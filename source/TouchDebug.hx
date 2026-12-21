package;

import flixel.FlxG;
import openfl.events.Event;
import openfl.text.TextField;
import openfl.text.TextFormat;

/**
 * Sementara: menampilkan angka posisi sentuhan untuk mencari hitbox yang geser.
 */
class TouchDebug extends TextField
{
	var last:String = "belum disentuh";

	public function new()
	{
		super();
		x = 10;
		y = 60;
		width = 800;
		height = 180;
		selectable = false;
		mouseEnabled = false;
		defaultTextFormat = new TextFormat("_sans", 20, 0xFFFF00);
		addEventListener(Event.ENTER_FRAME, refresh);
	}

	function refresh(_):Void
	{
		if (FlxG.game == null || FlxG.scaleMode == null) return;

		for (touch in FlxG.touches.list)
		{
			var p = touch.getScreenPosition();
			last = 'jari di layar: ${Std.int(FlxG.stage.mouseX)}, ${Std.int(FlxG.stage.mouseY)}'
				+ '\njari di game: ${Std.int(p.x)}, ${Std.int(p.y)}';
			p.put();
		}

		var mode = FlxG.scaleMode;
		text = last
			+ '\nstage: ${FlxG.stage.stageWidth} x ${FlxG.stage.stageHeight}'
			+ '\ngame.x: ${FlxG.game.x}  offset: ${mode.offset.x}'
			+ '\nscale: ${mode.scale.x}, ${mode.scale.y}'
			+ '\ngameSize: ${mode.gameSize.x}  FlxG.width: ${FlxG.width}'
			+ '\ncamera.x: ${FlxG.camera.x}  zoom: ${FlxG.camera.zoom}';
	}
}
