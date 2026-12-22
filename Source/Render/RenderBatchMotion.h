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

#include "Render/RenderBatchRig.h"
#include <algorithm>
#include <cmath>

namespace Dora::Gpu {
// DBATCH04: templates describe invariant draw commands. A frame selects
// samples from shared tracks without decoding any preceding frames.
struct Motion {
	struct Template {
		Bytes prefix;
		U track, transform = 0, input = 0;
	};
	struct Track {
		U count, width, active, rank;
		std::vector<U> channels;
		Bytes base;
		std::vector<float> values, weights;

		using Joint = BatchRig::Joint;
		U rig = 0;
		std::vector<Joint> joints;

		// DBATCH08 stores child transforms relative to the parent skin
		// matrix. Compose in bind space before uploading the palette.
		void pose(uint8_t* dst, Reader inputs) const {
			BatchRig layer(inputs, rig, U(joints.size()));
			for (size_t i = 0; i < joints.size(); ++i) {
				const auto& j = joints[i];
				if (!j.parent && !j.slot && !j.fromEnd && !layer.clip) continue;
				float m[16];
				auto p = dst + i * sizeof(m);
				if (j.fromEnd) {
					const size_t offset = j.fromEnd * 4;
					check(offset >= sizeof(m) && offset <= inputs.left, "Missing local pose");
					std::memcpy(m, inputs.p + inputs.left - offset, sizeof(m));
				} else std::memcpy(m, p, sizeof(m));
				if (layer.clip) layer.blend(m, i, BatchRig::v(j.pivot));
				if (j.slot) {
					float a[4];
					size_t offset = (j.slot - 1) * 4;
					check(offset + sizeof(a) <= inputs.left, "Missing joint control");
					std::memcpy(a, inputs.p + offset, sizeof(a));
					// Postmultiply by T(pivot) Ry Rx T(-pivot).
					for (int r = 0; r < 3; ++r) {
						float x = m[r], y = m[r + 4], z = m[r + 8];
						float v = x * a[3] + z * a[2];
						m[r] = x * a[2] - z * a[3];
						m[r + 4] = y * a[0] + v * a[1];
						m[r + 8] = v * a[0] - y * a[1];
						m[r + 12] += (x - m[r]) * j.pivot[0] + (y - m[r + 4]) * j.pivot[1] + (z - m[r + 8]) * j.pivot[2];
					}
				}
				if (j.parent) {
					float b[16];
					std::memcpy(b, dst + (j.parent - 1) * sizeof(b), sizeof(b));
					for (int c = 0; c < 16; c += 4) {
						float x = m[c], y = m[c + 1], z = m[c + 2];
						for (int r = 0; r < 3; ++r)
							m[c + r] = b[r] * x + b[r + 4] * y + b[r + 8] * z + b[r + 12] * m[c + 3];
					}
				}
				std::memcpy(p, m, sizeof(m));
			}
			if (layer.count) layer.solve(dst, joints);
		}

		void write(uint8_t* p, U sample) const {
			check(sample < count, "Invalid motion sample");
			if (base.empty()) {
				std::memcpy(p, values.data() + sample * width, width * 4);
				return;
			}
			std::memcpy(p, base.data(), width * 4);
			for (U j = 0; j < active; ++j) {
				auto dst = p + channels[j] * 4;
				float v;
				if (rank) {
					std::memcpy(&v, dst, 4);
					for (U k = 0; k < rank; ++k)
						v += values[j * rank + k] * weights[sample * rank + k];
				} else v = values[sample * active + j];
				std::memcpy(dst, &v, 4);
			}
		}
	};
	struct Frame {
		U first, count, ref, bytes;
	};
	std::vector<Template> commands;
	std::vector<Track> tracks;
	std::vector<Frame> frames;
	std::vector<uint16_t> codes;
	std::vector<U> refs;

