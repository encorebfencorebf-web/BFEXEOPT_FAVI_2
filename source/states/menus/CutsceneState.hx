package states.menus;

class CutsceneState extends MusicBeatState
{
    var vidToPlay:VideoSprite;
    var videos:Map<String, VideoSprite> = new Map(); // cache khusus galeri, ikut hilang saat keluar
    var pauseIcon:FlxSprite;

    var cutsceneButtons:FlxTypedGroup<FlxSprite>;
    var cutsceneOptions:Array<String> = [
        'episodeStart',
        'devilishIntro',
        'isolatedIntro',
        'lunacyIntro',
        'deluLyrics',
        'minniePart',
        'mickeyDeath'
    ];
    var curSelected:Int = 0;

    var camVideo:FlxCamera;
    var camOther:FlxCamera;

    var canUseControls:Bool = true;

    var fpTitle:FlxText;

    override function create()
    {
        #if desktop
        DiscordClient.changePresence('Cutscene Gallery', 'Browsing...', 'icon', 'mouse');
        #end

        openfl.Lib.application.window.title = "Funkin.avi - Cutscene Gallery";

        camVideo = new FlxCamera();
        camOther = new FlxCamera();

        camVideo.bgColor.alpha = 0;
        camOther.bgColor.alpha = 0;

        FlxG.cameras.add(camVideo, false);
        FlxG.cameras.add(camOther, false);

        var bg:FlxSprite = new FlxSprite().loadGraphic(Paths.image('Funkin_avi/category/menuBG'));
        bg.screenCenter();
        add(bg);

        cutsceneButtons = new FlxTypedGroup<FlxSprite>();
        add(cutsceneButtons);
        for (i in 0...cutsceneOptions.length)
        {
            var offset = 108 - (Math.max(cutsceneOptions.length, 4) - 4) * 80;
            var menuItem = new FlxSprite(0, (i * 100) + offset);
            menuItem.updateHitbox();
            menuItem.loadGraphic(Paths.image('Funkin_avi/cutsceneMenu/cutscenes/' + cutsceneOptions[i]));
            menuItem.ID = i;
            menuItem.screenCenter(X);
            menuItem.x += 560;
            cutsceneButtons.add(menuItem);
            menuItem.scale.set(0.14, 0.14);
            menuItem.alpha = 0.45;
            switch (menuItem.ID)
            {
                case 0:
                    menuItem.x -= 300;
                    menuItem.y = 130;
                case 1:
                    menuItem.x -= 100;
                    menuItem.y = 130;
                case 2:
                    menuItem.x += 100;
                    menuItem.y = 130;
                case 3:
                    menuItem.x += 300;
                    menuItem.y = 130;
                case 4:
                    menuItem.x -= 200;
                    menuItem.y = 260;
                case 5:
                    menuItem.y = 260;
                case 6:
                    menuItem.x += 200;
                    menuItem.y = 260;
            }
            menuItem.antialiasing = ClientPrefs.data.antialiasing;
            menuItem.updateHitbox();
        }

        fpTitle = new FlxText(0, 40, 1280, "Cutscene Gallery");
        fpTitle.setFormat(Paths.font('Oceanic_Cocktail_Demo.otf'), 65, FlxColor.WHITE, CENTER, OUTLINE, FlxColor.BLACK);
        fpTitle.screenCenter(X);
        fpTitle.borderSize = 3;
        add(fpTitle);

        pauseIcon = new FlxSprite().loadGraphic(Paths.image('Funkin_avi/cutsceneMenu/pauseIcon'));
        pauseIcon.cameras = [camVideo];
        pauseIcon.visible = false;
        pauseIcon.screenCenter();

        super.create();

        if (!ClientPrefs.data.lowQuality)
        {
            var scratchStuff:FlxSprite = new FlxSprite();
            scratchStuff.frames = Paths.getSparrowAtlas('Funkin_avi/filters/scratchShit');
            scratchStuff.scale.set(2.5, 2.5); // [resize_states]
            scratchStuff.animation.addByPrefix('idle', 'scratch thing 1', 24, true);
            scratchStuff.animation.play('idle');
            scratchStuff.screenCenter();
            scratchStuff.cameras = [camOther];
            scratchStuff.scale.x = 1.1;
            scratchStuff.scale.y = 1.1;
            add(scratchStuff);

            var grain:FlxSprite = new FlxSprite();
            grain.frames = Paths.getSparrowAtlas('Funkin_avi/filters/Grainshit');
            grain.animation.addByPrefix('idle', 'grains 1', 24, true);
            grain.animation.play('idle');
            grain.screenCenter();
            grain.cameras = [camOther];
            grain.scale.x = 1.1;
            grain.scale.y = 1.1;
            add(grain);
        }

        FlxG.mouse.load(Paths.image('favi/ui/Cursor').bitmap);
        FlxG.mouse.visible = true;

        // tombol sentuh (dipasang paling akhir supaya kameranya di atas semua kamera lain)
        #if mobile
        addTouchPad("LEFT_RIGHT", "A_B_X");
        updatePadMode();
        #end
    }

    // galeri: kiri/kanan = pilih, A = putar, B = kembali
    // video : B = lewati / berhenti, X = jeda
    function updatePadMode()
    {
        #if mobile
        if (touchPad == null) return;
        var gallery:Bool = canUseControls;
        touchPad.buttonLeft.visible = gallery;
        touchPad.buttonRight.visible = gallery;
        touchPad.buttonA.visible = gallery;
        touchPad.buttonX.visible = !gallery;
        #end
    }

