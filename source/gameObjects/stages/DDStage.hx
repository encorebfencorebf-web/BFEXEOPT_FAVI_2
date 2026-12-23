package gameObjects.stages;

import flixel.graphics.FlxGraphic;
#if !flash
import openfl.filters.ShaderFilter;
#end

class DDStage extends BaseStage
{
	//Stage vars
	var gradient:FlxSprite;
	var bg:FlxSprite;
	var whiteBG:FlxSprite;
	var lightingSound:FlxSound;
	var gradientTween:FlxTween;
	var gradientTarget:Float = 0;
	var lightTween:FlxTween;

	public static var devilishGaming:VideoSprite;
	public static var episodeIntro:VideoSprite;

	var skipSceneTxt:FlxText;
	var skipDial:FlxPieDial;
	var skipLerp:Float = 0.0;
	var skipTmr:FlxTimer;

	public static var minnieIcon:HealthIcon;
	public static var satanIcon:HealthIcon;
	public static var satanIconPulse:HealthIcon;
	var pulseRate:Float = 0;

	// shader ringan
	var gameFX:LiteFX;
	var hudFX:LiteFX;
	var hudOn:Bool = false;

	var warmSprites:Array<FlxSprite> = [];
	var warmFrames:Int = 0;

	function still(x:Float, y:Float, key:String, scroll:Float):FlxSprite
	{
		var s:FlxSprite = new FlxSprite(x, y).loadGraphic(Paths.image(PlayState.pathway + key));
		s.scale.set(0.84, 0.84);
		s.scrollFactor.set(scroll, scroll);
		s.antialiasing = ClientPrefs.data.antialiasing;
		s.active = false;
		return s;
	}

	override function create()
	{
		PlayState.isGreyscale = true;
		devilishGaming = null;
		episodeIntro = null;

		bg = still(-600, 130, "sky", 0.8);
		add(bg);

		whiteBG = new FlxSprite().makeGraphic(1, 1, 0xFFFFFFFF);
		whiteBG.scale.set(FlxG.width * 5, FlxG.height * 5);
		whiteBG.scrollFactor.set();
		whiteBG.screenCenter();
		whiteBG.alpha = 0;
		whiteBG.active = false;
		add(whiteBG);

		add(still(-600, 130, "back-buildings", 0.9));
		add(still(-600, 130, "alley_and_bench", 1));

		gradient = new FlxSprite().loadGraphic(Paths.image('favi/filters/gradient'));
		gradient.cameras = [game.camOther];
		gradient.screenCenter();
		gradient.scale.set(0.5, 0.5);
		gradient.alpha = 0;
		add(gradient);

		setStartCallback(devilIntro);

		lightingSound = new FlxSound();
		FlxG.sound.list.add(lightingSound);

		if (!ClientPrefs.data.lowQuality)
			for (i in 1...4)
				Paths.sound('lightning/Lightning' + i);
	}

	override function createPost()
	{
		if (!ClientPrefs.data.lowQuality)
		{
			var rain:FlxSprite = new FlxSprite(-600, 130);
			rain.frames = Paths.getSparrowAtlas(PlayState.pathway + "Rain");
			rain.animation.addByPrefix("fall", "rain but the side", 30, true);
			rain.scale.set(5.25, 5.25);
			rain.scrollFactor.set(1.1, 1.1);
			rain.animation.play("fall");
			rain.alpha = 0.5;
			add(rain);
		}

		add(still(-600, 290, "big-ass-wall", 1.18));

		game.dad.setColorTransform(-1, -1, -1, 1, 0, 0, 0, 0);
		camGame.alpha = 0.001;
		camHUD.alpha = 0.001;

		var iconY:Float = FlxG.height * (!ClientPrefs.data.downScroll ? 0.89 : 0.11);

		minnieIcon = new HealthIcon('minnie', false, false, false, true);
		minnieIcon.y = iconY - 75;
		minnieIcon.animation.curAnim.curFrame = 2;

		satanIcon = new HealthIcon('satanddNEW', true, false, true, false);
		satanIcon.y = iconY - 90;
		satanIcon.animation.curAnim.curFrame = 0;

		satanIconPulse = new HealthIcon('satan', true, false, true, true);
		satanIconPulse.y = iconY - 90;
		satanIconPulse.animation.curAnim.curFrame = 1;
		satanIconPulse.visible = false;

		// muat ikon kedua sekarang supaya changeIcon nanti tidak patah
		var secondIcon:HealthIcon = new HealthIcon('satandd2NEW', true, false, true, false);
		for (icon in [minnieIcon, satanIcon, satanIconPulse, secondIcon])
			warmUp(icon.graphic);
		secondIcon.destroy();
		warmFrames = 10;

		if (ClientPrefs.data.shaders)
		{
			gameFX = new LiteFX(0.7, 0.08);
			hudFX = new LiteFX();
			camGame.setFilters([new ShaderFilter(gameFX)]);
			camHUD.setFilters([new ShaderFilter(hudFX)]);
			hudOn = true;
		}
	}

