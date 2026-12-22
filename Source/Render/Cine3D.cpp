/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of
the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO
THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE. */
#include "Const/Header.h"
#include "Render/Cine3D.h"

NS_DORA_BEGIN
namespace Cine3D {
bool lookAt(View& view, double x, double y, double z, double a, double b, double c, double roll) {
	double i = x - a, j = y - b, k = z - c;
	double n = std::sqrt(i * i + j * j + k * k);
	if (!(n > 0)) return false;
	i /= n;
	j /= n;
	k /= n;
	// Right-handed Y-up view. Use +X when looking straight up or down.
	double len = std::sqrt(k * k + i * i);
	double d = len > 1e-12 ? k / len : 1, e = len > 1e-12 ? -i / len : 0;
	double g = j * e, h = k * d - i * e, w = -j * d;
	double r = std::cos(roll), s = std::sin(roll);
	double u = d * r + g * s, v = h * s, t = e * r + w * s;
	double p = g * r - d * s, q = h * r, f = w * r - e * s;
	view = {u, p, i, 0, v, q, j, 0, t, f, k, 0, -u * x - v * y - t * z, -p * x - q * y - f * z, -i * x - j * y - k * z, 1};

	return true;
}

double smooth(double u) { return u * u * (3 - 2 * u); }

double layerWeight(double weight, double fade, double age, double remaining) {
	weight = std::clamp(weight, 0., 1.);
	if (fade <= 0) return weight;
	const double u = std::clamp(std::min(age, remaining) / fade, 0., 1.);
	return weight * u * u * (3 - 2 * u);
}

void blend(Camera& current, const Camera& previous, double u) {
	constexpr double pi = 3.14159265358979323846;
	u = smooth(std::clamp(u, 0., 1.));
	for (size_t k = 0; k < current.size(); ++k) {
		double delta = current[k] - previous[k];
		if (k == 6) delta -= 2 * pi * std::floor((delta + pi) / (2 * pi));
		current[k] = previous[k] + delta * u;
	}
}
} // namespace Cine3D
NS_DORA_END
