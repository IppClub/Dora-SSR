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

#include "Render/RenderBatchGeometry.h"
#include "Render/RenderBatchTargets.h"
#include "Render/RenderBatchScene.h"
#include <string>

namespace Dora::Gpu {
// Binary GPU resources and independently addressable draw lists. No timeline
// or camera state is owned here. The caller selects a list on the logic thread.
struct Batch {
	OwnArray<uint8_t> data;
	Geometry geometry;
	Targets targets;
	U width = 0, height = 0;
	std::vector<Chunk> lists;
	std::vector<U> anchors;
	Bytes packet, reference, scratch;
	bool packed = false;
	Motion motion;
	BatchScene scene;
	size_t frameCount() const { return scene.duration ? scene.duration : motion.frames.empty() ? lists.size() : motion.frames.size(); }
	U cachedAnchor = 0;
	// DBATCH03 uses bounded groups of up to 32 frames. Sequential playback
	// reuses the previous list. Seeking reconstructs only CPU data.
	Reader unpack(U index, Motion::Palette palette) {
		if (!motion.frames.empty()) return motion.unpack(index, packet, palette);
		if (!packed) return decode(index);
		if (cachedAnchor != index + 1) {
			U first = index;
			while (anchors.at(first) && cachedAnchor != first) --first;
			for (U i = first; i <= index; ++i) {
				auto list = decode(i);
				reference.assign(list.p, list.p + list.left);
				cachedAnchor = i + 1;
			}
		}
		return {reference.data(), reference.size()};
	}
	Reader decode(U index) {
		packet.clear();
		lists.at(index).expand(packet);
		if (packed) {
			check(packet.size() % 4 == 0, "Invalid draw list");
			unpackPlanes<U>(scratch, packet.data(), packet.size() / 4, 4, false);
			scratch.swap(packet);
		}
		Reader r{packet.data(), packet.size()};
		const auto key = anchors.at(index);
		if (!key) return r;
		if (key != cachedAnchor) {
			cachedAnchor = 0;
			reference.clear();
			lists.at(key - 1).expand(reference);
			cachedAnchor = key;
		}
		const size_t count = r.limit(static_cast<U>(packet.size() / 8));
		Reader spans{r.take(count * 8), count * 8};
		auto dst = packet.data() + (packet.size() - r.left);
		size_t remaining = r.left;
		while (spans.left) {
			U offset = spans.word();
			size_t length = size_t(spans.word()) * 4;
			check(length && length <= remaining, "Invalid batch patch length");
			if (offset != UINT32_MAX) {
				size_t start = size_t(offset) * 4;
				check(start + length <= reference.size(), "Invalid batch patch source");
				const auto src = reference.data() + start;
				if (packed) {
					for (size_t i = 0; i < length; i += 4) {
						U a, b;
						std::memcpy(&a, dst + i, 4);
						std::memcpy(&b, src + i, 4);
						a += b;
						std::memcpy(dst + i, &a, 4);
					}
				} else {
					for (size_t i = 0; i < length; ++i)
						dst[i] ^= src[i];
				}
			}
			dst += length;
			remaining -= length;
		}
		check(!remaining, "Incomplete batch patch");
		return r;
	}

	static constexpr U MaxStages = 16, Registers = 96;
	struct Field {
		bool sampler;
		U location, rows;
	};
	struct Program {
		bgfx::ProgramHandle handle = BGFX_INVALID_HANDLE;
		Bytes vertex, fragment;
		std::vector<Field> fields;
		U registers = 0, stages = 0;

		std::array<std::array<float, 4>, Registers> values{};

		void set(Reader& r) {
			const auto& field = fields.at(r.word());
			U type = r.limit(12);
			auto input = r.blob();
			check(!field.sampler, "Unexpected texture unit");
			// Arrays and matrix columns each occupy one vec4 register.
			constexpr U widths[] = {0, 1, 2, 3, 4, 1, 2, 3, 4, 0, 2, 3, 4};
			const U n = widths[type];
			check(n && input.left && input.left % (4 * n) == 0 && input.left <= field.rows * 4 * n, "Invalid parameter size");
			for (U i = field.location; input.left; ++i) {
				auto& row = values[i];
				if (type >= 5 && type <= 8) {
					for (U j = 0; j < n; ++j)
						row[j] = float(int32_t(input.word()));
				} else
					std::memcpy(row.data(), input.take(n * 4), n * 4);
			}
		}
	};
	std::vector<Program> programs;
	U prepared = 0;
	bgfx::UniformHandle drawData = BGFX_INVALID_HANDLE;
	std::vector<bgfx::UniformHandle> samplers;

