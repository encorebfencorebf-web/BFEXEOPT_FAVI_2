package gameObjects.stages;

#if !flash 
import openfl.filters.ShaderFilter;
#end

import lime.app.Application;

class ForbiddenRealm extends BaseStage
{
	//MALFUNCTION
	static inline var MAX_PARTIKEL:Int = 50; // turunkan kalau masih berat

	var fuckingsquares:FlxSprite;
	var whiteBG:FlxSprite;
	var glitchBG:FlxRuntimeShader;
	var staticBG:FlxRuntimeShader;
	var accessPath:String;

	public var crashLives:FlxText;
	public var crashLivesIcon:FlxSprite;

	public var crashLivesCounter:Int = 0;

	var heartTween:FlxTween;
	var malfunctionTxt:FlxTween;

	public static var malFreakG:FlxRuntimeShader = new FlxRuntimeShader(Shaders.freakyGlitch, null, 120);
	public static var malBG:FlxRuntimeShader = new FlxRuntimeShader(Shaders.malfunctionBGEffect, null, 120);

	//SHADERS WOOOOOOOOOOOOOOOOO
	public static var chromZoomShader:FlxRuntimeShader = new FlxRuntimeShader(Shaders.aberration, null, 150);
	public static var chromNormalShader:FlxRuntimeShader = new FlxRuntimeShader(Shaders.aberrationDefault, null, 150);
	public static var blurShader:FlxRuntimeShader = new FlxRuntimeShader(Shaders.tiltShift, null, 120);

	public static var blurEffect:Float = 0.0;
	public var shaderAnim:Float = 0;

	public static var blurTween:FlxTween;

	override function create()
	{
		game.defaultCamZoom = 0.8;

		accessPath = PlayState.SONG.song == 'Malfunction Legacy' ? 'PixelMouse' : 'malfunctionBG-NEW';

		staticBG = new FlxRuntimeShader(Shaders.tvStatic, null, 120);
		glitchBG = new FlxRuntimeShader(Shaders.vignetteGlitch, null, 130);

		fuckingsquares = new FlxSprite(-750, -850);
		fuckingsquares.loadGraphic(Paths.image(PlayState.pathway + accessPath));
		fuckingsquares.scale.set(1.2, 1);
		fuckingsquares.updateHitbox();
		fuckingsquares.antialiasing = false;
		fuckingsquares.active = false;
		if (ClientPrefs.data.shaders && !ClientPrefs.data.lowQuality)
			fuckingsquares.shader = malBG;
		add(fuckingsquares);

		whiteBG = new FlxSprite(-800, -200).makeGraphic(1, 1, 0xFFFFFFFF);
		whiteBG.scale.set(FlxG.width, FlxG.height);
		whiteBG.alpha = 0.001;
		whiteBG.active = false;
		add(whiteBG);

		if (pakaiPartikel())
			add(buatPartikel(650.4, 'greyParticle', 4, 0, 0.12));
	}

	function pakaiPartikel():Bool
		return !ClientPrefs.data.lowQuality && PlayState.SONG.song != 'Malfunction Legacy';

	function buatPartikel(y:Float, gambar:String, awal:Float, akhir:Float, jeda:Float):FlxEmitter
	{
		var e:FlxEmitter = new FlxEmitter(-2080.5, y);
		e.launchMode = SQUARE;
		e.velocity.set(-60, -200, 60, -600, -100, 0, 100, -600);
		e.scale.set(awal, awal, awal, awal, akhir, akhir, akhir, akhir);
		e.width = 4787.45;
		e.lifespan.set(1.9, 4.9);
		e.loadParticles(Paths.image(PlayState.pathway + gambar), MAX_PARTIKEL, 0, false);
		e.start(false, jeda);
		return e;
	}

