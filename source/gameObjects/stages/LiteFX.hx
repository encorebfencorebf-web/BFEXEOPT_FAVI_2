package gameObjects.stages;

import flixel.FlxG;
import flixel.addons.display.FlxRuntimeShader;
import gameObjects.video.VideoSprite;

// shader 1 pass: chromatic, vignette, gelombang panas
class LiteFX extends FlxRuntimeShader
{
	static final FRAG:String = '
#pragma header
uniform float uChrom;
uniform float uVignette;
uniform float uWave;
uniform float uTime;

void main()
{
	vec2 uv = openfl_TextureCoordv;
	if (uWave > 0.0)
		uv.x += sin(uv.y * 24.0 + uTime * 3.0) * 0.0025 * uWave;

	vec4 c = texture2D(bitmap, uv);
	if (abs(uChrom) > 0.0008)
	{
		c.r = texture2D(bitmap, uv + vec2(uChrom, 0.0)).r;
		c.b = texture2D(bitmap, uv - vec2(uChrom, 0.0)).b;
	}

	vec2 d = openfl_TextureCoordv - 0.5;
	c.rgb *= 1.0 - dot(d, d) * uVignette;

	gl_FragColor = c;
}';

	// scan dibiarkan supaya pemanggilan lama tidak error
	public function new(vignette:Float = 0, scan:Float = 0)
	{
		super(FRAG);
		setFloat('uChrom', 0);
		setFloat('uVignette', vignette);
		setFloat('uWave', 0);
		setFloat('uTime', 0);
	}

	public static function fit(video:VideoSprite):Void
	{
		if (video == null || video.frameWidth <= 0 || video.frameHeight <= 0) return;
		var s:Float = Math.min(FlxG.width / video.frameWidth, FlxG.height / video.frameHeight);
		video.scale.set(s, s);
		video.updateHitbox();
		video.screenCenter();
	}
}
