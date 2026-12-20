package shaders;

import flixel.system.FlxAssets.FlxShader;

/**
 * Lightweight version.
 *
 * Original: 16 directions x 3 rings = 48 taps + center (49 texture reads per pixel).
 * Before:   8 directions x 2 rings = 16 taps + center (17 texture reads per pixel).
 * Now:      4 diagonal taps + 4 axis taps + center (9 texture reads per pixel), about 82% fewer than the original.
 *
 * Brightness is kept the same as the original (the original divided 49 samples by 33,
 * which gives a slight glow). Set GLOW to 1.0 for a plain, non-brightening blur.
 * Change BLUR_SIZE for a wider / narrower blur.
 */
class GaussianBlur extends FlxShader
{
    @:glFragmentSource('
        #pragma header

        uniform float iTime; // unused, kept so scripts that set it do not break

        const float BLUR_SIZE = 8.0;
        const float GLOW = 1.4848485;

        void main()
        {
            vec2 uv = openfl_TextureCoordv;
            vec2 r = BLUR_SIZE / openfl_TextureSize;

            // 9 taps: center + 4 diagonal taps on the inner ring + 4 axis taps on the outer ring.
            // The two rings are staggered, so the blur still covers the same area as the
            // old 2 rings of 8 taps, with about 47% fewer texture reads.
            vec2 d = r * 0.35355339; // inner ring radius 0.5 * r, on the diagonals

            vec4 color = flixel_texture2D(bitmap, uv);
            color += flixel_texture2D(bitmap, uv + vec2( d.x,  d.y));
            color += flixel_texture2D(bitmap, uv + vec2(-d.x,  d.y));
            color += flixel_texture2D(bitmap, uv + vec2( d.x, -d.y));
            color += flixel_texture2D(bitmap, uv + vec2(-d.x, -d.y));
            color += flixel_texture2D(bitmap, uv + vec2( r.x, 0.0));
            color += flixel_texture2D(bitmap, uv + vec2(-r.x, 0.0));
            color += flixel_texture2D(bitmap, uv + vec2(0.0,  r.y));
            color += flixel_texture2D(bitmap, uv + vec2(0.0, -r.y));

            gl_FragColor = color * (GLOW / 9.0);
        }
    ')
    public function new()
    {
        super();
    }
}
