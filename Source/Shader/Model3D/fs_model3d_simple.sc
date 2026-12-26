$input v_color0, v_texcoord01, v_worldPos, v_worldNormal, v_worldTangent, v_shadowCoord

#include <bgfx_shader.sh>
#include "specular_aa.sh"

// One filtered shadow map, one directional light and up to four point
// lights. The draw path checks the light set and material overrides.
#if defined(DORA_SINGLE_MASK) || defined(DORA_SINGLE_NMR) || defined(DORA_SINGLE_STANDARD)
#define DORA_SINGLE_SHADOW 1
#endif
#ifdef DORA_SINGLE_MASK
#define DORA_MASK_BASE 1
#elif defined(DORA_SINGLE_NMR)
#define DORA_OPAQUE_NORMAL_MR 1
#elif defined(DORA_SINGLE_STANDARD)
#define DORA_PBR_STANDARD 1
#endif

#ifdef DORA_MASK_BASE
#define DORA_BASE_COLOR_TEXTURE 1
#endif

#ifdef DORA_OPAQUE_NORMAL_MR
#define DORA_PBR_NORMAL_MR 1
#endif

#if defined(DORA_PBR_NORMAL) || defined(DORA_PBR_NORMAL_MR) || defined(DORA_PBR_STANDARD)
#define DORA_NORMAL_TEXTURE 1
#endif
#if defined(DORA_PBR_MR) || defined(DORA_PBR_NORMAL_MR) || defined(DORA_PBR_STANDARD)
#define DORA_METALLIC_ROUGHNESS_TEXTURE 1
#endif
#if defined(DORA_PBR_NORMAL) || defined(DORA_PBR_MR) || defined(DORA_PBR_NORMAL_MR) || defined(DORA_PBR_STANDARD)
#define DORA_BASE_COLOR_TEXTURE 1
#endif

#ifdef DORA_BASE_COLOR_TEXTURE
SAMPLER2D(s_baseColor, 0);
uniform vec4 u_uvBaseColor;
uniform vec4 u_uvBaseColorOffset;
#endif
#ifdef DORA_NORMAL_TEXTURE
SAMPLER2D(s_normal, 2);
uniform vec4 u_uvNormal;
uniform vec4 u_uvNormalOffset;
#endif
#ifdef DORA_METALLIC_ROUGHNESS_TEXTURE
SAMPLER2D(s_metallicRoughness, 1);
uniform vec4 u_uvMetallicRoughness;
uniform vec4 u_uvMetallicRoughnessOffset;
#endif
#ifdef DORA_PBR_STANDARD
SAMPLER2D(s_occlusion, 4);
SAMPLER2D(s_emissive, 3);
uniform vec4 u_uvOcclusion;
uniform vec4 u_uvOcclusionOffset;
uniform vec4 u_uvEmissive;
uniform vec4 u_uvEmissiveOffset;
#endif

#if BGFX_SHADER_LANGUAGE_GLSL >= 300
uniform highp samplerCube s_irradiance;
uniform highp samplerCube s_prefilter;
#else
SAMPLERCUBE(s_irradiance, 8);
SAMPLERCUBE(s_prefilter, 9);
#endif
#if BGFX_SHADER_LANGUAGE_GLSL >= 300
uniform highp sampler2D s_shadowMap;
#else
SAMPLER2D(s_shadowMap, 10);
#endif