    // dipakai saat video selesai maupun dihentikan
    function backToGallery()
    {
        vidToPlay.visible = false;
        pauseIcon.visible = false;
        remove(pauseIcon);
        canUseControls = true;
        updatePadMode();
        FlxG.sound.music.fadeIn(0.5, 0, 0.8);
        FlxG.camera.fade(FlxColor.BLACK, 0.5, true);
    }

    function stopVideo()
    {
        vidToPlay.pause();
        FlxG.sound.play(Paths.sound('cancelMenu'));
        backToGallery();
    }

    override function update(elapsed:Float)
    {
        var back:Bool = controls.BACK;
        var play:Bool = false;
        var pause:Bool = FlxG.keys.justPressed.SPACE;
        var move:Int = 0;

        #if mobile
        if (touchPad != null)
        {
            if (touchPad.buttonB.justPressed) back = true;
            if (touchPad.buttonA.justPressed) play = true;
            if (touchPad.buttonX.justPressed) pause = true;
            if (touchPad.buttonLeft.justPressed) move = -1;
            if (touchPad.buttonRight.justPressed) move = 1;
        }
        #end

        if (canUseControls)
        {
            if (back)
            {
                FlxG.sound.play(Paths.sound("cancelMenu"));
                if (FlxG.random.bool(8) && GameData.episode1FPLock == "unlocked")
                {
                    FlxG.sound.music.fadeOut(0.5);
                    MusicBeatState.switchState(new states.menus.legacy.LegacyMenuState());
                }
                else
                    MusicBeatState.switchState(new MainMenuState());
                canUseControls = false;
            }
            else
            {
                if (move != 0)
                    changeSelection(curSelected + move);

                if (play)
                    playVideo(cutsceneOptions[curSelected]);

                if (FlxG.mouse.justMoved)
                    for (i in 0...cutsceneButtons.length)
                    {
                        if (FlxG.mouse.overlaps(cutsceneButtons.members[i]) || (FlxG.mouse.overlaps(cutsceneButtons.members[curSelected]) && cutsceneButtons.members[curSelected].alpha == 0.45))
                            changeSelection(i);
                        else if (!FlxG.mouse.overlaps(cutsceneButtons.members[i]))
                        {
                            cutsceneButtons.members[i].setColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
                            cutsceneButtons.members[i].alpha = 0.45;
                        }
                    }
                if (canUseControls && FlxG.mouse.overlaps(cutsceneButtons.members[curSelected]) && FlxG.mouse.justPressed)
                    playVideo(cutsceneOptions[curSelected]);
            }
        }
        else if (vidToPlay != null && vidToPlay.visible) // saat video sedang diputar
        {
            if (back)
                stopVideo();
            else if (pause)
            {
                pauseIcon.visible = !pauseIcon.visible;
                if (pauseIcon.visible)
                    vidToPlay.pause();
                else
                    vidToPlay.resume();
            }
        }

        super.update(elapsed);
    }

    function changeSelection(selection:Int)
    {
        if (selection != curSelected)
            FlxG.sound.play(Paths.sound('funkinAVI/menu/scrollSfx'));

        if (selection < 0)
            selection = cutsceneButtons.length - 1;
        if (selection >= cutsceneButtons.length)
            selection = 0;
        curSelected = selection;

        for (i in 0...cutsceneOptions.length)
        {
            var menuItem:FlxSprite = cutsceneButtons.members[i];
            if (i == selection)
            {
                menuItem.setColorTransform(2, 2, 2, 1, 0, 0, 0, 0);
                menuItem.alpha = 1.0;
            }
            else
            {
                menuItem.setColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
                menuItem.alpha = 0.45;
            }
        }
    }

    function playVideo(vidName:String)
    {
        if (!canUseControls) return;
        canUseControls = false; // cegah ditekan dua kali saat fade berjalan

        FlxG.camera.fade(FlxColor.BLACK, 0.5, false);
        FlxG.sound.music.fadeOut(0.5, 0, function(twn:FlxTween)
        {
            vidToPlay = makeVideo(vidName);
            add(vidToPlay);
            vidToPlay.visible = true;
            vidToPlay.restart(); // load ulang lalu play

            pauseIcon.visible = false;
            add(pauseIcon);
            updatePadMode();
        });
    }

    // Stealing this from Episode1Street.hx
    private function makeVideo(name:String):VideoSprite
    {
        var video:VideoSprite = videos.get(name);
        if (video == null)
        {
            var baru:VideoSprite = new VideoSprite(false);
            baru.visible = false;
            baru.addCallback("onFormat", () -> fitVideo(baru)); // saat ukuran video sudah diketahui
            baru.addCallback("onEnd", () -> backToGallery());
            baru.load(Paths.video(name));
            videos.set(name, baru);
            video = baru;
        }

        video.visible = false;
        video.cameras = [camVideo];
        fitVideo(video);
        trace("Video Created, calling " + name);
        return video;
    }

    // besarkan video sampai memenuhi layar tanpa gepeng
    private function fitVideo(video:VideoSprite):Void
    {
        if (video.frameWidth <= 0 || video.frameHeight <= 0) return;

        var skala:Float = Math.min(FlxG.width / video.frameWidth, FlxG.height / video.frameHeight);
        video.scale.set(skala, skala);
        video.updateHitbox();
        video.screenCenter();
    }
}