	static U readDelta(const uint8_t* data, size_t size, size_t i) {
		U v = 0;
		for (U j = 0; j < 4; ++j)
			v |= U(data[i + j * size]) << (8 * j);
		return (v >> 1) ^ (0u - (v & 1));
	}
	// Integrate per-channel velocity or acceleration once at load time.
	// Scale 0 preserves exact IEEE bits for unquantized parameters.
	static void decode(Reader& r, std::vector<float>& out, U rows, U cols, U bits, U order) {
		size_t n = size_t(rows) * cols;
		check(n <= (32u << 20), "Motion table too large");
		auto src = r.take(n * 4);
		out.resize(n);
		float scale = std::ldexp(1.f, -int(bits));
		for (U c = 0; c < cols; ++c) {
			// Dyadic key samples plus bounded residual corrections. Expand once
			// so random seeks and playback have identical cost.
			if (order > 2) {
				check(bits == 16, "Invalid curve scale");
				const int64_t step = 2 * (order - 2) + 1;
				for (U stride = 32; stride; stride >>= 1) {
					const bool anchor = stride == 32;
					for (U i = anchor ? 0 : stride; i < rows; i += anchor ? stride : stride * 2) {
						int64_t prediction = 0;
						if (!anchor) {
							prediction = int64_t(out[(i - stride) * cols + c] * 65536.0);
							if (i + stride < rows) {
								prediction += int64_t(out[(i + stride) * cols + c] * 65536.0);
								prediction = (prediction - (prediction < 0)) / 2;
							}
						}
						int32_t delta = int32_t(readDelta(src, n, c * rows + i));
						out[i * cols + c] = float(prediction + step * delta) * scale;
					}
				}
				continue;
			}
			U value = 0, velocity = 0;
			for (U i = 0; i < rows; ++i) {
				velocity += readDelta(src, n, c * rows + i);
				value = order == 2 ? value + velocity : velocity;
				auto& f = out[i * cols + c];
				if (bits) f = int32_t(value) * scale;
				else std::memcpy(&f, &value, 4);
			}
		}
	}
	void load(Reader& file, U count, bool transforms, bool scripted, bool articulated, bool scene = false, bool spatial = false) {
		Bytes buf;
		size_t budget = 256u << 20;
		auto block = [&]() -> Reader {
			Chunk chunk{file.limit(128u << 20), file.blob()};
			check(chunk.length && chunk.length <= budget, "Invalid motion block");
			budget -= chunk.length;
			buf.clear();
			chunk.expand(buf);
			return {buf.data(), buf.size()};
		};
		auto meta = block();
		commands.resize(meta.limit(65536));
		tracks.resize(file.limit(65535) + 1);
		for (auto& cmd : commands) {
			U len = meta.limit(16) * 4;
			cmd.track = meta.limit(U(tracks.size() - 1));
			check(len, "Missing command");
			auto p = meta.take(len);
			cmd.prefix.assign(p, p + len);
			// DBATCH06: high bytes of a parameter opcode select a 1-based
			// column-major transform. The draw parser still sees opcode 5.
			if (scripted && (p[2] || p[3])) {
				check(cmd.track && ((p[0] == 5 && len == 16) || (p[0] == 8 && len == 12)), "Invalid input template");
				cmd.input = U(p[2]) + (U(p[3]) << 8);
				cmd.prefix[2] = cmd.prefix[3] = 0;
			}
			if (transforms && cmd.prefix[1]) {
				check(len == 16 && cmd.track && p[0] == 5 && !cmd.prefix[2] && !cmd.prefix[3], "Invalid transform template");
				cmd.transform = cmd.prefix[1];
				cmd.prefix[1] = 0;
			}
		}
		check(!meta.left, "Unexpected template data");
		for (size_t i = 1; i < tracks.size(); ++i) {
			auto& t = tracks[i];
			U joints = articulated ? file.limit(4096) : 0;
			t.joints.resize(joints);
			for (U j = 0; j < joints; ++j) {
				auto& joint = t.joints[j];
				joint.parent = file.limit(j); // one-based, parents precede children
				joint.slot = file.limit(65535);
				joint.fromEnd = scene ? file.limit(65535) : 0;
				std::memcpy(joint.pivot, file.take(12), 12);
			}
			if (spatial && joints) t.rig = file.limit(65535);
			t.count = file.limit(1u << 24);
			t.width = file.limit(1u << 20);
			t.active = file.limit(t.width);
			t.rank = file.limit(32);
			U bits = file.limit(30), order = file.limit(65535);
			check(joints * 16 <= t.width && t.width && t.count && order, "Invalid motion dimensions");
			auto r = block();
			const uint64_t samples = t.rank ? uint64_t(t.rank) * (t.active + t.count) : uint64_t(t.active) * t.count;
			check(samples * 4 <= r.left, "Truncated motion track");
			if (samples * 4 < r.left) {
				auto p = r.take(t.width * 4);
				t.base.assign(p, p + t.width * 4);
				t.channels.resize(t.active);
				for (auto& c : t.channels) c = r.limit(t.width - 1);
			} else check(!t.rank && t.active == t.width, "Missing motion basis");
			if (t.rank) {
				decode(r, t.values, t.active, t.rank, bits, 1);
				decode(r, t.weights, t.count, t.rank, 20, 1);
			} else decode(r, t.values, t.count, t.active, bits, order);
			check(!r.left, "Extra track data");
		}
		if (scene) return;
		auto r = block();
		U total = 0, refsCount = 0;
		frames.resize(count);
		for (auto& f : frames) {
			f = {total, r.limit(1u << 20), refsCount, 0};
			total += f.count;
			refsCount += r.limit(f.count);
			check(total <= (32u << 20) && refsCount <= (32u << 20), "Too many draw commands");
		}
		auto ids = r.take(total * 2);
		codes.resize(total);
		if (total) std::memcpy(codes.data(), ids, total * 2);
		auto deltas = r.take(refsCount * 4);
		check(!r.left, "Extra frame data");
		refs.resize(refsCount);
		U j = 0, last = 0, length = 0;
		U used = 0;
		Frame* lastFrame = nullptr;
		for (auto& f : frames) {
			check(j == f.ref, "Invalid reference count");
			uint64_t size = 0;
			for (U i = 0; i < f.count; ++i) {
				const auto& cmd = commands.at(codes[f.first + i]);
				size += cmd.prefix.size();
				if (!cmd.track) continue;
				const auto& t = tracks[cmd.track];
				if (cmd.transform)
					check(t.width == 9 || t.width == 16, "Invalid matrix track");
				check(j < refsCount, "Missing motion reference");
				U slot = j - f.ref;
				refs[j] = readDelta(deltas, refsCount, j) + (slot < length ? refs[last + slot] : 0);
				check(refs[j++] < t.count, "Invalid track index");
				size += t.width * 4;
			}
			check(size <= (16u << 20), "Draw list too large");
			f.bytes = U(size);
			// Consecutive poses often use exactly the same draw template.
			if (lastFrame && f.count == lastFrame->count && std::equal(codes.begin() + f.first, codes.begin() + f.first + f.count, codes.begin() + lastFrame->first)) {
				f.first = lastFrame->first;
			} else {
				if (used != f.first && f.count)
					std::memmove(codes.data() + used, codes.data() + f.first, f.count * sizeof(uint16_t));
				f.first = used;
				used += f.count;
			}
			lastFrame = &f;
			last = f.ref;
			length = j - last;
		}
		codes.resize(used);
		codes.shrink_to_fit();
		check(j == refsCount, "Unused motion references");
	}
	struct Palette {
		const float* data;
		size_t count;
		Reader inputs;