uniform vec4 u_viewPos;
uniform vec4 u_envDiffuse;
uniform vec4 u_envSpecular;
uniform vec4 u_pbrParams;
uniform vec4 u_directionalLightDirection;
uniform vec4 u_directionalLightColor;
uniform vec4 u_directionalLight2Direction;
uniform vec4 u_directionalLight2Color;
uniform vec4 u_spotLightPositionRange[2];
uniform vec4 u_spotLightDirectionInner[2];
uniform vec4 u_spotLightColorOuter[2];
uniform vec4 u_pointLightPositionRange[4];
uniform vec4 u_pointLightColorIntensity[4];
uniform vec4 u_overflowLightSH[4];
uniform vec4 u_shadowParams;
uniform mat4 u_shadowMatrixFar;
uniform vec4 u_shadowParams2;
uniform vec4 u_fogColorDensity;
uniform vec4 u_fogParams;
uniform vec4 u_fogSunColor;
uniform vec4 u_baseColor;
uniform vec4 u_emissiveFactor;
uniform vec4 u_metallicRoughness;
uniform vec4 u_alphaMode;
uniform vec4 u_materialExt;
uniform vec4 u_specularColor;

#define PI 3.14159265359

vec2 materialUv(vec4 coords, vec4 transform, vec4 offset)
{
	vec2 uv = offset.z > 0.5 ? coords.zw : coords.xy;
	return vec2(
		uv.x * transform.x + uv.y * transform.z + offset.x,
		uv.x * transform.y + uv.y * transform.w + offset.y);
}

float saturateFloat(float value)
{
	return clamp(value, 0.0, 1.0);
}

vec3 linearToSrgb(vec3 value)
{
	return pow(max(value, vec3_splat(0.0)), vec3_splat(1.0 / 2.2));
}

highp vec3 safeNormalize(highp vec3 value, highp vec3 fallback)
{
	highp float lengthSquared = dot(value, value);
	if (lengthSquared != lengthSquared || lengthSquared <= 0.000001) return fallback;
	return value * inversesqrt(lengthSquared);
}

float maxValue(vec3 value)
{
	return max(value.x, max(value.y, value.z));
}

float distributionGGX(float nDotH, float roughness)
{
	float alpha = roughness * roughness;
	float alpha2 = alpha * alpha;
	float denom = nDotH * nDotH * (alpha2 - 1.0) + 1.0;
	return alpha2 / max(PI * denom * denom, 0.000001);
}

float geometrySchlickGGX(float nDotV, float roughness)
{
	float r = roughness + 1.0;
	float k = (r * r) / 8.0;
	return nDotV / max(nDotV * (1.0 - k) + k, 0.000001);
}

vec3 fresnelSchlickF90(float cosTheta, vec3 f0, vec3 f90)
{
	return f0 + (f90 - f0) * pow(1.0 - cosTheta, 5.0);
}

vec3 fresnelSchlickRoughnessF90(float cosTheta, vec3 f0, vec3 f90, float roughness)
{
	vec3 roughF90 = max(f90 * (1.0 - roughness), f0);
	return f0 + (roughF90 - f0) * pow(1.0 - cosTheta, 5.0);
}

vec2 environmentBRDF(float nDotV, float roughness)
{
	vec4 c0 = vec4(-1.0, -0.0275, -0.572, 0.022);
	vec4 c1 = vec4(1.0, 0.0425, 1.04, -0.04);
	vec4 r = roughness * c0 + c1;
	float a004 = min(r.x * r.x, exp2(-9.28 * nDotV)) * r.x + r.y;
	return vec2(-1.04, 1.04) * a004 + r.zw;
}

