package gameObjects.stages;


class TrueGrinsOfSins extends BaseStage
{



	var funiLight:FlxSprite;

	override function create()
	{
		game.spawnShadow[0] = game.spawnShadow[1] = true;
		game.defaultCamZoom = 0.75;
		game.cameraSpeed = 2.5;
		PlayState.isGreyscale = true;


		var office:FlxSprite = new FlxSprite(-500, -300).loadGraphic(Paths.image(PlayState.pathway + 'office'));
		office.antialiasing = true;
		office.scrollFactor.set(1, 1);
		office.active = false;
		add(office);

		var chair:FlxSprite = new FlxSprite(-500, -300).loadGraphic(Paths.image(PlayState.pathway + 'chair'));
		chair.antialiasing = true;
		chair.scrollFactor.set(1, 1);
		chair.active = false;
		add(chair);

		office.scale.set(0.85, 0.8);
		chair.scale.set(0.9, 0.85);
	}

	override function createPost()
	{
		game.boyfriend.setPosition(1300, 400);
		game.dad.setPosition(340.5, 386);  // [resize_psych] dad (0,0) mr-smiles-new(+340.5,386)
		game.gf.setPosition(1100, 560);
		
		funiLight = new FlxSprite(-500, -300).loadGraphic(Paths.image(PlayState.pathway + 'light'));
		funiLight.antialiasing = true;
		funiLight.scrollFactor.set(1, 1);
		funiLight.alpha = 0.6;
		funiLight.blend = ADD;
		funiLight.active = false;
		add(funiLight);
		funiLight.scale.set(0.85, 0.8);

	}


	var skyTwn:FlxTween;
	// For events
	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		switch(eventName)
		{
			case "Trigger TG shader shi":
				switch (value1.toLowerCase())
				{
					case 'add':
					case 'remove':
					case 'addlight':
						funiLight.alpha = 0.6;
					case 'killlight':
						funiLight.alpha = 0.0001;
				}
				
		}
	}
}