	override function createPost()
	{
		if (pakaiPartikel())
			add(buatPartikel(912.4, 'particleBlack', 6, 2, 0.16));

		// shader dipasang sekali saja
		if (ClientPrefs.data.shaders && !ClientPrefs.data.lowQuality)
		{
			camGame.setFilters([new ShaderFilter(chromNormalShader)]);
			camHUD.setFilters([new ShaderFilter(chromNormalShader)]);
		}

		var posY:Float = ClientPrefs.data.downScroll ? 170 : 500;
		crashLives = new FlxText(600, posY, 0, "", 20);
		crashLives.setFormat(Paths.font("Retro Gaming.ttf"), 20, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		crashLives.borderSize = 2;
		crashLives.antialiasing = false;
		crashLives.scrollFactor.set();
		crashLives.cameras = [game.malThing];

		crashLivesIcon = new FlxSprite(550, posY);
		crashLivesIcon.frames = Paths.getSparrowAtlas('favi/ui/malfunctionGimmickIcon');
		crashLivesIcon.animation.addByPrefix('idle', 'lives-icon idle', 15);
		crashLivesIcon.animation.addByPrefix('OMFG IT GLITCHES', 'lives-icon glitchin', 15);
		crashLivesIcon.animation.play('idle');
		crashLivesIcon.scale.set(2.2, 2.2);
		crashLivesIcon.antialiasing = false;
		crashLivesIcon.cameras = [game.malThing];

		add(crashLives);
		add(crashLivesIcon);
		crashLivesCounter += 30;
		updateNyawa();

		game.gf.visible = false;
	}

	function updateNyawa()
		crashLives.text = 'Lives: ${crashLivesCounter}';

	override function update(elapsed:Float)
	{
		if (game.dad.curCharacter == 'gm-calm-pixel')
			game.dad.setPosition(-130, 50);
		else
			game.dad.setPosition(-100, 150);

		game.boyfriend.setPosition(1300, 600);
		game.gf.visible = false;

		if (ClientPrefs.data.shaders && !ClientPrefs.data.lowQuality)
		{
			chromNormalShader.setFloat('rOffset', game.chromEffect / 20);
			chromNormalShader.setFloat('bOffset', -game.chromEffect / 20);
		}
	}

	var malfunctionComboCheck:Int = 0;

	override function noteMiss(note:Note)
	{
		malfunctionComboCheck = 0;
	}

	function kedipNyawa(obj:FlxSprite, simpan:FlxTween->Void)
	{
		simpan(FlxTween.tween(obj, {alpha: 1}, 0.6, {
			ease: FlxEase.sineOut,
			onComplete: function(twn:FlxTween)
			{
				simpan(FlxTween.tween(obj, {alpha: 0.3}, 2, {ease: FlxEase.quartInOut, startDelay: 5}));
			}
		}));
	}

	override function goodNoteHit(note:Note)
	{
		if (note.noteType == "Error Note")
		{
			game.healthThing += note.hitHealth * 3.8;
			crashLivesCounter -= 1;
			updateNyawa();

			if (malfunctionTxt != null) malfunctionTxt.cancel();
			if (heartTween != null) heartTween.cancel();

			kedipNyawa(crashLives, function(t:FlxTween) malfunctionTxt = t);
			kedipNyawa(crashLivesIcon, function(t:FlxTween) heartTween = t);

			var geser:Array<Float> = [20, -15, 10, -5, 0];
			for (i in 0...geser.length)
			{
				FlxTween.tween(crashLives, {x: 600 + geser[i]}, 0.01, {startDelay: i * 0.1});
				FlxTween.tween(crashLivesIcon, {x: 550 + geser[i]}, 0.01, {startDelay: i * 0.1});
			}

			crashLivesIcon.animation.play("OMFG IT GLITCHES");
			new FlxTimer().start(0.25, function(tmr:FlxTimer)
			{
				crashLivesIcon.animation.play('idle');
			});

			if (crashLivesCounter == -1)
			{
				game.finishSong();
				trace('0 lives left, closing game...');
				FlxG.sound.play(Paths.sound('funkinAVI/wiiCrash'), 1);

				if (FlxG.random.bool(10))
					Application.current.window.alert("You Suck LMAO\n\n\nmaybe actually be good at the game for once instead of killing yourself so many times bro.", 'Note About Your Skill:');
				else
					Application.current.window.alert("<Message Log>\n========================\n\nPlayState.hx (7504):\n   if(crashLivesCounter == -1)\n   {trace('0 lives left, closing game...')}\n\n\njust give up, you stand no chance against me, everett.",
						'Error On Funkin.avi.exe!:');

				Sys.exit(0);
			}
		}

		if (!note.isSustainNote && PlayState.SONG.song == "Malfunction")
		{
			malfunctionComboCheck += 1;
			if (malfunctionComboCheck == 100)
			{
				malfunctionComboCheck = 0;
				if (game.ratingPercent == 1)
					crashLivesCounter += 5;
				else if (game.ratingPercent >= 0.9)
					crashLivesCounter += 3;
				else
					crashLivesCounter += 1;
				updateNyawa();
				crashLivesIcon.y -= 20;
				FlxTween.tween(crashLivesIcon, {y: crashLivesIcon.y + 20}, 0.3, {ease: FlxEase.sineOut});
			}
		}
	}

	override function opponentNoteHit(note:Note)
	{
		if (game.healthThing > 0.05)
			game.healthThing -= 0.016;
		if (ClientPrefs.data.shaking)
		{
			camGame.shake(0.008, 0.07);
			camHUD.shake(0.015, 0.07);
		}
		if (ClientPrefs.data.shaders && !ClientPrefs.data.lowQuality)
		{
			game.chromEffect += 0.3;
			if (game.chromTween != null)
				game.chromTween.cancel();
			game.chromTween = FlxTween.tween(game, {chromEffect: 0.0001}, 0.1, {
				ease: FlxEase.sineOut,
				onComplete: function(twn:FlxTween)
				{
					game.chromTween = null;
				}
			});
		}
	}
}
