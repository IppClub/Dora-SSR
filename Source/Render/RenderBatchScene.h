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

#include "Render/RenderBatchMotion.h"
#include <algorithm>
#include <cmath>

namespace Dora::Gpu {
// A clip owns a set of meshes, materials and independently sampled bindings.
// A zero depth hides a node. Lua supplies the pass order for each evaluation.
struct BatchScene {
	static constexpr size_t MaxSubmitBytes = 16u << 20;
	struct Node {
		U spatial = 0, gate = 0;
		U pass, state, shape, program, start, length, depth;
		size_t payload = 0;
		std::vector<U> maps, fields, channels;
	};
	struct Clip {
		U first, length;
		std::vector<Node> nodes;
		std::vector<U> parents;
		std::vector<std::vector<U>> curves;

		U sample(U key, U tick) const {
			return key & 0x80000000u ? curves.at(key & 0x7fffffffu).at(tick) : key;
		}
	};
	struct Item {
		uint64_t order;
		const Node* node;
		U tick;
	};
	U duration = 0, passSlot = 0, passCount = 0;
	std::vector<Clip> clips;
	std::vector<Item> visible;

	void load(Reader& file, U count, const Motion& motion, bool spatial) {
		Chunk chunk{file.limit(64u << 20), file.blob()};
		Bytes bytes;
		chunk.expand(bytes);
		Reader r{bytes.data(), bytes.size()};
		passSlot = r.limit(65535);
		passCount = r.limit(64);
		check(passSlot && passCount, "Missing scene passes");
		clips.resize(r.limit(4096));
		size_t budget = 128u << 20;
		auto reserve = [&](size_t size) {
			check(size <= budget, "Scene budget exceeded");
			budget -= size;
		};
		for (auto& clip : clips) {
			clip.first = duration;
			clip.length = r.limit(count - duration);
			check(clip.length, "Empty scene clip");
			duration += clip.length;
			if (spatial) {
				// Parents precede their children. Zero means an independent root.
				clip.parents.resize(r.limit(16));
				for (U j = 0; j < clip.parents.size(); ++j)
					clip.parents[j] = r.limit(j);
			}
			U n = r.limit(1u << 20);
			reserve(n * sizeof(std::vector<U>));
			clip.curves.resize(n);
			size_t total = 0;
			for (auto& curve : clip.curves) {
				U len = r.limit(clip.length);
				reserve(len * 4);
				total += len;
				curve.resize(len);
			}
			auto src = r.take(total * 4);
			size_t k = 0;
			// Validate shared curves in linear time, even if many materials
			// reference the same animation.
			std::vector<U> peaks(n);
			for (U i = 0; i < n; ++i) {
				U v = 0;
				for (auto& x : clip.curves[i]) {
					x = v += Motion::readDelta(src, total, k++);
					peaks[i] = std::max(peaks[i], x);
				}
			}
			auto peak = [&](U key, U length) -> U {
				if (!(key & 0x80000000u)) return key;
				U id = key & 0x7fffffffu;
				check(id < clip.curves.size() && clip.curves[id].size() == length, "Invalid scene curve");
				return peaks[id];
			};
			n = r.limit(1u << 18);
			check(!n || !motion.commands.empty(), "Missing scene templates");
			reserve(n * sizeof(Node));
			clip.nodes.resize(n);
			const auto maxId = U(motion.commands.size() - 1);
			for (auto& node : clip.nodes) {
				node.pass = r.limit(passCount - 1);
				node.state = r.limit(maxId);
				node.shape = r.limit(maxId);
				node.program = r.limit(1024);
				node.start = r.limit(clip.length);
				node.length = r.limit(clip.length - node.start);
				check(node.length, "Empty scene node");
				node.depth = r.word();
				peak(node.depth, node.length);
				node.maps.resize(r.limit(16));
				for (auto& map : node.maps) map = r.word();
				node.fields.resize(r.limit(512));
				for (auto& field : node.fields) field = r.limit(maxId);
				if (spatial) {
					// low 10 bits: model-view field + 1; 5 bits: projection
					// slot; 5 bits: transparent layer; high bits: radius / 64.
					node.spatial = r.word();
					if (node.spatial) {
						node.gate = r.limit(65535);
						U slot = node.spatial & 1023;
						check(slot && slot <= node.fields.size() && ((node.spatial >> 10) & 31), "Invalid spatial binding");
						const auto& matrix = motion.commands.at(node.fields[slot - 1]);
						check(matrix.track && motion.tracks.at(matrix.track).width == 16, "Missing spatial matrix");
					}
				}
				auto& shape = motion.commands.at(node.shape);
				node.channels.resize(node.fields.size() + (shape.track ? 1 : 0));
				reserve((node.maps.size() + node.fields.size() + node.channels.size()) * 4);
				for (auto& c : node.channels) c = r.word();
				auto& state = motion.commands.at(node.state);
				check(!state.track && state.prefix.size() == 16 && state.prefix[0] == 1, "Invalid scene state");
				check((node.program && !shape.track && shape.prefix[0] == 9)
						|| (!node.program && node.fields.empty() && (shape.track
							? shape.prefix[0] == 7 || shape.prefix[0] == 8
							: shape.prefix[0] == 2)), "Invalid scene node");
				for (size_t i = 0; i < node.channels.size(); ++i) {
					const auto& field = shape.track ? shape : motion.commands.at(node.fields[i]);
					check(field.track && (shape.track || field.prefix[0] == 5), "Invalid scene parameter");
					const auto& track = motion.tracks.at(field.track);
					check(peak(node.channels[i], node.length) < track.count, "Invalid scene sample");
					const size_t fieldBytes = field.prefix.size() - 4 + size_t(track.width) * 4;
					check(fieldBytes <= MaxSubmitBytes - node.payload, "Scene node too large");
					node.payload += fieldBytes;
				}
			}
		}
		check(!r.left && duration == count, "Invalid scene duration");
	}

