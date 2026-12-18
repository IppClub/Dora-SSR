#include "Cache/QrImage.h"
#include "3rdParty/quirc/quirc.h"
#include <cstring>
#include <memory>

namespace Dora {
std::string decodeQr(const std::string& bytes, int w, int h) {
	if (w <= 0 || h <= 0 || w > 2048 || h > 2048 || w * h > 2097152) return {};
	const size_t count = static_cast<size_t>(w) * h;
	if (bytes.size() != count && bytes.size() != count * 4) return {};
	std::unique_ptr<quirc, decltype(&quirc_destroy)> qr(quirc_new(), quirc_destroy);
	if (!qr || quirc_resize(qr.get(), w, h) < 0) return {};
	auto gray = quirc_begin(qr.get(), nullptr, nullptr);
	if (bytes.size() == count) {
		std::memcpy(gray, bytes.data(), count);
	} else {
		auto src = reinterpret_cast<const unsigned char*>(bytes.data());
		for (size_t i = 0; i < count; ++i, src += 4)
			gray[i] = (77 * src[0] + 150 * src[1] + 29 * src[2]) >> 8;
	}
	quirc_end(qr.get());
	for (int i=0;i<quirc_count(qr.get());++i) {
		quirc_code code; quirc_data data;
		quirc_extract(qr.get(), i, &code);
		auto result = quirc_decode(&code, &data);
		if (result == QUIRC_ERROR_DATA_ECC) {
			quirc_flip(&code);
			result = quirc_decode(&code, &data);
		}
		if (result == QUIRC_SUCCESS) return {reinterpret_cast<const char*>(data.payload),static_cast<size_t>(data.payload_len)};
	}
	return {};
}
}
