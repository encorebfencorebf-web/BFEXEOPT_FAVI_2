package gameObjects.ui.notes;

import backend.animation.PsychAnimationController;
import flixel.addons.effects.FlxSkewedSprite;

import shaders.RGBPalette;
import shaders.RGBPalette.RGBShaderReference;

using StringTools;

class StrumNote extends FlxSkewedSprite
{
	public var rgbShader:RGBShaderReference;
	public var resetAnim:Float = 0;
	private var noteData:Int = 0;
	public var direction:Float = 90;//plan on doing scroll directions soon -bb
	public var downScroll:Bool = false;//plan on doing scroll directions soon -bb
	public var sustainReduce:Bool = true;

	private var player:Int;

	public var inSettings:Bool = false;

	public var texture(default, set):String = null;
	public function set_texture(value:String):String {
		if(texture != value) {
			texture = value;
			reloadNote();
		}
		return value;
	}

	public var useRGBShader:Bool = true;
	public function new(x:Float, y:Float, leData:Int, player:Int, ?inSettings:Bool = false) {
		animation = new PsychAnimationController(this);
		this.inSettings = inSettings;

		rgbShader = new RGBShaderReference(this, Note.initializeGlobalRGBShader(leData));
		rgbShader.enabled = false;
		if(PlayState.SONG != null && PlayState.SONG.disableNoteRGB) useRGBShader = false;

		var arr:Array<FlxColor> = PlayState.isPixelStage ? ClientPrefs.data.arrowRGBPixel[leData] : ClientPrefs.data.arrowRGB[leData];

		if(!inSettings)
		{
			if(PlayState.curStage == "menuSongs") arr = [0xFFFFFFFF, 0xFFFFFFFF, 0xFFFFFFFF];
			if(PlayState.curStage == "waltRoom") arr = [0xFFFDD577, 0xFFFEEECA, 0xFF6F4F0D];
			if(PlayState.isGreyscale) arr = Note.arrowRGBGreyscale[leData]; // tabel bersama
		}

		if(leData <= arr.length)
		{
			@:bypassAccessor
			{
				rgbShader.r = arr[0];
				rgbShader.g = arr[1];
				rgbShader.b = arr[2];
			}
		}

		this.player = player;
		this.noteData = leData;
		super(x, y);

		texture = pilihSkin(); //Load texture and anims
		scrollFactor.set();
	}

	function pilihSkin():String
	{
		var skin:String = Note.defaultNoteSkin;

		if (PlayState.SONG != null && !inSettings)
		{
			var arrow:String = PlayState.SONG.arrowSkin;
			if (arrow != null && arrow.length > 1) skin = arrow;

			switch (arrow)
			{
				case "Mania":
					switch (FreeplayState.maniaSkin)
					{
						case 0: skin = "faviNotes/NOTE_assets-MANIA";
						case 1: skin = "faviNotes/NOTE_assets-MANIABAR";
						case 2: skin = "faviNotes/NOTE_assets-MANIACIRCLE";
					}
				case "Cartoon": skin = "faviNotes/NOTE_assets-CARTOON";
				case "Mercy": skin = "faviNotes/NOTE_assets-MERCY";
				case "Base Game": skin = "NOTE_assets";
				case "Sin": skin = "faviNotes/NOTE_assets-SIN";
				case "Cross": skin = "faviNotes/NOTE_assets-CROSS";
				case "Malfunction": skin = "faviNotes/NOTE_assets-MALFUNCTION";
				case "War": skin = "faviNotes/NOTE_assets-WAR";
				case "Birthday": skin = "faviNotes/NOTE_assets-BIRTHDAY";
				case "Default": skin = "faviNotes/NOTE_assets-DEFAULT";
			}
		}
		else if (PlayState.isPixelStage)
			skin = "faviNotes/NOTE_assets-MALFUNCTION";

		var customSkin:String = skin + Note.getNoteSkinPostfix();
		if(Paths.fileExists('images/$customSkin.png', IMAGE)) skin = customSkin;
		return skin;
	}

	public function reloadNote()
	{
		var lastAnim:String = null;
		if(animation.curAnim != null) lastAnim = animation.curAnim.name;

		var arah:Int = Std.int(Math.abs(noteData)) % 4;

		if(PlayState.isPixelStage)
		{
			var graphic = Paths.image('pixelUI/' + texture);
			loadGraphic(graphic, true, Math.floor(graphic.width / 4), Math.floor(graphic.height / 5));

			antialiasing = false;
			setGraphicSize(Std.int(width * PlayState.daPixelZoom));

			animation.add('green', [6]);
			animation.add('red', [7]);
			animation.add('blue', [5]);
			animation.add('purple', [4]);
			animation.add('static', [arah]);
			animation.add('pressed', [arah + 4, arah + 8], 12, false);
			animation.add('confirm', [arah + 12, arah + 16], arah == 2 ? 12 : 24, false);
		}
		else
		{
			frames = Paths.getSparrowAtlas(texture);
			animation.addByPrefix('green', 'arrowUP');
			animation.addByPrefix('blue', 'arrowDOWN');
			animation.addByPrefix('purple', 'arrowLEFT');
			animation.addByPrefix('red', 'arrowRIGHT');

			antialiasing = ClientPrefs.data.antialiasing;
			setGraphicSize(Std.int(width * 0.7));

			var nama:String = ['left', 'down', 'up', 'right'][arah];
			animation.addByPrefix('static', 'arrow' + nama.toUpperCase());
			animation.addByPrefix('pressed', nama + ' press', 24, false);
			animation.addByPrefix('confirm', nama + ' confirm', 24, false);
		}
		updateHitbox();

		if(lastAnim != null)
			playAnim(lastAnim, true);
	}

	public function postAddedToGroup() {
		playAnim('static');
		x += Note.swagWidth * noteData;
		x += 50;
		x += ((FlxG.width / 2) * player);
		ID = noteData;
	}

	override function update(elapsed:Float) {
		if(resetAnim > 0) {
			resetAnim -= elapsed;
			if(resetAnim <= 0) {
				playAnim('static');
				resetAnim = 0;
			}
		}
		if(!PlayState.isPixelStage && animation.curAnim != null && animation.curAnim.name == 'confirm')
			centerOrigin();

		super.update(elapsed);
	}

	public function playAnim(anim:String, ?force:Bool = false) {
		animation.play(anim, force);
		centerOffsets();
		centerOrigin();
		if(useRGBShader) rgbShader.enabled = (animation.curAnim != null && animation.curAnim.name != 'static');
	}
}
