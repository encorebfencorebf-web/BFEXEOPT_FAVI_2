package gameObjects.stages;

import flixel.graphics.FlxGraphic;
#if !flash
import openfl.filters.ShaderFilter;
#end

class AbandonedStreet extends BaseStage
{
	var death:VideoSprite;
	var deluSing:VideoSprite;
	var lununuIntro:VideoSprite;
	var isolatedIntro:VideoSprite;
	var minnieJumpscare:VideoSprite;

	var portCreditTxt:FlxText;
	var skipSceneTxt:FlxText;
	var skipDial:FlxPieDial;
	var skipLerp:Float = 0.0;
	var skipTmr:FlxTimer;

	//MICKEY STAGE ASSETS
	public static var colorsOrSmthElse:FlxSprite;
	public static var bg:FlxSprite;
	public static var floor:FlxSprite;
	public static var stageCurtains:FlxSprite;
	public static var stageFront:FlxSprite;
	public static var atmosphereParticle:FlxEmitter;
	public static var ashParticle:FlxEmitter;
	public static var rain:FlxSprite;
	public static var heavyRain:FlxSprite;
	public static var lightning:FlxSprite;
	public static var lightningFore:FlxSprite;
	public static var fakeLightOfHope:FlxSprite;
	public static var fireThing:FlxSprite;
	public static var fireForeground:FlxSprite;
	public static var fireTweenHandler:FlxTween;
	public static var rainTween:FlxTween;
	public static var mickeySpirit:Character;
	public static var memoryMickey:Character;
	public static var smokeShit:FlxTypedGroup<FlxSprite>;
	public static var smokeFore:FlxTypedGroup<FlxSprite>;
	public static var spriteShit:Array<String> = ['smokeBBack', 'smokeTBack'];
	public static var minnieBackground:FlxSprite;
	public static var totallyanoriginalname:FlxSprite;

	//Icon shits
	public static var demonBFIcon:HealthIcon;
	public static var lunacyIcon:HealthIcon;
	public static var delusionalIcon:HealthIcon;
	public static var isolatedHappy:HealthIcon;
	public static var fakeBFLosingFrame:HealthIcon;
	public static var demonBFScary:HealthIcon;

	public static var pathWay:String;
	public static var newTextShi:FlxText;
	public static var satzText:FlxText;
	public static var lite:Bool = #if mobile true #else false #end;

	var blackBG:FlxSprite;
	var tree:FlxSprite;

	var anniversaryArray:Array<String> = [
		'',
		'And Here Lies Mickey Mouse',
		'Stuck in an endless cycle',
		'of dying over and over again.',
		'No matter what he does',
		'the poor little mouse',
		'Just cant find a way to save himself',
		'from this cruel and unusual pugatory!',
		'Pfh, you should just give up now, mouse.',
		"Need I remind you of what you've lost?",
		"What you've RUINED?",
		''
	];
	var fuckingManage:Int = 0;
	var g_:Int = 0;

	// shader ringan
	var gameFX:LiteFX;
	var hudFX:LiteFX;
	var hudOn:Bool = false;

	// objek event disiapkan di awal, lalu dipakai ulang
	var warmSprites:Array<FlxSprite> = [];
	var warmFrames:Int = 0;
	var memories:Map<String, FlxSprite> = new Map();
	var minnieSprite:FlxSprite;
	var notePool:Array<FlxSprite> = [];
	var noteIndex:Int = 0;

	function isDelu():Bool
		return PlayState.SONG.song == "Delusional" || PlayState.SONG.song == 'delusional-anniversary';

	function img(key:String):FlxGraphic
		return Paths.image(PlayState.pathway + key);

	function sprite(x:Float, y:Float, ?key:String):FlxSprite
	{
		var s:FlxSprite = new FlxSprite(x, y);
		if (key != null) s.loadGraphic(img(key));
		s.antialiasing = ClientPrefs.data.antialiasing;
		return s;
	}

	function animated(x:Float, y:Float, key:String, prefix:String, fps:Int):FlxSprite
	{
		var s:FlxSprite = sprite(x, y);
		s.frames = Paths.getSparrowAtlas(PlayState.pathway + key);
		s.animation.addByPrefix('idle', prefix, fps, true);
		s.animation.play('idle');
		return s;
	}

	// sembunyikan tanpa destroy supaya tidak ada lonjakan di tengah lagu
	function hide(spr:FlxSprite)
	{
		if (spr == null) return;
		FlxTween.cancelTweensOf(spr);
		spr.kill();
	}

