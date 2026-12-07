$input v_texcoord0, v_camDist, v_color0

#include <bgfx_shader.sh>

// Emissive intensity, linear HDR output, shape, additive blend.
uniform highp vec4 u_vfxParams;

vec3 srgbToLinear(vec3 value)
{
	return pow(value, vec3_splat(2.2));
}

vec3 linearToSrgb(vec3 value)
{
	return pow(max(value, vec3_splat(0.0)), vec3_splat(1.0 / 2.2));
}

vec3 pbrNeutralToneMap(vec3 color)
{
	const float startCompression = 0.76;
	const float desaturation = 0.15;
	float lowestChannel = min(color.r, min(color.g, color.b));
	float offset = lowestChannel < 0.08 ? lowestChannel - 6.25 * lowestChannel * lowestChannel : 0.04;
	color -= offset;
	float peak = max(color.r, max(color.g, color.b));
	if (peak < startCompression)
	{
		return color;
	}
	float shoulder = 1.0 - startCompression;
	float compressedPeak = 1.0 - shoulder * shoulder / (peak + shoulder - startCompression);
	color *= compressedPeak / peak;
	float grayMix = 1.0 - 1.0 / (desaturation * (peak - compressedPeak) + 1.0);
	return mix(color, vec3_splat(compressedPeak), grayMix);
}

void main()
{
	float mode = u_vfxParams.z;
	float mask;
	if (mode < 0.5)
	{
		vec2 p = v_texcoord0 * 2.0 - 1.0;
		float r2 = dot(p, p);
		if (r2 > 1.0) discard;
		mask = exp(-r2 * 3.6) * (1.0 - r2);
	}
	else if (mode < 1.5)
	{
		float across = abs(v_texcoord0.y * 2.0 - 1.0);
		float core = exp(-across * across * 3.8);
		float edge = 1.0 - smoothstep(0.65, 1.0, across);
		mask = (core * 0.85 + edge * 0.15) * (1.0 - across * across) * smoothstep(0.0, 0.08, v_texcoord0.x);
	}
	else if (mode < 2.5)
	{
		float r = length(v_texcoord0 * 2.0 - 1.0);
		if (r > 1.0) discard;
		float band = (r - 0.84) / 0.052;
		float rim = exp(-band * band);
		float wakeOffset = (r - 0.72) / 0.11;
		float wake = exp(-wakeOffset * wakeOffset) * 0.18;
		mask = (rim + wake) * (1.0 - smoothstep(0.95, 1.0, r));
	}
	else
	{
		float across = abs(v_texcoord0.y * 2.0 - 1.0);
		float along = smoothstep(0.0, 0.18, v_texcoord0.x) * (1.0 - smoothstep(0.75, 1.0, v_texcoord0.x));
		mask = exp(-across * across * 4.5) * along;
	}
	highp vec3 linearCol = srgbToLinear(v_color0.rgb) * u_vfxParams.x;
	float alpha = v_color0.a * mask;
	float nearFade = smoothstep(2.8, 7.2, v_camDist);
	alpha *= nearFade;
	highp vec3 outputCol = u_vfxParams.y > 0.5 ? linearCol : linearToSrgb(pbrNeutralToneMap(linearCol));
	gl_FragColor = vec4(u_vfxParams.w > 0.5 ? outputCol * alpha : outputCol, alpha);
}
