package;

import backend.Framerate;

import flixel.graphics.FlxGraphic;
import flixel.FlxGame;
import flixel.FlxState;
import haxe.io.Path;
import openfl.Assets;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.display.StageScaleMode;
import lime.system.System as LimeSystem;
import lime.app.Application;
import states.menus.TitleState;
import mobile.backend.MobileScaleMode;
import openfl.events.KeyboardEvent;
#if COPYSTATE_ALLOWED
import states.CopyState;
#end

#if linux
import lime.graphics.Image;

@:cppInclude('./external/gamemode_client.h')
@:cppFileCode('
	#define GAMEMODE_AUTO
')
#end

class Main extends Sprite
{
	var gameWidth:Int = 1280; // Width of the game in pixels (might be less / more in actual pixels depending on your zoom).
	var gameHeight:Int = 720; // Height of the game in pixels (might be less / more in actual pixels depending on your zoom).
	public static var initialState:Class<FlxState> = /*EVILantileakState; *uncomment for playtest builds*/ TitleState; // The FlxState the game starts with.
	var zoom:Float = -1; // If -1, zoom is automatically calculated to fit the window dimensions.
	var framerate:Int = 60; // How many frames per second the game should run at.
	var skipSplash:Bool = true; // Whether to skip the flixel splash screen that appears in release mode.
	var startFullscreen:Bool = false; // Whether to start the game in fullscreen on desktop targets

	public static var fpsVar:Framerate;
	public static var debug:Bool = false;

	#if mobile
	public static final platform:String = "Phones";
	#else
	public static final platform:String = "PCs";
	#end

	// You can pretty much ignore everything from here on - your code should go in your states.

	public static function main():Void
	{
		Lib.current.addChild(new Main());
		#if cpp
		cpp.NativeGc.enable(true);
		cpp.NativeGc.run(true);
		#end
	}

	public function new()
	{
		super();
		#if mobile
		#if android
		StorageUtil.requestPermissions();
		#end
		Sys.setCwd(StorageUtil.getStorageDirectory());
		#end
		backend.CrashHandler.init();
		backend.FileLog.init();
		openfl.Lib.current.loaderInfo.uncaughtErrorEvents.addEventListener(openfl.events.UncaughtErrorEvent.UNCAUGHT_ERROR, backend.FileLog.onUncaught);
		trace('Main.new selesai init');

		#if windows
		@:functionCode("
		#include <windows.h>
		#include <winuser.h>
		setProcessDPIAware() // allows for more crisp visuals
		DisableProcessWindowsGhosting() // lets you move the window and such if it's not responding
		")
		#end

		if (stage != null)
		{
			init();
		}
		else
		{
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
	}

	private function init(?E:Event):Void
	{
		if (hasEventListener(Event.ADDED_TO_STAGE))
		{
			removeEventListener(Event.ADDED_TO_STAGE, init);
		}

		setupGame();
	}

	private function setupGame():Void
	{
		#if (openfl <= "9.2.0")
		var stageWidth:Int = Lib.current.stage.stageWidth;
		var stageHeight:Int = Lib.current.stage.stageHeight;

		if (zoom == -1)
		{
			var ratioX:Float = stageWidth / gameWidth;
			var ratioY:Float = stageHeight / gameHeight;
			zoom = Math.min(ratioX, ratioY);
			gameWidth = Math.ceil(stageWidth / zoom);
			gameHeight = Math.ceil(stageHeight / zoom);
		}
		#end

		ClientPrefs.loadDefaultKeys();
		Controls.instance = new Controls();

		var game:FlxGame = new FlxGame(gameWidth, gameHeight, Init, #if (flixel < "5.0.0") zoom, #end framerate, framerate, skipSplash, startFullscreen);
		@:privateAccess game._customSoundTray = gameObjects.ui.Soundtray;
		addChild(game);

		fpsVar = new Framerate(10, 3);
		fpsVar.textColor = FlxColor.WHITE;
		addChild(fpsVar);
		Lib.current.stage.align = "tl";
		Lib.current.stage.scaleMode = StageScaleMode.NO_SCALE;
		if(fpsVar != null) {
			fpsVar.visible = ClientPrefs.data.showFPS;
		}

		// teks kredit port, tampil di atas, di kanan FPS
		var portText = new openfl.text.TextField();
		portText.defaultTextFormat = new openfl.text.TextFormat("_sans", 16, 0xFFFFFF);
		portText.autoSize = openfl.text.TextFieldAutoSize.LEFT;
		portText.selectable = false;
		portText.mouseEnabled = false; // tidak menghalangi sentuhan
		portText.text = "Port Optimized| BF.EXE_OPT";
		addChild(portText);

		// diperbarui tiap frame karena lebar teks FPS bisa berubah
		var placePortText = function(_:Event)
		{
			var s:Float = Math.min(Lib.current.stage.stageWidth / 1280, Lib.current.stage.stageHeight / 720);
			portText.scaleX = portText.scaleY = s;
			portText.x = (fpsVar != null && fpsVar.visible) ? fpsVar.x + fpsVar.width + 12 * s : 10 * s;
			portText.y = (fpsVar != null) ? fpsVar.y : 3 * s;
		};
		placePortText(null);
		Lib.current.stage.addEventListener(Event.ENTER_FRAME, placePortText);

		#if linux
		var icon = Image.fromFile("icon.png");
		Lib.current.stage.window.setIcon(icon);
		#end

		#if desktop
		FlxG.stage.addEventListener(KeyboardEvent.KEY_UP, toggleFullScreen);
		#end

		#if html5
		FlxG.autoPause = false;
		FlxG.mouse.visible = false;
		#end

		#if DISCORD_ALLOWED
		#if DISCORD_ALLOWED DiscordClient.prepare(); #end
		#end

		#if android
		FlxG.android.preventDefaultKeys = [BACK];
		#end

		#if mobile
		LimeSystem.allowScreenTimeout = ClientPrefs.data.screensaver;
		FlxG.scaleMode = new MobileScaleMode();
		// perbaikan sentuhan yang bergeser: jaga lebar/tinggi jendela Lime tetap sama dengan stage
		Lib.current.stage.addEventListener(Event.ENTER_FRAME, syncWindowSize);
		// baca sentuhan langsung dari Lime, supaya tombol tidak bergantung pada pembacaan sentuhan Flixel
		mobile.backend.TouchFix.init();
		#end

		// shader coords fix
		FlxG.signals.gameResized.add(function (w, h) {
			if(fpsVar != null)
				fpsVar.positionFPS(10, 3, Math.min(Lib.current.stage.stageWidth / FlxG.width, Lib.current.stage.stageHeight / FlxG.height));
			if (FlxG.cameras != null) {
				for (cam in FlxG.cameras.list) {
					if (cam != null && cam.filters != null)
						resetSpriteCache(cam.flashSprite);
				}
			}

			if (FlxG.game != null)
			@:privateAccess {
				FlxG.game.__cacheBitmap = null;
				FlxG.game.__cacheBitmapData = null;
			}
		});
	}

	#if mobile
	// Sentuhan di Lime dihitung dari ukuran jendela yang tersimpan. Kalau ada kode yang mengubah ukuran itu
	// tanpa event resize sungguhan (mis. saat cutscene/lagu), sentuhan bergeser. Di sini ukurannya disamakan lagi dengan stage.
	@:access(lime.ui.Window)
	function syncWindowSize(_:Event):Void
	{
		var w = Application.current.window;
		var st = Lib.current.stage;
		if (w == null || st == null || st.stageWidth <= 0 || st.stageHeight <= 0) return;

		var realW:Int = Std.int(w.width * w.scale);
		var realH:Int = Std.int(w.height * w.scale);
		if (realW != st.stageWidth || realH != st.stageHeight)
		{
			trace('Ukuran jendela menyimpang: ${realW}x${realH}, stage ${st.stageWidth}x${st.stageHeight}. Disamakan.');
			w.__width = Std.int(st.stageWidth / w.scale);
			w.__height = Std.int(st.stageHeight / w.scale);
		}
	}
	#end

	static function resetSpriteCache(sprite:Sprite):Void {
		@:privateAccess {
			sprite.__cacheBitmap = null;
			sprite.__cacheBitmapData = null;
		}
	}

	// Code was entirely made by sqirra-rng for their fnf engine named "Izzy Engine", big props to them!!!
	// very cool person for real they don't get enough credit for their work
	#if CRASH_HANDLER
	function onCrash(e:UncaughtErrorEvent):Void
	{
		var errMsg:String = "";
		var path:String;
		var callStack:Array<StackItem> = CallStack.exceptionStack(true);
		var dateNow:String = Date.now().toString();

		dateNow = dateNow.replace(" ", "_");
		dateNow = dateNow.replace(":", "'");

		path = "./crash/" + "FunkinAVI_" + dateNow + ".txt";

		for (stackItem in callStack)
		{
			switch (stackItem)
			{
				case FilePos(s, file, line, column):
					errMsg += file + " (line " + line + ")\n";
				default:
					Sys.println(stackItem);
			}
		}

		errMsg += "\nUncaught Error: " + e.error + "\nPlease report this error to the Funkin.avi Community Server: https://discord.gg/eXWMDDkB\n\n> Crash Handler written by: sqirra-rng";

		if (!FileSystem.exists("./crash/"))
			FileSystem.createDirectory("./crash/");

		File.saveContent(path, errMsg + "\n");

		Sys.println(errMsg);
		Sys.println("Crash dump saved in " + Path.normalize(path));

		Application.current.window.alert(errMsg, "Error!");
		#if DISCORD_ALLOWED
		#if DISCORD_ALLOWED DiscordClient.shutdown(); #end
		#end
		Sys.exit(1);
	}
	#end
}
