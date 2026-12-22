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

#include "3rdParty/bgfx/dora/DoraCaps.h"
#include "Basic/Application.h"
#include "Cache/TextureCache.h"
#include "Render/RenderBatchReader.h"
#include "Render/View.h"
#include <algorithm>
#include <array>
#include <bgfx/bgfx.h>
#include <cmath>
#include "3rdParty/Godot/thirdparty/libwebp/src/webp/decode.h"

namespace Dora::Gpu {
// Texture data, render attachments and ordered passes for the GPU command stream.
struct Targets {
	using Format = bgfx::TextureFormat;
	// DBATCH02 encodes shape in bits 0..1, format in 2..4, image options
	// in 5..13 and layer count in 16..31. No backend enum is serialized.
	enum Shape : U { Map2D,
		Map3D,
		Cube,
		Array };
	enum Pixel : U { Linear8,
		Srgb8,
		Half4,
		Float4,
		Depth32,
		DepthStencil };
	enum Option : U {
		Pose = 1 << 5,
		MipChain = 1 << 6,
		Transient = 1 << 7,
		ClampU = 1 << 8,
		ClampV = 1 << 9,
		ClampW = 1 << 10,
		PointMin = 1 << 11,
		PointMag = 1 << 12,
		Anisotropic = 1 << 13
	};

	struct Map {
		bgfx::TextureHandle handle = BGFX_INVALID_HANDLE;
		Format::Enum format = Format::Unknown;
		uint64_t flags = 0;
		U w = 0, h = 0;
		bool pose = false;
	};
	struct Surface {
		bgfx::FrameBufferHandle handle = BGFX_INVALID_HANDLE;
		U w = 0, h = 0, colors = 0, alias = 0;
		uint16_t clearFlags = BGFX_CLEAR_COLOR;
	};
	std::vector<Map> images;
	std::vector<Surface> passes;
	Ref<Texture2D> result;
	U current = UINT32_MAX;
	bgfx::ViewId active = UINT16_MAX;
	uint64_t storage = 0;

	Targets() = default;
	Targets(const Targets&) = delete;
	Targets& operator=(const Targets&) = delete;
	~Targets() {
		// Framebuffers retain their attachments. Release them before the
		// owning image handles. The output texture has its own Dora lifetime.
		for (auto& p : passes)
			if (bgfx::isValid(p.handle)) bgfx::destroy(p.handle);
		for (auto& m : images)
			if (bgfx::isValid(m.handle)) bgfx::destroy(m.handle);
	}

	static Format::Enum pixelFormat(U code) {
		switch (code) {
			case Linear8:
			case Srgb8: return Format::RGBA8;
			case Half4: return Format::RGBA16F;
			case Float4: return Format::RGBA32F;
			case Depth32: return Format::D32F;
			case DepthStencil: return Format::D24S8;
			default: check(false, "Unsupported image format"); return Format::Unknown;
		}
	}

	void reserve(uint64_t bytes) {
		storage += bytes;
		check(storage <= (uint64_t(1) << 30), "GPU image budget exceeded");
	}

	// bgfx expects the complete chain for an immutable texture. Average sRGB
	// channels in linear light while keeping alpha and data channels linear.
	static const bgfx::Memory* mipChain(const uint8_t* pixels, U w, U h, bool srgb) {
		struct Transfer {
			std::array<uint16_t, 256> linear{};
			std::array<uint8_t, 65536> encoded{};
			Transfer() {
				for (U i = 0; i < linear.size(); ++i) {
					double c = i / 255.0;
					linear[i] = uint16_t(0.5 + 65535 * (c <= 0.04045 ? c / 12.92 : std::pow((c + 0.055) / 1.055, 2.4)));
				}
				for (U i = 0; i < encoded.size(); ++i) {
					double c = i / 65535.0;
					encoded[i] = uint8_t(0.5 + 255 * (c <= 0.0031308 ? 12.92 * c : 1.055 * std::pow(c, 1 / 2.4) - 0.055));
				}
			}
		};
		static const Transfer table;
		bgfx::TextureInfo info;
		bgfx::calcTextureSize(info, w, h, 0, false, true, 1, Format::RGBA8);
		auto mem = bgfx::alloc(info.storageSize);
		auto src = mem->data;
		std::memcpy(src, pixels, w * h * 4);
		while (w > 1 || h > 1) {
			auto dst = src + w * h * 4;
			U dx = w > 1 ? 4 : 0, dy = h > 1 ? w * 4 : 0;
			U nw = std::max(1u, w / 2), nh = std::max(1u, h / 2);
			for (U y = 0; y < nh; ++y) {
				for (U x = 0; x < nw; ++x) {
					auto a = src + 8 * (y * w + x);
					auto b = dst + 4 * (y * nw + x);
					for (U c = 0; c < 4; ++c) {
						auto p = a + c;
						if (srgb && c < 3) {
							auto& t = table.linear;
							b[c] = table.encoded[(t[*p] + t[p[dx]] + t[p[dy]] + t[p[dx + dy]] + 2) / 4];
						} else {
							b[c] = uint8_t((*p + p[dx] + p[dy] + p[dx + dy] + 2) / 4);
						}
					}
				}
			}
			src = dst;
			w = nw;
			h = nh;
		}
		return mem;
	}

