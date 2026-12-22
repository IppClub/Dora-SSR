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
#include <algorithm>
#include <array>
#include <bgfx/bgfx.h>

namespace Dora::Gpu {
// The exporter interleaves
// vertices and converts joint indices to floats. Only animated streams need
// a writable copy. Repeated draws can share vertex, index and instance data.
class Geometry {
	bool reduced = false, packed = false, quantized = false, spatial = false;
	struct Index {
		bgfx::IndexBufferHandle handle = BGFX_INVALID_HANDLE;
		U count = 0, largest = 0;
	};
	struct Stream {
		bgfx::VertexBufferHandle fixed = BGFX_INVALID_HANDLE;
		bgfx::DynamicVertexBufferHandle dynamic = BGFX_INVALID_HANDLE;
		U count = 0, stride = 0;
		Bytes bytes;
		bool dirty = false;
		void flush() {
			if (dirty) {
				bgfx::update(dynamic, 0, bgfx::copy(bytes.data(), U(bytes.size())));
				dirty = false;
			}
		}
	};
	struct Patch {
		U stream, offset, size;
	};
	struct Mesh {
		U indices, vertex, instance;
	};
	std::vector<Index> indices;
	std::vector<Stream> streams;
	std::vector<Mesh> meshes;
	std::vector<std::vector<Patch>> patches;

	// DBATCH10 stores unique rows in first-use order. Each component carries
	// the number of common low zero bits and only the nonempty byte planes
	// of its zigzag deltas. Restore the original rows before applying patches.
	static Reader spatialStream(Reader& r, Stream& stream, Bytes& decoded, size_t budget) {
		const U stride = stream.stride;
		stream.count = r.limit(1u << 22);
		const U rows = r.limit(stream.count);
		check(rows && stride && stride % 4 == 0 && stream.count <= budget / stride, "Invalid spatial stream");
		auto data = r.blob();
		Bytes indices;
		if (rows != stream.count) {
			check(rows <= 65536, "Invalid vertex dictionary");
			unpackPlanes<uint16_t>(indices, data.take(2 * stream.count), stream.count, 2, true);
		}
		decoded.resize(size_t(rows) * stride);
		for (U column = 0; column < stride; column += 4) {
			const U code = *data.take(1), shift = code & 31, planes = code >> 5;
			check(planes <= 4, "Invalid vertex planes");
			const auto src = data.take(rows * planes);
			U value = 0;
			for (U row = 0; row < rows; ++row) {
				U delta = 0;
				for (U b = 0; b < planes; ++b)
					delta |= U(src[b * rows + row]) << (8 * b);
				value += ((delta >> 1) ^ (0u - (delta & 1))) << shift;
				float x = int32_t(value) / 8192.f;
				std::memcpy(decoded.data() + row * stride + column, &x, 4);
			}
		}
		check(!data.left, "Extra vertex planes");
		if (!indices.empty()) {
			Bytes unique;
			unique.swap(decoded);
			decoded.resize(size_t(stream.count) * stride);
			for (U row = 0; row < stream.count; ++row) {
				uint16_t index;
				std::memcpy(&index, indices.data() + row * 2, 2);
				check(index < rows, "Invalid vertex remap");
				std::memcpy(decoded.data() + row * stride, unique.data() + index * stride, stride);
			}
		}
		return {decoded.data(), decoded.size()};
	}

