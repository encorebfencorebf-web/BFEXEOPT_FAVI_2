package gameObjects.stages;

import openfl.display.BlendMode;

class VaultRoom extends BaseStage
{
	//BLESS
	var vault:FlxSprite;
	var vaultDoor:FlxSprite;
	var chainsBehindLight:FlxSprite;
	var wires:FlxSprite;
	var lights:FlxSprite;
	var chainsFrontofLight:FlxSprite;
	var lightsOverlay:FlxSprite;

	var vaultRoom:FlxSprite;
	var vaultLight:FlxSprite;
	var vaultFore:FlxSprite;

	var theDoor:FlxSprite;
	


	override function create()
	{
		vaultRoom = new FlxSprite(250, 0).loadGraphic(Paths.image(PlayState.pathway + "BACKGROUND/VaultBG"));
		add(vaultRoom);

		vault = new FlxSprite(0, 0).loadGraphic(Paths.image(PlayState.pathway + 'BACKGROUND/MainBG'));
		vault.antialiasing = ClientPrefs.data.antialiasing;
		add(vault);

		vaultDoor = new FlxSprite(1750, 340).loadGraphic(Paths.image(PlayState.pathway + 'BACKGROUND/vaultDoor'));
		vaultDoor.antialiasing = ClientPrefs.data.antialiasing;
		add(vaultDoor);
		//game.dad.alpha = 0.0001;

	}

	override function createPost()
	{
		game.dad.setPosition(1050/*2250*/, 450);
		game.dad.alpha = 0.001;
		dad.alpha = 0.001;

		game.boyfriend.setPosition(2885 + (game.boyfriend.curCharacter == 'everett-ghost' ? 136.5 : 0), 1450 + (game.boyfriend.curCharacter == 'everett-ghost' ? 133 : 0));  // [resize_psych] boyfriend (2885,1450) everett-ghost(+136.5,133), everett-modern(+0,0)
		game.gf.visible = false;
		
		game.camBars.fade(FlxColor.BLACK, 0.0001);
		camHUD.alpha = 0;

		//FOREGROUND ELEMENTS

		chainsBehindLight = new FlxSprite(-50, -150).loadGraphic(Paths.image(PlayState.pathway + 'FOREGROUND/ChainsBehindLight'));
		chainsBehindLight.antialiasing = ClientPrefs.data.antialiasing;
		chainsBehindLight.scrollFactor.set(0.8, 0.8);
		add(chainsBehindLight);

		wires = new FlxSprite(942, -100).loadGraphic(Paths.image(PlayState.pathway + 'FOREGROUND/WeirdHangingWires'));
		wires.antialiasing = ClientPrefs.data.antialiasing;
		wires.scrollFactor.set(0.9, 0.9);
		add(wires);

		lights = new FlxSprite(125, 0).loadGraphic(Paths.image(PlayState.pathway + 'FOREGROUND/HangingLights'));
		lights.antialiasing = ClientPrefs.data.antialiasing;
		add(lights);

		chainsFrontofLight = new FlxSprite(0, 0).loadGraphic(Paths.image(PlayState.pathway + 'FOREGROUND/ChainsFrontofLight'));
		chainsFrontofLight.antialiasing = ClientPrefs.data.antialiasing;
		chainsFrontofLight.scrollFactor.set(1.1, 1.1);
		add(chainsFrontofLight);

		//OVERLAY

		lightsOverlay = new FlxSprite(0, 0).loadGraphic(Paths.image(PlayState.pathway + 'OVERLAYS/Lights'));
		lightsOverlay.alpha = 0.22;
		lightsOverlay.color = 0xffffd9a0;
		lightsOverlay.blend = BlendMode.ADD;
		if (!ClientPrefs.data.lowQuality) add(lightsOverlay);
	

		game.dad.blend = BlendMode.ADD;

		vaultFore = new FlxSprite(250, 0).loadGraphic(Paths.image(PlayState.pathway + "FOREGROUND/VaultFG"));
		vaultFore.visible = false;
		add(vaultFore);

		theDoor = new FlxSprite(0, 0).loadGraphic(Paths.image(PlayState.pathway + 'theDoor'));
		theDoor.antialiasing = ClientPrefs.data.antialiasing;
		theDoor.screenCenter();
		theDoor.scale.set(0.5, 0.5);
		theDoor.cameras = [game.camBars];
		add(theDoor);

	}

	override function update(elapsed:Float)
	{
		

		boyfriend.x = 2885;

		super.update(elapsed);
	}

	// For events
	override function eventCalled(eventName:String, value1:String, value2:String, flValue1:Null<Float>, flValue2:Null<Float>, strumTime:Float)
	{
		switch(eventName)
		{
			case 'Bless Events':
				switch (flValue1)
				{
					case 0:
						FlxTween.tween(theDoor, {alpha: 0}, 2, {ease: FlxEase.circInOut, startDelay: 0.9});
						FlxTween.tween(theDoor.scale, {x: 0.85, y: 0.85}, 2, {ease: FlxEase.circInOut});

					case 1:
						//FlxTween.tween(dad, {x:1050}, 7.5, {ease: FlxEase.sineInOut});
					case 2:
						FlxTween.tween(vaultDoor, {alpha: 0.0001}, 1, {ease: FlxEase.circInOut});
					case 3:
						for (stuff in [vault, vaultDoor, chainsBehindLight, wires, lights, chainsFrontofLight, lightsOverlay])
						{
							stuff.visible = false;
						}
						vaultFore.visible = true;
					case 4:
						for (stuff in [vault, vaultDoor, chainsBehindLight, wires, lights, chainsFrontofLight, lightsOverlay])
						{
							stuff.visible = true;
						}
						vaultFore.visible = false;
						game.boyfriend.setPosition(2885 + (game.boyfriend.curCharacter == 'everett-ghost' ? 136.5 : 0), 1450 + (game.boyfriend.curCharacter == 'everett-ghost' ? 133 : 0));  // [resize_psych] boyfriend (2885,1450) everett-ghost(+136.5,133), everett-modern(+0,0)
					case 5:
					case 6:

				}
			case 'Invert Shit':
				var triggerInfo:Array<String> = value2.split(',');
				if (value1.toLowerCase().trim() == "true")
				{
					AppIcon.changeIcon("blessIcon");
					CppAPI.lightMode();


					for (blessableObjects in [dad, boyfriend])
						FlxTween.tween(blessableObjects.colorTransform, {
							redOffset: 255,
							blueOffset: 255,
							greenOffset: 255,
							redMultiplier: -1,
							blueMultiplier: -1,
							greenMultiplier: -1
						}, Std.parseFloat(triggerInfo[0]), {ease: PlayState.returnTweenEase(triggerInfo[1])
					});
				}
				else
				{


					for (blessableObjects in [dad, boyfriend])
						FlxTween.tween(blessableObjects.colorTransform, {
							redOffset: 0,
							blueOffset: 0,
							greenOffset: 0,
							redMultiplier: 1,
							blueMultiplier: 1,
							greenMultiplier: 1
						}, Std.parseFloat(triggerInfo[0]), {
							ease: PlayState.returnTweenEase(triggerInfo[1])
						}
					);

					
					AppIcon.changeIcon("newIcon");
					CppAPI.darkMode();
				}
		}
	}
}