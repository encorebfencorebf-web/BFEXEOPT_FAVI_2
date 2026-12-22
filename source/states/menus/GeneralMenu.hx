package states.menus;

import lime.app.Application;
import flash.system.System;
import flixel.addons.transition.FlxTransitionableState;
import flixel.effects.FlxFlicker;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.input.keyboard.FlxKey;
import flixel.input.keyboard.FlxKeyboard;
import haxe.io.Path;
import openfl.net.SharedObject;
import lime.app.Application;
import openfl.net.SharedObjectFlushStatus;
import sys.io.File;
import flixel.addons.effects.FlxSkewedSprite;
import flixel.FlxSprite;
import flixel.FlxG;

using StringTools;

class GeneralMenu extends MusicBeatState {
    var camMain:FlxCamera;
    var camHUD:FlxCamera;

    var bg:FlxSprite;
    var bottom:FlxSprite;
    var dark:FlxSprite;

    var item:Array<String> = ['story', 'extra', 'legacy'];
    var itemGroup:FlxTypedGroup<FlxSprite>;

    var catDesc:FlxTypeText;
    var catTitle:FlxTypeText;
	var backdrop:FlxBackdrop;
	var defaultShader2:FlxRuntimeShader;

    var spectrum:SpectrumWaveform;
    var leaving:Bool = false;

    // mode ringan untuk HP
    var lite:Bool = #if mobile true #else false #end;
    var specTick:Int = 0;
    var shownSelected:Int = -1;

    var catDescInfo:Array<Array<String>> = [
		["Repeat the Story", "This little book contains all the songs that occurred in story mode, feel free to repeat their misery as much as you like."],
		["Unfamiliar Lands", "Everett & Lilith have had adventures of their own before the main story's events occurred, enter the portals that may lead to meeting some new faces."],
		["A Blast From the Past", "Relive the classic days of what this used to be back in 2022 - 2023! Oh so much has changed since then after all this time."]
	];

    private static var curSelected:Int = 0;
    
