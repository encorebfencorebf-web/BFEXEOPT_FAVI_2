package gameObjects.stages;


class TheLoop extends BaseStage
{


	public var waltScreenThing:FlxSprite; // idk, this is needed too for some reason

	override function create()
	{
		game.defaultCamZoom = 0.85;
		PlayState.isGreyscale = true;
				
		var street:FlxSprite = new FlxSprite(-500, -700).loadGraphic(Paths.image(PlayState.pathway + 'Mickeybg'));
		add(street);
	
		if(!ClientPrefs.data.lowQuality)
		{
			var grainstuff:FlxSprite = new FlxSprite(0, 0);
			grainstuff.frames = Paths.getSparrowAtlas('favi/filters/Grainshit');
			grainstuff.animation.addByPrefix('yucky', 'grains 1', 24, true);
			grainstuff.animation.play('yucky');
			grainstuff.cameras = [camHUD];
			grainstuff.scale.set(3, 3);
			grainstuff.screenCenter();
			add(grainstuff);
		}
	}
	
	override function createPost()
	{
		game.gf.visible = false;


		waltScreenThing = new FlxSprite().makeGraphic(1, 1, 0xFF000000);
		waltScreenThing.scale.set(FlxG.width, FlxG.height);
		waltScreenThing.updateHitbox();
		waltScreenThing.scrollFactor.set();
		waltScreenThing.cameras = [camOther];
		waltScreenThing.alpha = 0.001;

		if (PlayState.SONG.song == "Delusional Legacy")
				add(waltScreenThing);
	}

	override function update(elapsed:Float)
	{
		game.dad.setPosition(0 + (game.dad.curCharacter == 'mickey-delusional-unused' ? 495 : game.dad.curCharacter == 'mickey-hopeless-unused' ? 495 : game.dad.curCharacter == 'mickey-legacy' ? 450 : game.dad.curCharacter == 'mickey-lunacy-legacy' ? 450 : 0), 0 + (game.dad.curCharacter == 'mickey-delusional-unused' ? 450 : game.dad.curCharacter == 'mickey-hopeless-unused' ? 450 : game.dad.curCharacter == 'mickey-legacy' ? 420 : game.dad.curCharacter == 'mickey-lunacy-legacy' ? 420 : 0));  // [resize_psych] dad (0,0) mickey-delusional-unused(+495,450), mickey-hopeless-unused(+495,450), mickey-legacy(+450,420), mickey-lunacy-legacy(+450,420)
		if (game.boyfriend.curCharacter == 'bf')
		{
			game.boyfriend.setPosition(1000 + (game.boyfriend.curCharacter == 'bf-demon-old' ? 460 : game.boyfriend.curCharacter == 'bf-fake-legacy' ? 439 : 0), 130 + (game.boyfriend.curCharacter == 'bf-demon-old' ? 371.5 : game.boyfriend.curCharacter == 'bf-fake-legacy' ? 362 : 0));  // [resize_psych] boyfriend (1000,130) bf(+0,0), bf-demon-old(+460,371.5), bf-fake-legacy(+439,362)
		}else{
			game.boyfriend.setPosition(500 + (game.boyfriend.curCharacter == 'bf-demon-old' ? 460 : game.boyfriend.curCharacter == 'bf-fake-legacy' ? 439 : 0), -320 + (game.boyfriend.curCharacter == 'bf-demon-old' ? 371.5 : game.boyfriend.curCharacter == 'bf-fake-legacy' ? 362 : 0));  // [resize_psych] boyfriend (500,-320) bf(+0,0), bf-demon-old(+460,371.5), bf-fake-legacy(+439,362)
		}
		

	}
	
	// For events
	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		switch(eventName)
		{
			case 'Change Screen Dimming':
				var triggerInfo:Array<String> = value1.split(',');
				FlxTween.tween(waltScreenThing, {alpha: Std.parseFloat(triggerInfo[0])}, Std.parseFloat(triggerInfo[1]), {ease: returnTweenEase(value2)});
		}
	}

	public static function returnTweenEase(ease:String = '')
	{
		switch (ease.toLowerCase())
		{
			case 'linear':
				return FlxEase.linear;
			case 'backin':
				return FlxEase.backIn;
			case 'backinout':
				return FlxEase.backInOut;
			case 'backout':
				return FlxEase.backOut;
			case 'bouncein':
				return FlxEase.bounceIn;
			case 'bounceinout':
				return FlxEase.bounceInOut;
			case 'bounceout':
				return FlxEase.bounceOut;
			case 'circin':
				return FlxEase.circIn;
			case 'circinout':
				return FlxEase.circInOut;
			case 'circout':
				return FlxEase.circOut;
			case 'cubein':
				return FlxEase.cubeIn;
			case 'cubeinout':
				return FlxEase.cubeInOut;
			case 'cubeout':
				return FlxEase.cubeOut;
			case 'elasticin':
				return FlxEase.elasticIn;
			case 'elasticinout':
				return FlxEase.elasticInOut;
			case 'elasticout':
				return FlxEase.elasticOut;
			case 'expoin':
				return FlxEase.expoIn;
			case 'expoinout':
				return FlxEase.expoInOut;
			case 'expoout':
				return FlxEase.expoOut;
			case 'quadin':
				return FlxEase.quadIn;
			case 'quadinout':
				return FlxEase.quadInOut;
			case 'quadout':
				return FlxEase.quadOut;
			case 'quartin':
				return FlxEase.quartIn;
			case 'quartinout':
				return FlxEase.quartInOut;
			case 'quartout':
				return FlxEase.quartOut;
			case 'quintin':
				return FlxEase.quintIn;
			case 'quintinout':
				return FlxEase.quintInOut;
			case 'quintout':
				return FlxEase.quintOut;
			case 'sinein':
				return FlxEase.sineIn;
			case 'sineinout':
				return FlxEase.sineInOut;
			case 'sineout':
				return FlxEase.sineOut;
			case 'smoothstepin':
				return FlxEase.smoothStepIn;
			case 'smoothstepinout':
				return FlxEase.smoothStepInOut;
			case 'smoothstepout':
				return FlxEase.smoothStepInOut;
			case 'smootherstepin':
				return FlxEase.smootherStepIn;
			case 'smootherstepinout':
				return FlxEase.smootherStepInOut;
			case 'smootherstepout':
				return FlxEase.smootherStepOut;
		}
		return FlxEase.linear;
	}
}