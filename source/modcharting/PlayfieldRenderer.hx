package modcharting;

import flixel.math.FlxMath;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import openfl.geom.Vector3D;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.FlxSprite;
import flixel.FlxG;
import modcharting.Modifier;

import states.PlayState;
import gameObjects.ui.notes.Note;
import gameObjects.ui.notes.StrumNote;

using StringTools;

class PlayfieldRenderer extends FlxSprite //extending flxsprite just so i can edit draw
{
    public var strumGroup:FlxTypedGroup<StrumNote>;
    public var notes:FlxTypedGroup<Note>;
    public var instance:MusicBeatState;
    public var playStateInstance:PlayState;
    public var playfields:Array<Playfield> = []; //adding an extra playfield will add 1 for each player

    public var isInvertColors:Bool = false;

    public var eventManager:ModchartEventManager;
    public var modifierTable:ModTable;
    public var tweenManager:FlxTweenManager;

    public var modchart:ModchartFile;
    public var inEditor:Bool = false;
    public var editorPaused:Bool = false;

    public var speed:Float = 1.0;

    public var modifiers(get, default):Map<String, Modifier>;

    private function get_modifiers() : Map<String, Modifier>
    {
        return modifierTable.modifiers; //back compat with lua modcharts
    }

    // ===== MODE RINGAN (HP) =====
    public var lite:Bool = #if mobile true #else false #end;
    // note yang lebih jauh dari ini tidak dihitung (1800 = sekitar 810 pixel).
    // Naikkan kalau ada note yang terlihat muncul mendadak.
    public var cullDistance:Float = 1800;

    var isEditorPlay:Bool = false;
    var positionList:Array<NotePositionData> = [];
    var needSort:Bool = false;
    var warnaTerbalik:Bool = false;


    public function new(strumGroup:FlxTypedGroup<StrumNote>, notes:FlxTypedGroup<Note>,instance:MusicBeatState)
    {
        super(0,0);
        this.strumGroup = strumGroup;
        this.notes = notes;
        this.instance = instance;
        isEditorPlay = Std.isOfType(instance, states.editors.EditorPlayState);
        if (Std.isOfType(instance, PlayState))
            playStateInstance = cast instance; //so it just casts once

        strumGroup.visible = false; //drawing with renderer instead
        notes.visible = false;

        //fix stupid crash because the renderer in playstate is still technically null at this point and its needed for json loading
        instance.playfieldRenderer = this;

        tweenManager = new FlxTweenManager();
        eventManager = new ModchartEventManager(this);
        modifierTable = new ModTable(instance, this);
        addNewPlayfield(0,0,0);
        if (!isEditorPlay)
            modchart = new ModchartFile(this);
    }


    public function addNewPlayfield(?x:Float = 0, ?y:Float = 0, ?z:Float = 0, ?alpha:Float = 1)
    {
        playfields.push(new Playfield(x,y,z,alpha));
    }

    override function update(elapsed:Float)
    {
        eventManager.update(elapsed);
        tweenManager.update(elapsed); //should be automatically paused when you pause in game

        // Bless shit: note hanya diwarnai ulang selama terbalik, plus sekali saat kembali normal
        if (isInvertColors)
        {
            warnai(-1, 255);
            warnaTerbalik = true;
        }
        else if (warnaTerbalik)
        {
            warnai(1, 0);
            warnaTerbalik = false;
        }

        super.update(elapsed);
    }

    function warnai(kali:Float, tambah:Float)
    {
        for (spr in strumGroup.members)
            if (spr != null) spr.setColorTransform(kali, kali, kali, 1, tambah, tambah, tambah, 0);
        for (note in notes.members)
        {
            if (note == null) continue;
            note.setColorTransform(kali, kali, kali, 1, tambah, tambah, tambah, 0);
            if (note.mesh != null) note.mesh.setColorTransform(kali, kali, kali, 1, tambah, tambah, tambah, 0);
        }
    }


    override public function draw()
    {
        if (alpha == 0 || !visible)
            return;

        strumGroup.cameras = this.cameras;
        notes.cameras = this.cameras;

        try
        {
            drawStuff(getNotePositions());
        }
        catch (e)
        {
            trace(e);
        }
    }


    private function addDataToStrum(strumData:NotePositionData, strum:StrumNote)
    {
        strum.x = strumData.x;
        strum.y = strumData.y;
        strum.angle = strumData.angle;
        strum.alpha = strumData.alpha;
        strum.scale.x = strumData.scaleX;
        strum.scale.y = strumData.scaleY;
        strum.skew.x = strumData.skewX;
        strum.skew.y = strumData.skewY;
    }