	Batch() = default;
	Batch(const Batch&) = delete;
	Batch& operator=(const Batch&) = delete;
	~Batch() {
		for (auto& p : programs)
			if (bgfx::isValid(p.handle)) bgfx::destroy(p.handle);
		if (bgfx::isValid(drawData)) bgfx::destroy(drawData);
		for (auto h : samplers) bgfx::destroy(h);
	}

	static const char* variant() {
		switch (bgfx::getRendererType()) {
			case bgfx::RendererType::Metal: return "Metal.bin";
			case bgfx::RendererType::OpenGL: return "OpenGL.bin";
			case bgfx::RendererType::OpenGLES: return "OpenGLES.bin";
			case bgfx::RendererType::Vulkan: return "Vulkan.bin";
			case bgfx::RendererType::Direct3D11: return "Direct3D11.bin";
			case bgfx::RendererType::Direct3D12: return "Direct3D12.bin";
			default: throw std::runtime_error("No shader variant for this renderer");
		}
	}

	void load(OwnArray<uint8_t>&& bytes, size_t size, Reader binaries, Reader generated) {
		data = std::move(bytes);
		Reader file{data.get(), size};
		auto header = file.take(8);
		packed = !std::memcmp(header, "DBATCH03", 8);
		bool spatial = !std::memcmp(header, "DBATCH10", 8);
		bool native = spatial || !std::memcmp(header, "DBATCH09", 8);
		bool articulated = native || !std::memcmp(header, "DBATCH08", 8);
		bool scripted = articulated || !std::memcmp(header, "DBATCH07", 8);
		bool transforms = scripted || !std::memcmp(header, "DBATCH06", 8);
		bool compact = transforms || !std::memcmp(header, "DBATCH05", 8);
		bool procedural = compact || !std::memcmp(header, "DBATCH04", 8);
		check(procedural || packed || !std::memcmp(header, "DBATCH02", 8), "Unknown render batch");
		width = file.limit(8192);
		height = file.limit(8192);
		U count = file.limit(180000);
		check(width && height && count, "Invalid batch dimensions");
		if (procedural) {
			motion.load(file, count, transforms, scripted, articulated, native, spatial);
			if (native) scene.load(file, count, motion, spatial);
		} else {
			for (U i = 0; i < count; ++i) {
				U key = file.limit(i);
				check(!key || (packed ? (key == i && i % 32 != 0) : !anchors.at(key - 1)), "Chained draw list");
				anchors.push_back(key);
				lists.push_back({file.limit(16 << 20), file.blob()});
			}
		}
		AssetStream assets(file), shaders(binaries);
		Reader r{nullptr, 0, &assets}, code{nullptr, 0, &shaders};
		geometry.buffers(r, packed, procedural, compact, scripted ? &generated : nullptr, spatial);
		targets.maps(r, packed || procedural, spatial ? &generated : nullptr);
		check(!generated.left, "Unused generated data");
		targets.surfaces(r, width, height);

		drawData = bgfx::createUniform("u_drawData", bgfx::UniformType::Vec4, Registers);
		check(bgfx::isValid(drawData), "Could not allocate draw parameters");
		auto n = r.limit(1024);
		check(n, "No materials in render batch");
		programs.resize(n + 1);
		for (U i = 1; i <= n; ++i) {
			auto& p = programs[i];
			p.registers = r.limit(Registers);
			p.stages = r.limit(std::min<U>(MaxStages, bgfx::getCaps()->limits.maxTextureSamplers));
			check(p.registers >= 2, "Missing draw parameters");
			for (U j = r.limit(512); j; --j) {
				Field field{r.limit(1) != 0, r.limit(Registers), r.limit(Registers)};
				check(field.rows && field.location + field.rows <= (field.sampler ? p.stages : p.registers), "Invalid material field");
				p.fields.push_back(field);
			}
			while (samplers.size() < p.stages) {
				auto name = "s_draw" + std::to_string(samplers.size());
				auto h = bgfx::createUniform(name.c_str(), bgfx::UniformType::Sampler);
				check(bgfx::isValid(h), "Could not allocate sampler");
				samplers.push_back(h);
			}
			auto vs = code.blob();
			check(vs.left >= 16 && !std::memcmp(vs.p, "VSH", 3), "Missing vertex shader");
			p.vertex.assign(vs.p, vs.p + vs.left);
			auto fs = code.blob();
			check(fs.left >= 16 && !std::memcmp(fs.p, "FSH", 3), "Missing fragment shader");
			p.fragment.assign(fs.p, fs.p + fs.left);
		}
		check(!r.left && !assets.file.left && !code.left && !shaders.file.left, "Mismatched batch files");
		// Older draw lists retain views into the file. Motion tracks own their data.
		if (procedural) data.reset();
	}

