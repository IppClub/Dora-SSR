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

#include "Render/RenderBatchReader.h"
#include <bx/math.h>
#include <algorithm>
#include <cmath>

namespace Dora::Gpu {
// An optional packet can blend an animation over authored local transforms
// and constrain end effectors after the hierarchy has been composed.
struct BatchRig {
	using V = bx::Vec3;
	struct Joint {
		U parent, slot, fromEnd;
		float pivot[3];
	};
	struct Goal {
		U end;
		float weight, target[3], pole[3];
	};
	U count = 0;
	Goal goals[8];
	const uint8_t* clip = nullptr;

	BatchRig(Reader inputs, U fromEnd, U size) {
		if (!fromEnd) return;
		check(fromEnd * 4 <= inputs.left, "Missing rig directory");
		U offset;
		std::memcpy(&offset, inputs.p + inputs.left - fromEnd * 4, sizeof(offset));
		if (!offset) return;
		check(offset <= inputs.left, "Invalid rig offset");
		Reader r{inputs.p + inputs.left - offset, offset};
		U mix = r.limit(1);
		count = r.limit(8);
		if (mix) clip = r.take(size * 32);
		for (U i = 0; i < count; ++i) {
			auto& g = goals[i];
			g.end = r.limit(size - 1);
			float data[7];
			std::memcpy(data, r.take(sizeof(data)), sizeof(data));
			for (float x : data) check(std::isfinite(x) && std::abs(x) < 1e6f, "Invalid IK input");
			g.weight = std::clamp(data[0], 0.f, 1.f);
			std::memcpy(g.target, data + 1, 12);
			std::memcpy(g.pole, data + 4, 12);
		}
	}

	static V v(const float* a) { return {a[0], a[1], a[2]}; }
	static void put(float* p, V a) { p[0] = a.x; p[1] = a.y; p[2] = a.z; }
	static V point(const float* m, V a) {
		return add(add(mul(v(m), a.x), mul(v(m + 4), a.y)), add(mul(v(m + 8), a.z), v(m + 12)));
	}
	static V unit(V a, V fallback) {
		float n = dot(a, a);
		return n > 1e-12f ? mul(a, 1.f / std::sqrt(n)) : fallback;
	}
	static V perpendicular(V a) {
		return unit(cross(a, std::abs(a.x) < .8f ? V{1, 0, 0} : V{0, 1, 0}), V{0, 0, 1});
	}
	// Interpolate on the shortest arc from the source frame to the goal.
	struct Rotation {
		V axis;
		float cosine, sine;
		Rotation(V a, V b, float weight)
			: axis(unit(cross(a, b), perpendicular(a))) {
			float angle = std::acos(std::clamp(dot(a, b), -1.f, 1.f)) * weight;
			cosine = std::cos(angle);
			sine = std::sin(angle);
		}
		V apply(V a) const {
			return add(add(mul(a, cosine), mul(cross(axis, a), sine)), mul(axis, (1 - cosine) * dot(axis, a)));
		}
	};

	void blend(float* m, size_t id, V pivot) const {
		float q[8];
		std::memcpy(q, clip + id * 32, 32);
		for (float x : q) check(std::isfinite(x) && std::abs(x) < 1e6f, "Invalid clip key");
		float w = std::clamp(q[7], 0.f, 1.f);
		if (!w) return;
		V pos = lerp(point(m, pivot), add(pivot, v(q + 4)), w);
		V a = unit(v(m), V{1, 0, 0}), b = unit(v(m + 4), perpendicular(a));
		V xyz = v(q);
		float n = dot(xyz, xyz) + q[3] * q[3];
		check(n > 1e-10f, "Invalid joint rotation");
		auto target = [&](V p) { return add(p, mul(cross(xyz, add(cross(xyz, p), mul(p, q[3]))), 2 / n)); };
		V x = target(V{1, 0, 0}), y = target(V{0, 1, 0});
		// Swing followed by twist, keeping the basis orthogonal even at 180 degrees.
		Rotation swing(a, x, w);
		V swung = Rotation(a, x, 1).apply(b);
		float twist = w * std::atan2(dot(x, cross(swung, y)), dot(swung, y));
		V newX = swing.apply(a), newY = swing.apply(add(mul(b, std::cos(twist)), mul(cross(a, b), std::sin(twist))));
		put(m, newX);
		put(m + 4, newY);
		put(m + 8, cross(newX, newY));
		put(m + 12, sub(pos, sub(point(m, pivot), v(m + 12))));
	}

	void solve(uint8_t* dst, const std::vector<Joint>& joints) const {
		auto origin = [&](U i) {
			float m[16];
			std::memcpy(m, dst + i * 64, 64);
			return point(m, v(joints[i].pivot));
		};
		auto rotate = [&](U root, V center, const Rotation& rotation, U tipId, V tipPos) {
			// Keep the end effector's orientation and the grip of its children.
			V shift = sub(add(center, rotation.apply(sub(tipPos, center))), tipPos);
			// A rig need only be topologically sorted, not depth first.
			uint8_t affected[4096];
			for (U i = root; i < joints.size(); ++i) {
				U p = joints[i].parent;
				affected[i] = i == tipId ? 2 : i == root ? 1 : p > root ? affected[p - 1] : 0;
				if (!affected[i]) continue;
				float m[16];
				std::memcpy(m, dst + i * 64, 64);
				if (affected[i] == 2) {
					put(m + 12, add(v(m + 12), shift));
				} else {
					for (int k = 0; k < 12; k += 4) put(m + k, rotation.apply(v(m + k)));
					put(m + 12, add(center, rotation.apply(sub(v(m + 12), center))));
				}
				std::memcpy(dst + i * 64, m, 64);
			}
		};
		for (U i = 0; i < count; ++i) {
			const auto& g = goals[i];
			if (!g.weight) continue;
			check(joints[g.end].parent && joints[joints[g.end].parent - 1].parent, "Incomplete IK chain");
			U mid = joints[g.end].parent - 1, root = joints[mid].parent - 1;
			V a = origin(root), b = origin(mid), c = origin(g.end);
			float l = length(sub(b, a)), r = length(sub(c, b));
			if (std::min(l, r) < 1e-5f) continue;
			V offset = sub(v(g.target), a);
			V axis = unit(offset, unit(sub(c, a), V{1, 0, 0}));
			V pole = sub(v(g.pole), a);
			V across = unit(sub(pole, mul(axis, dot(pole, axis))), perpendicular(axis));
			float d = std::clamp(length(offset), std::max(1e-6f, std::abs(l - r)), l + r);
			float along = (l*l - r*r + d*d) / (2*d);
			V bend = add(mul(axis, along), mul(across, std::sqrt(std::max(0.f, l*l - along*along))));
			rotate(root, a, Rotation(mul(sub(b, a), 1/l), mul(bend, 1/l), g.weight), g.end, c);
			b = origin(mid);
			V tip = sub(origin(g.end), b);
			rotate(mid, b, Rotation(unit(tip, axis), unit(sub(mul(axis, d), bend), axis), g.weight), g.end, origin(g.end));
		}
	}
};
} // namespace Dora::Gpu
