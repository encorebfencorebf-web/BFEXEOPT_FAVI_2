package mobile.backend;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.input.IFlxInput;
import flixel.math.FlxPoint;
import lime.ui.Touch;
import openfl.Lib;

/**
 * Satu jari di layar, dibaca langsung dari Lime (nilai 0-1), bukan dari pembacaan sentuhan Flixel
 * yang bisa bergeser. Posisinya dihitung sendiri dari ukuran stage yang benar.
 */
class FixTouch implements IFlxInput
{
	public var id:Int;
	public var nx:Float;
	public var ny:Float;

	/** 0 = tidak ada, 1 = baru ditekan, 2 = ditahan, 3 = baru dilepas */
	public var state:Int = 1;
	public var fresh:Bool = true;
	public var pendingRelease:Bool = false;

	public var justReleased(get, never):Bool;
	public var released(get, never):Bool;
	public var pressed(get, never):Bool;
	public var justPressed(get, never):Bool;

	public function new(id:Int, nx:Float, ny:Float)
	{
		this.id = id;
		this.nx = nx;
		this.ny = ny;
	}

	inline function get_justReleased():Bool
		return state == 3;

	inline function get_released():Bool
		return state == 3 || state == 0;

	inline function get_pressed():Bool
		return state == 1 || state == 2;

	inline function get_justPressed():Bool
		return state == 1;

	/**
	 * Posisi jari di dunia kamera tertentu, rumusnya sama dengan Flixel
	 * tetapi dimulai dari ukuran stage yang benar.
	 */
	public function getWorldPosition(camera:FlxCamera, ?result:FlxPoint):FlxPoint
	{
		if (result == null)
			result = FlxPoint.get();

		var st = Lib.current.stage;
		var sx:Float = nx * st.stageWidth;
		var sy:Float = ny * st.stageHeight;

		// stage -> layar game (membuang bar hitam dan skala)
		var gx:Float = (sx - FlxG.game.x) / FlxG.scaleMode.scale.x;
		var gy:Float = (sy - FlxG.game.y) / FlxG.scaleMode.scale.y;

		// layar game -> tampilan kamera -> dunia kamera
		var vx:Float = (gx - camera.x - camera.width * 0.5) / camera.zoom + camera.width * 0.5;
		var vy:Float = (gy - camera.y - camera.height * 0.5) / camera.zoom + camera.height * 0.5;

		return result.set(vx + camera.scroll.x, vy + camera.scroll.y);
	}
}

class TouchFix
{
	public static var list:Array<FixTouch> = [];

	/** true setelah event sentuhan Lime pertama diterima; sebelum itu tombol memakai jalur Flixel biasa */
	public static var working:Bool = false;

	static var inited:Bool = false;
	static var queue:Array<{kind:Int, id:Int, x:Float, y:Float}> = [];

	public static function init():Void
	{
		if (inited)
			return;
		inited = true;

		Touch.onStart.add(function(t:Touch)
		{
			working = true;
			queue.push({kind: 0, id: t.id, x: t.x, y: t.y});
		});
		Touch.onMove.add(function(t:Touch)
		{
			queue.push({kind: 1, id: t.id, x: t.x, y: t.y});
		});
		Touch.onEnd.add(function(t:Touch)
		{
			queue.push({kind: 2, id: t.id, x: t.x, y: t.y});
		});
		Touch.onCancel.add(function(t:Touch)
		{
			queue.push({kind: 2, id: t.id, x: t.x, y: t.y});
		});

		// diproses sekali per frame, sebelum state/tombol diperbarui
		FlxG.signals.preUpdate.add(process);
	}

	static function find(id:Int):Null<FixTouch>
	{
		for (t in list)
			if (t.id == id)
				return t;
		return null;
	}

	static function process():Void
	{
		// 1. luruhkan status dari frame sebelumnya
		var i:Int = list.length;
		while (--i >= 0)
		{
			var t:FixTouch = list[i];
			t.fresh = false;

			if (t.state == 3)
				list.splice(i, 1);
			else if (t.pendingRelease)
			{
				t.pendingRelease = false;
				t.state = 3;
			}
			else if (t.state == 1)
				t.state = 2;
		}

		// 2. terapkan event baru
		for (e in queue)
		{
			var t:Null<FixTouch> = find(e.id);
			switch (e.kind)
			{
				case 0:
					if (t != null)
						list.remove(t);
					list.push(new FixTouch(e.id, e.x, e.y));
				case 1:
					if (t != null)
					{
						t.nx = e.x;
						t.ny = e.y;
					}
				case 2:
					if (t != null)
					{
						t.nx = e.x;
						t.ny = e.y;
						if (t.fresh)
							t.pendingRelease = true; // beri satu frame "baru ditekan" dulu
						else if (t.state != 3)
							t.state = 3;
					}
			}
		}
		queue = [];
	}
}