	override function create()
	{
		pathWay = "abandonedStreet";

		colorsOrSmthElse = bg = floor = stageCurtains = stageFront = null;
		rain = heavyRain = lightning = lightningFore = null;
		fakeLightOfHope = fireThing = fireForeground = null;
		minnieBackground = totallyanoriginalname = null;
		mickeySpirit = memoryMickey = null;
		atmosphereParticle = ashParticle = null;
		smokeShit = smokeFore = null;
		fireTweenHandler = rainTween = null;

		game.defaultCamZoom = 0.87;
		game.cameraSpeed = 1;
		PlayState.isGreyscale = true;

		var low:Bool = ClientPrefs.data.lowQuality;

		colorsOrSmthElse = sprite(-990, 1600, 'randomColors');
		colorsOrSmthElse.setGraphicSize(Std.int(colorsOrSmthElse.width * 4));
		colorsOrSmthElse.updateHitbox();
		colorsOrSmthElse.screenCenter();
		colorsOrSmthElse.scale.set(3, 3);
		colorsOrSmthElse.scrollFactor.set(0.9, 0.9);
		colorsOrSmthElse.active = false;
		add(colorsOrSmthElse);

		if (PlayState.SONG.song == 'Delusional')
		{
			fakeLightOfHope = sprite(-990, 1600, 'delusional/falseHope');
			fakeLightOfHope.setGraphicSize(Std.int(fakeLightOfHope.width * 4));
			fakeLightOfHope.updateHitbox();
			fakeLightOfHope.screenCenter();
			fakeLightOfHope.scale.set(3, 3);
			fakeLightOfHope.scrollFactor.set(0.9, 0.9);
			add(fakeLightOfHope);
		}

		bg = sprite(-160, -210, 'street-bg');
		add(bg);

		if (!low && PlayState.SONG.song != "Isolated")
		{
			fireThing = animated(0, -80, 'delusional-fire', 'delusional-fire fire-idle', 16);
			fireThing.scale.set(5.85, 3);
			fireThing.alpha = 0;
			fireThing.scrollFactor.set(0.8, 0.8);
			add(fireThing);
		}
		if (!low && PlayState.SONG.song == 'Delusional')
		{
			mickeySpirit = new Character(-200, -700, "avier-bg");
			mickeySpirit.alpha = 0;
			add(mickeySpirit);
		}

		floor = sprite(-160, -210, 'street');
		add(floor);

		for (item in [bg, floor])
		{
			item.scale.set(2.3, 2.3);
			item.active = false;
		}

		if (isDelu())
		{
			if (!low)
			{
				lightning = sprite(359, 41);
				lightning.frames = Paths.getSparrowAtlas(PlayState.pathway + "delusional/lightning");
				lightning.animation.addByPrefix('boom', 'lightning1', 12);
				lightning.animation.addByPrefix('boom2', 'lightning2', 12);
				lightning.scale.set(5.0, 5.0);
				lightning.scrollFactor.set(0.8, 0.8);
				lightning.alpha = 0;
				add(lightning);
			}

			memoryMickey = new Character(575, 50, "Mickey-Bedroom", true);
			memoryMickey.alpha = 0;
			memoryMickey.cameras = [game.camVideo];
			add(memoryMickey);

			minnieBackground = sprite(-20, 200, 'delusional/background');
			minnieBackground.scale.set(2, 2);
			minnieBackground.visible = false;
			add(minnieBackground);

			if (!low)
			{
				totallyanoriginalname = sprite(-20, 200, 'delusional/shading');
				totallyanoriginalname.scale.set(2, 2);
				totallyanoriginalname.visible = false;
				add(totallyanoriginalname);

				smokeShit = new FlxTypedGroup();
				add(smokeShit);

				// mode ringan: cukup 1 lapis asap
				for (i in 0...(lite ? 1 : spriteShit.length))
				{
					var smoke:FlxBackdrop = new FlxBackdrop(img(spriteShit[i]), X, 0, 0);
					smoke.x = -20;
					smoke.y = 200;
					smoke.scale.set(2.8, 2.5);
					smoke.scrollFactor.set(1.2, 1.1);
					smoke.alpha = 0;
					smoke.antialiasing = ClientPrefs.data.antialiasing;
					smoke.velocity.set(i == 0 ? -160 : 160, 0);
					smokeShit.add(smoke);
				}
			}
		}

		if (!low)
		{
			stageCurtains = sprite(0, 0, 'i_forgor');
			stageCurtains.setGraphicSize(Std.int(stageCurtains.width * 0.9));
			stageCurtains.updateHitbox();
			stageCurtains.screenCenter();
			stageCurtains.scale.set(1.3, 1.3);
			stageCurtains.cameras = [camOther];
			stageCurtains.scrollFactor.set(1.3, 1.3);
			add(stageCurtains);

			atmosphereParticle = new FlxEmitter(-2080.5, 2000);
			atmosphereParticle.launchMode = SQUARE;
			atmosphereParticle.velocity.set(-50, -200, 50, -600, -90, 0, 90, -600);
			atmosphereParticle.scale.set(4, 4, 4, 4, 0, 0, 0, 0);
			atmosphereParticle.drag.set(0, 0, 0, 0, 5, 5, 10, 10);
			atmosphereParticle.width = 4787.45;
			atmosphereParticle.alpha.set(1, 0.3);
			atmosphereParticle.lifespan.set(1.9, 4.9);
			atmosphereParticle.loadParticles(img('dustParticle'), lite ? 25 : 200, 0, true);
			atmosphereParticle.start(false, lite ? 0.2 : 0.08, 0);

			ashParticle = new FlxEmitter(-2080.5, 2150.4);
			for (i in 0...(lite ? 15 : 60))
			{
				var p = new FlxParticle();
				p.frames = Paths.getSparrowAtlas(PlayState.pathway + 'ashParticle');
				p.animation.addByPrefix('idle', 'ashParticle idle', 5, true);
				p.animation.play('idle');
				p.exists = false;
				ashParticle.add(p);
			}
			ashParticle.launchMode = SQUARE;
			ashParticle.velocity.set(-50, -200, 50, -600, -90, 0, 90, -600);
			ashParticle.scale.set(4, 4, 4, 4, 0, 0, 0, 0);
			ashParticle.drag.set(0, 0, 0, 0, 5, 5, 10, 10);
			ashParticle.width = 4787.45;
			ashParticle.alpha.set(1, 1);
			ashParticle.lifespan.set(1.9, 4.9);
			ashParticle.start(false, lite ? 0.35 : 0.08, 0);
			ashParticle.angle.set(290, 0);
			ashParticle.launchAngle.set(0, 280);

			stageFront = sprite(-3000, 130, 'cables');
			stageFront.scale.set(9, 2.1);
			stageFront.updateHitbox();
			stageFront.scrollFactor.set(2.3, 1.7);
			stageFront.active = false;

			if (PlayState.SONG.song != "Isolated")
			{
				rain = animated(155, -307.5, 'rain', 'Rain', 30);
				rain.scale.set(5.0, 5.0);
				rain.alpha = 0;

				if (isDelu())
				{
					heavyRain = animated(-550, -900, 'delusional/heavyRain', 'Rain full', 30);
					heavyRain.scale.set(2, 2);
					heavyRain.alpha = 0;
				}
			}
		}

		if (isDelu())
		{
			// gambar 1x1 yang diperbesar, hemat sekitar 25 MB dibanding 3200x2000
			blackBG = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
			blackBG.scale.set(3200, 2000);
			blackBG.updateHitbox();
			blackBG.screenCenter();
			blackBG.scrollFactor.set();
			blackBG.alpha = 0;
			add(blackBG);

			tree = animated(0, 0, 'delusional/tree', 'frame', 5);
			tree.scale.set(1.8, 1.8);
			tree.alpha = 0;
			tree.screenCenter();
			tree.y += 280;
			tree.x += 210;
			add(tree);
		}

		if (isStoryMode && !seenCutscene)
		{
			switch (PlayState.SONG.song)
			{
				case "Isolated": setStartCallback(isoIntro);
				case "Lunacy": setStartCallback(lunaIntro);
			}
		}
	}

