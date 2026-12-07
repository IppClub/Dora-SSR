// Broaden the GGX lobe when the shading normal varies across a pixel.
highp float filterSpecularRoughness(highp vec3 n, highp float roughness)
{
	highp vec3 dndu = dFdx(n);
	highp vec3 dndv = dFdy(n);
	highp float normalVariance = clamp(dot(dndu, dndu) + dot(dndv, dndv), 0.0, 0.36);
	return sqrt(clamp(roughness * roughness + normalVariance * 0.5, 0.0016, 1.0));
}