    private function getDataForStrum(i:Int, pf:Int)
    {
        var strumX = NoteMovement.defaultStrumX[i];
        var strumY = NoteMovement.defaultStrumY[i];
        var strumZ = 0;
        var strumScaleX = NoteMovement.defaultScale[i];
        var strumScaleY = NoteMovement.defaultScale[i];
        var strumSkewX = NoteMovement.defaultSkewX[i];
        var strumSkewY = NoteMovement.defaultSkewY[i];
        if (ModchartUtil.getIsPixelStage(instance))
        {
            //work on pixel stages
            strumScaleX = 1*PlayState.daPixelZoom;
            strumScaleY = 1*PlayState.daPixelZoom;
        }
        if (isEditorPlay && ClientPrefs.data.middleScroll)
        {
            switch (i)
            {
                case 0 | 1 | 2 | 3:
                    strumX = -9999999;
                    strumY = 9999999;
            }
        }

        if (PlayState.curStage == "menuSongs")
        {
            switch (i)
            {
                case 0 | 1 | 2 | 3:
                    strumX = -9999999;
                    strumY = 9999999;
                case 4 | 5 | 6 | 7:
                    strumX += 11;
                    strumY += 10;
                    strumZ -= 25;
            }
        }

        var strumData:NotePositionData = NotePositionData.get();
        strumData.setupStrum(strumX, strumY, strumZ, i, strumScaleX, strumScaleY, strumSkewX, strumSkewY, pf);
        playfields[pf].applyOffsets(strumData);
        modifierTable.applyStrumMods(strumData, i, pf);
        return strumData;
    }

    private function addDataToNote(noteData:NotePositionData, daNote:Note)
    {
        daNote.x = noteData.x;
        daNote.y = noteData.y;
        daNote.z = noteData.z;
        daNote.angle = noteData.angle;
        daNote.alpha = noteData.alpha;
        daNote.scale.x = noteData.scaleX;
        daNote.scale.y = noteData.scaleY;
        daNote.skew.x = noteData.skewX;
        daNote.skew.y = noteData.skewY;
    }

    private function createDataFromNote(noteIndex:Int, playfieldIndex:Int, curPos:Float, noteDist:Float, incomingAngle:Array<Float>)
    {
        var daNote = notes.members[noteIndex];
        var noteX = daNote.x;
        var noteY = daNote.y;
        var noteZ = daNote.z;
        var lane = getLane(noteIndex);
        var noteScaleX = NoteMovement.defaultScale[lane];
        var noteScaleY = NoteMovement.defaultScale[lane];

        if (ModchartUtil.getIsPixelStage(instance))
        {
            //work on pixel stages
            noteScaleX = 1*PlayState.daPixelZoom;
            noteScaleY = 1*PlayState.daPixelZoom;
        }
        if (isEditorPlay && ClientPrefs.data.middleScroll)
        {
            switch (noteIndex)
            {
                case 0 | 1 | 2 | 3:
                    noteX = -9999999;
                    noteY = 9999999;
            }
        }

        var noteData:NotePositionData = NotePositionData.get();
        noteData.setupNote(noteX, noteY, noteZ, lane, noteScaleX, noteScaleY, daNote.skew.x, daNote.skew.y, playfieldIndex, daNote.multAlpha,
            curPos, noteDist, incomingAngle[0], incomingAngle[1], daNote.strumTime, noteIndex);
        playfields[playfieldIndex].applyOffsets(noteData);
        return noteData;
    }

    private function getNoteCurPos(noteIndex:Int, strumTimeOffset:Float = 0, ?pf:Int = 0)
    {
        var daNote = notes.members[noteIndex];
        var scroll = getCorrectScrollSpeed();

        if (daNote.isSustainNote)
        {
            var downscroll = ModchartUtil.getDownscroll(instance);
            var perStep:Int = Std.int(Conductor.stepCrochet / scroll);
            var noteDist = modifierTable.applyNoteDistMods(getNoteDist(noteIndex), getLane(noteIndex), pf);

            if (downscroll)
                strumTimeOffset -= perStep; //psych does this to fix its sustains but that breaks the visuals so basically reverse it back to normal

            strumTimeOffset += perStep;
            if (downscroll)
            {
                if (noteDist > 0)
                    strumTimeOffset -= Std.int(Conductor.stepCrochet);
            }
            else
            {
                strumTimeOffset -= perStep;
                if (noteDist > 0)
                    strumTimeOffset -= Std.int(Conductor.stepCrochet);
            }
        }

        return ((Conductor.songPosition - daNote.strumTime) + strumTimeOffset) * scroll;
    }