		void apply(uint8_t* dst, U width, U slot) const {
			check(slot <= count, "Missing batch transform");
			const float* m = data + (slot - 1) * 16;
			const U n = width == 9 ? 3 : 4;
			for (U col = 0; col < n; ++col) {
				float v[4] = {};
				std::memcpy(v, dst, n * 4);
				for (U row = 0; row < n; ++row) {
					float x = m[row] * v[0] + m[row + 4] * v[1] + m[row + 8] * v[2] + m[row + 12] * v[3];
					std::memcpy(dst + row * 4, &x, 4);
				}
				dst += n * 4;
			}
		}
	};
	Reader unpack(U index, Bytes& out, Palette palette) const {
		const auto& f = frames.at(index);
		if (out.size() < f.bytes) out.resize(f.bytes);
		auto dst = out.data();
		U ref = f.ref;
		for (U i = 0; i < f.count; ++i) {
			const auto& cmd = commands[codes[f.first + i]];
			std::memcpy(dst, cmd.prefix.data(), cmd.prefix.size());
			dst += cmd.prefix.size();
			if (cmd.track) {
				const auto& t = tracks[cmd.track];
				const U sample = refs[ref++];
				if (cmd.input) {
					const size_t offset = (cmd.input - 1) * 4;
					check(offset + t.width * 4 <= palette.inputs.left, "Missing batch inputs");
					std::memcpy(dst, palette.inputs.p + offset, t.width * 4);
				} else {
					t.write(dst, sample);
					if (!t.joints.empty()) t.pose(dst, palette.inputs);
				}
				if (cmd.transform) palette.apply(dst, t.width, cmd.transform);
				dst += t.width * 4;
			}
		}
		return {out.data(), f.bytes};
	}
};
} // namespace Dora::Gpu