	// Spread native program creation across frames on a cold shader cache.
	// Callers that need an immediate first draw can submit directly.
	float prepare(U count) {
		const U total = U(programs.size() - 1);
		while (prepared < total && count > 0) {
			auto& p = programs[prepared + 1];
			auto v = bgfx::createShader(bgfx::copy(p.vertex.data(), U(p.vertex.size())));
			check(bgfx::isValid(v), "Invalid vertex shader");
			auto f = bgfx::createShader(bgfx::copy(p.fragment.data(), U(p.fragment.size())));
			if (bgfx::isValid(f)) {
				p.handle = bgfx::createProgram(v, f);
				bgfx::destroy(f);
			}
			bgfx::destroy(v);
			check(bgfx::isValid(p.handle), "Invalid GPU program");
			Bytes().swap(p.vertex);
			Bytes().swap(p.fragment);
			++prepared;
			--count;
		}
		return float(prepared) / total;
	}

	struct State {
		uint64_t flags = 0;
		uint32_t stencil = 0;
		float direction = 1, bias = 0;

		void apply(Reader& r, Targets& targets, const bgfx::Caps& caps) {
			const U target = r.word(), mode = r.limit(255), reference = r.limit(255);
			targets.state(target);
			// Map clip space to the attachment's UV convention. Intermediate
			// textures keep bottom-left UVs. Dora sprites use top-left UVs.
			const bool flip = (target == 0) == caps.originBottomLeft;
			direction = flip ? -1.f : 1.f;
			// Screen effects follow the output pixel grid independently of clip space.
			bias = target == 0 ? float(targets.height()) : 0.f;
			enum : U { DepthTest = 1,
				Cull = 2,
				Blend = 4,
				StencilTest = 8,
				WriteDepth = 16,
				FrontCCW = 32,
				Additive = 64,
				Replace = 128 };
			flags = BGFX_STATE_WRITE_RGB | BGFX_STATE_WRITE_A | BGFX_STATE_MSAA;
			if (mode & DepthTest) {
				flags |= BGFX_STATE_DEPTH_TEST_LEQUAL;
				if (mode & WriteDepth) flags |= BGFX_STATE_WRITE_Z;
			}
			if (mode & Cull) flags |= BGFX_STATE_CULL_CCW;
			if (bool(mode & FrontCCW) != flip) flags |= BGFX_STATE_FRONT_CCW;
			if (mode & Blend) {
				auto dst = (mode & Additive) ? BGFX_STATE_BLEND_ONE : BGFX_STATE_BLEND_INV_SRC_ALPHA;
				flags |= BGFX_STATE_BLEND_FUNC_SEPARATE(BGFX_STATE_BLEND_SRC_ALPHA, dst, BGFX_STATE_BLEND_ONE, dst);
			}
			stencil = 0;
			if (mode & StencilTest) {
				stencil = BGFX_STENCIL_FUNC_REF(reference) | BGFX_STENCIL_FUNC_RMASK(255)
						| BGFX_STENCIL_OP_FAIL_S_KEEP | BGFX_STENCIL_OP_FAIL_Z_KEEP
						| ((mode & Replace) ? (BGFX_STENCIL_TEST_ALWAYS | BGFX_STENCIL_OP_PASS_Z_REPLACE)
											: (BGFX_STENCIL_TEST_EQUAL | BGFX_STENCIL_OP_PASS_Z_KEEP));
			}
		}
	};