	void loadStream(Reader& r, U id, size_t& budget, Reader* generated, Reader replacement) {
		const U prefix = generated ? r.limit(1 << 22) : 0;
		const U suffix = generated ? r.limit(1 << 22) : 0;
		auto& stream = streams[id];
		bgfx::VertexLayout format;
		format.begin();
		U used = 0;
		for (U j = r.limit(bgfx::Attrib::Count); j; --j) {
			U slot = r.limit(bgfx::Attrib::Count - 1), width = r.limit(4);
			check(width && !(used & (1u << slot)), "Invalid vertex layout");
			used |= 1u << slot;
			format.add(bgfx::Attrib::Enum(slot), uint8_t(width), bgfx::AttribType::Float);
		}
		format.end();
		stream.stride = format.getStride();
		U fields = r.limit(bgfx::Attrib::Count);
		for (U j = 0; j < fields; ++j) {
			U key = r.limit(100000), off = r.limit(stream.stride), size = r.limit(stream.stride - off);
			check(key && size, "Invalid animated field");
			if (key >= patches.size()) patches.resize(key + 1);
			patches[key].push_back({id, off, size});
		}
		Bytes decoded;
		auto data = spatial ? spatialStream(r, stream, decoded, budget) : r.blob();
		check(data.left && stream.stride && data.left % stream.stride == 0 && data.left <= budget, "Invalid vertex stream");
		budget -= data.left;
		stream.count = U(data.left / stream.stride);
		if (!spatial && (packed || quantized)) {
			unpackPlanes<U>(decoded, data.p, stream.count, stream.stride, !quantized);
			if (quantized) {
				for (U c = 0; c < stream.stride; c += 4) {
					U value = 0;
					for (size_t j = c; j < decoded.size(); j += stream.stride) {
						U v;
						std::memcpy(&v, decoded.data() + j, 4);
						value += (v >> 1) ^ (0u - (v & 1));
						float x = int32_t(value) / (reduced ? 8192.f : 32768.f);
						std::memcpy(decoded.data() + j, &x, 4);
					}
				}
			}
			data.p = decoded.data();
		}
		// Insert procedural instances around the static span before uploading once.
		if (prefix || suffix) {
			const size_t head = size_t(prefix) * stream.stride, tail = size_t(suffix) * stream.stride;
			check(!fields && quantized && head + tail <= budget, "Invalid generated stream");
			budget -= head + tail;
			const auto src = generated->take(head + tail);
			decoded.resize(head + data.left + tail);
			std::memmove(decoded.data() + head, decoded.data(), data.left);
			std::memcpy(decoded.data(), src, head);
			std::memcpy(decoded.data() + head + data.left, src + head, tail);
			data = {decoded.data(), decoded.size()};
			stream.count += prefix + suffix;
		}
		if (replacement.left) {
			check(replacement.left == data.left, "Mismatched replacement vertex stream");
			data = replacement;
		}
		auto memory = bgfx::copy(data.p, U(data.left));
		if (fields) {
			stream.dynamic = bgfx::createDynamicVertexBuffer(memory, format);
			check(bgfx::isValid(stream.dynamic), "Cannot create animated vertex buffer");
			stream.bytes.assign(data.p, data.p + data.left);
		} else {
			stream.fixed = bgfx::createVertexBuffer(memory, format);
			check(bgfx::isValid(stream.fixed), "Cannot create vertex buffer");
		}
	}

public:
	Geometry() = default;
	Geometry(const Geometry&) = delete;
	Geometry& operator=(const Geometry&) = delete;
	~Geometry() {
		for (auto& s : streams) {
			if (bgfx::isValid(s.fixed)) bgfx::destroy(s.fixed);
			if (bgfx::isValid(s.dynamic)) bgfx::destroy(s.dynamic);
		}
		for (auto& idx : indices)
			if (bgfx::isValid(idx.handle)) bgfx::destroy(idx.handle);
	}
	void buffers(Reader& r, bool compact, bool fixed, bool reducedPrecision, Reader* generated, bool spatialEncoding = false) {
		spatial = spatialEncoding;
		reduced = reducedPrecision;
		quantized = fixed;
		packed = compact;
		check(indices.empty(), "Duplicate geometry");
		size_t budget = 512u << 20;
		indices.resize(r.limit(65535) + 1);
		for (U i = 1; i < indices.size(); ++i) {
			auto data = r.blob();
			check(data.left && data.left % 2 == 0 && data.left <= budget, "Invalid index buffer");
			budget -= data.left;
			auto& idx = indices[i];
			idx.count = U(data.left / 2);
			Bytes decoded;
			if (packed || quantized) {
				unpackPlanes<uint16_t>(decoded, data.p, idx.count, 2, true);
				data.p = decoded.data();
			}
			for (U j = 0; j < idx.count; ++j) {
				uint16_t value;
				std::memcpy(&value, data.p + 2 * j, 2);
				idx.largest = std::max(idx.largest, U(value));
			}
			idx.handle = bgfx::createIndexBuffer(bgfx::copy(data.p, U(data.left)));
			check(bgfx::isValid(idx.handle), "Cannot create index buffer");
		}
		streams.resize(r.limit(65535) + 1);
		// Optional, load-time vertex overrides precede procedural instances.
		// Existing materials, index order, skin and animation patches are retained.
		std::vector<Reader> replacements;
		if (spatial && generated && generated->left >= 4 && !std::memcmp(generated->p, "VTX1", 4)) {
			generated->take(4);
			replacements.resize(streams.size());
			for (U n = generated->limit(U(streams.size() - 1)); n; --n) {
				U id = generated->limit(U(streams.size() - 1));
				check(id && !replacements[id].left, "Invalid replacement vertex ID");
				replacements[id] = generated->blob();
				check(replacements[id].left, "Empty replacement vertex stream");
			}
		}
		for (U i = 1; i < streams.size(); ++i)
			loadStream(r, i, budget, generated, replacements.empty() ? Reader{} : replacements[i]);
		meshes.resize(r.limit(65535) + 1);
		for (U i = 1; i < meshes.size(); ++i) {
			auto& m = meshes[i];
			m = {r.word(), r.word(), r.word()};
			check(m.vertex && indices.at(m.indices).largest < streams.at(m.vertex).count, "Vertex index out of bounds");
			U stride = streams.at(m.instance).stride;
			check(!m.instance || stride == 64 || stride == 80, "Invalid instance stream");
		}
	}
	void update(Reader& r, Bytes& scratch) {
		const auto& fields = patches.at(r.word());
		auto data = r.fixedBlob(scratch, packed ? 1.f / 32768 : 0);
		check(!fields.empty(), "Unknown patch");
		for (const auto& field : fields) {
			auto& s = streams[field.stream];
			check(data.left == size_t(field.size) * s.count, "Invalid vertex patch");
			if (field.size == s.stride)
				std::memcpy(s.bytes.data(), data.p, data.left);
			else
				for (U i = 0; i < s.count; ++i)
					std::memcpy(s.bytes.data() + i * s.stride + field.offset, data.p + i * field.size, field.size);
			s.dirty = true;
		}
	}
	uint64_t draw(Reader& r) {
		U id = r.word(), mode = r.limit(2), off = r.word(), count = r.word(), indexed = r.limit(1), instances = r.word();
		check(id && count && instances && uint64_t(count) * instances <= 100000000, "Invalid draw range");
		const auto& m = meshes.at(id);
		auto& v = streams[m.vertex];
		auto& inst = streams[m.instance];
		check(m.instance ? instances <= inst.count : instances == 1, "Invalid instance count");
		if (indexed) {
			const auto& src = indices[m.indices];
			check(off <= src.count && count <= src.count - off, "Invalid index range");
			bgfx::setIndexBuffer(src.handle, off, count);
		} else
			check(off <= v.count && count <= v.count - off, "Invalid vertex range");
		v.flush();
		U start = indexed ? 0 : off, length = indexed ? v.count : count;
		if (bgfx::isValid(v.fixed))
			bgfx::setVertexBuffer(0, v.fixed, start, length);
		else
			bgfx::setVertexBuffer(0, v.dynamic, start, length);
		if (m.instance) {
			inst.flush();
			if (bgfx::isValid(inst.fixed))
				bgfx::setInstanceDataBuffer(inst.fixed, 0, instances);
			else
				bgfx::setInstanceDataBuffer(inst.dynamic, 0, instances);
		}
		return mode == 2 ? BGFX_STATE_PT_POINTS : mode == 1 ? BGFX_STATE_PT_LINES
															: 0;
	}
};
} // namespace Dora::Gpu
