package gameObjects.stages;


class SmilesOffice extends BaseStage
{

	
	override function create()
	{
		game.defaultCamZoom = 0.9;
		game.cameraSpeed = 2;
		PlayState.isGreyscale = true;

		var office:FlxSprite = new FlxSprite(-100, -100).loadGraphic(Paths.image(PlayState.pathway + 'office'));
		office.scale.set(1, 1);
		office.updateHitbox();
		office.antialiasing = true;
		office.scrollFactor.set(1, 1);
		office.active = false;
		add(office);
	}

	override function createPost()
	{
		game.boyfriend.setPosition(1439, 662);  // [resize_psych] boyfriend (1000,300) bf-fake-legacy(+439,362)
		game.dad.setPosition(407.5, 639.5);  // [resize_psych] dad (200,400) mr-smiles(+207.5,239.5)
		game.gf.visible = false;
		
		var funiLight:FlxSprite = new FlxSprite(-100, -100).loadGraphic(Paths.image(PlayState.pathway + 'officeLight'));
		funiLight.scale.set(1, 1);
		funiLight.updateHitbox();
		funiLight.antialiasing = true;
		funiLight.scrollFactor.set(1, 1);
		funiLight.alpha = 0.6;
		funiLight.blend = ADD;
		funiLight.active = false;
		add(funiLight);

	}

}