float sampleDirectionalShadow(vec2 atlasUv, float receiverDepth, vec2 texel, vec2 xBounds)
{
	float visibility = 0.0;
#if defined(DORA_SINGLE_SHADOW) && (BGFX_SHADER_LANGUAGE_GLSL >= 300 || BGFX_SHADER_LANGUAGE_SPIRV)
	// Android selects these specialized programs only for native depth.
	vec4 depthWeights = vec4(1.0, 0.0, 0.0, 0.0);
#else
	// Android can bind either a depth texture or the original RGBA shadow map.
	vec4 depthWeights = vec4(0.000000059604645, 0.000015258789, 0.00390625, 1.0);
#if BGFX_SHADER_LANGUAGE_GLSL >= 300 || BGFX_SHADER_LANGUAGE_SPIRV
	if (u_shadowParams.w > 1.5) depthWeights = vec4(1.0, 0.0, 0.0, 0.0);
#endif
#endif
#define DORA_SHADOW_SAMPLE(_x, _y, _weight) \
	{ \
		vec2 uv = atlasUv + vec2(_x, _y) * texel; \
		if (xBounds.x > 0.0) uv.x = clamp(uv.x, xBounds.x, xBounds.y); \
		float casterDepth = dot(texture2D(s_shadowMap, uv), depthWeights); \
		visibility += (receiverDepth <= casterDepth ? 1.0 : 0.0) * _weight; \
	}
#ifndef DORA_SINGLE_SHADOW
	// A zero filter radius collapses all taps to the same atlas coordinate.
	if (texel.x == 0.0 && texel.y == 0.0)
	{
		DORA_SHADOW_SAMPLE(0.0, 0.0, 1.0)
		return visibility;
	}
#endif
	DORA_SHADOW_SAMPLE(-1.5, -1.5, 1.0)
	DORA_SHADOW_SAMPLE(-1.5, -0.5, 3.0)
	DORA_SHADOW_SAMPLE(-1.5,  0.5, 3.0)
	DORA_SHADOW_SAMPLE(-1.5,  1.5, 1.0)
	DORA_SHADOW_SAMPLE(-0.5, -1.5, 3.0)
	DORA_SHADOW_SAMPLE(-0.5, -0.5, 9.0)
	DORA_SHADOW_SAMPLE(-0.5,  0.5, 9.0)
	DORA_SHADOW_SAMPLE(-0.5,  1.5, 3.0)
	DORA_SHADOW_SAMPLE( 0.5, -1.5, 3.0)
	DORA_SHADOW_SAMPLE( 0.5, -0.5, 9.0)
	DORA_SHADOW_SAMPLE( 0.5,  0.5, 9.0)
	DORA_SHADOW_SAMPLE( 0.5,  1.5, 3.0)
	DORA_SHADOW_SAMPLE( 1.5, -1.5, 1.0)
	DORA_SHADOW_SAMPLE( 1.5, -0.5, 3.0)
	DORA_SHADOW_SAMPLE( 1.5,  0.5, 3.0)
	DORA_SHADOW_SAMPLE( 1.5,  1.5, 1.0)
#undef DORA_SHADOW_SAMPLE
	return visibility / 64.0;
}

bool shadowCoordInside(vec3 coord, float border)
{
	return coord.x > border && coord.x < 1.0 - border
		&& coord.y > border && coord.y < 1.0 - border && coord.z > 0.0 && coord.z < 1.0;
}

float directionalShadow(vec3 normal, vec3 lightDirection, vec4 shadowCoord, vec3 worldPos)
{
	if (u_shadowParams.w < 0.5) return 1.0;
	vec3 coord0 = shadowCoord.xyz / max(shadowCoord.w, 0.000001);
	float normalOffset = u_shadowParams.y * (1.0 - saturateFloat(dot(normal, lightDirection)));
	float visibility = 1.0;
#ifndef DORA_SINGLE_SHADOW
	if (u_shadowParams2.w > 1.5)
	{
		float edgeDist = min(min(coord0.x, 1.0 - coord0.x), min(coord0.y, 1.0 - coord0.y));
		float blend = shadowCoordInside(coord0, 0.002) ? smoothstep(0.0, 0.12, edgeDist) : 0.0;
		if (blend < 1.0)
		{
			vec4 farCoord = mul(u_shadowMatrixFar, vec4(worldPos, 1.0));
			vec3 coord1 = farCoord.xyz / max(farCoord.w, 0.000001);
			if (shadowCoordInside(coord1, 0.002))
			{
				float stepFar = u_shadowParams2.x;
				visibility = sampleDirectionalShadow(vec2(0.5 + coord1.x * 0.5, coord1.y),
					coord1.z - u_shadowParams.x * 1.6 - normalOffset * 1.6,
					vec2(stepFar * 0.5, stepFar), vec2(0.501, 0.999));
			}
		}
		if (blend > 0.0)
		{
			float stepNear = u_shadowParams.z;
			float nearVisibility = sampleDirectionalShadow(vec2(coord0.x * 0.5, coord0.y),
				coord0.z - u_shadowParams.x - normalOffset,
				vec2(stepNear * 0.5, stepNear), vec2(0.001, 0.499));
			visibility = mix(visibility, nearVisibility, blend);
		}
	}
	else
#endif
	if (shadowCoordInside(coord0, 0.0))
	{
		// Leave the original single-map PCF tap coordinates unchanged.
		visibility = sampleDirectionalShadow(coord0.xy, coord0.z - u_shadowParams.x - normalOffset,
			vec2_splat(u_shadowParams.z), vec2(-2.0, 3.0));
	}
	if (u_shadowParams2.z > u_shadowParams2.y)
	{
		float camDist = length(worldPos - u_viewPos.xyz);
		visibility = mix(visibility, 1.0, smoothstep(u_shadowParams2.y, u_shadowParams2.z, camDist));
	}
	return visibility;
}