    private function getLane(noteIndex:Int)
    {
        return (notes.members[noteIndex].mustPress ? notes.members[noteIndex].noteData+NoteMovement.keyCount : notes.members[noteIndex].noteData);
    }

    private function getNoteDist(noteIndex:Int)
    {
        return ModchartUtil.getDownscroll(instance) ? 0.45 : -0.45;
    }


    private function getNotePositions()
    {
        var notePositions = positionList;
        // kembalikan data frame sebelumnya ke pool
        for (data in notePositions)
            data.put();
        notePositions.resize(0);
        needSort = false;
        var songSpeed = getCorrectScrollSpeed();
        var canCull:Bool = lite && !inEditor;

        for (pf in 0...playfields.length)
        {
            for (i in 0...strumGroup.members.length)
            {
                var strumData = getDataForStrum(i, pf);
                if (strumData.z != 0) needSort = true;
                notePositions.push(strumData);
            }
            for (i in 0...notes.members.length)
            {
                var daNote = notes.members[i];
                if (daNote == null || !daNote.exists) continue;

                var lane = getLane(i);
                var curPos = getNoteCurPos(i, 0, pf);
                curPos = modifierTable.applyCurPosMods(lane, curPos, pf);

                if (canCull && curPos < -cullDistance)
                    continue;

                var noteDist = modifierTable.applyNoteDistMods(getNoteDist(i), lane, pf);

                if (daNote.isSustainNote && curPos >= 0 && (daNote.wasGoodHit || daNote.prevNote.wasGoodHit))
                    curPos = 0; // sustain clip

                var incomingAngle:Array<Float> = modifierTable.applyIncomingAngleMods(lane, curPos, pf);
                if (noteDist < 0)
                    incomingAngle[0] += 180; // make it match for both scrolls

                // get the general note path
                NoteMovement.setNotePath(daNote, lane, songSpeed, curPos, noteDist, incomingAngle[0], incomingAngle[1]);

                var noteData = createDataFromNote(i, pf, curPos, noteDist, incomingAngle);
                modifierTable.applyNoteMods(noteData, lane, curPos, pf);

                if (noteData.z != 0) needSort = true;
                notePositions.push(noteData);
            }
        }
        // sort by z before drawing (dilewati kalau semua z = 0)
        if (needSort)
            notePositions.sort(sortByZ);
        return notePositions;
    }

    static function sortByZ(a:NotePositionData, b:NotePositionData):Int
    {
        return a.z < b.z ? -1 : (a.z > b.z ? 1 : 0);
    }

    private function drawStrum(noteData:NotePositionData)
    {
        if (noteData.alpha <= 0)
            return;
        var strumNote = strumGroup.members[noteData.index];

        if (noteData.z != 0)
        {
            var thisNotePos = ModchartUtil.calculatePerspective(new Vector3D(noteData.x + (strumNote.width / 2), noteData.y + (strumNote.height / 2),
                noteData.z * 0.001),
                ModchartUtil.defaultFOV * (Math.PI / 180),
                -(strumNote.width / 2),
                -(strumNote.height / 2));

            noteData.x = thisNotePos.x;
            noteData.y = thisNotePos.y;
            noteData.scaleX *= (1 / -thisNotePos.z);
            noteData.scaleY *= (1 / -thisNotePos.z);
        }

        addDataToStrum(noteData, strumNote);
        strumNote.cameras = this.cameras;
        strumNote.draw();
    }

    private function drawNote(noteData:NotePositionData)
    {
        if (noteData.alpha <= 0)
            return;
        var daNote = notes.members[noteData.index];

        if (noteData.z != 0)
        {
            var thisNotePos = ModchartUtil.calculatePerspective(new Vector3D(noteData.x + (daNote.width / 2) + ModchartUtil.getNoteOffsetX(daNote, instance),
                noteData.y + (daNote.height / 2), noteData.z * 0.001),
                ModchartUtil.defaultFOV * (Math.PI / 180),
                -(daNote.width / 2),
                -(daNote.height / 2));

            noteData.x = thisNotePos.x;
            noteData.y = thisNotePos.y;
            noteData.scaleX *= (1 / -thisNotePos.z);
            noteData.scaleY *= (1 / -thisNotePos.z);
        }

        addDataToNote(noteData, daNote);
        daNote.cameras = this.cameras;
        daNote.draw();
    }

