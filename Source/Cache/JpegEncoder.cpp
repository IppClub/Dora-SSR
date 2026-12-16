#include "Cache/JpegEncoder.h"
#define STBI_WRITE_NO_STDIO
#define STB_IMAGE_WRITE_STATIC
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "3rdParty/stb/stb_image_write.h"

namespace Dora {
std::string encodeJpeg(const std::string& bytes, int w, int h) {
	if (w <= 0 || h <= 0 || w > 2048 || h > 2048 || bytes.size() != static_cast<size_t>(w) * h * 4) return {};
	std::string result;
	auto append = [](void* context, void* data, int size) {
		static_cast<std::string*>(context)->append(static_cast<const char*>(data), size);
	};
	if (!stbi_write_jpg_to_func(append, &result, w, h, 4, bytes.data(), 85)) return {};
	return result;
}
}
