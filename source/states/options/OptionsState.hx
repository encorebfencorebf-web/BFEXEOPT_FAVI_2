package states.options;

import flash.text.TextField;
import lime.utils.Assets;
import haxe.Json;
import flixel.input.keyboard.FlxKey;

class OptionsState extends MusicBeatState
{
	var options:Array<String> = [
		'Note Colors', 
		'Preferences',
		'Graphics',
		'Gameplay',
		'Controls',
		'Note Offsets'
	];

	private static var curSelected:Int = 0;
	public static var menuBG:FlxSprite;
	var dogshitPath:String = 'Funkin_avi/options';
	var leaving:Bool = false;
	var nextAccept:Int = 5; // sama seperti di BaseOptionsMenu

	function openSelectedSubstate(label:String)
	{
		switch (label)
		{
			case 'Note Colors':
				openSubState(new NotesSubState());
			case 'Preferences':
				openSubState(new VisualsUISubState());
			case 'Controls':
				openSubState(new ControlsSubState());
			case 'Graphics':
				openSubState(new GraphicsSettingsSubState());
			case 'Gameplay':
				openSubState(new GameplaySettingsSubState());
			case 'Note Offsets':
				MusicBeatState.switchState(new NoteOffsetState());
		}
	}

	var selectorLeft:FlxSprite;
	var selectorRight:FlxSprite;

	var art:FlxSprite;
	var optionText:FlxSprite;

	var iForgot:FlxSprite;

	var shit:FlxText;

	public static var onPlayState:Bool = false;

	override function create()
	{
		#if desktop
		DiscordClient.changePresence("Options Menu", "Changing settings...", "icon", "gear");
		#end

		FlxG.stage.window.title = "Funkin.avi - Settings";
		leaving = false;
		nextAccept = 5;

		var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.image('$dogshitPath/background'));
		bg.setGraphicSize(FlxG.width, FlxG.height);
		bg.updateHitbox();
		bg.screenCenter();
		bg.antialiasing = ClientPrefs.data.antialiasing;
		add(bg);

		art = new FlxSprite().loadGraphic(Paths.image('$dogshitPath/art_${options[curSelected].toLowerCase()}'));
		art.scale.set(.7, .7);
		art.updateHitbox();
		art.screenCenter();
		art.y += 100;
		art.antialiasing = ClientPrefs.data.antialiasing;
		add(art);

		if (!ClientPrefs.data.lowQuality)
		{
			var gradient:FlxSprite = new FlxSprite().loadGraphic(Paths.image('Funkin_avi/filters/gradient'));
			gradient.scrollFactor.set(0, 0);
			gradient.setGraphicSize(Std.int(gradient.width * 0.75));
			gradient.updateHitbox();
			gradient.screenCenter();
			gradient.antialiasing = true;
			gradient.scale.x += .1;
			add(gradient);

			var scratchStuff:FlxSprite = new FlxSprite();
			scratchStuff.frames = Paths.getSparrowAtlas('Funkin_avi/filters/scratchShit');
			scratchStuff.scale.set(2.5, 2.5); // [resize_states]
			scratchStuff.animation.addByPrefix('idle', 'scratch thing 1', 24, true);
			scratchStuff.animation.play('idle');
			scratchStuff.screenCenter();
			scratchStuff.scale.x = 1.1;
			scratchStuff.scale.y = 1.1;
			add(scratchStuff);

			var grain:FlxSprite = new FlxSprite();
			grain.frames = Paths.getSparrowAtlas('Funkin_avi/filters/Grainshit');
			grain.animation.addByPrefix('idle', 'grains 1', 24, true);
			grain.animation.play('idle');
			grain.screenCenter();
			grain.scale.x = 1.1;
			grain.scale.y = 1.1;
			add(grain);
		}

		curSelected = 0;

		shit = new FlxText(0, FlxG.height * 0.1, 0);
		shit.setFormat(Paths.font("disneyFreeplayFont.ttf"), 40, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
		add(shit);

		changeSelection();
		ClientPrefs.saveSettings();

		super.create();
		#if mobile
		addTouchPad("LEFT_RIGHT", "A_B");
		#end
	}