	function warmUp(graphic:FlxGraphic)
	{
		if (graphic == null) return;
		var s:FlxSprite = new FlxSprite().loadGraphic(graphic);
		s.setGraphicSize(2, 2);
		s.updateHitbox();
		s.scrollFactor.set();
		s.alpha = 0.01;
		s.cameras = [game.camOther];
		add(s);
		warmSprites.push(s);
	}

	function setWindowTitle()
	{
		if (PlayState.SONG.song != "Devilish Deal" || !isStoryMode || GameData.episode1FPLock == "unlocked")
			return;

		PlayState.windowName = "Funkin.avi - Episode 1 - " + PlayState.SONG.song +
			" (Composed by: " + FreeplayState.getArtistName() +
			") - Chart by: " + Song.getCharterCredits() +
			" [" + FreeplayState.getDiffRank() + "]";
		lime.app.Application.current.window.title = PlayState.windowName;

		PlayState.windowTimer = new FlxTimer().start(5, function(tmr:FlxTimer)
		{
			PlayState.windowName = "Funkin.avi - Episode 1 - " + PlayState.SONG.song +
				" [" + FreeplayState.getDiffRank() + "]";
			lime.app.Application.current.window.title = PlayState.windowName;
		});
	}

	function loadDevilVideo()
	{
		var video:VideoSprite = new VideoSprite(false);
		video.addCallback("onFormat", () -> LiteFX.fit(video));
		video.load(Paths.video("devilishIntro"), [VideoSprite.muted]);
		add(video);
		video.cameras = [game.camVideo];
		video.play();
		video.visible = false;
		devilishGaming = video;
		game.camVideo.visible = true;
		new FlxTimer().start(0.001, function(tmr:FlxTimer)
		{
			video.pause();
			video.setVideoTime(0);
		});
	}

	// dipakai saat video intro selesai atau dilewati, hanya jalan sekali
	function finishIntro()
	{
		if (episodeIntro == null) return;

		var intro:VideoSprite = episodeIntro;
		episodeIntro = null;
		intro.pause();
		intro.visible = false;
		remove(intro);
		intro.kill();

		if (skipDial != null) skipDial.visible = false;
		if (skipSceneTxt != null) skipSceneTxt.visible = false;

		camHUD.alpha = 0.001;
		game.camBars.fade(FlxColor.BLACK, 0.001);
		camGame.visible = true;
		setWindowTitle();
		loadDevilVideo();
		startCountdown();
	}

