/* SPDX-License-Identifier: MIT */
#pragma once

#include "Basic/GamePackage.h"
#include <algorithm>
#include <cctype>
#include <vector>

extern "C" size_t dora_web_subset_font(uint8_t* font, size_t length, const uint8_t* text, size_t size);

namespace Dora::GamePackage {

// The ranges come from the Emscripten file packager. Only rewrite verified
// built-in fonts, never user-provided fonts that happen to share their names.
class WebPlayerPackage {
public:
	using Allocator = rapidjson::Document::AllocatorType;
	explicit WebPlayerPackage(bool fullFont)
		: full(fullFont) { }

	void collect(std::string_view name, std::string_view bytes) {
		if (full) return;
		auto dot = name.rfind('.');
		std::string ext{dot == std::string_view::npos ? std::string_view{} : name.substr(dot)};
		std::transform(ext.begin(), ext.end(), ext.begin(), [](unsigned char c) {
			return static_cast<char>(std::tolower(c));
		});
		// XLSX stores dialogue in compressed XML, invisible to the UTF-8 scan.
		if (ext == ".xlsx" || ext == ".wasm" || ext == ".luac" || ext == ".zip" || ext == ".db" || ext == ".mo" || bytes.starts_with("\x1bLua")) {
			full = true;
			return;
		}
		// A file with an unfamiliar extension may still contain dialogue.
		if (bytes.substr(0, 8192).find('\0') == std::string_view::npos) {
			text.append(bytes);
			text.push_back('\n');
		}
	}

	template <class Hash>
	void prepare(std::string& data, const rapidjson::Value& ranges, Hash hash) {
		auto& alloc = config.GetAllocator();
		require(ranges.IsObject() && ranges.MemberCount() == 2, "Invalid Web Player font table");
		rapidjson::Value fonts(rapidjson::kObjectType);
		fonts.CopyFrom(ranges, alloc);
		// Preserve Lua library strings too. The file packager stores the
		// built-ins consecutively, so skip binary font ranges when scanning.
		std::vector<std::pair<size_t, size_t>> spans;
		for (auto it = fonts.MemberBegin(); it != fonts.MemberEnd(); ++it) {
			auto& entry = *it;
			auto& start = member(entry.value, "start");
			auto& end = member(entry.value, "end");
			require(start.IsUint() && end.IsUint() && start.GetUint() < end.GetUint() && end.GetUint() <= data.size(), "Invalid Web font range");
			spans.emplace_back(start.GetUint(), end.GetUint());
		}
		std::sort(spans.begin(), spans.end());
		size_t pos = 0;
		for (auto [start, end] : spans) {
			require(start >= pos, "Overlapping Web fonts");
			text.append(data, pos, start - pos);
			pos = end;
		}
		text.append(data, pos);
		for (auto it = fonts.MemberBegin(); it != fonts.MemberEnd(); ++it) {
			auto& entry = *it;
			auto& face = entry.value;
			const auto start = face["start"].GetUint();
			const size_t size = face["end"].GetUint() - start;
			auto bytes = std::string_view(data).substr(start, size);
			require(hash(bytes) == entry.name.GetString(), "Web font checksum mismatch");
			auto length = full ? size : dora_web_subset_font(reinterpret_cast<uint8_t*>(data.data() + start), size, reinterpret_cast<const uint8_t*>(text.data()), text.size());
			require(length > 0 && length <= size, "Invalid Web font length");
			face.AddMember("size", static_cast<uint64_t>(length), alloc);
			face.AddMember("sha256", stringValue(hash(bytes.substr(0, length)), alloc), alloc);
		}
		config.AddMember("fonts", fonts, alloc);
	}

	void record(const char* key, std::string_view url, std::string_view sha, size_t size, size_t packed, bool deflate = false) {
		auto& alloc = config.GetAllocator();
		rapidjson::Value file(rapidjson::kObjectType);
		file.AddMember("url", stringValue(url, alloc), alloc);
		file.AddMember("sha256", stringValue(sha, alloc), alloc);
		file.AddMember("size", static_cast<uint64_t>(size), alloc);
		file.AddMember("compressed", static_cast<uint64_t>(packed), alloc);
		if (deflate) file.AddMember("encoding", "deflate", alloc);
		config.AddMember(stringValue(key, alloc), file, alloc);
	}

	rapidjson::Document config{rapidjson::kObjectType};

private:
	static rapidjson::Value stringValue(std::string_view value, Allocator& allocator) {
		return rapidjson::Value(value.data(), static_cast<rapidjson::SizeType>(value.size()), allocator);
	}
	std::string text;
	bool full;
};

} // namespace Dora::GamePackage
