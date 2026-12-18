/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Cache/TextureCache.h"

#include "Basic/Content.h"
#include "Common/Async.h"
#include "bimg/decode.h"
#include "bx/pixelformat.h"
#include "bx/error.h"

NS_DORA_BEGIN

uint64_t Texture2D::_storageSize = 0;
uint32_t Texture2D::_count = 0;

Texture2D* Texture2D::fromRgba(const char* bytes, size_t size, uint16_t w, uint16_t h) {
	if (!bytes || !w || !h || size > UINT32_MAX || size != static_cast<uint64_t>(w) * h * 4) return nullptr;
	constexpr auto format = bgfx::TextureFormat::RGBA8;
	constexpr uint64_t flags = BGFX_SAMPLER_U_CLAMP | BGFX_SAMPLER_V_CLAMP;
	bgfx::TextureInfo info;
	bgfx::calcTextureSize(info, w, h, 1, false, false, 1, format);
	// Passing initial data to bgfx would make this texture immutable.
	auto handle = bgfx::createTexture2D(w, h, false, 1, format, flags);
	if (!bgfx::isValid(handle)) return nullptr;
	auto texture = Texture2D::create(handle, info, flags);
	texture->_mutableRgba = true;
	texture->update(bytes, size);
	return texture;
}

bool Texture2D::update(const char* bytes, size_t size) {
	if (!_mutableRgba || !bytes || size != _info.storageSize) return false;
	bgfx::updateTexture2D(_handle, 0, 0, 0, 0, _info.width, _info.height, bgfx::copy(bytes, _info.storageSize));
	return true;
}

Texture2D::Texture2D(bgfx::TextureHandle handle, const bgfx::TextureInfo& info, uint64_t flags)
	: _handle(handle)
	, _info(info)
	, _flags(flags) {
	_count++;
	_storageSize += info.storageSize;
}

Texture2D::~Texture2D() {
	_storageSize -= _info.storageSize;
	_count--;
	if (bgfx::isValid(_handle)) {
		bgfx::destroy(_handle);
		_handle = BGFX_INVALID_HANDLE;
	}
}

uint32_t Texture2D::getCount() {
	return _count;
}

uint64_t Texture2D::getStorageSize() {
	return _storageSize;
}

bgfx::TextureHandle Texture2D::getHandle() const noexcept {
	return _handle;
}

int Texture2D::getWidth() const noexcept {
	return s_cast<int>(_info.width);
}

int Texture2D::getHeight() const noexcept {
	return s_cast<int>(_info.height);
}

const bgfx::TextureInfo& Texture2D::getInfo() const noexcept {
	return _info;
}

TextureFilter Texture2D::getFilter() const noexcept {
	if ((_flags & (BGFX_SAMPLER_MIN_POINT | BGFX_SAMPLER_MAG_POINT)) != 0) {
		return TextureFilter::Point;
	}
	return TextureFilter::Anisotropic;
}

TextureWrap Texture2D::getUWrap() const noexcept {
	if ((_flags & BGFX_SAMPLER_U_CLAMP) != 0) {
		return TextureWrap::Clamp;
	} else if ((_flags & BGFX_SAMPLER_U_BORDER) != 0) {
		return TextureWrap::Border;
	}
	return TextureWrap::Mirror;
}

TextureWrap Texture2D::getVWrap() const noexcept {
	if ((_flags & BGFX_SAMPLER_V_CLAMP) != 0) {
		return TextureWrap::Clamp;
	} else if ((_flags & BGFX_SAMPLER_V_BORDER) != 0) {
		return TextureWrap::Border;
	}
	return TextureWrap::Mirror;
}

uint64_t Texture2D::getFlags() const noexcept {
	return _flags;
}

Texture2D* TextureCache::update(String name, Texture2D* texture) {
	std::string fullPath = SharedContent.getFullPath(name);
	_textures[fullPath] = texture;
	return texture;
}

Texture2D* TextureCache::get(String filename) {
	std::string fullPath = SharedContent.getFullPath(filename);
	auto it = _textures.find(fullPath);
	if (it != _textures.end()) {
		return it->second;
	}
	return nullptr;
}

static void releaseImage(void* _ptr, void* _userData) {
	DORA_UNUSED_PARAM(_ptr);
	bimg::ImageContainer* imageContainer = s_cast<bimg::ImageContainer*>(_userData);
	bimg::imageFree(imageContainer);
}