vec3 evaluateDirectLight(
	vec3 n,
	vec3 v,
	vec3 l,
	vec3 lightColor,
	vec3 baseColor,
	vec3 dielectricF0Color,
	vec3 dielectricF90Color,
	float metallic,
	float roughness)
{
	highp vec3 h = safeNormalize(v + l, n);
	float nDotL = saturateFloat(dot(n, l));
	float nDotV = max(saturateFloat(dot(n, v)), 0.000001);
	float nDotH = saturateFloat(dot(n, h));
	float hDotV = saturateFloat(dot(h, v));
	vec3 dielectricF = fresnelSchlickF90(hDotV, dielectricF0Color, dielectricF90Color);
	vec3 metalF = fresnelSchlickF90(hDotV, baseColor, vec3_splat(1.0));
	vec3 f = mix(dielectricF, metalF, metallic);
	float d = distributionGGX(nDotH, roughness);
	float g = geometrySchlickGGX(nDotV, roughness) * geometrySchlickGGX(nDotL, roughness);
	vec3 specular = (d * g * f) / max(4.0 * nDotV * nDotL, 0.000001);
	vec3 diffuse = vec3_splat(1.0 - maxValue(dielectricF)) * (1.0 - metallic) * baseColor / PI;
	return (diffuse + specular) * nDotL * lightColor;
}

vec3 pbrNeutralToneMap(vec3 color)
{
	const float startCompression = 0.76;
	const float desaturation = 0.15;
	float lowestChannel = min(color.r, min(color.g, color.b));
	float offset = lowestChannel < 0.08 ? lowestChannel - 6.25 * lowestChannel * lowestChannel : 0.04;
	color -= offset;
	float peak = max(color.r, max(color.g, color.b));
	if (peak < startCompression) return color;
	float shoulder = 1.0 - startCompression;
	float compressedPeak = 1.0 - shoulder * shoulder / (peak + shoulder - startCompression);
	color *= compressedPeak / peak;
	float grayMix = 1.0 - 1.0 / (desaturation * (peak - compressedPeak) + 1.0);
	return mix(color, vec3_splat(compressedPeak), grayMix);
}