	float composed[16 * 16];

	void resolve(const Clip& clip, Motion::Palette& palette) {
		if (clip.parents.empty()) return;
		check(palette.count >= clip.parents.size() && palette.count <= 16, "Missing scene transforms");
		std::memcpy(composed, palette.data, palette.count * 16 * sizeof(float));
		palette.data = composed;
		for (size_t j = 0; j < clip.parents.size(); ++j) {
			if (auto parent = clip.parents[j])
				palette.apply(reinterpret_cast<uint8_t*>(composed + j * 16), 16, parent);
		}
	}

	// Test a local sphere against the six planes in the source camera's
	// homogeneous clip space. Renderer-specific adjustments stay in bgfx.
	static bool project(const Node& node, const Clip& clip, U tick, const Motion& motion, Motion::Palette palette, U& depth) {
		if (node.gate) {
			check(node.gate * 4 <= palette.inputs.left, "Missing visibility control");
			float active;
			std::memcpy(&active, palette.inputs.p + (node.gate - 1) * 4, 4);
			check(std::isfinite(active), "Invalid visibility control");
			if (active <= 0) return false;
		}
		U idx = (node.spatial & 1023) - 1;
		U projection = (node.spatial >> 10) & 31;
		check(projection <= palette.count, "Missing projection");
		const auto& field = motion.commands.at(node.fields[idx]);
		float m[16];
		auto bytes = reinterpret_cast<uint8_t*>(m);
		if (field.input) {
			size_t offset = (field.input - 1) * 4;
			check(offset + sizeof(m) <= palette.inputs.left, "Missing bounds input");
			std::memcpy(m, palette.inputs.p + offset, sizeof(m));
		} else {
			motion.tracks.at(field.track).write(bytes, clip.sample(node.channels[idx], tick));
		}
		// Unparented world-space fields use the first camera.
		palette.apply(bytes, 16, field.transform ? field.transform : 1);
		float z = -m[14];
		palette.apply(bytes, 16, projection);
		const float radius = float(node.spatial >> 20) / 64.f;
		for (int i = 0; i < 3; ++i) {
			for (int sign : {-1, 1}) {
				const float d = m[15] + sign * m[12 + i];
				if (d >= 0) continue;
				const float x = m[3] + sign * m[i], y = m[7] + sign * m[i + 4], w = m[11] + sign * m[i + 8];
				if (d * d > radius * radius * (x * x + y * y + w * w)) return false;
			}
		}
		if (U group = (node.spatial >> 15) & 31) {
			check(std::isfinite(z), "Invalid sort distance");
			U distance = U(std::clamp(z * 4096.f + 33554432.f, 0.f, 67108860.f));
			depth = 0x80000000u | (group << 26) | (0x3ffffffu - distance);
		}
		return true;
	}

	const Clip& collect(U index, Motion::Palette& palette, const Motion& motion) {
		auto inputs = palette.inputs;
		check(index < duration && (passSlot - 1 + passCount) * 4 <= inputs.left, "Missing scene inputs");
		float ranks[64];
		std::memcpy(ranks, inputs.p + (passSlot - 1) * 4, passCount * 4);
		for (U i = 0; i < passCount; ++i)
			check(ranks[i] >= 0 && ranks[i] <= 64 && std::floor(ranks[i]) == ranks[i], "Invalid scene pass order");
		const auto& clip = *std::find_if(clips.begin(), clips.end(), [index](const Clip& c) { return index < c.first + c.length; });
		resolve(clip, palette);
		visible.clear();
		// Charge each visible use of a shared track before staging any data.
		size_t remaining = MaxSubmitBytes;
		for (const auto& node : clip.nodes) {
			const U tick = index - clip.first - node.start;
			if (tick >= node.length || !ranks[node.pass]) continue;
			U depth = clip.sample(node.depth, tick);
			if (!depth) continue;
			if (node.spatial && !project(node, clip, tick, motion, palette, depth)) continue;
			check(node.payload <= remaining, "Scene submission too large");
			remaining -= node.payload;
			visible.push_back({(uint64_t(ranks[node.pass]) << 32) | depth, &node, tick});
		}
		std::sort(visible.begin(), visible.end(), [](auto& a, auto& b) { return a.order == b.order ? a.node < b.node : a.order < b.order; });
		return clip;
	}
};
} // namespace Dora::Gpu