static Texture2D* createTexture(bx::AllocatorI* allocator, bimg::ImageContainer* image, String filename, LoadError* error = nullptr) {
	if (!image) {
		if (error) *error = makeLoadError("IMAGE_DECODE_FAILED", "decode", "Image data could not be decoded");
		return nullptr;
	}
	bimg::ImageContainer* dstImage = image;
	bool isPNG = Path::getExt(filename) == "png"_slice;
	if (isPNG) {
		if (image->m_format == bimg::TextureFormat::RG8) {
			dstImage = bimg::imageAlloc(allocator, bimg::TextureFormat::RGBA8, uint16_t(image->m_width), uint16_t(image->m_height), uint16_t(image->m_depth), image->m_numLayers, image->m_cubeMap, false);
			if (!dstImage) {
				bimg::imageFree(image);
				if (error) *error = makeLoadError("IMAGE_CONVERSION_FAILED", "decode", "Image could not be converted to RGBA8");
				return nullptr;
			}
			auto unpack = [](float* dst, const void* src) {
				const uint8_t* _src = (const uint8_t*)src;
				dst[0] = dst[1] = dst[2] = bx::fromUnorm(_src[0], 255.0f);
				dst[3] = bx::fromUnorm(_src[1], 255.0f);
			};
			const auto srcbpp = 16;
			const auto dstbpp = 32;
			bimg::imageConvert(dstImage->m_data, dstbpp, bx::packRgba8,
				image->m_data, srcbpp, unpack,
				image->m_width, image->m_height, image->m_depth,
				image->m_width * (srcbpp / 8), image->m_width * (dstbpp / 8));
			bimg::imageFree(image);
		} else if (image->m_format != bimg::TextureFormat::RGBA8) {
			dstImage = bimg::imageConvert(allocator, bimg::TextureFormat::RGBA8, *image, false);
			bimg::imageFree(image);
		}
	}
	if (!dstImage) {
		if (error) *error = makeLoadError("IMAGE_CONVERSION_FAILED", "decode", "Image could not be converted to RGBA8");
		return nullptr;
	}
	uint64_t flags = BGFX_SAMPLER_U_CLAMP | BGFX_SAMPLER_V_CLAMP;
	if (dstImage->m_width == 0 || dstImage->m_height == 0
		|| dstImage->m_width > bgfx::getCaps()->limits.maxTextureSize
		|| dstImage->m_height > bgfx::getCaps()->limits.maxTextureSize
		|| !bgfx::isTextureValid(0, false, dstImage->m_numLayers, s_cast<bgfx::TextureFormat::Enum>(dstImage->m_format), flags)) {
		bimg::imageFree(dstImage);
		if (error) *error = makeLoadError("TEXTURE_UNSUPPORTED", "upload", "Texture dimensions or format are not supported by the renderer");
		return nullptr;
	}
	bgfx::TextureInfo info;
	bgfx::calcTextureSize(info,
		s_cast<uint16_t>(dstImage->m_width),
		s_cast<uint16_t>(dstImage->m_height),
		s_cast<uint16_t>(dstImage->m_depth),
		dstImage->m_cubeMap,
		dstImage->m_numMips > 1,
		dstImage->m_numLayers,
		s_cast<bgfx::TextureFormat::Enum>(dstImage->m_format));
	const bgfx::Memory* mem = bgfx::makeRef(
		dstImage->m_data, dstImage->m_size,
		releaseImage, dstImage);
	bgfx::TextureHandle handle = bgfx::createTexture2D(
		s_cast<uint16_t>(dstImage->m_width),
		s_cast<uint16_t>(dstImage->m_height),
		dstImage->m_numMips > 1,
		dstImage->m_numLayers,
		s_cast<bgfx::TextureFormat::Enum>(dstImage->m_format),
		flags,
		mem);
	if (!bgfx::isValid(handle)) {
		if (error) *error = makeLoadError("GPU_UPLOAD_FAILED", "upload", "GPU texture creation returned an invalid handle");
		return nullptr;
	}
	Texture2D* texture = Texture2D::create(handle, info, flags);
	return texture;
}

Texture2D* TextureCache::update(String filename, const uint8_t* data, int64_t size) {
	AssertUnless(data && size > 0, "add invalid data to texture cache.");
	auto image = bimg::imageParse(&_allocator, data, s_cast<uint32_t>(size));
	if (auto texture = createTexture(&_allocator, image, filename)) {
		std::string fullPath = SharedContent.getFullPath(filename);
		_textures[fullPath] = texture;
		return texture;
	}
	Error("texture format \"{}\" is not supported for \"{}\".", Path::getExt(filename.toString()), filename.toString());
	return nullptr;
}

Texture2D* TextureCache::load(String filename) {
	std::string fullPath = SharedContent.getFullPath(filename);
	auto it = _textures.find(fullPath);
	if (it != _textures.end()) {
		return it->second;
	}
	auto data = SharedContent.load(filename);
	if (data.second == 0) {
		Error("failed to load texture \"{}\"", filename.toString());
		return nullptr;
	}
	return update(filename, data.first.get(), data.second);
}