    private function drawSustainNote(noteData:NotePositionData)
    {
        if (noteData.alpha <= 0)
            return;

        var daNote = notes.members[noteData.index];
        if (daNote.mesh == null)
            daNote.mesh = new SustainStrip(daNote);

        daNote.alpha = noteData.alpha;
        daNote.mesh.alpha = daNote.alpha;

        var downscroll = ModchartUtil.getDownscroll(instance);
        // makes the sustain match the center of the parent note when at weird angles
        var halfArrow = NoteMovement.arrowSizes[noteData.lane] / 2;

        var thisNotePos = ModchartUtil.calculatePerspective(new Vector3D(noteData.x+(daNote.width/2)+ModchartUtil.getNoteOffsetX(daNote, instance), noteData.y+halfArrow, noteData.z*0.001),
            ModchartUtil.defaultFOV*(Math.PI/180), -(daNote.width/2), 0);

        var timeToNextSustain = ModchartUtil.getFakeCrochet() / 4;
        if (noteData.noteDist < 0)
            timeToNextSustain *= -1; // weird shit that fixes upscroll lol

        // mode ringan: titik tengah tidak dihitung lewat modifier
        var half:NotePositionData = lite ? null : getSustainPoint(noteData, timeToNextSustain * (downscroll ? 0.458 : 0.548));
        var next:NotePositionData = getSustainPoint(noteData, timeToNextSustain + (downscroll ? 2.2 : -2.2));

        // mod/bound to 360, add 360 for negative angles, mod again just in case
        var fixedAngY = ((noteData.incomingAngleY%360)+360)%360;
        var reverseClip = (fixedAngY > 90 && fixedAngY < 270);
        var flipGraphic = (noteData.noteDist > 0) ? !downscroll : downscroll;

        daNote.mesh.constructVertices(noteData, thisNotePos, half, next, flipGraphic, reverseClip);

        if (half != null) half.put();
        next.put();

        daNote.mesh.cameras = this.cameras;
        daNote.mesh.draw();
    }

    private function drawStuff(notePositions:Array<NotePositionData>)
    {
        for (noteData in notePositions)
        {
            if (noteData.isStrum) // draw strum
                drawStrum(noteData);
            else if (!notes.members[noteData.index].isSustainNote) // draw note
                drawNote(noteData);
            else // draw Sustain
                drawSustainNote(noteData);
        }
    }

    function getSustainPoint(noteData:NotePositionData, timeOffset:Float):NotePositionData
    {
        var daNote:Note = notes.members[noteData.index];
        var lane:Int = noteData.lane;
        var pf:Int = noteData.playfieldIndex;

        var curPos:Float = getNoteCurPos(noteData.index, timeOffset);
        curPos = modifierTable.applyCurPosMods(lane, curPos, pf);

        if (curPos >= 0 && (daNote.wasGoodHit || daNote.prevNote.wasGoodHit))
            curPos = 0;
        var noteDist:Float = modifierTable.applyNoteDistMods(getNoteDist(noteData.index), lane, pf);
        var incomingAngle:Array<Float> = modifierTable.applyIncomingAngleMods(lane, curPos, pf);
        if (noteDist < 0)
            incomingAngle[0] += 180; //make it match for both scrolls
        //get the general note path for the next note
        NoteMovement.setNotePath(daNote, lane, getCorrectScrollSpeed(), curPos, noteDist, incomingAngle[0], incomingAngle[1]);
        //save the position data
        var point = createDataFromNote(noteData.index, pf, curPos, noteDist, incomingAngle);
        //add offsets to data with modifiers
        modifierTable.applyNoteMods(point, lane, curPos, pf);
        var finalNotePos = ModchartUtil.calculatePerspective(new Vector3D(point.x+(daNote.width/2)+ModchartUtil.getNoteOffsetX(daNote, instance), point.y+(NoteMovement.arrowSizes[lane]/2), point.z*0.001),
            ModchartUtil.defaultFOV*(Math.PI/180), -(daNote.width/2), 0);

        point.x = finalNotePos.x;
        point.y = finalNotePos.y;
        point.z = finalNotePos.z;

        return point;
    }

    public function getCorrectScrollSpeed()
    {
        if (inEditor)
            return PlayState.SONG.speed; //just use this while in editor so the instance shit works
        return ModchartUtil.getScrollSpeed(playStateInstance);
    }

    override public function destroy()
    {
        for (data in positionList)
            data.put();
        positionList.resize(0);

        if (!isEditorPlay && modchart != null)
        {
            #if hscript
            for (customMod in modchart.customModifiers)
            {
                customMod.destroy(); //make sure the interps are dead
            }
            #end
        }
        super.destroy();
    }
}