highp vec3 applyAtmosphericFog(highp vec3 color, highp vec3 worldPos)
{
	if (u_fogColorDensity.w <= 0.0) return color;
	highp vec3 toFrag = worldPos - u_viewPos.xyz;
	highp float dist = length(toFrag);
	highp float effDist = max(dist - u_fogParams.x, 0.0);
	if (effDist <= 0.0) return color;

	highp float heightFactor = 1.0;
	if (u_fogParams.y > 0.0)
	{
		// Average exponential density over the ray segment beyond the fog start.
		// Factor out the denser endpoint so the remaining exponent is nonpositive.
		highp float startY = mix(worldPos.y, u_viewPos.y, effDist / max(dist, 0.0001));
		highp float span = min(abs(worldPos.y - startY) * u_fogParams.y, 1000000.0);
		highp float logDensity = clamp((u_fogParams.z - min(startY, worldPos.y)) * u_fogParams.y, -40.0, 40.0);
		highp float integral = span < 0.001 ? 1.0 - 0.5 * span : (1.0 - exp(-span)) / span;
		heightFactor = exp(logDensity) * integral;
	}
	highp float fogAmount = clamp(1.0 - exp(-effDist * u_fogColorDensity.w * heightFactor), 0.0, u_fogSunColor.w);
	highp vec3 fogColor = u_fogColorDensity.rgb;
	if (u_fogParams.w > 0.0001 && u_directionalLightDirection.w > 0.5)
	{
		highp float sunCos = max(dot(toFrag / max(dist, 0.0001), normalize(u_directionalLightDirection.xyz)), 0.0);
		fogColor += u_fogSunColor.rgb * pow(sunCos, 5.0) * u_fogParams.w;
	}
	return mix(color, fogColor, fogAmount);
}

highp vec3 outputColor(highp vec3 color)
{
	if (u_pbrParams.y > 0.5) return max(color, vec3_splat(0.0));
	return linearToSrgb(pbrNeutralToneMap(color));
}