	static uint64_t sampling(U options) {
		uint64_t flags = 0;
		if (options & ClampU) flags |= BGFX_SAMPLER_U_CLAMP;
		if (options & ClampV) flags |= BGFX_SAMPLER_V_CLAMP;
		if (options & ClampW) flags |= BGFX_SAMPLER_W_CLAMP;
		if (options & PointMin) flags |= BGFX_SAMPLER_MIN_POINT;
		if (options & PointMag) flags |= BGFX_SAMPLER_MAG_POINT;
		if (options & Anisotropic) {
			check(!(options & (PointMin | PointMag)), "Conflicting filter modes");
			flags |= BGFX_SAMPLER_MIN_ANISOTROPIC | BGFX_SAMPLER_MAG_ANISOTROPIC;
		}
		if (options & Transient) flags |= BGFX_TEXTURE_RT_WRITE_ONLY;
		return flags;
	}

	static void upload(const Map& m, Reader data) {
		check(m.pose && data.left == size_t(m.w) * m.h * 16, "Invalid pose map");
		bgfx::updateTexture2D(m.handle, 0, 0, 0, 0, m.w, m.h, bgfx::copy(data.p, U(data.left)));
	}
	void update(Reader& r, Bytes& scratch, bool packed) {
		auto& m = images.at(r.word());
		upload(m, r.fixedBlob(scratch, packed ? 1.f / 65536 : 0));
	}
	bgfx::TextureHandle texture(U id) const {
		auto h = images.at(id).handle;
		check(bgfx::isValid(h) && !(images[id].flags & BGFX_TEXTURE_RT_WRITE_ONLY), "Missing texture");
		return h;
	}

	void maps(Reader& r, bool packed, Reader* generated = nullptr) {
		auto n = r.limit(16384);
		images.resize(n + 1);
		for (U i = 1; i <= n; ++i) {
			auto& m = images[i];
			U desc = r.word(), extent = r.word();
			bool webp = packed && (desc & 0x4000);
			if (webp) desc &= ~0x4000u;
			U target = desc & 3, fmt = (desc >> 2) & 7, layers = desc >> 16;
			m.w = extent & 65535;
			m.h = extent >> 16;
			m.format = pixelFormat(fmt);
			m.flags = sampling(desc);
			if (fmt == Srgb8) m.flags |= BGFX_TEXTURE_SRGB;
			bool mip = (desc & MipChain) != 0;
			m.pose = (desc & Pose) != 0;
			auto data = r.blob();
			const auto& limits = bgfx::getCaps()->limits;
			check(!(desc & 0xc000) && m.w && m.h && m.w <= limits.maxTextureSize && m.h <= limits.maxTextureSize, "Invalid image extent");
			check(layers && layers <= 2048 && (target == Map3D || target == Array || layers == 1), "Invalid image layer count");
			check(target != Cube || m.w == m.h, "Non-square cube texture");
			check(!mip || (target == Map2D && m.format == Format::RGBA8), "Unsupported mip chain");
			Bytes rgba;
			if (webp) {
				int w, h;
				check(target == Map2D && layers == 1 && fmt == Srgb8 && uint64_t(m.w) * m.h <= (32u << 20)
					&& WebPGetInfo(data.p, data.left, &w, &h) && U(w) == m.w && U(h) == m.h, "Invalid compressed texture");
				rgba.resize(m.w * m.h * 4);
				check(WebPDecodeRGBAInto(data.p, data.left, rgba.data(), rgba.size(), w * 4) != nullptr, "Texture decode failed");
				data = {rgba.data(), rgba.size()};
			}
			// A volume without inline data is supplied by the caller after
			// generated geometry, in texture order. Keep 2D attachments empty.
			if (generated && target == Map3D && !data.left) {
				uint64_t size = uint64_t(m.w) * m.h * layers * 4;
				check(!webp && fmt == Linear8 && size <= generated->left, "Invalid generated volume");
				data = {generated->take(size_t(size)), size_t(size)};
			}
			if (!data.left) {
				check(target == Map2D && !mip && !m.pose, "Invalid attachment image");
				continue;
			}
			check(fmt <= Float4 && !(desc & Transient), "Invalid sampled image");
			check(!m.pose || (target == Map2D && fmt == Float4), "Invalid pose texture");
			U bytes = fmt == Float4 ? 16 : fmt == Half4 ? 8
														: 4;
			check(data.left == uint64_t(m.w) * m.h * layers * bytes, "Truncated image");
			reserve(data.left * (target == Cube ? 6 : mip ? 2
														  : 1));
			check(bgfx::isTextureValid(target == Map3D ? layers : 0, target == Cube, target == Array ? layers : 1, m.format, m.flags), "Unsupported GPU texture");
			if (target == Cube) {
				auto mem = bgfx::alloc(U(data.left) * 6);
				for (U f = 0; f < 6; ++f)
					std::memcpy(mem->data + f * data.left, data.p, data.left);
				m.handle = bgfx::createTextureCube(m.w, false, 1, m.format, m.flags, mem);
			} else if (target == Map3D) {
				m.handle = bgfx::createTexture3D(m.w, m.h, layers, false, m.format, m.flags, bgfx::copy(data.p, U(data.left)));
			} else {
				auto mem = m.pose ? nullptr : mip ? mipChain(data.p, m.w, m.h, fmt == Srgb8)
												  : bgfx::copy(data.p, U(data.left));
				m.handle = bgfx::createTexture2D(m.w, m.h, mip, layers, m.format, m.flags, mem);
			}
			check(bgfx::isValid(m.handle), "GPU texture allocation failed");
			if (m.pose) upload(m, data);
		}
	}

