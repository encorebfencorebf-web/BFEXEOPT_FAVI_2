package states;

#if COPYSTATE_ALLOWED
import states.menus.TitleState;
import lime.utils.Assets as LimeAssets;
import openfl.utils.Assets as OpenFLAssets;
import flixel.addons.util.FlxAsyncLoop;
import haxe.io.Path;
import flixel.ui.FlxBar;
import flixel.ui.FlxBar.FlxBarFillDirection;
import sys.FileSystem;
import sys.io.File;

/**
 * Menyalin assets dari APK ke penyimpanan.
 * Tidak memakai Paths.image/Paths.font karena assets belum ada saat state ini berjalan.
 */
class CopyState extends MusicBeatState
{
	private static final textFilesExtensions:Array<String> = ['ini', 'txt', 'xml', 'hxs', 'hx', 'lua', 'json', 'frag', 'vert'];
	public static final IGNORE_FOLDER_FILE_NAME:String = "CopyState-Ignore.txt";
	private static var directoriesToIgnore:Array<String> = [];
	public static var locatedFiles:Array<String> = [];
	public static var maxLoopTimes:Int = 0;

	public var loadingBar:FlxBar;
	public var loadedText:FlxText;
	public var copyLoop:FlxAsyncLoop;

	var failedFilesStack:Array<String> = [];
	var failedFiles:Array<String> = [];
	var shouldCopy:Bool = false;
	var canUpdate:Bool = true;
	var loopTimes:Int = 0;
	var waitingOk:Bool = false; // true saat pesan "Ekstrak selesai" tampil
	var okDelay:Float = 0.5; // jeda supaya tidak langsung terpencet

	override function create()
	{
		locatedFiles = [];
		maxLoopTimes = 0;
		checkExistingFiles();

		backend.FileLog.write('CopyState: file yang perlu disalin = ' + maxLoopTimes);

		if (maxLoopTimes <= 0)
		{
			MusicBeatState.switchState(new TitleState());
			return;
		}

		shouldCopy = true;

		add(new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, 0xFF101010));

		var title:FlxText = new FlxText(0, FlxG.height * 0.35, FlxG.width, 'Menyalin file game...\nJangan tutup aplikasi', 32);
		title.alignment = CENTER;
		add(title);

		loadingBar = new FlxBar(0, FlxG.height - 26, FlxBarFillDirection.LEFT_TO_RIGHT, FlxG.width, 26);
		loadingBar.setRange(0, maxLoopTimes);
		add(loadingBar);

		loadedText = new FlxText(loadingBar.x, loadingBar.y - 40, FlxG.width, '', 24);
		loadedText.alignment = CENTER;
		add(loadedText);

		// jumlah file per frame; kecil = layar lebih sering digambar (FPS lebih tinggi)
		var ticks:Int = 3;
		if (maxLoopTimes <= 3)
			ticks = 1;

		copyLoop = new FlxAsyncLoop(maxLoopTimes, copyAsset, ticks);
		add(copyLoop);
		copyLoop.start();

