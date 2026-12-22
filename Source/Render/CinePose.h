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
#pragma once

#include <algorithm>
#include <array>
#include <cmath>
#include <vector>

NS_DORA_BEGIN
namespace CinePose {
using Pose = std::array<double, 7>; // local XYZW followed by bind-relative XYZ
struct Channel {
	enum Mode { Linear, Step, Cubic } mode = Linear;
	std::vector<double> times, keys;

	template <size_t N>
	void sample(double t, double* dst) const {
		const auto upper = std::upper_bound(times.begin(), times.end(), t);
		const size_t i = upper == times.begin() ? 0 : size_t(upper - times.begin() - 1);
		const double* a = keys.data() + (mode == Cubic ? 3 * i + 1 : i) * N;
		if (mode == Step || t <= times[i] || i + 1 == times.size()) {
			std::copy_n(a, N, dst);
			return;
		}
		const double dt = times[i + 1] - times[i], u = (t - times[i]) / dt;
		if (mode == Cubic) {
			// glTF stores an incoming tangent, value and outgoing tangent per key.
			const double h = u * u * (3 - 2 * u);
			const double b = dt * u * std::pow(1 - u, 2), d = dt * u * u * (u - 1);
			for (size_t j = 0; j < N; ++j)
				dst[j] = (1 - h) * a[j] + b * a[N + j] + d * a[2 * N + j] + h * a[3 * N + j];
			return;
		}
		double p = 1 - u, q = u;
		if constexpr (N == 4) {
			double dot = 0;
			for (int j = 0; j < 4; ++j) dot += a[j] * a[4 + j];
			const double sign = dot < 0 ? -1 : 1;
			if (std::abs(dot) < .9999999) {
				const double theta = std::acos(std::abs(dot)), k = 1 / std::sin(theta);
				p = std::sin(p * theta) * k;
				q = std::sin(q * theta) * k;
			}
			q *= sign;
		}
		for (size_t j = 0; j < N; ++j) dst[j] = p * a[j] + q * a[N + j];
	}
};

struct Bone {
	Channel rotation, translation;
	double bind[3]{};
	bool locked = false;
	bool empty() const { return rotation.times.empty() && translation.times.empty(); }
	void sample(double t, Pose& v) const {
		if (!rotation.times.empty()) rotation.sample<4>(t, v.data());
		if (!translation.times.empty()) {
			translation.sample<3>(t, v.data() + 4);
			for (int i = 0; i < 3; ++i) v[4 + i] -= bind[i];
		}
	}
};

struct Mix {
	Pose sum{};
	double total = 0;
	bool add(const Pose& v, double weight) {
		double dot = 0, norm = 0;
		for (int i = 0; i < 4; ++i) {
			norm += v[i] * v[i];
			dot += sum[i] * v[i];
		}
		if (!std::isfinite(norm) || norm <= 1e-20) return false;
		double k = (dot < 0 ? -weight : weight) / std::sqrt(norm);
		for (int i = 0; i < 4; ++i) sum[i] += v[i] * k;
		for (int i = 4; i < 7; ++i) sum[i] += v[i] * weight;
		total += weight;
		return true;
	}
	std::array<float, 8> finish() const {
		if (!total) return {0, 0, 0, 1, 0, 0, 0, 0};
		double norm = 0;
		for (int i = 0; i < 4; ++i) norm += sum[i] * sum[i];
		const double length = std::sqrt(norm);
		std::array<float, 8> out;
		for (int i = 0; i < 4; ++i) out[i] = float(sum[i] / length);
		for (int i = 4; i < 7; ++i) out[i] = float(sum[i] / total);
		out[7] = float(std::min(1.0, total));
		return out;
	}
};
} // namespace CinePose
NS_DORA_END
