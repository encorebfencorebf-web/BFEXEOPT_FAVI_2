package modcharting;

import flixel.graphics.tile.FlxDrawTrianglesItem.DrawData;
import openfl.geom.Vector3D;
import flixel.FlxStrip;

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
        loadGraphic(daNote.updateFramePixels());
        shader = daNote.shader;
        for (uv in noteUV)
        {
            uvtData.push(uv);
            vertices.push(0);
        }
        for (ind in noteIndices)
            indices.push(ind);
    }

    public function constructVertices(noteData:NotePositionData, thisNotePos:Vector3D, nextHalfNotePos:NotePositionData, nextNotePos:NotePositionData, flipGraphic:Bool, reverseClip:Bool)
    {
        // tulis langsung ke vertices: tanpa Array dan DrawData baru tiap frame
        var width = daNote.frameWidth;
        var halfWidth = width * (1 / -nextHalfNotePos.z) * noteData.scaleX;

        if (flipGraphic)
        {
            setRow(0, nextNotePos.x, nextNotePos.y, width * (1 / -nextNotePos.z) * noteData.scaleX);
            setRow(4, nextHalfNotePos.x, nextHalfNotePos.y, halfWidth);
            setRow(8, thisNotePos.x, thisNotePos.y, width * (1 / -thisNotePos.z) * nextNotePos.scaleX);
        }
        else
        {
            setRow(0, thisNotePos.x, thisNotePos.y, width * (1 / -thisNotePos.z) * noteData.scaleX);
            setRow(4, nextHalfNotePos.x, nextHalfNotePos.y, halfWidth);
            setRow(8, nextNotePos.x, nextNotePos.y, width * (1 / -nextNotePos.z) * nextNotePos.scaleX);
        }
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
