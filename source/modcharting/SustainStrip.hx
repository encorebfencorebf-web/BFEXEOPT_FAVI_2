package modcharting;

import flixel.FlxG;
import flixel.FlxStrip;
import flixel.graphics.FlxGraphic;
import openfl.geom.Vector3D;
import gameObjects.ui.notes.Note;

class SustainStrip extends FlxStrip
{
    private static final noteUV:Array<Float> = [
        0,0, //top left
        1,0, //top right
        0,0.5, //half left
        1,0.5, //half right
        0,1, //bottom left
        1,1, //bottom right
    ];
    private static final noteIndices:Array<Int> = [
        0,1,2,1,3,2, 2,3,4,3,4,5
        //makes 4 triangles
    ];

    private var daNote:Note;

    override public function new(daNote:Note)
    {
        this.daNote = daNote;
        daNote.alpha = 1;
        super(0,0);
        loadGraphic(ambilGambar(daNote));
        shader = daNote.shader;
        for (uv in noteUV)
        {
            uvtData.push(uv);
            vertices.push(0);
        }
        for (ind in noteIndices)
            indices.push(ind);
    }

    // potongan dengan frame yang sama memakai satu gambar bersama (hemat RAM)
    static function ambilGambar(note:Note):FlxGraphic
    {
        var key:String = 'sustain_' + note.graphic.key + note.frame.frame.toString() + note.flipX + note.flipY;
        var gambar:FlxGraphic = FlxG.bitmap.get(key);
        if (gambar == null)
            gambar = FlxG.bitmap.add(note.updateFramePixels().clone(), false, key);
        return gambar;
    }

    // nextHalfNotePos boleh null (mode ringan): titik tengah dihitung dari kedua ujung
    public function constructVertices(noteData:NotePositionData, thisNotePos:Vector3D, nextHalfNotePos:NotePositionData, nextNotePos:NotePositionData, flipGraphic:Bool, reverseClip:Bool)
    {
        var width = daNote.frameWidth;
        var lebarIni = width * (1 / -thisNotePos.z) * (flipGraphic ? nextNotePos.scaleX : noteData.scaleX);
        var lebarUjung = width * (1 / -nextNotePos.z) * (flipGraphic ? noteData.scaleX : nextNotePos.scaleX);
        var atas:Int = flipGraphic ? 8 : 0;
        var bawah:Int = flipGraphic ? 0 : 8;

        setRow(atas, thisNotePos.x, thisNotePos.y, lebarIni);
        setRow(bawah, nextNotePos.x, nextNotePos.y, lebarUjung);

        if (nextHalfNotePos != null)
            setRow(4, nextHalfNotePos.x, nextHalfNotePos.y, width * (1 / -nextHalfNotePos.z) * noteData.scaleX);
        else
            setRow(4, (thisNotePos.x + nextNotePos.x) * 0.5, (thisNotePos.y + nextNotePos.y) * 0.5, (lebarIni + lebarUjung) * 0.5);
    }

    // satu baris = titik kiri dan titik kanan
    private inline function setRow(i:Int, x:Float, y:Float, w:Float)
    {
        vertices[i] = x;
        vertices[i + 1] = y;
        vertices[i + 2] = x + w;
        vertices[i + 3] = y;
    }
}