		super.create();
	}

	override function update(elapsed:Float)
	{
		if (shouldCopy && copyLoop != null)
		{
			loadingBar.percent = loopTimes / maxLoopTimes * 100;
			if (copyLoop.finished && canUpdate)
			{
				canUpdate = false;
				if (failedFiles.length > 0)
				{
					backend.FileLog.write('CopyState: ' + failedFiles.length + ' file gagal disalin');
					for (f in failedFiles)
						backend.FileLog.write('  ' + f);
				}
				backend.FileLog.write('CopyState: selesai');

				// kalau tidak ada file baru yang berhasil disalin, langsung masuk game
				// (supaya tidak keluar terus-terusan gara-gara file yang selalu gagal)
				if (loopTimes - failedFiles.length > 0)
					showDonePopup();
				else
					MusicBeatState.switchState(new TitleState());
			}

			if (loopTimes >= maxLoopTimes)
				loadedText.text = "Completed!";
			else
				loadedText.text = '$loopTimes/$maxLoopTimes';
		}
		super.update(elapsed);

		if (waitingOk)
		{
			if (okDelay > 0)
				okDelay -= elapsed;
			else if (okPressed())
			{
				waitingOk = false;
				backend.FileLog.write('CopyState: OK ditekan, game ditutup');
				Sys.exit(0);
			}
		}
	}

	function showDonePopup():Void
	{
		add(new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF101010));

		var message:FlxText = new FlxText(0, FlxG.height * 0.28, FlxG.width,
			'Ekstrak selesai!\nTekan OK, lalu buka lagi gamenya.', 36);
		message.alignment = CENTER;
		add(message);

		var okButton:FlxSprite = new FlxSprite().makeGraphic(260, 100, 0xFFFFFFFF);
		okButton.screenCenter(X);
		okButton.y = FlxG.height * 0.6;
		add(okButton);

		var okText:FlxText = new FlxText(okButton.x, okButton.y + 24, okButton.width, 'OK', 40);
		okText.alignment = CENTER;
		okText.color = 0xFF000000;
		add(okText);

		waitingOk = true;
	}

	// tap di mana saja dihitung OK, supaya tetap jalan walaupun posisi sentuh bergeser
	function okPressed():Bool
	{
		#if mobile
		for (touch in FlxG.touches.list)
			if (touch.justReleased)
				return true;
		#end

		return FlxG.mouse.justReleased || FlxG.keys.justPressed.ENTER;
	}

	public function copyAsset()
	{
		if (loopTimes >= locatedFiles.length)
			return;

		var file = locatedFiles[loopTimes];
		loopTimes++;
		if (!FileSystem.exists(file))
		{
			var directory = Path.directory(file);
			try
			{
				if (directory != '' && !FileSystem.exists(directory))
					FileSystem.createDirectory(directory);

				var internal:String = getFile(file);
				if (OpenFLAssets.exists(internal))
				{
					if (textFilesExtensions.contains(Path.extension(file).toLowerCase()))
						createContentFromInternal(file);
					else
						copyBinary(file, internal);
				}
				else
				{
					failedFiles.push(internal + " (File Doesn't Exist)");
				}
			}
			catch (e:haxe.Exception)
			{
				failedFiles.push(getFile(file) + ' (' + e.message + ')');
			}
		}
	}

	function copyBinary(file:String, internal:String):Void
	{
		try
		{
			File.saveBytes(file, OpenFLAssets.getBytes(internal));
		}
		catch (e:Dynamic)
		{
			// cadangan (terutama font): baca langsung dari APK
			try
			{
				var bytes = lime.utils.Bytes.fromFile(file);
				if (bytes == null)
					throw 'Bytes.fromFile mengembalikan null';
				File.saveBytes(file, bytes);
			}
			catch (e2:Dynamic)
			{
				failedFiles.push(internal + ' (' + Std.string(e2) + ')');
			}
		}
	}

	public function createContentFromInternal(file:String)
	{
		var directory = Path.directory(file);
		try
		{
			var fileData:String = OpenFLAssets.getText(getFile(file));
			if (fileData == null)
				fileData = '';
			if (directory != '' && !FileSystem.exists(directory))
				FileSystem.createDirectory(directory);
			File.saveContent(file, fileData);
		}
		catch (e:haxe.Exception)
		{
			failedFiles.push(getFile(file) + ' (' + e.message + ')');
		}
	}

	public static function getFile(file:String):String
	{
		if (OpenFLAssets.exists(file))
			return file;

		@:privateAccess
		for (library in LimeAssets.libraries.keys())
		{
			if (OpenFLAssets.exists('$library:$file') && library != 'default')
				return '$library:$file';
		}

		return file;
	}

	public static function checkExistingFiles():Bool
	{
		locatedFiles = OpenFLAssets.list();

		// hanya assets/ dan mods/
		var assets = locatedFiles.filter(folder -> folder.startsWith('assets/'));
		var mods = locatedFiles.filter(folder -> folder.startsWith('mods/'));
		locatedFiles = assets.concat(mods);
		locatedFiles = locatedFiles.filter(file -> !FileSystem.exists(file));

		var filesToRemove:Array<String> = [];

		for (file in locatedFiles)
		{
			if (filesToRemove.contains(file))
				continue;

			if (file.endsWith(IGNORE_FOLDER_FILE_NAME) && !directoriesToIgnore.contains(Path.directory(file)))
				directoriesToIgnore.push(Path.directory(file));

			if (directoriesToIgnore.length > 0)
			{
				for (directory in directoriesToIgnore)
				{
					if (file.startsWith(directory))
						filesToRemove.push(file);
				}
			}
		}

		locatedFiles = locatedFiles.filter(file -> !filesToRemove.contains(file));

		maxLoopTimes = locatedFiles.length;

		return (maxLoopTimes <= 0);
	}
}
#end
