package gameObjects.stages;

import flixel.group.FlxGroup.FlxTypedGroup;

class Clubhouse extends BaseStage
{
	// BIRTHDAY NOTES
	// you welcome
	public static var spawnNotes:Map<String, Bool> = [
		"muckney" => false,
		"bf" => false
	];

	static inline var MAX_PARTICLES:Int = 12; // batas partikel di layar

	public var offsetTwn:FlxTween;
	var particles:FlxTypedGroup<FlxSprite>;

	override function create()
	{
		game.defaultCamZoom = 1.25;
		game.cameraSpeed = 50;
		PlayState.isGreyscale = true;

		var clubhouse:FlxSprite = new FlxSprite(-470, -150).loadGraphic(Paths.image(PlayState.pathway + 'clubhouse'));
		clubhouse.active = false;
		add(clubhouse);

		if (!ClientPrefs.data.lowQuality)
		{
			for (posX in [157.5, 757.5])
			{
				var ballon = new FlxSprite(posX, -38);
				ballon.frames = Paths.getSparrowAtlas(PlayState.pathway + "Balloon_assets");
				ballon.scale.set(0.45, 0.45);
				ballon.animation.addByPrefix("bop", "idle", 24, true);
				ballon.animation.play("bop");
				add(ballon);
			}

			var vignette:FlxSprite = new FlxSprite(-250, -140).loadGraphic(Paths.image(PlayState.pathway + 'vignetteOverlay'));
			vignette.cameras = [game.camOther];
			vignette.scale.set(0.75, 0.75);
			vignette.antialiasing = ClientPrefs.data.antialiasing;
			vignette.scrollFactor.set();
			vignette.active = false;
			add(vignette);

			// muat gambar partikel di awal supaya tidak lag di tengah lagu
			for (i in 1...4) Paths.image('favi/ui/bdaynotes/note_$i');
		}

		spawnNotes['bf'] = false;
		spawnNotes['muckney'] = false;
	}

	override function update(elapsed:Float)
	{
		if (game.dad.curCharacter == 'munpet')
			game.dad.setPosition(-240, 0);
		else
		{
			game.dad.setPosition(144, 109); // [resize_psych]
			spawnNotes['muckney'] = spawnNotes['muckney'] && game.dad.curCharacter == 'muckney';
		}

		game.boyfriend.setPosition(650, game.boyfriend.curCharacter == 'xyloboy' ? -100 : -360);
		game.gf.setPosition(280, -410);

		super.update(elapsed);
	}

	override function createPost()
	{
		game.camBars.fade(FlxColor.BLACK, 0.0001);
		camHUD.alpha = 0.001;

		if (!ClientPrefs.data.lowQuality)
		{
			var banners = new FlxSprite(-480, -110).loadGraphic(Paths.image(PlayState.pathway + "birthdayBanners"));
			banners.scrollFactor.set(1.2, 1.2);
			banners.active = false;
			add(banners);

			var foreObj = new FlxSprite(-470, -400).loadGraphic(Paths.image(PlayState.pathway + 'foreBG'));
			foreObj.scrollFactor.set(1.4, 1.4);
			foreObj.active = false;
			add(foreObj);

			particles = new FlxTypedGroup<FlxSprite>(MAX_PARTICLES);
			add(particles);
		}
	}

	// For events
	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		if (eventName != 'Tween Char Scale') return;

		switch (value1.toLowerCase())
		{
			case 'dad1':
				game.dadGroup.scale.set(0.6, 0.6);
				FlxTween.tween(game.dadGroup, {'scale.x': 0}, 0.3, {ease: FlxEase.quartInOut});

			case 'dad2':
				FlxTween.tween(game.dadGroup, {'scale.x': 1, 'scale.y': 1}, 0.3, {ease: FlxEase.quartOut});
				spawnNotes['muckney'] = true;

			case 'dad3':
				FlxTween.tween(game.dadGroup, {'scale.x': 0}, 0.3, {ease: FlxEase.quartInOut, onComplete: function(twn:FlxTween)
				{
					// ukuran asli muckney dari JSON karakternya
					var s:Float = game.dad.jsonScale;
					game.dadGroup.scale.y = s;
					FlxTween.tween(game.dadGroup, {'scale.x': s}, 0.3, {ease: FlxEase.quartOut});
				}});
				spawnNotes['muckney'] = false;

			case 'bf1':
				game.boyfriendGroup.scale.set(0.9, 0.9);
				FlxTween.tween(game.boyfriendGroup, {'scale.y': 0}, 0.5, {ease: FlxEase.quartInOut, onComplete: function(twn:FlxTween)
				{
					game.boyfriendGroup.scale.x = 0.7;
					FlxTween.tween(game.boyfriendGroup, {'scale.y': 0.7}, 0.5, {ease: FlxEase.quartOut});
				}});
				spawnNotes['bf'] = true;

			case 'bf2':
				FlxTween.tween(game.boyfriendGroup, {'scale.x': 0}, 0.7, {ease: FlxEase.quartInOut, onComplete: function(twn:FlxTween)
				{
					game.boyfriendGroup.scale.y = 0.9;
					FlxTween.tween(game.boyfriendGroup, {'scale.x': 0.9}, 0.7, {ease: FlxEase.quartOut});
				}});
				spawnNotes['bf'] = false;
		}
	}

	override function opponentNoteHit(note:Note)
	{
		if (spawnNotes['muckney'] && !note.isSustainNote) birthdayParticles(game.dadGroup);
	}

	override function goodNoteHit(note:Note)
	{
		if (spawnNotes['bf'] && !note.isSustainNote) birthdayParticles(game.boyfriendGroup);
	}

	public function birthdayParticles(targetGroup:FlxSpriteGroup)
	{
		if (particles == null) return; // mati di mode low quality

		var isBf:Bool = targetGroup == game.boyfriendGroup;
		var p:FlxSprite = particles.recycle(FlxSprite); // pakai ulang sprite lama
		FlxTween.cancelTweensOf(p);

		p.reset(
			FlxG.random.int(Std.int(targetGroup.x - (isBf ? 0 : 150)), Std.int(targetGroup.x + (isBf ? 500 : 300))),
			targetGroup.y + 170
		);
		p.loadGraphic(Paths.image('favi/ui/bdaynotes/note_${FlxG.random.int(1, 3)}'));
		p.scale.set(0.7, 0.7);
		p.updateHitbox();
		p.alpha = 1;
		p.velocity.y = targetGroup.y - 400;
		p.acceleration.y = 400 * game.playbackRate;
		p.angle = FlxG.random.int(0, 360);

		FlxTween.tween(p, {alpha: 0}, 1.5, {
			onComplete: function(twn:FlxTween)
			{
				p.kill();
			}
		});
	}
}
