#pragma once

#include <initializer_list>
#include <string>
#include <string_view>

namespace Dora {
// Only a public HTTPS repository URL is accepted. Decode the query value once;
// neither shell arguments nor arbitrary query fields reach Git.
inline std::string projectRepository(std::string_view link) {
	constexpr std::string_view prefix = "dora-ssr://open";
	if (link.size() > 2048 || link.substr(0, prefix.size()) != prefix) return {};
	link.remove_prefix(prefix.size());
	if (!link.empty() && link.front() == '/') link.remove_prefix(1);
	constexpr std::string_view query = "?repo=";
	if (link.substr(0, query.size()) != query) return {};
	link.remove_prefix(query.size());
	std::string_view commit;
	auto separator = link.find('&');
	if (separator != std::string_view::npos) {
		auto field = link.substr(separator + 1);
		if (field.substr(0, 7) != "commit=") return {};
		commit = field.substr(7);
		if (commit.empty()) return {};
		link = link.substr(0, separator);
	}
	std::string url;
	auto hex = [](char c) -> int {
		if (c >= '0' && c <= '9') return c - '0';
		if (c >= 'A' && c <= 'F') return c - 'A' + 10;
		if (c >= 'a' && c <= 'f') return c - 'a' + 10;
		return -1;
	};
	for (size_t i = 0; i < link.size(); ++i) {
		char c = link[i];
		if (c == '%') {
			if (i + 2 >= link.size()) return {};
			int a = hex(link[i + 1]), b = hex(link[i + 2]);
			if (a < 0 || b < 0) return {};
			c = static_cast<char>(a * 16 + b); i += 2;
		}
		if (static_cast<unsigned char>(c) <= 32 || static_cast<unsigned char>(c) >= 127) return {};
		url += c;
	}
	constexpr std::string_view https = "https://";
	if (url.compare(0, https.size(), https) != 0) return {};
	if (url.back() == '/') url.pop_back();
	auto slash = url.find('/', https.size());
	if (slash == std::string::npos) return {};
	const auto host = url.substr(https.size(), slash - https.size());
	if (host != "github.com" && host != "atomgit.com" && host != "gitee.com" && host != "gitcode.com") return {};
	auto next = url.find('/', slash + 1);
	if (next == std::string::npos) return {};
	std::string revision;
	auto suffix = url.find('/', next + 1);
	if (suffix != std::string::npos) {
		if (!commit.empty()) return {};
		auto path = std::string_view(url).substr(suffix);
		if (path.substr(0, 3) == "/-/") path.remove_prefix(2);
		if (path.substr(0, 8) == "/commit/") path.remove_prefix(8);
		else if (path.substr(0, 6) == "/tree/") path.remove_prefix(6);
		else return {};
		if (path.empty()) return {};
		commit = path;
	}
	if (!commit.empty()) {
		if (commit.size() != 40) return {};
		for (char c : commit) {
			if (hex(c) < 0) return {};
			revision += c >= 'A' && c <= 'F' ? static_cast<char>(c - 'A' + 'a') : c;
		}
	}
	if (suffix != std::string::npos) url.resize(suffix);
	if (url.size() >= 4 && url.compare(url.size() - 4, 4, ".git") == 0) url.resize(url.size() - 4);
	for (auto part : {url.substr(slash + 1, next - slash - 1), url.substr(next + 1)}) {
		if (part.empty() || part == "." || part == "..") return {};
		for (char c : part) if (!((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_' || c == '-' || c == '.')) return {};
	}
	return revision.empty() ? url : url + "/commit/" + revision;
}
} // namespace Dora