	function devilIntro()
	{
		if (!isStoryMode || seenCutscene)
		{
			startCountdown();
			loadDevilVideo();
			return;
		}

		camGame.visible = false;
		game.camVideo.visible = true;

		var intro:VideoSprite = new VideoSprite(false);
		intro.addCallback("onFormat", () -> LiteFX.fit(intro));
		intro.addCallback("onStart", () -> intro.visible = true);
		intro.addCallback("onEnd", finishIntro);
		intro.load(Paths.video('episodeStart'));
		intro.cameras = [game.camVideo];
		add(intro);
		intro.play();
		episodeIntro = intro;

		var hint:String = #if mobile "Tap the screen to skip this cutscene." #else "Spam SPACE to skip this cutscene." #end;
		skipSceneTxt = new FlxText(0, 25, 1280, hint);
		skipSceneTxt.setFormat(Paths.font("MagicOwlFont.otf"), 32, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
		skipSceneTxt.alpha = 0;
		skipSceneTxt.cameras = [game.camVideo];
		add(skipSceneTxt);

		skipDial = new FlxPieDial(0, 0, 45, FlxColor.WHITE, 10, CIRCLE, true, 30);
		skipDial.screenCenter();
		skipDial.amount = 0.0;
		skipDial.alpha = 0;
		skipDial.cameras = [game.camVideo];
		add(skipDial);
	}

	// tanpa membuat tween baru tiap beat
	function pulseIcons(strength:Float)
	{
		satanIconPulse.alpha = strength;
		satanIcon.alpha = 1 - strength;
		pulseRate = strength / 0.65;
	}

	function fadeGradient(target:Float, time:Float)
	{
		if (gradientTween != null) gradientTween.cancel();
		gradientTarget = target;
		gradientTween = FlxTween.tween(gradient, {alpha: target}, time);
	}

	override function beatHit()
	{
		if (curBeat >= 64 && curBeat < 95 && gradientTarget != 0.3)
			fadeGradient(0.3, 2);
		if (curBeat >= 96 && curBeat < 111 && gradientTarget != 0.6)
			fadeGradient(0.6, 2);

		if (curBeat >= 64 && curBeat <= 79) pulseIcons(0.25);
		else if (curBeat >= 80 && curBeat <= 95) pulseIcons(0.35);
		else if (curBeat >= 96 && curBeat <= 111) pulseIcons(0.5);
		else if (curBeat >= 112 && curBeat <= 130) pulseIcons(0.75);

		if (!ClientPrefs.data.lowQuality && curBeat >= 32 && curBeat <= 128 && FlxG.random.bool(5))
		{
			lightingSound.loadEmbedded(Paths.soundRandom('lightning/Lightning', 1, 3));
			lightingSound.volume = 0.25;
			lightingSound.play();
			if (lightTween != null) lightTween.cancel();
			whiteBG.alpha = 0.75;
			lightTween = FlxTween.tween(whiteBG, {alpha: 0}, FlxG.random.float(1, 3), {ease: FlxEase.circOut});
		}

		minnieIcon.scale.set(1.2, 1.2);
		minnieIcon.updateHitbox();

		satanIconPulse.scale.set(1.35, 1.35);
		satanIconPulse.updateHitbox();
	}

	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		switch (eventName)
		{
			case 'Change Screen Dimming':
				var info:Array<String> = value1.split(',');
				fadeGradient(Std.parseFloat(info[0]), Std.parseFloat(info[1]));

			case 'Devilish Events':
				switch (Std.int(Std.parseFloat(value1)))
				{
					case 1:
						if (devilishGaming != null)
						{
							devilishGaming.play();
							devilishGaming.visible = true;
						}
						minnieIcon.visible = true;
						satanIcon.visible = true;
						game.iconP1.visible = false;
						game.iconP2.visible = false;
						game.uiGroup.add(minnieIcon);
						game.uiGroup.add(satanIcon);
						game.uiGroup.add(satanIconPulse);
					case 2:
						FlxTween.tween(game.dad.colorTransform, {redMultiplier: 1, blueMultiplier: 1, greenMultiplier: 1}, 2, {ease: FlxEase.circInOut});
				}

			case 'Icon Handler':
				switch (Std.int(Std.parseFloat(value1)))
				{
					case 1: satanIcon.changeIcon('satandd2NEW', false, true, false);
					case 2: minnieIcon.animation.curAnim.curFrame = 1;
					case 3:
						satanIconPulse.visible = true;
						satanIconPulse.alpha = 0;
					case 4: minnieIcon.animation.curAnim.curFrame = 2;
					case 5: minnieIcon.animation.curAnim.curFrame = 0;
					case 6:
						game.healthBar.visible = false;
						minnieIcon.visible = false;
						satanIcon.visible = false;
						game.noteGroup.visible = false;
						game.fancyBarOverlay.visible = false;
						game.scoreTxt.visible = false;
						game.watermarkTxt.visible = false;
						game.songTxt.visible = false;
					case 7:
						FlxTween.tween(game.dad.colorTransform, {redMultiplier: 1, blueMultiplier: 1, greenMultiplier: 1}, 2, {ease: FlxEase.circInOut});
				}

			case 'Tween Chromatic Abberation':
				var info:Array<String> = value2.split(',');
				if (ClientPrefs.data.shaders)
				{
					switch (value1.toLowerCase())
					{
						case 'tween':
							game.chromEffect = Std.parseFloat(info[0]);
							chromTo(0.0001, Std.parseFloat(info[1]));
						case 'zoom':
							chromTo(Std.parseFloat(info[0]), Std.parseFloat(info[1]));
						case 'set':
							game.chromEffect = Std.parseFloat(info[0]);
					}
				}
		}
	}