	// Evaluate one animated property directly into a material or a dynamic
	// buffer. Only the largest individual property needs staging memory.
	Reader property(const Motion::Template& field, U sample, Motion::Palette palette) {
		const auto& track = motion.tracks.at(field.track);
		check(field.track && sample < track.count, "Invalid property binding");
		const size_t bytes = size_t(track.width) * 4;
		const size_t head = field.prefix.size() - 4;
		if (packet.size() < head + bytes) packet.resize(head + bytes);
		std::memcpy(packet.data(), field.prefix.data() + 4, head);
		auto dst = packet.data() + head;
		if (field.input) {
			const size_t offset = (field.input - 1) * 4;
			check(offset + bytes <= palette.inputs.left, "Missing property input");
			std::memcpy(dst, palette.inputs.p + offset, bytes);
		} else {
			track.write(dst, sample);
			if (!track.joints.empty()) track.pose(dst, palette.inputs);
		}
		if (field.transform) {
			check(track.width == 9 || track.width == 16, "Invalid property matrix");
			palette.apply(dst, track.width, field.transform);
		}
		return {packet.data(), head + bytes};
	}

	U renderScene(U index, float x, float y, Motion::Palette palette) {
		const auto& clip = scene.collect(index, palette, motion);
		const auto& caps = *bgfx::getCaps();
		U draws = 0;
		targets.begin();
		for (auto& item : scene.visible) {
			const auto& node = *item.node;
			auto& raw = motion.commands.at(node.state).prefix;
			Reader settings{raw.data() + 4, raw.size() - 4};
			State state;
			state.apply(settings, targets, caps);
			auto& shape = motion.commands.at(node.shape);
			Reader range{shape.prefix.data() + 4, shape.prefix.size() - 4};
			if (!node.program) {
				if (!shape.track) targets.clear(range);
				else {
					auto buffer = property(shape, clip.sample(node.channels.at(0), item.tick), palette);
					if (shape.prefix[0] == 7) targets.update(buffer, scratch, false);
					else geometry.update(buffer, scratch);
				}
				continue;
			}
			auto& p = programs.at(node.program);
			check(bgfx::isValid(p.handle) && node.maps.size() == p.stages, "Invalid scene material");
			for (size_t i = 0; i < node.fields.size(); ++i) {
				const auto& field = motion.commands.at(node.fields[i]);
				auto r = property(field, clip.sample(node.channels[i], item.tick), palette);
				p.set(r);
			}
			p.values[0] = {x, y, state.direction, caps.homogeneousDepth ? 1.f : .5f};
			p.values[1][0] = state.bias;
			bgfx::setUniform(drawData, p.values.data(), p.registers);
			for (U j = 0; j < p.stages; ++j)
				bgfx::setTexture(uint8_t(j), samplers[j], targets.texture(node.maps[j]));
			bgfx::setState(state.flags | geometry.draw(range));
			bgfx::setStencil(state.stencil);
			bgfx::submit(targets.view(), p.handle);
			++draws;
		}
		return draws;
	}

	U submit(U index, float x, float y, Motion::Palette palette) {
		prepare(UINT32_MAX);
		if (scene.duration) return renderScene(index, x, y, palette);
		Reader r = unpack(index, palette);
		U draws = 0;
		auto& caps = *bgfx::getCaps();
		Program* program = nullptr;
		std::array<U, MaxStages> bound{};
		State state;
		targets.begin();
		while (r.left) {
			switch (r.word()) {
				case 1: state.apply(r, targets, caps); break;
				case 2: targets.clear(r); break;
				case 4:
					program = &programs.at(r.word());
					check(bgfx::isValid(program->handle), "No shader program");
					break;
				case 5:
					check(program, "Parameters without a material");
					program->set(r);
					break;
				case 6: {
					auto slot = r.limit(MaxStages - 1);
					bound[slot] = r.word();
					break;
				}
				case 7: targets.update(r, scratch, packed); break;
				case 8: geometry.update(r, scratch); break;
				case 9: {
					check(program && state.flags, "Missing draw state");
					auto& p = *program;
					p.values[0] = {x, y, state.direction, caps.homogeneousDepth ? 1.f : .5f};
					p.values[1][0] = state.bias;
					bgfx::setUniform(drawData, p.values.data(), p.registers);
					for (U j = 0; j < p.stages; ++j)
						bgfx::setTexture(uint8_t(j), samplers[j], targets.texture(bound[j]));
					bgfx::setState(state.flags | geometry.draw(r));
					bgfx::setStencil(state.stencil);
					bgfx::submit(targets.view(), p.handle);
					++draws;
					break;
				}
				default: throw std::runtime_error("Unknown draw command");
			}
		}
		return draws;
	}
};
} // namespace Dora::Gpu
