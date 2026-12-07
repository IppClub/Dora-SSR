#include <bimg/decode.h>
#include <bx/allocator.h>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

static void check(bool condition, const char* message) {
	if (!condition) {
		std::fprintf(stderr, "FAIL: %s\n", message);
		std::exit(1);
	}
}

struct FailingAllocator : bx::AllocatorI {
	void* realloc(void*, size_t, size_t, const char*, uint32_t) override { return nullptr; }
};

int main(int argc, char** argv) {
	check(argc == 2, "pass the fixture directory");
	bx::DefaultAllocator allocator;
	const uint8_t expected[] = {255, 0, 0, 255, 0, 255, 0, 128, 0, 0, 255, 64, 255, 255, 0, 255};
	for (const char* name : {"lossless.webp", "lossy.webp", "control.png", "control.jpg", "webp-as-png.png",
			 "animation.webp", "truncated.webp", "invalid.webp"}) {
		std::ifstream stream(std::string(argv[1]) + "/" + name, std::ios::binary);
		check(bool(stream), "fixture exists");
		std::vector<uint8_t> data((std::istreambuf_iterator<char>(stream)), std::istreambuf_iterator<char>());
		auto image = bimg::imageParse(&allocator, data.data(), uint32_t(data.size()), bimg::TextureFormat::RGBA8);
		const std::string file(name);
		if (file == "animation.webp" || file == "truncated.webp" || file == "invalid.webp") {
			check(image == nullptr, name);
		} else {
			check(image != nullptr, name);
			const bool lossy = file == "lossy.webp" || file == "control.jpg";
			check(image->m_width == (lossy ? 16 : 4) && image->m_height == (lossy ? 16 : 4), "dimensions");
			const auto pixels = static_cast<const uint8_t*>(image->m_data);
			for (uint32_t i = 0; i < image->m_size; ++i) {
				const int value = lossy ? (i % 4 == 3 ? 255 : 80 + int(i % 4) * 40)
										: expected[((i / 16 + i / 4) % 4) * 4 + i % 4];
				check(std::abs(int(pixels[i]) - value) <= (lossy ? 5 : 0), "RGBA pixels including partial alpha");
			}
			bimg::imageFree(image);
		}
		if (file == "lossless.webp") {
			FailingAllocator failing;
			check(bimg::imageParse(&failing, data.data(), uint32_t(data.size())) == nullptr, "allocation failure");
		}
		std::printf("PASS %s\n", name);
	}
}
