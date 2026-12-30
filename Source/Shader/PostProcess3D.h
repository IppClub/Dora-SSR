/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#pragma once

NS_DORA_BEGIN

// Embedded sources keep the pipeline available even when --asset replaces
// the asset root. ShaderCache compiles each variant once on first use.
namespace PostProcess3D {
inline constexpr auto Varying = R"sc(vec4 v_color0 : COLOR0 = vec4(1.0, 1.0, 1.0, 1.0);
vec2 v_texcoord0 : TEXCOORD0 = vec2(0.0, 0.0);
)sc";

inline constexpr auto Bloom = R"sc($input v_color0, v_texcoord0
#include <bgfx_shader.sh>
SAMPLER2D(s_texColor, 0);
uniform vec4 u_postTent; // source texel, threshold, radius

void main()
{
	vec2 uv = v_texcoord0;
	vec2 d = u_postTent.xy * u_postTent.w;
	vec3 color = texture2D(s_texColor, uv).rgb * 4.0;
	color += texture2D(s_texColor, uv + d).rgb;
	color += texture2D(s_texColor, uv - d).rgb;
	color += texture2D(s_texColor, uv + vec2(d.x, -d.y)).rgb;
	color += texture2D(s_texColor, uv + vec2(-d.x, d.y)).rgb;
	color *= 0.125;
	float peak = max(max(color.r, color.g), color.b);
	color *= max(peak - u_postTent.z, 0.0) / max(peak, 0.0001);
	gl_FragColor = vec4(color, 1.0) * v_color0;
}
)sc";

inline constexpr auto Composite = R"sc($input v_color0, v_texcoord0
#include <bgfx_shader.sh>
SAMPLER2D(s_texColor, 0);
SAMPLER2D(s_postDepth, 1);
SAMPLER2D(s_postBloom, 2);
SAMPLER2D(s_postWide, 3);
uniform vec4 u_postColor; // exposure, bloom strength, HDR flag, reserved
uniform vec4 u_postLens;  // output texel, focus distance, maximum blur radius
uniform vec4 u_postZ;     // near and far distances

// The same neutral curve as fs_model3d.sc, applied once after compositing.
vec3 neutral(vec3 color)
{
	float low = min(color.r, min(color.g, color.b));
	color -= low < 0.08 ? low - 6.25 * low * low : 0.04;
	float peak = max(color.r, max(color.g, color.b));
	if (peak < 0.76) return color;
	float compressed = 1.0 - 0.24 * 0.24 / (peak + 0.24 - 0.76);
	return mix(color * (compressed / peak), vec3_splat(compressed),
		1.0 - 1.0 / (0.15 * (peak - compressed) + 1.0));
}

float distanceAt(vec2 uv)
{
	float z = texture2D(s_postDepth, uv).r;
	return u_postZ.x * u_postZ.y / max(u_postZ.x, mix(u_postZ.y, u_postZ.x, z));
}

vec3 defocus(vec3 color, vec2 uv)
{
	float center = distanceAt(uv);
	float radius = u_postLens.w * min(1.0, abs(1.0 - u_postLens.z / center));
	if (radius < 0.5) return color;
	vec2 offset = vec2(1.0, 0.0);
	float weight = 1.0;
	for (int i = 0; i < 12; ++i) {
		// Golden-angle disk. Reject foreground taps on distant surfaces.
		vec2 tap = clamp(uv + offset * u_postLens.xy * radius * sqrt((float(i) + 0.5) / 12.0),
			vec2_splat(0.0), vec2_splat(1.0));
		float w = smoothstep(0.88, 1.0, distanceAt(tap) / center);
		color += texture2D(s_texColor, tap).rgb * w;
		weight += w;
		offset = vec2(-0.737369 * offset.x - 0.675490 * offset.y,
			0.675490 * offset.x - 0.737369 * offset.y);
	}
	return color / weight;
}

void main()
{
	vec2 uv = v_texcoord0;
	vec3 color = texture2D(s_texColor, uv).rgb;
	if (u_postLens.w > 0.0) color = defocus(color, uv);
	if (u_postColor.y > 0.0) {
		color += u_postColor.y * mix(texture2D(s_postBloom, uv).rgb,
			texture2D(s_postWide, uv).rgb, 0.65);
	}
	color = max(color * u_postColor.x, vec3_splat(0.0));
	if (u_postColor.z > 0.5) color = pow(neutral(color), vec3_splat(1.0 / 2.2));
	gl_FragColor = vec4(color, 1.0) * v_color0;
}
)sc";

inline String source(String name) {
	if (name == "fs_post3d_bloom"sv) return Bloom;
	if (name == "fs_post3d_composite"sv) return Composite;
	return {};
}
} // namespace PostProcess3D

NS_DORA_END
