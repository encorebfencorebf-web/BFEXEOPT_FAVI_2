package gameObjects.transitions;

class CustomFadeTransition extends MusicBeatSubstate {
	public static var finishCallback:Void->Void;
	private var leTween:FlxTween = null;
	var isTransIn:Bool = false;
	var transBlack:FlxSprite;

	var duration:Float;
	public function new(duration:Float, isTransIn:Bool)
	{
		this.duration = duration;
		this.isTransIn = isTransIn;
		super();
	}

	override function create()
	{
		cameras = [FlxG.cameras.list[FlxG.cameras.list.length-1]];
		var width:Int = Std.int(FlxG.width / Math.max(camera.zoom, 0.001));
		var height:Int = Std.int(FlxG.height / Math.max(camera.zoom, 0.001));

		// gambar 1x1 piksel yang dibesarkan, jauh lebih hemat RAM daripada gambar seukuran layar
		transBlack = new FlxSprite().makeGraphic(1, 1, FlxColor.BLACK);
		transBlack.scale.set(width, height + 400);
		transBlack.updateHitbox();
		transBlack.antialiasing = false;
		transBlack.scrollFactor.set(0, 0);
		transBlack.screenCenter();
		if(!isTransIn)
			transBlack.alpha = 0.001;
		add(transBlack);

		if(isTransIn) {
			FlxTween.tween(transBlack, {alpha: 0}, duration, {
				onComplete: function(twn:FlxTween) {
					close();
				},
			ease: FlxEase.linear});
		} else {
			FlxTween.tween(transBlack, {alpha: 1}, duration, {
				onComplete: function(twn:FlxTween) {
					if(finishCallback != null) {
						finishCallback();
					}
				},
			ease: FlxEase.linear});
		}

		super.create();
	}

	override function destroy() {
		if(leTween != null) {
			if(finishCallback != null) finishCallback();
			leTween.cancel();
		}
		super.destroy();
	}
}