	override function createPost()
	{
		portCreditTxt = new FlxText(0, 6, FlxG.width, "Port Optimized By BFEXEOPT");
		portCreditTxt.setFormat(Paths.font("vcr.ttf"), 18, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		portCreditTxt.borderSize = 1.25;
		portCreditTxt.scrollFactor.set();
		portCreditTxt.alpha = 0.85;
		portCreditTxt.cameras = [camOther];
		add(portCreditTxt);

		if (PlayState.SONG.song == "Delusional")
		{
			death = makeVideo("mickeyDeath", false);
			deluSing = makeVideo("deluLyrics", true);
			minnieJumpscare = makeVideo("minniePart", true);
		}

		switch (PlayState.SONG.song)
		{
			case 'Isolated' | 'Lunacy' | 'Delusional':
				if (ClientPrefs.data.shaders)
				{
					gameFX = new LiteFX(0.7, 0.08);
					hudFX = new LiteFX();
					camGame.setFilters([new ShaderFilter(gameFX)]);
					// dipasang sebentar supaya shader HUD ter-compile sebelum lagu mulai
					camHUD.setFilters([new ShaderFilter(hudFX)]);
					hudOn = true;
				}
		}

		if (PlayState.SONG.song == 'Delusional' && !ClientPrefs.data.lowQuality)
		{
			smokeFore = new FlxTypedGroup();
			add(smokeFore);

			fireForeground = animated(0, 550, 'delusional-fire', 'delusional-fire fire-idle', 16);
			fireForeground.scale.set(7.8, 5);
			fireForeground.alpha = 0;
			fireForeground.scrollFactor.set(1.35, 1.18);
			fireForeground.blend = ADD;
			add(fireForeground);
		}

		if (atmosphereParticle != null) add(atmosphereParticle);
		if (ashParticle != null) add(ashParticle);
		if (stageFront != null) add(stageFront);

		if (PlayState.SONG.song == "Delusional")
		{
			if (!ClientPrefs.data.lowQuality)
			{
				stageFront.y -= 250;
				stageFront.alpha = 0;
				floor.alpha = 0;
				bg.alpha = 0;
			}
			game.camBars.fade(0x000000, .0001);

			newTextShi = makeLine(FlxColor.WHITE);
			satzText = makeLine(FlxColor.RED);
		}

		if (rain != null) add(rain);
		if (heavyRain != null) add(heavyRain);

		if (game.gf != null) game.gf.visible = false;

		if (PlayState.SONG.song == "Isolated")
		{
			demonBFIcon = new HealthIcon('evilcy', true, false, true, false);
			demonBFScary = new HealthIcon('evildelu', true, false, true, false);
			demonBFScary.animation.curAnim.curFrame = 1;
			fakeBFLosingFrame = new HealthIcon('evilrett', true, false, true, false);
			fakeBFLosingFrame.animation.curAnim.curFrame = 1;
			isolatedHappy = new HealthIcon('lunaavier', false, false, false, true);
			isolatedHappy.animation.curAnim.curFrame = 2;
			lunacyIcon = new HealthIcon('lunaavier', false, false, true, false);
			delusionalIcon = new HealthIcon('deluavier', false, false, true, false);

			for (i in [demonBFIcon, demonBFScary, fakeBFLosingFrame, isolatedHappy, lunacyIcon, delusionalIcon])
			{
				i.visible = false;
				i.cameras = [camHUD];
			}

			for (i in 0...8)
			{
				var n:FlxSprite = new FlxSprite().loadGraphic(Paths.image('favi/ui/bdaynotes/note_' + (i % 3 + 1)));
				n.setGraphicSize(Std.int(n.width * 0.5));
				n.updateHitbox();
				n.setColorTransform(-1, -1, -1, 1, 128, 128, 128, 0);
				n.visible = false;
				addBehindDad(n);
				notePool.push(n);
			}
		}

		prepareEventSprites();
		warmUpAll();
	}

	function makeLine(color:FlxColor):FlxText
	{
		var t:FlxText = new FlxText(0, ClientPrefs.data.downScroll ? -100 : FlxG.height + 100);
		t.setFormat("disneyFreeplayFont.ttf", 32, color, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		t.scrollFactor.set();
		t.text = anniversaryArray[8];
		t.alpha = 0;
		t.cameras = [camOther];
		add(t);
		return t;
	}

	function prepareEventSprites()
	{
		if (!isDelu()) return;

		minnieSprite = new FlxSprite().loadGraphic(img('AHHH_FUCK_YOU_MINNIE'));
		minnieSprite.scale.set(0.45, 0.45);
		minnieSprite.updateHitbox();
		minnieSprite.cameras = [camOther]; // lapisan atas, tidak tertutup video
		minnieSprite.screenCenter();
	}

	// ===== PEMANASAN TEKSTUR =====
	function warmUpAll()
	{
		var list:Array<FlxSprite> = [fireThing, fireForeground, rain, heavyRain, lightning, tree, mickeySpirit, memoryMickey, stageFront, minnieSprite,
			demonBFIcon, demonBFScary, fakeBFLosingFrame, isolatedHappy, lunacyIcon, delusionalIcon];
		if (smokeShit != null)
			for (s in smokeShit.members)
				list.push(s);

		for (spr in list)
			if (spr != null)
				warmUp(spr.graphic);

		if (PlayState.SONG.song == "Delusional")
		{
			warmUp(img('delusional/street-bg'));
			warmUp(img('delusional/street-delusional'));
		}
		warmFrames = 10;
	}

	function warmUp(graphic:FlxGraphic)
	{
		if (graphic == null) return;
		var s:FlxSprite = new FlxSprite().loadGraphic(graphic);
		s.setGraphicSize(2, 2);
		s.updateHitbox();
		s.scrollFactor.set();
		s.alpha = 0.01;
		s.cameras = [camOther];
		add(s);
		warmSprites.push(s);
	}

	// daftar event baru dibaca setelah createPost, jadi gambar mem dibuat di sini
	override function eventPushedUnique(event:EventNote)
	{
		if (event.event == 'Delusional Events' && Std.parseFloat(event.value1) == 61 && !memories.exists(event.value2))
		{
			var m:FlxSprite = new FlxSprite().loadGraphic(img(event.value2));
			m.scale.set(0.45, 0.45);
			m.updateHitbox();
			m.cameras = [camHUD];
			memories.set(event.value2, m);
			warmUp(m.graphic);
		}
	}

	// video tidak disimpan di Paths, supaya restart tidak memakai video yang sudah dihancurkan
	function makeVideo(name:String, mute:Bool):VideoSprite
	{
		var video:VideoSprite = new VideoSprite(false);
		video.visible = false;
		video.addCallback("onFormat", () -> LiteFX.fit(video));
		video.addCallback("onEnd", () -> video.visible = false);
		video.load(Paths.video(name), mute ? [VideoSprite.muted] : null);
		video.cameras = [game.camVideo];
		add(video);
		return video;
	}

	override function beatHit()
	{
		if (!ClientPrefs.data.lowQuality && PlayState.SONG.song == "Delusional" && curBeat > 880)
			if (FlxG.random.bool(lite ? 15 : 45)) lightningStrike();

		if (PlayState.SONG.song == "Isolated")
		{
			for (icon in [lunacyIcon, isolatedHappy, demonBFIcon, fakeBFLosingFrame])
			{
				icon.scale.set(1.2, 1.2);
				icon.updateHitbox();
			}
		}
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

		updateShader();

		switch (game.dad.curCharacter)
		{
			case 'delusional-mickey': game.dad.setPosition(-260, 120);
			case 'mickey-delu-intro': game.dad.setPosition(-210, 180);
			case 'death-part-1': game.dad.setPosition(-450, 100);
			case 'death-part-2': game.dad.setPosition(-430, 100);
			case 'delumickey' | 'deluMick-eyeless': game.dad.setPosition(-471, 75.5);
			case 'avier-whistle' | 'lunamick-new' | 'mickey-FINAL-HOLYSHI': game.dad.setPosition(-375, 230);
			default: game.dad.setPosition(-870, -190);
		}
		switch (game.boyfriend.curCharacter)
		{
			case 'evildelu': game.boyfriend.setPosition(550, 190);
			case 'bf-delu-intro': game.boyfriend.setPosition(750, 350);
			case 'bf-demon': game.boyfriend.setPosition(505, 331.5);
			case 'Mickey-Bedroom': game.boyfriend.setPosition(959, 350);
			case 'bf-fake-new': game.boyfriend.setPosition(680, 365);
			case 'bf-lunacy': game.boyfriend.setPosition(680, 368.5);
			default: game.boyfriend.setPosition(275, 50);
		}

		if (PlayState.SONG.song == "Isolated")
		{
			var t:Float = CoolUtil.boundTo(1 - (elapsed * 9 * game.playbackRate), 0, 1);
			for (icon in [demonBFIcon, lunacyIcon, isolatedHappy, fakeBFLosingFrame])
			{
				var mult:Float = FlxMath.lerp(1, icon.scale.x, t);
				icon.scale.set(mult, mult);
				icon.updateHitbox();
			}

			fakeBFLosingFrame.x = demonBFIcon.x = demonBFScary.x = game.iconP1.x;
			fakeBFLosingFrame.y = demonBFIcon.y = demonBFScary.y = game.iconP1.y;
			isolatedHappy.x = lunacyIcon.x = delusionalIcon.x = game.iconP2.x;
			isolatedHappy.y = lunacyIcon.y = delusionalIcon.y = game.iconP2.y;
		}

		updateSkip(elapsed);
	}

	function updateShader()
	{
		if (gameFX == null) return;

		var offset:Float = game.chromEffect / 45;
		gameFX.setFloat('uChrom', offset);
		gameFX.setFloat('uTime', Conductor.songPosition / 1000);

		if (warmFrames > 0) return;

		// filter HUD hanya dipasang saat efeknya terlihat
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
		if ((isolatedIntro == null && lununuIntro == null) || skipDial == null) return;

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

	function setVideosPaused(pause:Bool)
	{
		for (v in [isolatedIntro, lununuIntro, minnieJumpscare, deluSing, death])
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

	function tweenSmoke(props:Dynamic, time:Float, ?ease:Float->Float)
	{
		if (smokeShit != null)
			smokeShit.forEachAlive(function(spr:FlxSprite) FlxTween.tween(spr, props, time, {ease: ease}));
	}

	function swapIcon(icon:HealthIcon, original:FlxSprite)
	{
		original.alpha = 0;
		icon.visible = true;
		icon.alpha = 1;
		FlxTween.tween(icon, {alpha: 0}, 1);
		FlxTween.tween(original, {alpha: 1}, 0.6);
		add(icon);
	}

	function chromTo(value:Float, time:Float, ?ease:Float->Float)
	{
		if (game.chromTween != null) game.chromTween.cancel();
		game.chromTween = FlxTween.tween(game, {chromEffect: value}, time, {
			ease: ease,
			onComplete: function(_) game.chromTween = null
		});
	}

	function setWave(value:Float)
	{
		if (gameFX != null) gameFX.setFloat('uWave', value);
	}

	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		switch (eventName)
		{
			case 'Icon Handler':
				if (PlayState.SONG.song == "Isolated")
				{
					switch (Std.parseFloat(value1))
					{
						case 1: swapIcon(isolatedHappy, game.iconP2);
						case 2: swapIcon(lunacyIcon, game.iconP2);
						case 3: swapIcon(delusionalIcon, game.iconP2);
						case 4: swapIcon(fakeBFLosingFrame, game.iconP1);
						case 5: swapIcon(demonBFIcon, game.iconP1);
						case 188: swapIcon(demonBFScary, game.iconP1);
					}
				}

			case 'Tween Chromatic Abberation':
				var info:Array<String> = value2.split(',');
				if (ClientPrefs.data.shaders)
				{
					switch (value1.toLowerCase())
					{
						case 'tween':
							game.chromEffect = Std.parseFloat(info[0]);
							chromTo(0.0001, Std.parseFloat(info[1]), FlxEase.sineOut);
						case 'zoom':
							chromTo(Std.parseFloat(info[0]), Std.parseFloat(info[1]), FlxEase.sineOut);
						case 'set':
							game.chromEffect = Std.parseFloat(info[0]);
					}
				}

			case 'Lunacy Event Thing idk':
				FlxTween.tween(game, {healthThing: 0.01}, 20);
				if (game.globalGradient != null)
					FlxTween.tween(game.globalGradient, {alpha: 0.8}, 10);

			case 'Fire Handler':
				var info:Array<String> = value1.split(',');
				if (fireThing != null && fireThing.exists)
				{
					if (fireTweenHandler != null) fireTweenHandler.cancel();
					fireTweenHandler = FlxTween.tween(fireThing, {alpha: Std.parseFloat(info[0]), y: Std.parseFloat(info[1])}, Std.parseFloat(info[2]),
						{ease: PlayState.returnTweenEase(value2), onComplete: function(_) fireTweenHandler = null});
				}

			case 'Rain Handler':
				var info:Array<String> = value1.split(',');
				if (rain != null && rain.exists)
				{
					if (rainTween != null) rainTween.cancel();
					rainTween = FlxTween.tween(rain, {alpha: Std.parseFloat(info[0])}, Std.parseFloat(info[1]),
						{ease: PlayState.returnTweenEase(value2), onComplete: function(_) rainTween = null});
				}

			case 'Delusional Events':
				delusionalEvent(Std.int(Std.parseFloat(value1)), value2);
		}
	}

	function delusionalEvent(id:Int, value2:String)
	{
		var downY:Float = ClientPrefs.data.downScroll ? 100 : FlxG.height - 100;

		switch (id)
		{
			case 1:
				if (rain != null) rain.alpha = 1;
				game.boundValue = 1;
				game.drainValue = 0.02;
			case 2:
				game.camVideo.fade(FlxColor.BLACK, 5, true);
				game.camVideo.alpha = 1;
				if (deluSing != null)
				{
					deluSing.visible = true;
					deluSing.play();
				}
				PlayState.instance.vocals.volume = 1;
			case 3:
				// tanpa heavyRain, hujan biasa tetap dipakai
				if (heavyRain != null)
				{
					if (rainTween != null) rainTween.cancel();
					hide(rain);
					heavyRain.alpha = 0.21;
				}
			case 4:
				game.camVideo.alpha = 0.0001;
				game.boundValue = 0.6;
				game.drainValue = 0.025;
				game.chromEffect = 0.3;
				chromTo(1, 1.2);
				game.camBars.fade(0x00000, .000001, true);
				game.defaultCamZoom = 0.75;
				camGame.shake(0.01, 1.2);
				camGame.visible = true;
				camGame.alpha = 1;
			case 5:
				chromTo(0.18, 0.6, FlxEase.sineOut);
				game.camVideo.alpha = 0.0001;
				if (ClientPrefs.data.flashing)
					camGame.flash(FlxColor.WHITE, 0.5);
				setWave(0.4);
			case 6:
				game.chromTween = null;
			case 7:
				chromTo(1, 0.1, FlxEase.sineInOut);
			case 8:
				if (game.chromTween != null) game.chromTween.cancel();
				game.chromTween = null;
			case 9:
				chromTo(0.1, 0.6, FlxEase.quadOut);
			case 10:
				game.boundValue = 2;
				game.drainValue = 0;
				if (atmosphereParticle != null) atmosphereParticle.visible = false;
				if (ashParticle != null) ashParticle.visible = false;
				setWave(0);
				PlayState.useFakeDeluName = true;
				game.chromEffect = 0.00001;
				dad.alpha = 0;
				game.boyfriend.x += 1000;
				boyfriend.alpha = 0;
			case 11:
				FlxTween.tween(boyfriend, {alpha: 0.45}, 2.5, {ease: FlxEase.expoOut});
			case 12:
				if (minnieJumpscare != null)
				{
					minnieJumpscare.play();
					minnieJumpscare.visible = true;
				}
				game.boyfriend.alpha = 0;
			case 13:
				dad.alpha = 1;
				if (blackBG != null) blackBG.alpha = 0;
				game.chromEffect = 0.1;
				game.boundValue = 0.45;
				game.drainValue = 0.032;
				PlayState.useFakeDeluName = false;
				setWave(1);
			case 14:
				if (mickeySpirit != null) FlxTween.tween(mickeySpirit, {alpha: 0.6}, 2, {ease: FlxEase.sineOut});
			case 15:
				if (mickeySpirit != null) FlxTween.tween(mickeySpirit, {alpha: 0}, 4, {ease: FlxEase.quartOut});
			case 16:
				if (fakeLightOfHope != null) FlxTween.tween(fakeLightOfHope, {alpha: 0}, 1.7);
				FlxTween.tween(floor, {alpha: 1}, 1.7);
				FlxTween.tween(bg, {alpha: 1}, 1.7, {startDelay: 1.75});
				if (stageFront != null) FlxTween.tween(stageFront, {alpha: 1}, 1.5);
			case 17:
				tweenSmoke({alpha: 0.55}, 1.5);
			case 18:
				if (fireThing != null) FlxTween.tween(fireThing, {alpha: 1}, 1);
			case 19:
				tweenSmoke({alpha: 0.25}, 1.5);
			case 20:
				hide(colorsOrSmthElse);
				hide(stageFront);
				if (fireThing != null) fireThing.visible = false;
				if (smokeShit != null) smokeShit.visible = false;
				if (heavyRain != null) heavyRain.visible = false;
				if (totallyanoriginalname != null) totallyanoriginalname.visible = true;
				if (stageCurtains != null) stageCurtains.visible = false;
				floor.visible = false;
				bg.visible = false;
				if (minnieBackground != null) minnieBackground.visible = false;
			case 21:
				if (stageCurtains != null)
				{
					stageCurtains.alpha = 0;
					stageCurtains.visible = true;
				}
			case 22:
				if (stageCurtains != null)
				{
					stageCurtains.alpha = 1;
					FlxTween.tween(stageCurtains, {alpha: 0}, 1, {ease: FlxEase.circOut});
				}
			case 23:
				if (stageCurtains != null) FlxTween.tween(stageCurtains, {alpha: 1}, 5);
			case 24:
				if (smokeShit != null)
				{
					smokeShit.visible = true;
					smokeShit.forEach(function(spr:FlxSprite) spr.alpha = 0.7);
				}
				if (heavyRain != null) heavyRain.visible = true;
				hide(totallyanoriginalname);
				hide(minnieBackground);
				if (fireThing != null)
				{
					fireThing.visible = true;
					fireThing.alpha = 0.55;
				}
				bg.loadGraphic(img('delusional/street-bg'));
				floor.loadGraphic(img('delusional/street-delusional'));
				bg.visible = true;
				floor.visible = true;
				if (fakeLightOfHope != null) fakeLightOfHope.alpha = 0.5;
			case 25:
				if (fakeLightOfHope != null)
				{
					fakeLightOfHope.alpha = 1;
					FlxTween.tween(fakeLightOfHope, {alpha: 0.5}, 0.85);
				}
			case 26:
				for (spr in [fakeLightOfHope, fireThing, floor, fireForeground, heavyRain])
					if (spr != null)
						FlxTween.color(spr, 2, spr.color, FlxColor.RED, {ease: FlxEase.circInOut});
				if (fakeLightOfHope != null) FlxTween.tween(fakeLightOfHope, {alpha: 1}, 2, {ease: FlxEase.circInOut});
				if (smokeShit != null)
					smokeShit.forEachAlive(function(spr:FlxSprite) FlxTween.color(spr, 2, FlxColor.WHITE, FlxColor.RED));
			case 27:
				for (spr in [fakeLightOfHope, fireThing, floor, fireForeground])
					if (spr != null)
						FlxTween.color(spr, 0.5, spr.color, FlxColor.WHITE, {ease: FlxEase.circOut});
				if (fireThing != null) FlxTween.tween(fireThing, {alpha: 0.75}, 1.2, {ease: FlxEase.circOut});
				if (fireForeground != null) FlxTween.tween(fireForeground, {alpha: 0.6}, 2, {ease: FlxEase.circOut});
				if (heavyRain != null) FlxTween.color(heavyRain, 0.5, heavyRain.color, FlxColor.fromRGB(252, 141, 141), {ease: FlxEase.circOut});
				if (smokeShit != null)
					smokeShit.forEachAlive(function(spr:FlxSprite) FlxTween.color(spr, 0.5, spr.color, FlxColor.WHITE));
				lightningStrike();
			case 28:
				if (fakeLightOfHope != null) FlxTween.tween(fakeLightOfHope, {alpha: 0}, 2);
				if (fireThing != null) FlxTween.tween(fireThing, {alpha: 1}, 2);
			case 29:
				for (spr in [fireForeground, fireThing, heavyRain, rain, floor, bg, fakeLightOfHope])
					hide(spr);
				if (smokeShit != null)
				{
					smokeShit.forEach(function(spr:FlxSprite) FlxTween.cancelTweensOf(spr));
					smokeShit.visible = false;
					smokeShit.active = false;
				}
				if (stageCurtains != null) stageCurtains.visible = true;
			case 30:
				game.camVideo.zoom += 0.3;
				game.camVideo.fade(FlxColor.BLACK, 0.2, true);
				FlxTween.tween(game.camVideo, {zoom: 1}, 0.5, {ease: FlxEase.sineOut});
				if (death != null)
				{
					death.play();
					death.visible = true;
				}
			case 50:
				FlxTween.tween(boyfriend, {alpha: 0}, 11, {ease: FlxEase.cubeInOut});
				if (tree != null) FlxTween.tween(tree, {alpha: 0}, 8, {ease: FlxEase.cubeInOut});
			case 53:
				dad.alpha = 1;
				if (blackBG != null) blackBG.alpha = 0;
			case 57:
				if (blackBG == null) return;
				if (blackBG.alpha == 0)
				{
					var previousY:Float = boyfriend.y;
					tree.alpha = 1;
					blackBG.alpha = 1;
					boyfriend.y = previousY + 50;
					FlxTween.tween(boyfriend, {alpha: 1, y: previousY}, 2.4, {ease: FlxEase.expoOut});
					FlxTween.tween(camGame, {alpha: 1}, 2.4);
				}
				else
					blackBG.alpha = 0;
			case 60:
				if (newTextShi == null || fuckingManage >= anniversaryArray.length - 1) return;
				fuckingManage++;
				for (t in [newTextShi, satzText])
				{
					FlxTween.cancelTweensOf(t);
					t.y = ClientPrefs.data.downScroll ? -100 : FlxG.height + 100;
					t.text = anniversaryArray[fuckingManage];
					t.screenCenter(X);
				}
				newTextShi.alpha = 0;
				satzText.alpha = 0;
				FlxTween.tween(newTextShi, {y: downY, alpha: 1}, 0.4, {ease: FlxEase.quadInOut});
				FlxTween.tween(satzText, {y: downY}, 0.4, {ease: FlxEase.quadInOut});
				if (fuckingManage == 8) FlxTween.tween(satzText, {alpha: 1}, 2, {ease: FlxEase.quadInOut});
			case 61:
				var memory:FlxSprite = memories.get(value2);
				if (memory == null)
				{
					trace('gambar mem tidak ada: ' + value2);
					return;
				}
				g_++;
				FlxTween.cancelTweensOf(memory);
				memory.setPosition(g_ % 2 == 0 ? 840 : -180, 60);
				memory.alpha = 0.7;
				add(memory);
				FlxTween.tween(memory, {alpha: 0}, 4, {ease: FlxEase.sineInOut, onComplete: function(_) remove(memory)});
			case 62:
				game.camVideo.visible = !game.camVideo.visible;
			case 63:
				trace('event 63 jalan');
				if (minnieSprite == null) return;
				FlxTween.cancelTweensOf(minnieSprite);
				minnieSprite.alpha = 0;
				add(minnieSprite);
				FlxTween.tween(minnieSprite, {alpha: 1}, 4, {ease: FlxEase.sineInOut, onComplete: function(_) {
					FlxTween.tween(minnieSprite, {alpha: 0}, 2, {ease: FlxEase.sineInOut, onComplete: function(__) remove(minnieSprite)});
				}});
		}
	}

	function lightningStrike()
	{
		if (lightning == null) return;
		FlxTween.cancelTweensOf(lightning);
		lightning.alpha = 1;
		lightning.animation.play(FlxG.random.bool(50) ? 'boom' : 'boom2', true);
		FlxTween.tween(lightning, {alpha: 0}, 0.3, {startDelay: 1.2});
	}

	function isoIntro()
	{
		isolatedIntro = makeIntro('isolatedIntro');
	}

	function lunaIntro()
	{
		lununuIntro = makeIntro('lunacyIntro');
		game.camBars.visible = false;
	}

	function makeIntro(name:String):VideoSprite
	{
		camGame.visible = false;
		game.camVideo.visible = true;

		var video:VideoSprite = new VideoSprite(false);
		video.addCallback("onFormat", () -> LiteFX.fit(video));
		video.addCallback("onStart", () -> video.visible = true);
		video.addCallback("onEnd", finishIntro);
		video.load(Paths.video(name));
		video.cameras = [game.camOther];
		add(video);
		video.play();

		skipSceneTxt = new FlxText(0, 25, 1280, #if mobile "Tap the screen to skip this cutscene." #else "Spam SPACE to skip this cutscene." #end);
		skipSceneTxt.setFormat(Paths.font("MagicOwlFont.otf"), 32, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
		skipSceneTxt.alpha = 0;
		skipSceneTxt.cameras = [game.camOther];
		add(skipSceneTxt);

		skipDial = new FlxPieDial(0, 0, 45, FlxColor.WHITE, 10, CIRCLE, true, 30);
		skipDial.screenCenter();
		skipDial.amount = 0.0;
		skipDial.alpha = 0;
		skipDial.cameras = [game.camOther];
		add(skipDial);

		return video;
	}

	// dipakai saat video selesai atau dilewati, hanya jalan sekali
	function finishIntro()
	{
		var video:VideoSprite = isolatedIntro != null ? isolatedIntro : lununuIntro;
		if (video == null) return;
		isolatedIntro = null;
		lununuIntro = null;

		video.pause();
		video.visible = false;
		remove(video);
		video.kill();

		skipSceneTxt.visible = false;
		skipDial.visible = false;
		game.camVideo.visible = false;
		game.camBars.visible = true;
		camGame.visible = true;
		game.camBars.fade(FlxColor.BLACK, 0.001);
		startCountdown();
	}

	override function opponentNoteHit(note:Note)
	{
		switch (PlayState.SONG.song)
		{
			case 'Isolated':
				if (dad.curCharacter == "avier-whistle" && !note.isSustainNote) whistleNotes(dadGroup);
			case 'Lunacy' | 'Delusional':
				if (ClientPrefs.data.mechanics && game.healthThing > game.boundValue)
					game.healthThing -= game.drainValue;
		}

		if (mickeySpirit != null && mickeySpirit.alpha > 0 && PlayState.SONG.song == "Delusional")
		{
			mickeySpirit.playAnim(game.singAnimations[Std.int(Math.abs(Math.min(game.singAnimations.length - 1, note.noteData)))], true);
			mickeySpirit.holdTimer = 0;
		}
	}

	public function whistleNotes(targetGroup:FlxSpriteGroup)
	{
		if (notePool.length == 0) return;
		var n:FlxSprite = notePool[noteIndex];
		noteIndex = (noteIndex + 1) % notePool.length;

		FlxTween.cancelTweensOf(n);
		n.visible = true;
		n.angle = FlxG.random.float(-15, 18);
		n.setPosition(targetGroup.x - 175, targetGroup.y + 375);
		n.velocity.set(-(targetGroup.y - 475), 0);
		n.alpha = 0;

		FlxTween.tween(n, {y: n.y - 70}, FlxG.random.float(0.5, 2), {ease: FlxEase.sineInOut, type: PINGPONG});
		FlxTween.tween(n, {alpha: 1}, 0.5, {ease: FlxEase.sineInOut, onComplete: function(_) {
			FlxTween.tween(n, {alpha: 0}, 1, {ease: FlxEase.sineInOut, startDelay: 0.25, onComplete: function(__) {
				FlxTween.cancelTweensOf(n);
				n.visible = false;
			}});
		}});
	}
}
