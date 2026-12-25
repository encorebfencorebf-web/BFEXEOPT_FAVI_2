package gameObjects.stages;


class StaticVoid extends BaseStage {

	
    var datTV:FlxSprite;

    override function create() {
        game.defaultCamZoom = 0.45;	
	
		var whoaBlackBG:FlxSprite = new FlxSprite(0, 0).makeGraphic(1, 1, 0x000000);
		whoaBlackBG.scale.set(FlxG.width * 4, FlxG.height * 4);
		whoaBlackBG.screenCenter();
		add(whoaBlackBG);
	
		datTV = new FlxSprite(-250, -160);
		datTV.frames = Paths.getSparrowAtlas(PlayState.pathway + 'white');
		datTV.animation.addByPrefix('idle', 'white idle');
		datTV.animation.play('idle');
		datTV.scale.set(0.6, 0.6);
		datTV.visible = false;
		add(datTV);
	

    }

	override function createPost()
	{
		game.boyfriend.visible = false;
		game.gf.visible = false;
		game.dadGroup.alpha = 0.001;
	}



    override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
    {
        switch (eventName)
        {
			case 'Dad Tween':
				FlxTween.tween(game.dadGroup, {alpha: flValue1}, flValue2, {ease: FlxEase.circInOut});

            case "Toggle TV":
                datTV.visible = !datTV.visible;


        }
    }
}