	// sembunyikan tombol state ini saat substate pengaturan terbuka, supaya tidak menumpuk
	override function openSubState(SubState:flixel.FlxSubState)
	{
		#if mobile
		if (touchPad != null) touchPad.visible = false;
		#end
		super.openSubState(SubState);
	}

	override function closeSubState()
	{
		super.closeSubState();
		nextAccept = 5;
		#if mobile
		if (touchPad != null) touchPad.visible = true;
		#end
		ClientPrefs.saveSettings();
	}

	// true kalau jari sedang menyentuh salah satu tombol touchpad
	function touchOnPad():Bool
	{
		#if mobile
		if (touchPad == null || touchPadCam == null) return false;
		for (b in touchPad.members)
			if (b != null && b.exists && b.visible && FlxG.mouse.overlaps(b, touchPadCam))
				return true;
		#end
		return false;
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);

		if (leaving) return;

		// abaikan input beberapa frame setelah submenu ditutup
		if (nextAccept > 0)
		{
			nextAccept -= 1;
			return;
		}

		var left:Bool = controls.UI_LEFT_P;
		var right:Bool = controls.UI_RIGHT_P;
		var back:Bool = controls.BACK;
		var accept:Bool = controls.ACCEPT;

		#if mobile
		if (touchPad != null)
		{
			if (touchPad.buttonLeft.justPressed) left = true;
			if (touchPad.buttonRight.justPressed) right = true;
			if (touchPad.buttonB.justPressed) back = true;
			if (touchPad.buttonA.justPressed) accept = true;
		}
		#end

		if (left)
		{
			changeSelection(-1);
		}
		if (right)
		{
			changeSelection(1);
		}

		if (FlxG.mouse.justPressed && !touchOnPad())
		{
			if (FlxG.mouse.overlaps(art))
			{
				openSelectedSubstate(options[curSelected]);
			}
		}

		if (back)
		{
			leaving = true;
			FlxG.sound.play(Paths.sound('funkinAVI/menu/selectSfx'));
			if(onPlayState)
			{
				StageData.loadDirectory(PlayState.SONG);
				LoadingState.loadAndSwitchState(new PlayState());
				FlxG.sound.music.volume = 0;
			}
			else 
			{
				if (FlxG.random.bool(8) && GameData.episode1FPLock == "unlocked")
				{
					FlxG.sound.music.fadeOut(0.5);
					MusicBeatState.switchState(new states.menus.legacy.LegacyMenuState());
				}
				else
					MusicBeatState.switchState(new MainMenuState());
			}
			return;
		}

		if (accept)
		{
			openSelectedSubstate(options[curSelected]);
		}
	}

	function changeSelection(change:Int = 0)
	{
		curSelected = FlxMath.wrap(curSelected + change, 0, options.length - 1);

		art.loadGraphic(Paths.image('$dogshitPath/art_${options[curSelected].toLowerCase()}'));
		shit.text = '< ${options[curSelected]} >';
		shit.x = (FlxG.width - shit.width) * .5;

		switch (curSelected)
		{
			case 1:
				art.setPosition(((FlxG.width - art.width) / 2) + 150, ((FlxG.height - art.height) / 2) + 200);
				art.scale.set(.7, .7);
				art.updateHitbox();
				art.screenCenter();
				art.y += 100;
			case 2:
				art.setPosition(((FlxG.width - art.width) / 2) + 170, ((FlxG.height - art.height) / 2) + 170);
				art.scale.set(.35, .35);
				art.updateHitbox();
				art.screenCenter();
				art.y += 100;
			case 3:
				art.setPosition(((FlxG.width - art.width) / 2) + 150, ((FlxG.height - art.height) / 2) + 200);
				art.scale.set(.35, .35);
				art.updateHitbox();
				art.screenCenter();
				art.y += 100;

			default:
				art.setPosition(((FlxG.width - art.width) / 2) + 150, ((FlxG.height - art.height) / 2) + 200);
				art.scale.set(.5, .5);
				art.updateHitbox();
				art.screenCenter();
				art.y += 100;
		}

		FlxG.sound.play(Paths.sound('funkinAVI/menu/scrollSfx'));
	}
}