void main()
{
	highp vec4 baseColor = u_baseColor * v_color0;
#ifdef DORA_BASE_COLOR_TEXTURE
#ifdef DORA_MASK_BASE
	highp vec4 baseSample = texture2D(s_baseColor, v_texcoord01.xy);
	baseColor.a *= baseSample.a;
#else
	vec2 baseColorUv = materialUv(v_texcoord01, u_uvBaseColor, u_uvBaseColorOffset);
	highp vec4 baseSample = texture2D(s_baseColor, baseColorUv);
	baseColor *= vec4(pow(baseSample.rgb, vec3_splat(2.2)), baseSample.a);
#endif
#endif
	highp vec3 n = normalize(v_worldNormal.xyz);
#ifdef DORA_BASE_COLOR_TEXTURE
	// Match the full path's tangent basis, including missing/mirrored glTF tangents.
	highp vec3 tangent = v_worldTangent.xyz - n * dot(n, v_worldTangent.xyz);
	highp float tangentLengthSquared = dot(tangent, tangent);
	if (tangentLengthSquared != tangentLengthSquared || tangentLengthSquared <= 0.000001)
	{
		highp vec3 axis = abs(n.y) < 0.999 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
		tangent = cross(axis, n);
		tangentLengthSquared = max(dot(tangent, tangent), 0.000001);
	}
	tangent *= inversesqrt(tangentLengthSquared);
	highp vec3 bitangent = cross(n, tangent) * (v_worldTangent.w < -0.5 ? -1.0 : 1.0);
#ifdef DORA_NORMAL_TEXTURE
	vec2 normalUv = materialUv(v_texcoord01, u_uvNormal, u_uvNormalOffset);
	vec3 tangentNormal = texture2D(s_normal, normalUv).xyz * 2.0 - 1.0;
#else
	// RGBA8 (128, 128, 255) fallback, without a texture fetch.
	vec3 tangentNormal = vec3(1.0 / 255.0, 1.0 / 255.0, 1.0);
#endif
	tangentNormal.xy *= u_metallicRoughness.z;
	n = normalize(tangent * tangentNormal.x + bitangent * tangentNormal.y + n * tangentNormal.z);
#endif
	highp vec3 v = safeNormalize(u_viewPos.xyz - v_worldPos.xyz, n);
	float nDotV = max(saturateFloat(dot(n, v)), 0.000001);
#ifdef DORA_METALLIC_ROUGHNESS_TEXTURE
	vec2 metallicRoughnessUv = materialUv(v_texcoord01, u_uvMetallicRoughness, u_uvMetallicRoughnessOffset);
	vec4 metallicRoughness = texture2D(s_metallicRoughness, metallicRoughnessUv);
#else
	vec4 metallicRoughness = vec4_splat(1.0);
#endif
#ifdef DORA_MASK_BASE
	float metallic = 0.0;
#else
	float metallic = saturateFloat(u_metallicRoughness.x * metallicRoughness.b);
#endif
	float roughness = filterSpecularRoughness(n, max(u_metallicRoughness.y * metallicRoughness.g, 0.04));
#ifdef DORA_MASK_BASE
	// Preserve the roughness derivatives before rejecting cutouts.
	if (baseColor.a < u_alphaMode.y) discard;
	baseColor.rgb *= pow(baseSample.rgb, vec3_splat(2.2));
#elif !defined(DORA_OPAQUE_NORMAL_MR) && !defined(DORA_SINGLE_STANDARD)
	// Evaluate derivatives before discarding individual fragments in a quad.
	if (u_alphaMode.x > 0.5 && u_alphaMode.x < 1.5 && baseColor.a < u_alphaMode.y) discard;
#endif
#ifdef DORA_PBR_STANDARD
	vec2 occlusionUv = materialUv(v_texcoord01, u_uvOcclusion, u_uvOcclusionOffset);
	float occlusion = mix(1.0, texture2D(s_occlusion, occlusionUv).r, u_metallicRoughness.w);
	vec2 emissiveUv = materialUv(v_texcoord01, u_uvEmissive, u_uvEmissiveOffset);
	vec3 emissive = pow(texture2D(s_emissive, emissiveUv).rgb, vec3_splat(2.2)) * u_emissiveFactor.rgb;
#elif defined(DORA_BASE_COLOR_TEXTURE)
	float occlusion = 1.0;
	// The full textured path binds black when no emissive map is present.
	vec3 emissive = vec3_splat(0.0);
#else
	float occlusion = 1.0;
	vec3 emissive = u_emissiveFactor.rgb;
#endif
#ifndef DORA_SINGLE_SHADOW
	if (u_materialExt.z > 0.5)
	{
		highp vec3 unlitColor = (baseColor.rgb + emissive) * u_pbrParams.x;
		gl_FragColor = vec4(outputColor(unlitColor), baseColor.a);
		return;
	}
#endif
	float dielectricF0 = pow((u_materialExt.y - 1.0) / (u_materialExt.y + 1.0), 2.0);
	float specularStrength = saturateFloat(u_materialExt.x);
	highp vec3 dielectricF0Color = min(vec3_splat(dielectricF0) * u_specularColor.rgb, vec3_splat(1.0)) * specularStrength;
	highp vec3 dielectricF90Color = vec3_splat(specularStrength);
	highp vec3 direct = vec3_splat(0.0);
	if (u_directionalLightDirection.w > 0.5 && dot(n, u_directionalLightDirection.xyz) > 0.0)
	{
		vec3 directionalLight = normalize(u_directionalLightDirection.xyz);
		direct += evaluateDirectLight(n, v, directionalLight, u_directionalLightColor.rgb, baseColor.rgb, dielectricF0Color, dielectricF90Color, metallic, roughness) * directionalShadow(n, directionalLight, v_shadowCoord, v_worldPos.xyz);
	}
#ifndef DORA_SINGLE_SHADOW
	if (u_directionalLight2Direction.w > 0.5)
	{
		direct += evaluateDirectLight(n, v, normalize(u_directionalLight2Direction.xyz), u_directionalLight2Color.rgb, baseColor.rgb, dielectricF0Color, dielectricF90Color, metallic, roughness);
	}
	for (int spotIndex = 0; spotIndex < 2; ++spotIndex)
	{
		float range = u_spotLightPositionRange[spotIndex].w;
		if (range <= 0.0) break; // Light slots are packed from index zero.
		vec3 offset = u_spotLightPositionRange[spotIndex].xyz - v_worldPos.xyz;
		float distanceToLight = length(offset);
		if (distanceToLight < range)
		{
			vec3 l = offset / max(distanceToLight, 0.0001);
			float theta = dot(-l, normalize(u_spotLightDirectionInner[spotIndex].xyz));
			float outer = u_spotLightColorOuter[spotIndex].w;
			float inner = u_spotLightDirectionInner[spotIndex].w;
			// Equal cone angles are a hard edge (smoothstep requires distinct edges).
			float cone = inner > outer ? smoothstep(outer, inner, theta) : step(outer, theta);
			float cutoff = saturateFloat(1.0 - pow(distanceToLight / range, 4.0));
			float attenuation = cutoff * cutoff / max(distanceToLight * distanceToLight, 0.01);
			direct += evaluateDirectLight(n, v, l, u_spotLightColorOuter[spotIndex].rgb * attenuation * cone, baseColor.rgb, dielectricF0Color, dielectricF90Color, metallic, roughness);
		}
	}
#endif
	for (int lightIndex = 0; lightIndex < 4; ++lightIndex)
	{
		float range = u_pointLightPositionRange[lightIndex].w;
		if (range <= 0.0) break; // Light slots are packed from index zero.
		vec3 lightOffset = u_pointLightPositionRange[lightIndex].xyz - v_worldPos.xyz;
		// The direct BRDF is zero on back-facing fragments. Test squared
		// range first and reuse it for the quartic cutoff and inverse falloff.
		float distance2 = dot(lightOffset, lightOffset);
		float range2 = range * range;
		if (distance2 < range2 && dot(n, lightOffset) > 0.0)
		{
			float normalized2 = distance2 / range2;
			float cutoff = 1.0 - normalized2 * normalized2;
			float attenuation = cutoff * cutoff / max(distance2, 0.01);
			vec3 pointColor = u_pointLightColorIntensity[lightIndex].rgb * u_pointLightColorIntensity[lightIndex].w * attenuation;
			direct += evaluateDirectLight(n, v, normalize(lightOffset), pointColor, baseColor.rgb, dielectricF0Color, dielectricF90Color, metallic, roughness);
		}
	}

	vec3 dielectricFAmbient = fresnelSchlickRoughnessF90(nDotV, dielectricF0Color, dielectricF90Color, roughness);
	vec3 metalFAmbient = fresnelSchlickRoughnessF90(nDotV, baseColor.rgb, vec3_splat(1.0), roughness);
	vec3 kD = vec3_splat(1.0 - maxValue(dielectricFAmbient)) * (1.0 - metallic);
#ifndef DORA_SINGLE_SHADOW
	vec3 overflowIrradiance = max(u_overflowLightSH[0].rgb + u_overflowLightSH[1].rgb * n.x + u_overflowLightSH[2].rgb * n.y + u_overflowLightSH[3].rgb * n.z, vec3_splat(0.0));
	direct += kD * baseColor.rgb * overflowIrradiance * occlusion / PI;
#endif
	highp vec3 diffuseIrradiance = textureCube(s_irradiance, n).rgb * u_envDiffuse.a;
	highp vec3 diffuseAmbient = kD * baseColor.rgb * diffuseIrradiance * occlusion / PI;
	vec3 reflection = reflect(-v, n);
	highp vec3 specularIrradiance = textureCubeLod(s_prefilter, reflection, roughness * u_envSpecular.y).rgb * u_envSpecular.a;
	vec2 envBRDF = environmentBRDF(nDotV, roughness);
	vec3 dielectricSpecularAmbient = specularIrradiance * (dielectricF0Color * envBRDF.x + dielectricF90Color * envBRDF.y);
	vec3 metalSpecularAmbient = specularIrradiance * (baseColor.rgb * envBRDF.x + vec3_splat(envBRDF.y));
	highp vec3 color = (diffuseAmbient + mix(dielectricSpecularAmbient, metalSpecularAmbient, metallic) * occlusion + direct + emissive) * u_pbrParams.x;
	color = applyAtmosphericFog(color, v_worldPos.xyz);
	gl_FragColor = vec4(outputColor(color), baseColor.a);
}
