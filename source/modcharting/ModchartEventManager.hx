package modcharting;

import haxe.ds.ArraySort;

class ModchartEventManager
{
    private var renderer:PlayfieldRenderer;
    private var events:Array<ModchartEvent> = [];
    private var needSort:Bool = false;

    public function new(renderer:PlayfieldRenderer)
    {
        this.renderer = renderer;
    }

    public function update(elapsed:Float)
    {
        // urutkan hanya kalau ada event baru, bukan tiap frame
        if (needSort)
        {
            ArraySort.sort(events, compareEvents);
            needSort = false;
        }

        while (events.length > 0 && Conductor.songPosition >= events[0].time)
        {
            var event:ModchartEvent = events.shift();
            event.func(event.args);
        }
        Modifier.beat = ((Conductor.songPosition * 0.001) * (Conductor.bpm / 60));
    }

    static function compareEvents(a:ModchartEvent, b:ModchartEvent):Int
    {
        if (a.time < b.time) return -1;
        if (a.time > b.time) return 1;
        return 0;
    }

    public function addEvent(beat:Float, func:Array<String>->Void, args:Array<String>)
    {
        events.push(new ModchartEvent(ModchartUtil.getTimeFromBeat(beat), func, args));
        needSort = true;
    }

    public function clearEvents()
    {
        events = [];
        needSort = false;
    }
}