    override function create() 
    {
        leaving = false;

        camMain = new FlxCamera();
        FlxG.cameras.reset(camMain);
        FlxG.cameras.setDefaultDrawTarget(camMain, true);

        #if desktop
		// Updating Discord Rich Presence
		DiscordClient.changePresence("Freeplay Menu", "Choosing Category...", 'icon', 'disc-player');
		#end

		Application.current.window.title = "Funkin.avi - Freeplay: Category Menu";

        AppIcon.changeIcon("newIcon");
		
		defaultShader2 = new FlxRuntimeShader(Shaders.monitorFilter, null, 140);
		FlxG.camera.setFilters(
			[
				new openfl.filters.ShaderFilter(defaultShader2)
			]);

        bg = new FlxSprite().loadGraphic(Paths.image('Funkin_avi/category/menuBG'));
        bg.screenCenter();
        add(bg);
        
        backdrop = new FlxBackdrop(FlxGridOverlay.createGrid(80, 80, 160, 160, true, 0xFFFFFF, 0x33FFFFFF));
		backdrop.velocity.set(40, 40);
		backdrop.alpha = 0.5;
        backdrop.setGraphicSize(Std.int(backdrop.width * 0.6));
		add(backdrop);

        if (!ClientPrefs.data.lowQuality)
        {
            var greyParticles:FlxEmitter = new FlxEmitter(-2080.5, 650.4);
			greyParticles.launchMode = SQUARE;
			greyParticles.velocity.set(-50, -200, 50, -600, -90, 0, 90, -600);
			greyParticles.scale.set(1, 2, 0.3, 0.5, 0, 0, 0, 0);
			greyParticles.drag.set(0, 0, 0, 0, 5, 5, 10, 10);
			greyParticles.width = 4787.45;
			greyParticles.alpha.set(1, 1);
			greyParticles.lifespan.set(1.9, 4.9);
			greyParticles.loadParticles(Paths.image('Funkin_avi/category/categoryParticle'), #if mobile 80 #else 500 #end, 16, true);
			greyParticles.start(false, #if mobile 0.15 #else FlxG.random.float(.0521, .1060) #end, 1000000);
            add(greyParticles);

            spectrum = new SpectrumWaveform(0, 630, FlxG.sound.music, FlxG.width, FlxG.height, TO_UP_FROM_DOWN, ROUNDED, 0xffff5e5e);
            spectrum.design = ROUNDED;
            spectrum.barWidth = lite ? 20 : 12;
            spectrum.barSpacing = lite ? 28 : 16;
            spectrum.roundValue = 25;
            spectrum.blend = ADD;
            spectrum.alpha = 0.6;
            add(spectrum);
        }

        itemGroup = new FlxTypedGroup<FlxSprite>();
        add(itemGroup);

        for (i in 0...3) {
            var itemSprite = new FlxSprite(426*i, 0);
            itemSprite.antialiasing = ClientPrefs.data.antialiasing;
            itemSprite.loadGraphic(Paths.image('Funkin_avi/category/item/itemsSheet-IDLE'), true, 426, 720);
            itemSprite.updateHitbox();
            itemSprite.animation.add('anim', [i], 24, true);
			itemSprite.animation.play('anim', true);
            itemSprite.ID = i;
            itemGroup.add(itemSprite);
        }

        bottom = new FlxSprite(0, 0).loadGraphic(Paths.image('Funkin_avi/category/bottom'));
        bottom.setGraphicSize(0, FlxG.height);
        bottom.screenCenter();
        add(bottom);

        catDesc = new FlxTypeText(0, 610, 500, '');
		catDesc.setFormat(Paths.font("Oceanic_Cocktail_Demo.otf"), 28, FlxColor.WHITE, CENTER);
		catDesc.screenCenter(X);
		add(catDesc);

        var fpTitle:FlxText = new FlxText(0, 40, 1280, "Freeplay Menu");
        fpTitle.setFormat(Paths.font('Oceanic_Cocktail_Demo.otf'), 65, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
        fpTitle.screenCenter(X);
        fpTitle.borderSize = 3;
        add(fpTitle);

        catTitle = new FlxTypeText(0, 100, 1280, "");
        catTitle.setFormat(Paths.font('Oceanic_Cocktail_Demo.otf'), 32, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
        catTitle.borderSize = 3;
        catTitle.screenCenter(X);
        add(catTitle);

        dark = new FlxSprite().loadGraphic(Paths.image('Funkin_avi/category/vingnette'));
        dark.screenCenter();
        add(dark);

        var frame = new FlxSprite().loadGraphic(Paths.image("Funkin_avi/category/categoryFrame"));
        frame.setGraphicSize(0, FlxG.height);
        frame.screenCenter();
        add(frame);
        FlxTween.tween(frame, {alpha: 0.25}, 3, {ease: FlxEase.quartInOut, type: 4});

        if(!ClientPrefs.data.lowQuality)
        {
            if (!lite) // lapisan goresan layar penuh dilewati di HP
            {
                var scratchStuff:FlxSprite = new FlxSprite();
                scratchStuff.frames = Paths.getSparrowAtlas('Funkin_avi/filters/scratchShit');
                scratchStuff.scale.set(2.5, 2.5); // [resize_states]
                scratchStuff.animation.addByPrefix('idle', 'scratch thing 1', 24, true);
                scratchStuff.animation.play('idle');
                scratchStuff.screenCenter();
                scratchStuff.scale.x = 1.1;
                scratchStuff.scale.y = 1.1;
                add(scratchStuff);
            }

            var grain:FlxSprite = new FlxSprite();
            grain.frames = Paths.getSparrowAtlas('Funkin_avi/filters/Grainshit');
            grain.animation.addByPrefix('idle', 'grains 1', 24, true);
            grain.animation.play('idle');
            grain.screenCenter();
            grain.scale.x = 1.1;
            grain.scale.y = 1.1;
            add(grain);
        }

        super.create();
        updateSelection();

        FlxG.mouse.load(Paths.image('favi/ui/Cursor').bitmap);

		if (!FlxG.mouse.visible)
			FlxG.mouse.visible = true;

        // tombol B untuk kembali ke main menu (di HP)
        #if mobile
        addTouchPad("NONE", "B");
        #end
    }

    // true kalau jari sedang berada di tombol B, supaya tidak ikut memilih kartu di belakangnya
    function touchOnBack():Bool
    {
        #if mobile
        if (touchPad == null) return false;
        if (touchPad.buttonB.pressed || touchPad.buttonB.justPressed || touchPad.buttonB.justReleased)
            return true;
        if (touchPadCam != null && FlxG.mouse.overlaps(touchPad.buttonB, touchPadCam))
            return true;
        #end
        return false;
    }

    override function update(elapsed:Float) {
        super.update(elapsed);

        if (leaving) return;

        if (spectrum != null && lite)
            spectrum.active = (++specTick % 2 == 0);

        var blocked:Bool = touchOnBack();

        if (!blocked && FlxG.mouse.overlaps(itemGroup))
        {
            itemGroup.forEachAlive(function(item:FlxSprite) {
                if (leaving) return;
                if (curSelected != item.ID && FlxG.mouse.overlaps(item))
                {
                    curSelected = item.ID;
                    updateSelection();
                }
                if (FlxG.mouse.overlaps(item) && curSelected == item.ID && FlxG.mouse.justPressed)
                {
                    selectItem(curSelected);
                }
            });
        }

        if (leaving) return;

        var back:Bool = controls.BACK;
        #if mobile
        if (touchPad != null && touchPad.buttonB.justPressed) back = true;
        #end
        
		if (back) {
            leaving = true;
            Conductor.bpm = 50;
			FreeplayState.songInstPlaying = false;
			FlxG.sound.play(Paths.sound("cancelMenu"));
            if (FlxG.random.bool(8) && GameData.episode1FPLock == "unlocked")
			{
				FlxG.sound.music.fadeOut(0.5);
				MusicBeatState.switchState(new states.menus.legacy.LegacyMenuState());
			}
			else
            {
				MusicBeatState.switchState(new MainMenuState());
			    FlxG.sound.playMusic(Paths.music('aviOST/rottenPetals'));
            }
		}
    }

    function selectItem(id:Int) {
        leaving = true;
        FlxG.mouse.visible = false;
	    FreeplayState.freeplayMenuList = id;
		MusicBeatState.switchState(new FreeplayState());
    }

    function refreshItem(i:Int) {
        var spr:FlxSprite = itemGroup.members[i];
        spr.loadGraphic(Paths.image('Funkin_avi/category/item/itemsSheet-' + (i == curSelected ? 'SELECT' : 'IDLE')), true, 426, 720);
        spr.updateHitbox();
        spr.animation.add('anim', [i], 24, true);
        spr.animation.play('anim', true);
    }

    function updateSelection() {
        // dulu ketiga kartu dimuat ulang tiap ganti pilihan; sekarang hanya yang berubah
        if (shownSelected == -1)
        {
            for (i in 0...item.length) refreshItem(i);
        }
        else if (shownSelected != curSelected)
        {
            refreshItem(shownSelected);
            refreshItem(curSelected);
        }
        shownSelected = curSelected;

        FlxG.sound.play(Paths.sound('funkinAVI/menu/scrollSfx'));
        catDesc.resetText(catDescInfo[curSelected][1]);
		catDesc.start(0.012, true);
        catTitle.resetText(catDescInfo[curSelected][0]);
        catTitle.start(0.017, true);
    }
}
