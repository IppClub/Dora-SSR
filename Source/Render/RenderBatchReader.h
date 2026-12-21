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

#include "3rdParty/Zip/miniz.h"
#include <cstdint>
#include <cstring>
#include <stdexcept>
#include <vector>

namespace Dora::Gpu {
using Bytes = std::vector<uint8_t>;
using U = uint32_t;
inline void check(bool ok, const char* message) {
	if (!ok)
		throw std::runtime_error(message);
}
struct AssetStream;
struct Reader {
	const uint8_t* p;
	size_t left;
	AssetStream* stream = nullptr;
	const uint8_t* take(size_t n);
	U word() {
		U n;
		std::memcpy(&n, take(4), 4);
		return n;
	}
	U limit(U max) {
		auto n = word();
		check(n <= max, "Batch value out of range");
		return n;
	}
	Reader blob() {
		size_t n = limit(128u << 20);
		return {take((n + 3) & ~size_t(3)), n};
	}
};
struct Chunk {
	U length;
	Reader encoded;
	void expand(Bytes& bytes) const {
		size_t start = bytes.size();
		bytes.resize(start + length);
		if (length == 0)
			return;
		check(tinfl_decompress_mem_to_mem(bytes.data() + start, length, encoded.p, encoded.left, 0) == length,
			"Invalid batch compression");
	}
};
// Records may cross deflate blocks. Pointers into the current window
// are consumed or copied before reading the next record.
struct AssetStream {
	Reader file;
	Bytes block;
	size_t budget = 768u << 20;
	explicit AssetStream(Reader r)
		: file(r) { }
	void refill(Reader& r, size_t need) {
		if (r.left)
			std::memmove(block.data(), r.p, r.left);
		block.resize(r.left);
		while (block.size() < need) {
			Chunk c{file.limit(128u << 20), file.blob()};
			check(c.length <= budget, "Assets too large");
			budget -= c.length;
			c.expand(block);
		}
		r.p = block.data();
		r.left = block.size();
	}
};
inline const uint8_t* Reader::take(size_t n) {
	if (n > left && stream)
		stream->refill(*this, n);
	check(n <= left, "Truncated render batch");
	auto result = p;
	p += n;
	left -= n;
	return result;
}
} // namespace Dora::Gpu