	static uint64_t renderFlags(U samples) {
		switch (samples) {
			case 2: return BGFX_TEXTURE_RT_MSAA_X2;
			case 4: return BGFX_TEXTURE_RT_MSAA_X4;
			case 8: return BGFX_TEXTURE_RT_MSAA_X8;
			default: return BGFX_TEXTURE_RT;
		}
	}

	// A full-size resolve shares the sampled framebuffer. Fall back to
	// single-sample rendering if any attachment would lose readable depth.
	void build(Surface& p, const U* ids, U count, U samples) {
		check(count && count <= 8, "Invalid attachment count");
		check(!samples || samples == 2 || samples == 4 || samples == 8, "Invalid sample count");
		const auto& caps = *bgfx::getCaps();
		bool msaa = samples > 1;
		for (U i = 0; i < count; ++i) {
			auto& a = images.at(ids[i]);
			check(!bgfx::isValid(a.handle) && a.w && a.h, "Invalid render image");
			for (U j = 0; j < i; ++j)
				check(ids[i] != ids[j], "Repeated render image");
			check(!i || (a.w == p.w && a.h == p.h), "Mismatched render dimensions");
			p.w = a.w;
			p.h = a.h;
			if (a.format == Format::D32F || a.format == Format::D24S8) {
				check(i + 1 == count, "Depth must be the last attachment");
				p.clearFlags |= BGFX_CLEAR_DEPTH;
				if (a.format == Format::D24S8) p.clearFlags |= BGFX_CLEAR_STENCIL;
				if (!(a.flags & BGFX_TEXTURE_RT_WRITE_ONLY))
					msaa &= (caps.supported & DORA_BGFX_CAPS_DEPTH_RESOLVE) != 0;
			} else {
				++p.colors;
			}
			if (msaa) {
				msaa &= (caps.formats[a.format] & BGFX_CAPS_FORMAT_TEXTURE_FRAMEBUFFER_MSAA) != 0;
				msaa &= bgfx::isTextureValid(0, false, 1, a.format, a.flags | renderFlags(samples));
			}
		}
		check(p.colors && p.colors <= caps.limits.maxFBAttachments, "Too many render outputs");
		bgfx::TextureHandle handles[8];
		for (U i = 0; i < count; ++i) {
			auto& a = images[ids[i]];
			auto flags = a.flags | renderFlags(msaa ? samples : 0);
			reserve(uint64_t(a.w) * a.h * (a.format == Format::RGBA32F ? 16 : 8) * (1 + (msaa ? samples : 0)));
			check(bgfx::isTextureValid(0, false, 1, a.format, flags), "Unsupported render attachment");
			a.handle = bgfx::createTexture2D(a.w, a.h, false, 1, a.format, flags);
			check(bgfx::isValid(a.handle), "Render attachment allocation failed");
			handles[i] = a.handle;
		}
		p.handle = bgfx::createFrameBuffer(uint8_t(count), handles, false);
		check(bgfx::isValid(p.handle), "Invalid GPU framebuffer");
	}