	function chromTo(value:Float, time:Float)
	{
		if (game.chromTween != null) game.chromTween.cancel();
		game.chromTween = FlxTween.tween(game, {chromEffect: value}, time, {
			ease: FlxEase.sineOut,
			onComplete: function(_) game.chromTween = null
		});
	}

	function setVideosPaused(pause:Bool)
	{
		for (v in [devilishGaming, episodeIntro])
			if (v != null && v.visible)
			{
				if (pause) v.pause();
				else v.resume();
			}
	}

	override function closeSubState()
	{
		if (paused) setVideosPaused(false);
	}

	override function openSubState(SubState:flixel.FlxSubState)
	{
		if (paused) setVideosPaused(true);
	}

	override public function onFocus():Void
	{
		if (FlxG.autoPause && !paused) setVideosPaused(false);
	}

	override public function onFocusLost():Void
	{
		if (FlxG.autoPause) setVideosPaused(true);
	}

	override function update(elapsed:Float)
	{
		if (warmFrames > 0 && --warmFrames == 0)
		{
			for (s in warmSprites)
			{
				remove(s);
				s.destroy();
			}
			warmSprites = [];
		}

		game.boyfriend.setPosition(1265, 870);
		game.dad.setPosition(1660, 120);
		if (game.gf != null) game.gf.visible = false;

		var t:Float = CoolUtil.boundTo(1 - (elapsed * 9 * game.playbackRate), 0, 1);
		for (icon in [minnieIcon, satanIconPulse])
		{
			var mult:Float = FlxMath.lerp(1, icon.scale.x, t);
			icon.scale.set(mult, mult);
			icon.updateHitbox();
		}

		if (pulseRate > 0)
		{
			satanIconPulse.alpha = Math.max(0, satanIconPulse.alpha - pulseRate * elapsed);
			satanIcon.alpha = 1 - satanIconPulse.alpha;
			if (satanIconPulse.alpha <= 0) pulseRate = 0;
		}

		super.update(elapsed);

		updateShader();
		updateSkip(elapsed);
	}

	function updateShader()
	{
		if (gameFX == null) return;

		var offset:Float = game.chromEffect / 70;
		gameFX.setFloat('uChrom', offset);

		if (warmFrames > 0) return;

		var wantHud:Bool = game.chromEffect > (hudOn ? 0.015 : 0.03);
		if (wantHud != hudOn)
		{
			hudOn = wantHud;
			camHUD.setFilters(wantHud ? [new ShaderFilter(hudFX)] : []);
		}
		if (hudOn) hudFX.setFloat('uChrom', offset);
	}

	function updateSkip(elapsed:Float)
	{
		if (episodeIntro == null || skipDial == null) return;

		var pressed:Bool = FlxG.keys.justPressed.SPACE;
		#if mobile
		for (touch in FlxG.touches.list)
			if (touch.justPressed) pressed = true;
		#end

		if (pressed)
		{
			if (skipTmr != null) skipTmr.cancel();
			skipTmr = new FlxTimer().start(2.5, function(tmr) {
				skipLerp = 0.0;
				skipDial.amount = 0;
			});
			skipLerp = 1.0;
			skipDial.amount += #if mobile 0.25 #else 0.1 #end;
		}

		for (skipper in [skipSceneTxt, skipDial])
			skipper.alpha = FlxMath.lerp(skipLerp, skipper.alpha, CoolUtil.boundTo(1 - (elapsed * 9), 0, 1));

		if (skipDial.amount >= 1)
		{
			if (skipTmr != null) skipTmr.cancel();
			finishIntro();
		}
	}
}