// Decode a network PNG off the logic thread. Enforce dimensions before decoding.
void TextureCache::decodeAsync(std::string bytes, const std::function<void(Texture2D*)>& handler) {
	SharedAsyncThread.run([this, bytes = std::move(bytes)] {
		bimg::ImageContainer* image = nullptr;
		if (bytes.size() >= 33 && bytes.size() <= (8u << 20)
			&& std::memcmp(bytes.data(), "\x89PNG\r\n\x1a\n\0\0\0\rIHDR", 16) == 0) {
			auto dimension = [&](size_t offset) {
				uint32_t n = 0;
				for (size_t i = offset; i < offset + 4; ++i) n = (n << 8) | static_cast<uint8_t>(bytes[i]);
				return n;
			};
			auto width = dimension(16), height = dimension(20);
			if (width && height && width <= 4096 && height <= 4096 && width * height <= 4194304)
				image = bimg::imageParse(&_allocator, bytes.data(), static_cast<uint32_t>(bytes.size()));
		}
		return Values::alloc(image);
	}, [this, handler](Own<Values> result) {
		bimg::ImageContainer* image;
		result->get(image);
		handler(createTexture(&_allocator, image, "memory.png"_slice));
	});
}

void TextureCache::loadAsync(String filename, const std::function<void(Texture2D*)>& handler) {
	loadAsyncWithDiagnostic(filename, [handler](Texture2D* texture, LoadError) {
		handler(texture);
	});
}

void TextureCache::loadAsyncWithDiagnostic(String filename, const std::function<void(Texture2D*, LoadError)>& handler) {
	std::string fullPath = SharedContent.getFullPath(filename);
	auto it = _textures.find(fullPath);
	if (it != _textures.end()) {
		handler(it->second, {});
		return;
	}
	std::string file(filename.toString());
	SharedContent.loadAsyncUnsafe(fullPath, [this, file, handler](uint8_t* data, int64_t size, std::string readError) {
		if (!data) {
			Error("failed to read file data from \"{}\".", file);
			auto cause = makeLoadError("RESOURCE_READ_FAILED", "read", std::move(readError));
			handler(nullptr, makeLoadError("TEXTURE_LOAD_FAILED", "load", "Could not load texture", std::move(cause)));
			return;
		}
		SharedAsyncThread.run(
			[this, data, size]() {
				bx::Error parseError;
				bimg::ImageContainer* imageContainer = bimg::imageParse(&_allocator, data, s_cast<uint32_t>(size), bimg::TextureFormat::Count, &parseError);
				std::string message;
				if (!parseError.isOk()) message.assign(parseError.getMessage().getCPtr(), parseError.getMessage().getLength());
				delete[] data;
				return Values::alloc(imageContainer, std::move(message));
			},
			[this, file, handler](Own<Values> result) {
				bimg::ImageContainer* imageContainer;
				std::string parseMessage;
				result->get(imageContainer, parseMessage);
				LoadError error;
				if (Texture2D* texture = createTexture(&_allocator, imageContainer, file, &error)) {
					std::string fullPath = SharedContent.getFullPath(file);
					_textures[fullPath] = texture;
					handler(texture, {});
				} else {
					if (error->code == "IMAGE_DECODE_FAILED" && !parseMessage.empty()) {
						error = makeLoadError(error->code, error->stage, std::move(parseMessage));
					}
					Error("failed to load texture \"{}\": {}", file, error->message);
					handler(nullptr, makeLoadError("TEXTURE_LOAD_FAILED", "load", "Could not load texture", std::move(error)));
				}
			});
	});
}

bool TextureCache::unload(Texture2D* texture) {
	for (auto it = _textures.begin(); it != _textures.end(); ++it) {
		if (it->second == texture) {
			_textures.erase(it);
			return true;
		}
	}
	return false;
}

bool TextureCache::unload(String filename) {
	std::string fullPath = SharedContent.getFullPath(filename);
	auto it = _textures.find(fullPath);
	if (it != _textures.end()) {
		_textures.erase(it);
		return true;
	}
	return false;
}

bool TextureCache::unload() {
	if (_textures.empty()) {
		return false;
	}
	_textures.clear();
	return true;
}

void TextureCache::removeUnused() {
	std::vector<StringMap<Ref<Texture2D>>::iterator> targets;
	for (auto it = _textures.begin(); it != _textures.end(); ++it) {
		if (it->second->isSingleReferenced()) {
			targets.push_back(it);
		}
	}
	for (const auto& it : targets) {
		_textures.erase(it);
	}
}

NS_DORA_END