	void surfaces(Reader& r, U width, U height) {
		auto count = r.limit(1024);
		passes.resize(count + 1);
		for (U i = 1; i <= count; ++i) {
			auto& p = passes[i];
			U spec = r.word();
			p.alias = spec >> 16;
			if (p.alias) {
				check(!(spec & 65535) && p.alias <= count, "Invalid framebuffer alias");
				continue;
			}
			U n = spec & 255, samples = spec >> 8;
			check(n && n <= 8, "Invalid render attachments");
			U ids[8];
			for (U j = 0; j < n; ++j) {
				ids[j] = r.word();
				check(ids[j] != 0, "Reserved output image");
			}
			build(p, ids, n, samples);
		}
		for (const auto& p : passes)
			check(!p.alias || !passes[p.alias].alias, "Chained framebuffer aliases");

		// The final pass is display encoded. Texture2D takes ownership of
		// its image, so a sprite may keep the result after the batch closes.
		auto& m = images[0];
		m.w = width;
		m.h = height;
		m.flags = BGFX_SAMPLER_U_CLAMP | BGFX_SAMPLER_V_CLAMP;
		m.format = Format::RGBA8;
		const U id = 0;
		build(passes[0], &id, 1, 0);
		bgfx::TextureInfo info;
		bgfx::calcTextureSize(info, width, height, 0, false, false, 1, m.format);
		result = Texture2D::create(m.handle, info, m.flags | BGFX_TEXTURE_RT);
		m.handle = BGFX_INVALID_HANDLE;
	}

	Texture2D* output() const { return result.get(); }
	U width() const { return passes.at(current).w; }
	U height() const { return passes.at(current).h; }

	void begin() {
		current = UINT32_MAX;
		active = UINT16_MAX;
	}
	void state(U targetId) {
		auto alias = passes.at(targetId).alias;
		U id = alias ? alias : targetId;
		if (current != id) {
			current = id;
			active = UINT16_MAX;
		}
	}

	// bgfx snapshots its shared 16-slot palette at frame submission. Dedup
	// float clears across all batches on the logic thread, not per player.
	static uint8_t palette(const float* rgba) {
		static std::array<std::array<float, 4>, 16> colors;
		static U frame = 0, count = 0;
		const U now = SharedApplication.getFrame();
		if (frame != now) {
			frame = now;
			count = 0;
		}
		for (U i = 0; i < count; ++i)
			if (std::equal(colors[i].begin(), colors[i].end(), rgba))
				return uint8_t(i);
		if (count == colors.size()) return UINT8_MAX;
		auto id = uint8_t(count++);
		std::copy_n(rgba, 4, colors[id].begin());
		bgfx::setPaletteColor(id, rgba);
		return id;
	}

	void clear(Reader& r) {
		auto& p = passes.at(current);
		float v[6];
		std::memcpy(v, r.take(sizeof(v)), sizeof(v));
		check(v[4] >= 0 && v[4] <= 1 && v[5] >= 0 && v[5] <= 255, "Invalid pass clear");
		U packed = 0;
		bool exact = true;
		for (U i = 0; i < 4; ++i) {
			check(std::isfinite(v[i]), "Invalid clear color");
			U c = U(std::clamp(v[i], 0.0f, 1.0f) * 255 + 0.5f);
			packed = (packed << 8) | c;
			exact &= float(c) / 255 == v[i];
		}
		SharedView.pushBack("GpuPass"_slice, [&] {
			active = SharedView.getId();
		});
		bgfx::setViewFrameBuffer(active, p.handle);
		bgfx::setViewRect(active, 0, 0, p.w, p.h);
		uint8_t index = exact ? UINT8_MAX : palette(v);
		if (index == UINT8_MAX) {
			// Exact byte colors cost no slots. Also use nearest bytes on
			// overflow, without changing any earlier pass in this frame.
			bgfx::setViewClear(active, p.clearFlags, packed, v[4], uint8_t(v[5]));
		} else {
			uint8_t slots[8];
			for (U i = 0; i < 8; ++i) slots[i] = i < p.colors ? index : UINT8_MAX;
			bgfx::setViewClear(active, p.clearFlags, v[4], uint8_t(v[5]), slots[0], slots[1], slots[2], slots[3], slots[4], slots[5], slots[6], slots[7]);
		}
	}
	bgfx::ViewId view() const {
		check(active != UINT16_MAX, "Draw outside a GPU pass");
		return active;
	}
};
} // namespace Dora::Gpu
