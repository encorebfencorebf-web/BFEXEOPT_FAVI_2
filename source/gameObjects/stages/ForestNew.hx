package gameObjects.stages;


class ForestNew extends BaseStage
{
	var treesFront:FlxSprite;
	var goofyStreet:FlxSprite;
	var treesBack:FlxSprite;
	var otherBack:FlxSprite;
	var goofyBG:FlxSprite;


	override function create()
	{

		game.cameraSpeed = 0.9;
		game.defaultCamZoom = 0.65;
		PlayState.isGreyscale = true;

		treesBack = new FlxSprite(-600, -450).loadGraphic(Paths.image(PlayState.pathway + 'actualNew/treesBG'));
		treesBack.scrollFactor.set(1, 0.8);
		add(treesBack);

		goofyStreet = new FlxSprite(-600, -450).loadGraphic(Paths.image(PlayState.pathway + 'actualNew/road'));
		goofyStreet.scrollFactor.set(1, 1);
		add(goofyStreet);

		if(!ClientPrefs.data.lowQuality)
		{
			treesFront = new FlxSprite(-600, -450).loadGraphic(Paths.image(PlayState.pathway + 'actualNew/treesFG'));
			treesFront.scrollFactor.set(1.2, 1.2);
		}

		for (item in [treesBack,goofyStreet,treesFront]){
			if (item == null) continue; // cegah crash di low quality
			item.scale.set(1.25,1.25);
		}

		var bgShi:FlxSprite = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
		bgShi.scale.set(1280, 720);
		bgShi.updateHitbox();
		add(bgShi);
		bgShi.cameras = [camOther];
		FlxTween.tween(bgShi, {alpha:0},6, {startDelay:2.5, onComplete: function(_:FlxTween){
			remove(bgShi);
		}});

	}
	
	override function createPost()
	{
		if (treesFront != null) add(treesFront);

		game.dad.setPosition(-110, 70); // goofy ahh goofy offsets - malyplus
		game.boyfriend.setPosition(630, -155);
		game.gf.setPosition(320, 15);
	}


	// For events
	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		switch(eventName)
		{
			case 'Trigger Hunted Stuffs':
				switch (value1.toLowerCase())
				{
					case 'weeblewobble':
						//camHudMoves = true;
						if (ClientPrefs.data.flashing)
							camGame.flash(FlxColor.WHITE, 1.5);
					case 'no more weeblewobble':
						game.camBars.flash(FlxColor.BLACK, 2);

				}
		}
	}
}