// SPDX-License-Identifier: MIT
// c++ -std=c++20 -ISource -ISource/3rdParty Projects/Web/test-web-font-policy.cpp -o /tmp/web-font-policy
#include "Basic/WebPlayerPackage.h"
#include <cassert>

static int subsetCalls;

// Check which text reaches the subsetter. Actual font coverage is tested by Cargo.
extern "C" size_t dora_web_subset_font(uint8_t*, size_t length, const uint8_t* text, size_t size) {
	std::string_view corpus(reinterpret_cast<const char*>(text), size);
	assert(corpus.find("剧情") != std::string_view::npos);
	assert(corpus.find("对白") != std::string_view::npos);
	++subsetCalls;
	return length;
}

static int countCalls(std::string_view asset) {
	Dora::GamePackage::WebPlayerPackage player(false);
	player.collect("story.yarn", "剧情");
	player.collect("chapter.md", "对白");
	player.collect(asset, std::string_view("PK\x03\x04\0", 5));
	std::string data = "AB";
	rapidjson::Document ranges;
	ranges.Parse(R"({"A":{"start":0,"end":1},"B":{"start":1,"end":2}})");
	subsetCalls = 0;
	player.prepare(data, ranges, [](std::string_view bytes) { return bytes; });
	return subsetCalls;
}

int main() {
	assert(countCalls("image.png") == 2);
	assert(countCalls("dialogue.xlsx") == 0);
	assert(countCalls("data/Story.XLSX") == 0);
}
