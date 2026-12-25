package gameObjects.stages;


class ForestOld extends BaseStage
{



	override function create()
	{
		PlayState.isGreyscale = true;

		var forest:FlxSprite = new FlxSprite(-180, -350).loadGraphic(Paths.image('favi/stages/forestOld/forest'));
		add(forest);
	}
	
	override function createPost()
	{
		game.dad.setPosition(0, 0);
    	game.boyfriend.setPosition(1339, 342);  // [resize_psych] boyfriend (900,-20) bf-fake-legacy(+439,362)
		game.gf.visible = false;
		
	}
}