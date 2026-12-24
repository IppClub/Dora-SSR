/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Basic/Content.h"

#include "Basic/Application.h"
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
#include "Basic/WindowsGame.h"
#endif
#include "Common/Async.h"
#include "Event/Event.h"
#include "Render/VGRender.h"
#include "Other/utf8.h"

#if BX_PLATFORM_EMSCRIPTEN
#include "Web/WebAssetLoader.h"
#endif

#if BX_PLATFORM_LINUX
#include <limits.h>
#include <unistd.h>

#include "ghc/fs_impl.hpp"

#include "ghc/fs_fwd.hpp"
namespace fs = ghc::filesystem;
#elif BX_PLATFORM_WINDOWS
#include "ghc/fs_impl.hpp"

#include "ghc/fs_fwd.hpp"
namespace fs = ghc::filesystem;
#else
#include <filesystem>
namespace fs = std::filesystem;
#endif // BX_PLATFORM_LINUX

#include "ZipUtils.h"

#include "miniz.h"

#include "SDL.h"

#if BX_PLATFORM_WINDOWS
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#elif BX_PLATFORM_POSIX && !BX_PLATFORM_EMSCRIPTEN
#include <sys/stat.h>
#include <unistd.h>
#endif

#include <atomic>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <thread>

#define TINY_REGEX_IMPLEMENTATION
#include "tiny-regex-c/tiny_regex.h"

#define DORA_BINARY_CHECK_SIZE 8000

static void releaseFileData(void* _ptr, void* _userData) {
	DORA_UNUSED_PARAM(_userData);
	if (_ptr) {
		uint8_t* data = r_cast<uint8_t*>(_ptr);
		delete[] data;
	}
}

NS_DORA_BEGIN

#if BX_PLATFORM_ANDROID

bool Content::isAndroidAsset(String fullPath) const {
	return fullPath.left(_assetPath.length()) == _assetPath;
}

std::string Content::getAndroidAssetName(String fullPath) const {
	const auto& apkPath = SharedApplication.getAPKPath();
	fullPath.skip(apkPath.length() + 1);
	return fullPath.toString();
}

#endif // BX_PLATFORM_ANDROID

static std::mutex pathCacheMutex;

Content::~Content() {
#if BX_PLATFORM_EMSCRIPTEN
	Web::cancelAssetFetches();
#endif
}

static bool isBinaryData(const uint8_t* data, size_t size) {
	size_t n = size < DORA_BINARY_CHECK_SIZE ? size : DORA_BINARY_CHECK_SIZE;
	return memchr(data, 0, n) != nullptr;
}

static void trimTrailingSlashes(std::string& str) {
	const auto rootLength = fs::path(str).root_path().string().size();
	while (str.size() > rootLength && (str.back() == '\\' || str.back() == '/')) {
		str.pop_back();
	}
}

void Content::setAssetPath(String assetPath) {
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN
	std::error_code err;
	std::string fullPath = fs::absolute(assetPath.toString(), err).lexically_normal().string();
	if (err) {
		Issue("got invalid asset path \"{}\"", assetPath.toString());
	}
	if (fs::exists(fullPath, err)) {
		_assetPath = fullPath;
		trimTrailingSlashes(_assetPath);
	} else {
		Issue("got invalid asset path \"{}\"", assetPath.toString());
	}
#else
	Issue("changing asset path is not supported on platform \"{}\"", SharedApplication.getPlatform().toString());
#endif
}

const std::string& Content::getAssetPath() const noexcept {
	return _assetPath;
}

const std::string& Content::getAppPath() const noexcept {
	return _appPath;
}

void Content::setWritablePath(String writablePath) {
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX || BX_PLATFORM_ANDROID || BX_PLATFORM_EMSCRIPTEN
	if (_writablePath == writablePath) {
		return;
	}
	std::error_code err;
	std::string fullPath = fs::absolute(writablePath.toString(), err).lexically_normal().string();
	if (err) {
		Issue("got invalid writable path \"{}\"", writablePath.toString());
	}
	if (fs::exists(fullPath, err)) {
		_writablePath = fullPath;
		trimTrailingSlashes(_writablePath);
	} else {
		Issue("got invalid writable path \"{}\"", writablePath.toString());
	}
#else
	Issue("changing writable path is not supported on platform \"{}\"", SharedApplication.getPlatform().toString());
#endif
}

const std::string& Content::getWritablePath() const noexcept {
	return _writablePath;
}

Async* Content::getThread() const noexcept {
	return _thread;
}

std::pair<OwnArray<uint8_t>, size_t> Content::load(String filename) {
	int64_t size = 0;
	uint8_t* data = loadInMainUnsafe(filename, size);
	return {OwnArray<uint8_t>(data), s_cast<size_t>(size)};
}

std::string Content::loadStr(String filename) {
	return loadInMainUnsafe(filename);
}

bool Content::isInstalledAsset(const std::string& path, bool directory) {
#if BX_PLATFORM_WINDOWS
	const auto native = fs::u8path(path).wstring();
	const DWORD attributes = GetFileAttributesW(native.c_str());
	if (attributes == INVALID_FILE_ATTRIBUTES || (attributes & FILE_ATTRIBUTE_REPARSE_POINT)
		|| bool(attributes & FILE_ATTRIBUTE_DIRECTORY) != directory) return false;
	// A read-only attribute alone says nothing about directory permissions.
	// Probe access without creating, truncating or writing a file.
	constexpr DWORD share = FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE;
	constexpr DWORD flags = FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT;
	HANDLE file = CreateFileW(native.c_str(), GENERIC_READ, share, nullptr, OPEN_EXISTING, flags, nullptr);
	if (file == INVALID_HANDLE_VALUE) return false;
	const bool disk = GetFileType(file) == FILE_TYPE_DISK;
	CloseHandle(file);
	if (!disk) return false;
	file = CreateFileW(native.c_str(), directory ? FILE_ADD_FILE : FILE_WRITE_DATA, share, nullptr, OPEN_EXISTING, flags, nullptr);
	if (file == INVALID_HANDLE_VALUE) return GetLastError() == ERROR_ACCESS_DENIED;
	CloseHandle(file);
	return false;
#elif BX_PLATFORM_POSIX && !BX_PLATFORM_EMSCRIPTEN
	struct stat info;
	return lstat(path.c_str(), &info) == 0 && info.st_uid == 0
		&& !(info.st_mode & (S_IWGRP | S_IWOTH))
		&& (directory ? S_ISDIR(info.st_mode) : S_ISREG(info.st_mode))
		&& access(path.c_str(), directory ? R_OK | X_OK : R_OK) == 0
		&& access(path.c_str(), W_OK) != 0;
#else
	return false;
#endif
}

SDL_IOStream* Content::openReadFile(String filename) {
	if (filename.empty()) return nullptr;
	SDL_IOStream* io = nullptr;
	_thread->runInMainSync([&]() {
		auto resolved = getFullPathAndPackage(filename);
		if (resolved.zipFile || resolved.fullPath.empty()) return;
#if BX_PLATFORM_ANDROID
		if (isAndroidAsset(resolved.fullPath)) return;
#endif
		io = SDL_IOFromFile(resolved.fullPath.c_str(), "rb");
	});
	return io;
}

std::string Content::read(String filename, int64_t offset, int64_t length) {
	if (filename.empty() || offset < 0 || length <= 0) return {};
	std::string result;
	_thread->runInMainSync([&]() {
		auto resolved = getFullPathAndPackage(filename);
		if (resolved.zipFile) {
			result = resolved.zipFile->getFileDataRange(resolved.zipRelativePath, offset, length);
			return;
		}
#if BX_PLATFORM_ANDROID
		if (isAndroidAsset(resolved.fullPath)) {
			result = _apkFile->getFileDataRange(getAndroidAssetName(resolved.fullPath), offset, length);
			return;
		}
#endif
		if (resolved.fullPath.empty()) return;
		SDL_IOStream* io = SDL_IOFromFile(resolved.fullPath.c_str(), "rb");
		if (!io) return;
		DEFER(SDL_CloseIO(io));
		const auto size = SDL_GetIOSize(io);
		if (size < 0 || offset >= size || SDL_SeekIO(io, offset, SDL_IO_SEEK_SET) != offset) return;
		const auto count = s_cast<uint64_t>(std::min<int64_t>(length, size - offset));
		if (count > result.max_size()) return;
		result.resize(s_cast<size_t>(count));
		if (SDL_ReadIO(io, result.data(), result.size()) != result.size()) result.clear();
	});
	return result;
}

const bgfx::Memory* Content::loadBX(String filename) {
	int64_t size = 0;
	uint8_t* data = loadInMainUnsafe(filename, size);
	return bgfx::makeRef(data, (uint32_t)size, releaseFileData);
}

bool Content::copy(String src, String dst) {
	PROFILE("FileIO"_slice);
	bool result = false;
	_thread->runInMainSync([&]() {
		result = Content::copyUnsafe(src, dst);
	});
	return result;
}

bool Content::move(String src, String dst) {
	auto source = Content::getFullPathForWriting(src);
	auto target = Content::getFullPathForWriting(dst);
	if (source.empty() || target.empty()) return false;
	std::error_code err;
	fs::rename(source, target, err);
	if (!err) {
		return true;
	}
	bool isCrossDevice = err == std::errc::cross_device_link;
#if BX_PLATFORM_WINDOWS
	isCrossDevice = isCrossDevice || err.value() == ERROR_NOT_SAME_DEVICE;
#endif // BX_PLATFORM_WINDOWS
	if (!isCrossDevice) {
		Warn("failed to move file from \"{}\" to \"{}\" due to \"{}\", trying copy and remove fallback.", src.toString(), dst.toString(), err.message());
	}
	if (!Content::copyUnsafe(source, target)) {
		Warn("failed to copy file from \"{}\" to \"{}\" during move fallback.", src.toString(), dst.toString());
		return false;
	}
	if (!Content::remove(source)) {
		Warn("failed to remove file from \"{}\" after move fallback copy.", src.toString());
		return false;
	}
	return true;
}

bool Content::save(String filename, String content) {
	return save(filename, r_cast<const uint8_t*>(content.rawData()), s_cast<int64_t>(content.size()));
}

bool Content::save(String filename, const uint8_t* content, int64_t size) {
	PROFILE("FileIO"_slice);
	auto fullPath = Content::getFullPathForWriting(filename);
	if (fullPath.empty()) return false;
	SDL_IOStream* io = SDL_IOFromFile(fullPath.c_str(), "wb+");
	if (!io) return false;
	DEFER(SDL_CloseIO(io));
	if (size <= 0) return true;
	size_t written = SDL_WriteIO(io, content, size);
	bool success = written == size;
	if (!success) {
		Error("failed to write to file {}", fullPath);
	}
	return success;
}

bool Content::remove(String filename) {
	auto fullPathAndPackage = Content::getFullPathAndPackage(filename);
	if (fullPathAndPackage.zipFile) {
		Error("can not remove file \"{}\" from a zip package", filename.toString());
		return false;
	}
	auto fullPath = fullPathAndPackage.fullPath.empty() ? filename.toString() : fullPathAndPackage.fullPath;
	if (!Content::isFileExist(fullPath)) return false;
	std::error_code err;
	fs::remove_all(fullPath, err);
	WarnIf(err, "failed to remove files from \"{}\" due to \"{}\".", filename.toString(), err.message());
	return !err;
}

bool Content::createFolder(String folder) {
	auto target = Content::getFullPathForWriting(folder);
	if (target.empty()) return false;
	fs::path path = target;
	std::error_code err;
	bool result = fs::create_directories(path, err);
	WarnIf(err, "failed to create folder due to \"{}\".", err.message());
	return result;
}

std::list<std::string> Content::getDirs(String path) {
	return Content::getDirEntries(path, true);
}

std::list<std::string> Content::getFiles(String path) {
	return Content::getDirEntries(path, false);
}

std::list<std::string> Content::getAllFiles(String path) {
	std::string searchName = path.empty() ? _assetPath : path.toString();
	auto fullPathAndPackage = Content::getFullPathAndPackage(searchName);
	if (fullPathAndPackage.zipFile) {
		return fullPathAndPackage.zipFile->getAllFiles();
	}
	auto fullPath = fullPathAndPackage.fullPath.empty() ? searchName : fullPathAndPackage.fullPath;
#if BX_PLATFORM_ANDROID
	if (isAndroidAsset(fullPath)) {
		return _apkFile->getAllFiles(getAndroidAssetName(fullPath));
	}
#endif // BX_PLATFORM_ANDROID
	std::list<std::string> files;
	if (Content::isFileExist(fullPath)) {
		fs::path parentPath = fullPath;
		std::error_code err;
		for (const auto& item : fs::recursive_directory_iterator(parentPath, fs::directory_options::skip_permission_denied, err)) {
			bool isDir = item.is_directory(err);
			if (err) {
				Warn("failed to get entry of \"{}\" due to \"{}\".", item.path().string(), err.message());
				err.clear();
				continue;
			}
			if (!isDir) {
				files.push_back(item.path().lexically_relative(parentPath).string());
			}
		}
		ErrorIf(err, "failed to get entry of \"{}\" due to \"{}\".", fullPath, err.message());
	} else {
		Error("Content failed to get entry of \"{}\"", fullPath);
	}
	return files;
}

static std::string normalizeGlobPattern(String glob) {
	if (glob.empty()) return std::string();
	auto pattern = Slice(glob);
	pattern.trimSpace();
	if (pattern.empty()) return std::string();
	std::string normalized = pattern.toString();
	for (auto& ch : normalized) {
		if (ch == '\\') ch = '/';
	}
	return normalized;
}

struct GlobRule {
	std::string regex;
	bool matchPath = false;
	bool rootOnly = false;
	bool negated = false;
};

static std::string globToRegex(const std::string& glob) {
	if (glob.empty()) return std::string();
	std::string regex;
	regex.reserve(glob.size() * 4 + 2);
	regex.push_back('^');
	for (size_t i = 0; i < glob.size();) {
		char ch = glob[i];
		if (ch == '*') {
			bool isDoubleStar = (i + 1 < glob.size() && glob[i + 1] == '*');
			if (isDoubleStar) {
				bool hasSlashAfter = (i + 2 < glob.size() && glob[i + 2] == '/');
				if (hasSlashAfter) {
					regex.append(".*");
					i += 3;
				} else {
					regex.append(".*");
					i += 2;
				}
			} else {
				regex.append("[^/]*");
				i += 1;
			}
			continue;
		}
		if (ch == '?') {
			regex.append("[^/]");
			i += 1;
			continue;
		}
		if (ch == '[') {
			size_t end = glob.find(']', i + 1);
			if (end == std::string::npos) {
				regex.append("\\[");
				i += 1;
				continue;
			}
			regex.push_back('[');
			size_t j = i + 1;
			if (j < end && (glob[j] == '!' || glob[j] == '^')) {
				regex.push_back('^');
				j++;
			}
			for (; j < end; ++j) {
				char c = glob[j];
				if (c == '\\') c = '/';
				if (c == ']' || c == '\\') {
					regex.push_back('\\');
				}
				regex.push_back(c);
			}
			regex.push_back(']');
			i = end;
			i += 1;
			continue;
		}
		switch (ch) {
			case '.':
			case '^':
			case '$':
			case '+':
			case '(':
			case ')':
			case '{':
			case '}':
			case '|':
			case '\\':
				regex.push_back('\\');
				break;
			default:
				break;
		}
		regex.push_back(ch);
		i += 1;
	}
	regex.push_back('$');
	return regex;
}

static bool regexMatch(const std::string& regex, const std::string& text) {
	if (regex.empty()) return true;
	int matchLength = 0;
	return re_match(regex.c_str(), text.c_str(), &matchLength) >= 0;
}

static bool globPatternMatches(const std::string& regex, bool matchPath, const std::string& file) {
	if (regex.empty()) return true;
	std::string normalized = file;
	for (auto& ch : normalized) {
		if (ch == '\\') ch = '/';
	}
	auto filename = Path::getFilename(normalized);
	return regexMatch(regex, matchPath ? normalized : filename);
}

static std::vector<GlobRule> compileGlobRules(const std::vector<std::string>& globs) {
	std::vector<GlobRule> rules;
	rules.reserve(globs.size());
	for (const auto& rawGlob : globs) {
		auto glob = normalizeGlobPattern(Slice(rawGlob));
		if (glob.empty()) continue;
		GlobRule rule;
		if (glob.front() == '!') {
			rule.negated = true;
			glob.erase(glob.begin());
			if (glob.empty()) continue;
		}
		rule.matchPath = glob.find('/') != std::string::npos;
		rule.rootOnly = !rule.matchPath && glob.find("**") == std::string::npos;
		rule.regex = globToRegex(glob);
		if (rule.regex.empty()) continue;
		rules.push_back(std::move(rule));
	}
	return rules;
}

static bool globRuleMatches(const GlobRule& rule, const std::string& file) {
	std::string normalized = file;
	for (auto& ch : normalized) {
		if (ch == '\\') ch = '/';
	}
	// For patterns like "*.yue", only match files directly under root path.
	if (rule.rootOnly && normalized.find('/') != std::string::npos) return false;
	return globPatternMatches(rule.regex, rule.matchPath, normalized);
}

static std::unordered_map<std::string, int> normalizeExtensionLevels(std::unordered_map<std::string, int>&& extensionLevels) {
	std::unordered_map<std::string, int> result;
	if (extensionLevels.empty()) return result;
	result.reserve(extensionLevels.size());
	for (const auto& item : extensionLevels) {
		auto ext = Slice(item.first);
		if (!ext.empty() && ext.front() == '.') ext.skip(1);
		if (!ext.empty()) result[ext.toLower()] = item.second;
	}
	return result;
}

static bool matchGlobRules(const std::vector<GlobRule>& rules, const std::string& file) {
	if (rules.empty()) return true;
	bool hasPositiveRule = false;
	for (const auto& rule : rules) {
		if (!rule.negated) {
			hasPositiveRule = true;
			break;
		}
	}
	bool matched = !hasPositiveRule;
	for (const auto& rule : rules) {
		if (globRuleMatches(rule, file)) {
			matched = !rule.negated;
		}
	}
	return matched;
}

static bool shouldSkipDirectoryByNegatedRules(const std::vector<GlobRule>& rules, const std::string& relativeDir) {
	if (rules.empty()) return false;
	std::string normalized = relativeDir;
	for (auto& ch : normalized) {
		if (ch == '\\') ch = '/';
	}
	std::string normalizedWithSlash = normalized;
	if (!normalizedWithSlash.empty() && normalizedWithSlash.back() != '/') {
		normalizedWithSlash.push_back('/');
	}
	for (const auto& rule : rules) {
		if (!rule.negated) continue;
		if (rule.rootOnly) continue;
		if (globPatternMatches(rule.regex, rule.matchPath, normalized)) return true;
		if (globPatternMatches(rule.regex, rule.matchPath, normalizedWithSlash)) return true;
	}
	return false;
}

static std::list<std::string> filterFilesByExtensionLevels(std::list<std::string>&& files, const std::unordered_map<std::string, int>& extensionLevels) {
	if (extensionLevels.empty()) return std::move(files);
	std::unordered_map<std::string, std::pair<int, std::list<std::string>::iterator>> bestEntries;
	for (auto it = files.begin(); it != files.end();) {
		auto current = it++;
		auto ext = Path::getExt(*current);
		int level = 0;
		auto levelIt = extensionLevels.find(ext);
		if (levelIt != extensionLevels.end()) {
			level = levelIt->second;
		}
		auto basePath = fs::path(*current).replace_extension().string();
		auto bestIt = bestEntries.find(basePath);
		if (bestIt == bestEntries.end()) {
			bestEntries.emplace(basePath, std::make_pair(level, current));
			continue;
		}
		if (level > bestIt->second.first) {
			files.erase(bestIt->second.second);
			bestIt->second = std::make_pair(level, current);
		} else {
			files.erase(current);
		}
	}
	return files;
}

static std::list<std::string> filterFilesByGlob(std::list<std::string>&& files, const std::vector<GlobRule>& rules) {
	if (rules.empty()) return std::move(files);
	std::list<std::string> filtered;
	for (const auto& file : files) {
		if (matchGlobRules(rules, file)) filtered.push_back(file);
	}
	return filtered;
}

std::list<std::string> Content::glob(String path, std::vector<std::string>&& globs, std::unordered_map<std::string, int>&& extensionLevels, bool followSymlinks) {
	std::string searchName = path.empty() ? _assetPath : path.toString();
	auto globRules = compileGlobRules(globs);
	auto normalizedExtensionLevels = normalizeExtensionLevels(std::move(extensionLevels));
	auto fullPathAndPackage = Content::getFullPathAndPackage(searchName);
	if (fullPathAndPackage.zipFile) {
		auto files = filterFilesByExtensionLevels(fullPathAndPackage.zipFile->getAllFiles(), normalizedExtensionLevels);
		return filterFilesByGlob(std::move(files), globRules);
	}
	auto fullPath = fullPathAndPackage.fullPath.empty() ? searchName : fullPathAndPackage.fullPath;
#if BX_PLATFORM_ANDROID
	if (isAndroidAsset(fullPath)) {
		auto files = filterFilesByExtensionLevels(_apkFile->getAllFiles(getAndroidAssetName(fullPath)), normalizedExtensionLevels);
		return filterFilesByGlob(std::move(files), globRules);
	}
#endif // BX_PLATFORM_ANDROID
	std::list<std::string> files;
	if (Content::isFileExist(fullPath)) {
		fs::path parentPath = fullPath;
		std::error_code err;
		auto isSkippedLink = [followSymlinks](const fs::directory_entry& item) {
			std::error_code error;
			return !followSymlinks && (item.is_symlink(error) || error);
		};
		std::vector<fs::path> dirStack;
		dirStack.push_back(parentPath);
		if (normalizedExtensionLevels.empty()) {
			while (!dirStack.empty()) {
				fs::path currentDir = std::move(dirStack.back());
				dirStack.pop_back();
				fs::directory_iterator it(currentDir, err);
				if (err) {
					Warn("failed to get entry of \"{}\" due to \"{}\".", currentDir.string(), err.message());
					err.clear();
					continue;
				}
				fs::directory_iterator end;
				for (; it != end; it.increment(err)) {
					if (err) {
						Warn("failed to get entry of \"{}\" due to \"{}\".", currentDir.string(), err.message());
						err.clear();
						break;
					}
					const auto& item = *it;
					if (isSkippedLink(item)) continue;
					bool isDir = item.is_directory(err);
					if (err) {
						Warn("failed to get entry of \"{}\" due to \"{}\".", item.path().string(), err.message());
						err.clear();
						continue;
					}
					if (isDir) {
						auto relativeDir = item.path().lexically_relative(parentPath).string();
						if (!shouldSkipDirectoryByNegatedRules(globRules, relativeDir)) {
							dirStack.push_back(item.path());
						}
						continue;
					}
					bool isFile = item.is_regular_file(err);
					if (err) {
						Warn("failed to get entry of \"{}\" due to \"{}\".", item.path().string(), err.message());
						err.clear();
						continue;
					}
					if (!isFile) continue;
					auto relativePath = item.path().lexically_relative(parentPath).string();
					if (matchGlobRules(globRules, relativePath)) {
						files.push_back(std::move(relativePath));
					}
				}
			}
			return files;
		}
		std::unordered_map<std::string, std::pair<int, std::string>> bestFiles;
		while (!dirStack.empty()) {
			fs::path currentDir = std::move(dirStack.back());
			dirStack.pop_back();
			fs::directory_iterator it(currentDir, err);
			if (err) {
				Warn("failed to get entry of \"{}\" due to \"{}\".", currentDir.string(), err.message());
				err.clear();
				continue;
			}
			fs::directory_iterator end;
			for (; it != end; it.increment(err)) {
				if (err) {
					Warn("failed to get entry of \"{}\" due to \"{}\".", currentDir.string(), err.message());
					err.clear();
					break;
				}
				const auto& item = *it;
				if (isSkippedLink(item)) continue;
				bool isDir = item.is_directory(err);
				if (err) {
					Warn("failed to get entry of \"{}\" due to \"{}\".", item.path().string(), err.message());
					err.clear();
					continue;
				}
				if (isDir) {
					auto relativeDir = item.path().lexically_relative(parentPath).string();
					if (!shouldSkipDirectoryByNegatedRules(globRules, relativeDir)) {
						dirStack.push_back(item.path());
					}
					continue;
				}
				bool isFile = item.is_regular_file(err);
				if (err) {
					Warn("failed to get entry of \"{}\" due to \"{}\".", item.path().string(), err.message());
					err.clear();
					continue;
				}
				if (!isFile) continue;
				auto relativePath = item.path().lexically_relative(parentPath).string();
				if (!matchGlobRules(globRules, relativePath)) continue;
				auto ext = Path::getExt(relativePath);
				int level = 0;
				auto levelIt = normalizedExtensionLevels.find(ext);
				if (levelIt != normalizedExtensionLevels.end()) {
					level = levelIt->second;
				}
				auto basePath = fs::path(relativePath).replace_extension().string();
				auto bestIt = bestFiles.find(basePath);
				if (bestIt == bestFiles.end()) {
					bestFiles.emplace(std::move(basePath), std::make_pair(level, std::move(relativePath)));
				} else if (level > bestIt->second.first) {
					bestIt->second = std::make_pair(level, std::move(relativePath));
				}
			}
		}
		for (auto& item : bestFiles) {
			files.push_back(std::move(item.second.second));
		}
		return files;
	} else {
		Error("Content failed to get entry of \"{}\"", fullPath);
	}
	return files;
}


void Content::searchFilesAsync(String path, std::vector<std::string>&& exts, std::unordered_map<std::string, int>&& extensionLevels, std::vector<std::string>&& globs, String pattern, bool useRegex, bool caseSensitive, bool includeContent, int contentWindow, const std::function<bool(SearchResult&&)>& callbackFunc) {
	auto notifyDone = [&]() {
		SearchResult done;
		callbackFunc(std::move(done));
	};
	std::string searchRoot = path.empty() ? _assetPath : path.toString();
	if (!SharedContent.exist(searchRoot)) {
		notifyDone();
		return;
	}
	auto filesList = Content::glob(searchRoot, std::move(globs), std::move(extensionLevels));
	if (filesList.empty()) {
		notifyDone();
		return;
	}

	std::string patternStr = pattern.toString();
	std::string normalizedPattern;
	normalizedPattern.reserve(patternStr.size());
	for (size_t i = 0; i < patternStr.size(); ++i) {
		if (patternStr[i] == '\\') {
			if (i + 1 >= patternStr.size()) continue;
			char next = patternStr[i + 1];
			bool keepEscape = false;
			if (useRegex) {
				keepEscape =
					next == '\\' || next == '^' || next == '$' || next == '.' ||
					next == '*' || next == '+' || next == '?' || next == '[' ||
					next == ']' || next == 'd' || next == 'D' || next == 'w' ||
					next == 'W' || next == 's' || next == 'S';
			} else {
				keepEscape =
					next == '\\' || next == '\'' || next == '"' || next == '/' ||
					next == 'b' || next == 'f' || next == 'n' || next == 'r' ||
					next == 't' || next == '0';
			}
			if (!keepEscape) continue;
		}
		normalizedPattern.push_back(patternStr[i]);
	}
	patternStr = std::move(normalizedPattern);
	if (patternStr.empty()) {
		notifyDone();
		return;
	}

	std::vector<std::string> files;
	{
		std::unordered_set<std::string> extSet;
		extSet.reserve(exts.size());
		for (const auto& ext_ : exts) {
			auto ext = Slice(ext_);
			if (!ext.empty() && ext.front() == '.') ext.skip(1);
			if (!ext.empty()) extSet.insert(ext.toLower());
		}
		files.reserve(filesList.size());
		for (const auto& file : filesList) {
			if (!extSet.empty()) {
				auto ext = Path::getExt(file);
				if (extSet.find(ext) == extSet.end()) continue;
			}
			files.push_back(file);
		}
	}

	auto callbackPtr = std::make_shared<std::function<bool(SearchResult&&)>>(callbackFunc);
	auto stopToken = std::make_shared<std::atomic<bool>>(false);
	auto stoped = [stopToken]() {
		return stopToken->load(std::memory_order_relaxed);
	};
	auto markStoped = [stopToken]() {
		return stopToken->store(true, std::memory_order_relaxed);
	};

	SharedAsyncThread.run([files = std::move(files), searchRoot, patternStr, useRegex, caseSensitive, includeContent, contentWindow, callbackPtr, stoped, markStoped, this]() {
		auto isContinuationByte = [](unsigned char c) {
			return (c & 0xC0) == 0x80;
		};
		auto adjustUtf8Bounds = [&](const std::string& str, size_t& start, size_t& end) {
			if (start >= end || end > str.size()) return;
			while (start < end && isContinuationByte(s_cast<unsigned char>(str[start]))) {
				start++;
			}
			while (end > start) {
				size_t lead = end - 1;
				while (lead > start && isContinuationByte(s_cast<unsigned char>(str[lead]))) {
					lead--;
				}
				unsigned char leadByte = s_cast<unsigned char>(str[lead]);
				size_t expected = 1;
				if ((leadByte & 0x80) == 0x00) {
					expected = 1;
				} else if ((leadByte & 0xE0) == 0xC0) {
					expected = 2;
				} else if ((leadByte & 0xF0) == 0xE0) {
					expected = 3;
				} else if ((leadByte & 0xF8) == 0xF0) {
					expected = 4;
				} else {
					end = lead;
					continue;
				}
				if (lead + expected <= end) {
					break;
				}
				end = lead;
			}
		};

		std::atomic<size_t> nextIndex{0};
#if !BX_PLATFORM_EMSCRIPTEN
		size_t maxThreads = s_cast<size_t>(std::thread::hardware_concurrency());
		if (maxThreads == 0) maxThreads = 1;
		size_t workerCount = std::min(maxThreads, files.size());
		std::vector<std::thread> workers;
		workers.reserve(workerCount);
#endif

		auto worker = [&]() {
			while (true) {
				if (stoped()) break;
				size_t idx = nextIndex.fetch_add(1);
				if (idx >= files.size()) break;
				if (stoped()) break;

				const auto& file = files[idx];
				std::list<Slice> segments;
				segments.emplace_back(searchRoot);
				segments.emplace_back(file);
				auto relativePath = Path::concat(segments);
				auto fullPath = Content::getFullPath(relativePath);
				std::string content;
#if BX_PLATFORM_EMSCRIPTEN
				content = SharedContent.loadUnsafe(fullPath);
#else
				bx::Semaphore waitForLoaded;
				SharedContent.getThread()->run([&]() {
					content = SharedContent.loadUnsafe(fullPath);
					waitForLoaded.post();
				});
				waitForLoaded.wait();
#endif
				if (stoped()) break;
				if (content.empty()) continue;

				std::string targetPattern = patternStr;
				if (!caseSensitive) {
					for (auto& ch : targetPattern) ch = s_cast<char>(std::tolower(s_cast<unsigned char>(ch)));
				}

				std::vector<size_t> lineStarts;
				lineStarts.reserve(128);
				lineStarts.push_back(0);
				for (size_t i = 0; i < content.size(); ++i) {
					if (content[i] == '\n') lineStarts.push_back(i + 1);
				}

				auto pushResult = [&](size_t pos, size_t matchLen) {
					if (stoped()) return;
					int line = 1;
					int column = 1;
					auto it = std::upper_bound(lineStarts.begin(), lineStarts.end(), pos);
					if (it != lineStarts.begin()) {
						size_t lineIndex = s_cast<size_t>(it - lineStarts.begin() - 1);
						line = s_cast<int>(lineIndex + 1);
						size_t lineStart = lineStarts[lineIndex];
						if (pos > lineStart) {
							auto linePrefix = content.substr(lineStart, pos - lineStart);
							column = CodeCvt::utf8_count_characters(linePrefix.c_str()) + 1;
						}
					}

					SearchResult result;
					result.file = fullPath;
					result.pos = pos;
					result.line = line;
					result.column = column;
					if (includeContent) {
						if (contentWindow < 0) {
							result.content = content;
						} else {
							size_t start = pos > s_cast<size_t>(contentWindow) ? pos - s_cast<size_t>(contentWindow) : 0;
							size_t end = std::min(content.size(), pos + matchLen + s_cast<size_t>(contentWindow));
							adjustUtf8Bounds(content, start, end);
							result.content = content.substr(start, end - start);
						}
					}
					SharedApplication.invokeInLogic([callbackPtr, stoped, markStoped, result = std::move(result)]() mutable {
						if (stoped()) return;
						if ((*callbackPtr)(std::move(result))) {
							markStoped();
						}
					});
				};

				re_t re = nullptr;
				if (useRegex) {
					re = re_compile(targetPattern.c_str());
					if (!re) continue;
				}

				for (size_t lineIndex = 0; lineIndex < lineStarts.size(); ++lineIndex) {
					if (stoped()) break;
					size_t lineStart = lineStarts[lineIndex];
					size_t lineEnd = (lineIndex + 1 < lineStarts.size()) ? (lineStarts[lineIndex + 1] - 1) : content.size();
					if (lineEnd > lineStart && content[lineEnd - 1] == '\r') {
						lineEnd -= 1;
					}
					if (lineEnd < lineStart) continue;

					std::string lineContent = content.substr(lineStart, lineEnd - lineStart);
					std::string targetLine = lineContent;
					if (!caseSensitive) {
						for (auto& ch : targetLine) ch = s_cast<char>(std::tolower(s_cast<unsigned char>(ch)));
					}

					if (useRegex) {
						const char* text = targetLine.c_str();
						size_t basePos = 0;
						int matchLen = 0;
						int m = re_matchp(re, text, &matchLen);
						while (m >= 0) {
							if (stoped()) break;
							size_t offset = basePos + s_cast<size_t>(m);
							size_t len = matchLen > 0 ? s_cast<size_t>(matchLen) : 0;
							if (offset > targetLine.size() || len > targetLine.size() - offset) break;
							pushResult(lineStart + offset, len);
							// A zero-width match at end-of-line must not advance beyond
							// the terminating NUL. Anchors refer to the original line,
							// rather than each progressively shortened suffix.
							if (offset == targetLine.size() || (!targetPattern.empty() && targetPattern.front() == '^')) break;
							size_t advance = len > 0 ? len : 1;
							basePos += s_cast<size_t>(m) + advance;
							text += m + s_cast<int>(advance);
							matchLen = 0;
							m = re_matchp(re, text, &matchLen);
						}
					} else {
						size_t posInLine = 0;
						size_t matchLen = targetPattern.size();
						while ((posInLine = targetLine.find(targetPattern, posInLine)) != std::string::npos) {
							if (stoped()) break;
							pushResult(lineStart + posInLine, matchLen);
							posInLine += matchLen > 0 ? matchLen : 1;
						}
					}
				}
			}
		};

#if BX_PLATFORM_EMSCRIPTEN
		worker();
#else
		for (size_t i = 0; i < workerCount; ++i) {
			workers.emplace_back(worker);
		}
		for (auto& t : workers) {
			t.join();
		}
#endif
		SharedApplication.invokeInLogic([callbackPtr]() {
			SearchResult done;
			(*callbackPtr)(std::move(done));
		});
	});
}

bool Content::visitDir(String path, const std::function<bool(String, String)>& func) {
	std::function<bool(String)> visit;
	visit = [&visit, &func, this](String path) {
		auto files = getFiles(path);
		for (const auto& file : files) {
			if (func(file, path)) return true;
		}
		auto dirs = getDirs(path);
		auto parent = fs::path(path.begin(), path.end());
		for (const auto& dir : dirs) {
			if (visit((parent / dir).string())) return true;
		}
		return false;
	};
	return visit(path);
}

static std::tuple<std::string, std::string> splitDirectoryAndFilename(const std::string& filePath) {
	return std::make_tuple(Path::getPath(filePath), Path::getFilename(filePath));
}

static bool isRelativePathWithin(const fs::path& relativePath) {
	if (relativePath.empty()) return false;
	auto first = relativePath.begin();
	return first != relativePath.end() && *first != fs::path("..");
}

Content::SearchedPath Content::getFullPathAndPackage(String filename, bool includeWritable) {
	AssertIf(filename.empty(), "invalid filename for full path.");

	Slice targetFile = filename;
	targetFile.trimSpace();

	std::scoped_lock<std::mutex> lock(pathCacheMutex);

	if (Content::isAbsolutePath(targetFile)) {
		for (const auto& zipFile : _searchZipPaths) {
			auto relativePath = fs::path(targetFile.begin(), targetFile.end()).lexically_relative(zipFile.first);
			auto relative = relativePath.string();
			if (isRelativePathWithin(relativePath)) {
				if (relative == "."_slice || zipFile.second->fileExists(relative)) {
					return {targetFile.toString(), zipFile.second.get(), relative};
				}
			}
		}

		return {targetFile.toString(), nullptr, Slice::Empty};
	}

	while (targetFile.size() > 1 && (targetFile.back() == '\\' || targetFile.back() == '/')) {
		targetFile.skipRight(1);
	}

	auto fName = fs::path(targetFile.begin(), targetFile.end()).lexically_normal();
	auto fStr = fName.string();

	auto it = _fullPathCache.find(fStr);
	if (it != _fullPathCache.end()) {
		return {it->second.first, it->second.second, it->second.second ? fStr : Slice::Empty};
	}

	std::string path, file, fullPath;
	for (const auto& searchPath : _searchPaths) {
		auto it = _searchZipPaths.find(searchPath);
		if (it != _searchZipPaths.end()) {
			auto fstr = fName.string();
			if (it->second->fileExists(fstr)) {
				fullPath = (fs::path(searchPath) / fName).string();
				auto zipPair = std::make_pair(fullPath, it->second.get());
				_fullPathCache[fStr] = zipPair;
				return {zipPair.first, zipPair.second, fStr};
			}
			continue;
		}
		std::tie(path, file) = splitDirectoryAndFilename((fs::path(searchPath) / fName).string());
		fullPath = Content::getFullPathForDirectoryAndFilename(path, file);
		if (!fullPath.empty()) {
			_fullPathCache[fStr] = {fullPath, nullptr};
			return {fullPath, nullptr, Slice::Empty};
		}
	}

	std::tie(path, file) = splitDirectoryAndFilename((fs::path(_assetPath) / fName).string());
	fullPath = Content::getFullPathForDirectoryAndFilename(path, file);
	if (!fullPath.empty()) {
		_fullPathCache[fStr] = {fullPath, nullptr};
		return {fullPath, nullptr, Slice::Empty};
	}

	// Never cache user data in the resource cache shared with module lookup.
	if (includeWritable && !_writablePath.empty() && !fName.has_root_path()
		&& fName != "." && isRelativePathWithin(fName)) {
		fullPath = (fs::path(_writablePath) / fName).string();
		if (Content::isFileExist(fullPath)) return {fullPath, nullptr, Slice::Empty};
	}
	return {Slice::Empty, nullptr, Slice::Empty};
}

std::string Content::getModulePath(String filename) {
	auto result = getFullPathAndPackage(filename, false);
	if (result.zipFile || (!result.fullPath.empty() && isFileExist(result.fullPath))) return result.fullPath;
	return {};
}

std::string Content::getFullPath(String filename) {
	auto fullPath = getFullPathAndPackage(filename).fullPath;
	return fullPath.empty() ? filename.toString() : fullPath;
}

std::string Content::getFullPathForWriting(String filename) {
	if (filename.empty()) return {};
	auto result = getFullPathAndPackage(filename, false);
	if (result.zipFile) {
		Error("can not write to \"{}\" in a zip package", filename.toString());
		return {};
	}
	return result.fullPath.empty() ? Path::concat({getWritablePath(), filename}) : result.fullPath;
}

std::list<std::string> Content::getFullPathsToTry(String filename) {
	AssertIf(filename.empty(), "invalid filename for full path.");

	Slice targetFile = filename;
	targetFile.trimSpace();

	while (targetFile.size() > 1 && (targetFile.back() == '\\' || targetFile.back() == '/')) {
		targetFile.skipRight(1);
	}

	if (Content::isAbsolutePath(targetFile)) {
		return {targetFile.toString()};
	}

	std::list<std::string> paths;
	std::string path, file, fullPath;
	auto fname = fs::path(targetFile.begin(), targetFile.end()).lexically_normal();
	{
		std::scoped_lock<std::mutex> lock(pathCacheMutex);
		for (const auto& searchPath : _searchPaths) {
			paths.push_back((fs::path(searchPath) / fname).string());
		}
	}
	return paths;
}

void Content::insertSearchPath(int index, String path) {
	std::string searchPath = Content::getFullPath(path);
	insertSearchPath(index, searchPath, true);
}

void Content::insertSearchPath(int index, String path, bool withLock) {
	auto searchPath = path.toString();
	if (Content::isFileExist(searchPath)) {
		auto insertion = [&]() {
			if (Content::isPathFolder(searchPath)) {
				if (index >= s_cast<int>(_searchPaths.size())) {
					_searchPaths.push_back(searchPath);
				} else {
					_searchPaths.insert(_searchPaths.begin() + index, searchPath);
					_fullPathCache.clear();
				}
			} else {
				auto relativePath = fs::path(searchPath).lexically_relative(fs::path(Content::getAssetPath()));
				if (isRelativePathWithin(relativePath)) {
					Error("can not set file \"{}\" under asset path as search package", path.toString());
				} else {
					auto zipFile = New<ZipFile>(searchPath);
					if (zipFile->isOK()) {
						if (index >= s_cast<int>(_searchPaths.size())) {
							_searchPaths.push_back(searchPath);
						} else {
							_searchPaths.insert(_searchPaths.begin() + index, searchPath);
							_fullPathCache.clear();
						}
						_searchZipPaths[searchPath] = std::move(zipFile);
					} else {
						Error("search path \"{}\" is neither a folder nor a zip file", path.toString());
					}
				}
			}
		};
		if (withLock) {
			std::scoped_lock<std::mutex> lock(pathCacheMutex);
			insertion();
		} else {
			insertion();
		}
	} else {
		Warn("search path \"{}\" is not existed", path.toString());
	}
}

void Content::addSearchPath(String path) {
	Content::insertSearchPath(_searchPaths.size(), path);
}

void Content::removeSearchPath(String path) {
	std::string realPath = Content::getFullPath(path);
	{
		std::scoped_lock<std::mutex> lock(pathCacheMutex);
		for (auto it = _searchPaths.begin(); it != _searchPaths.end(); ++it) {
			if (*it == realPath) {
				_searchPaths.erase(it);
				_searchZipPaths.erase(*it);
				_fullPathCache.clear();
				break;
			}
		}
	}
}

void Content::setSearchPaths(const std::vector<std::string>& searchPaths) {
	std::scoped_lock<std::mutex> lock(pathCacheMutex);
	_searchPaths.clear();
	_fullPathCache.clear();
	for (const std::string& searchPath : searchPaths) {
		Content::insertSearchPath(_searchPaths.size(), searchPath, false);
	}
}

const std::vector<std::string>& Content::getSearchPaths() const noexcept {
	return _searchPaths;
}

bool Content::copyUnsafe(String src, String dst) {
	auto source = Content::getFullPathAndPackage(src);
	auto srcPath = source.fullPath.empty() ? Path::concat({getWritablePath(), src}) : source.fullPath;
	auto dstPath = Content::getFullPathForWriting(dst);
	if (dstPath.empty() || !Content::exist(srcPath)) return false;
	std::error_code sameFileError;
	if (fs::equivalent(srcPath, dstPath, sameFileError)) return false;
	// Info("copy file from {}", srcPath);
	// Info("copy file to {}", dst);
	if (Content::isPathFolder(srcPath)) {
		if (!Content::isFileExist(dstPath)) {
			if (!Content::createFolder(dstPath)) {
				Error("failed to create folder \"{}\"", dst.toString());
				return false;
			}
		}
		auto folders = Content::getDirEntries(srcPath, true);
		for (const std::string& folder : folders) {
			std::string dstFolder = (fs::path(dstPath) / folder).string();
			if (!Content::isFileExist(dstFolder)) {
				if (!Content::createFolder(dstFolder)) {
					Error("failed to create folder \"{}\"", dstFolder);
					return false;
				}
			}
			std::string srcFolder = (fs::path(srcPath) / folder).string();
			if (!Content::copyUnsafe(srcFolder, dstFolder)) {
				return false;
			}
		}
		auto files = Content::getDirEntries(srcPath, false);
		for (const std::string& file : files) {
			// Info("now copy file {}",file);
			auto fullPath = (fs::path(dstPath) / file).string();
			SDL_IOStream* io = SDL_IOFromFile(fullPath.c_str(), "wb+");
			if (!io) return false;
			DEFER(SDL_CloseIO(io));
			bool result = Content::loadByChunks((fs::path(srcPath) / file).string(), [&](uint8_t* buffer, int size) {
				size_t written = SDL_WriteIO(io, buffer, s_cast<size_t>(size));
				if (written != s_cast<size_t>(size)) {
					Error("failed to copy to file \"{}\"", (fs::path(dstPath) / file).string());
					return true;
				}
				return false;
			});
			if (!result) {
				return false;
			}
		}
	} else {
		auto fullPath = dstPath;
		SDL_IOStream* io = SDL_IOFromFile(fullPath.c_str(), "wb+");
		if (!io) {
			Error("failed to open file: \"{}\"", dst.toString());
			return false;
		}
		DEFER(SDL_CloseIO(io));
		bool result = Content::loadByChunks(srcPath, [&](uint8_t* buffer, int size) {
			size_t written = SDL_WriteIO(io, buffer, s_cast<size_t>(size));
			if (written != s_cast<size_t>(size)) {
				Error("failed to copy to file \"{}\"", dst.toString());
				return true;
			}
			return false;
		});
		if (!result) {
			return false;
		}
	}
	return true;
}

void Content::loadAsyncUnsafe(String filename, const std::function<void(uint8_t*, int64_t)>& callback) {
	loadAsyncUnsafe(filename, [callback](uint8_t* buffer, int64_t size, std::string) {
		callback(buffer, size);
	});
}

void Content::loadAsyncUnsafe(String filename, const std::function<void(uint8_t*, int64_t, std::string)>& callback) {
	std::string fileStr = filename.toString();
	auto load = [fileStr, callback, this]() {
		_thread->run(
			[fileStr, this]() {
				int64_t size = 0;
				std::string error;
				uint8_t* buffer = this->loadUnsafe(fileStr, size, &error);
				return Values::alloc(buffer, size, std::move(error));
			},
			[callback](Own<Values> result) {
				uint8_t* buffer;
				int64_t size;
				std::string error;
				result->get(buffer, size, error);
				callback(buffer, size, std::move(error));
			});
	};
#if BX_PLATFORM_EMSCRIPTEN
	if (!Content::exist(fileStr)) {
		Web::fetchAsset(fileStr, [fileStr, callback, load = std::move(load), this](bool success, std::string error) mutable {
			if (!success) {
				Error("failed to fetch Web asset \"{}\": {}", fileStr, error);
				callback(nullptr, 0, std::move(error));
				return;
			}
			clearPathCache();
			load();
		});
		return;
	}
#endif
	load();
}

void Content::loadAsync(String filename, const std::function<void(String)>& callback) {
	Content::loadAsyncUnsafe(filename, [callback](uint8_t* buffer, int64_t size) {
		auto data = MakeOwnArray(buffer);
		callback(Slice(r_cast<char*>(data.get()), s_cast<size_t>(size)));
	});
}

void Content::loadAsyncData(String filename, const std::function<void(OwnArray<uint8_t>&&, size_t)>& callback) {
	Content::loadAsyncUnsafe(filename, [callback](uint8_t* buffer, int64_t size) {
		callback(MakeOwnArray(buffer), s_cast<size_t>(size));
	});
}

void Content::loadAsyncBX(String filename, const std::function<void(const bgfx::Memory*)>& callback) {
	Content::loadAsyncUnsafe(filename, [callback](uint8_t* buffer, int64_t size) {
		callback(bgfx::makeRef(buffer, s_cast<uint32_t>(size), releaseFileData));
	});
}

void Content::copyAsync(String src, String dst, const std::function<void(bool)>& callback) {
	std::string srcFile(src.toString()), dstFile(dst.toString());
	_thread->run(
		[srcFile, dstFile, this]() {
			bool success = Content::copyUnsafe(srcFile, dstFile);
			return Values::alloc(success);
		},
		[callback](Own<Values> result) {
			bool success = false;
			result->get(success);
			callback(success);
		});
}

void Content::saveAsync(String filename, String content, const std::function<void(bool)>& callback) {
	std::string file(filename.toString());
	auto data = std::make_shared<std::string>(content);
	_thread->run(
		[file, data, this]() {
			bool success = Content::save(file, *data);
			return Values::alloc(success);
		},
		[callback](Own<Values> result) {
			bool success = false;
			result->get(success);
			callback(success);
		});
}

void Content::saveAsync(String filename, OwnArray<uint8_t> content, size_t size, const std::function<void(bool)>& callback) {
	std::string file(filename.toString());
	auto data = std::make_shared<OwnArray<uint8_t>>(std::move(content));
	_thread->run(
		[file, data, size, this]() {
			bool success = Content::save(file, Slice(r_cast<char*>((*data).get()), size));
			return Values::alloc(success);
		},
		[callback](Own<Values> result) {
			bool success = false;
			result->get(success);
			callback(success);
		});
}

void Content::zipAsync(String folderPath, String zipFile, const std::function<bool(String)>& filter, const std::function<void(bool)>& callback) {
	std::error_code err;
	auto source = Content::getFullPathAndPackage(folderPath);
	auto fullFolderPath = source.fullPath.empty() ? Path::concat({getWritablePath(), folderPath}) : source.fullPath;
	auto fullZipPath = Content::getFullPathForWriting(zipFile);
	if (fullZipPath.empty()) { callback(false); return; }
	if (!fs::exists(fullFolderPath, err)) {
		Error("\"{}\" must be a local disk folder to zip", folderPath.toString());
		callback(false);
		return;
	}
	if (!Content::isFolder(fullFolderPath)) {
		Error("\"{}\" must be a folder to zip", folderPath.toString());
		callback(false);
		return;
	}
	auto files = Content::getAllFiles(fullFolderPath);
	std::list<std::pair<std::string, std::string>> filePairs;
	for (auto& file : files) {
		if (!filter(file)) continue;
		for (auto& ch : file) {
			if (ch == '\\') ch = '/';
		}
		auto fullPath = Path::concat({fullFolderPath, file});
		filePairs.push_back({fullPath, file});
	}
	SharedAsyncThread.run([files = std::move(filePairs), zipFile = std::move(fullZipPath)]() {
		mz_zip_archive archive;
		mz_zip_zero_struct(&archive);
		if (mz_zip_writer_init_file(&archive, zipFile.c_str(), 0)) {
			for (const auto& file : files) {
				if (!mz_zip_writer_add_file(&archive, file.second.c_str(), file.first.c_str(), nullptr, 0, MZ_BEST_SPEED)) {
					Error("failed to write file \"{}\" to zip, due to: {}", file.first, mz_zip_get_error_string(mz_zip_get_last_error(&archive)));
					mz_zip_writer_end(&archive);
					return Values::alloc(false);
				}
			}
			bool success = mz_zip_writer_finalize_archive(&archive) != 0;
			mz_zip_writer_end(&archive);
			return Values::alloc(success);
		} else {
			Error("failed to init zip file \"{}\", due to: {}", zipFile, mz_zip_get_error_string(mz_zip_get_last_error(&archive)));
			mz_zip_writer_end(&archive);
			return Values::alloc(false);
		}
	},
		[callback](Own<Values> values) {
			bool success = false;
			values->get(success);
			callback(success);
		});
}

void Content::unzipAsync(String zipFile, String folderPath, const std::function<bool(String)>& filter, const std::function<void(bool)>& callback, uint64_t maxBytes, uint32_t maxFiles) {
	std::error_code err;
	auto source = Content::getFullPathAndPackage(zipFile);
	auto fullZipPath = source.fullPath.empty() ? Path::concat({getWritablePath(), zipFile}) : source.fullPath;
	auto fullFolderPath = Content::getFullPathForWriting(folderPath);
	if (fullFolderPath.empty()) { callback(false); return; }
	if (!fs::exists(fullZipPath, err)) {
		Error("\"{}\" must be a local disk zip file to unzip", zipFile.toString());
		callback(false);
		return;
	}
	if (Content::exist(fullFolderPath)) {
		Error("unzip target \"{}\" existed", folderPath.toString());
		callback(false);
		return;
	}
	auto zip = std::make_shared<ZipFile>(fullZipPath);
	if (!zip->isOK()) {
		Error("failed to unzip file \"{}\"", zipFile.toString());
		callback(false);
		return;
	}
	// Validate before writing anything. ZIP names are untrusted on every platform.
	const uint64_t maxUnpackedBytes = maxBytes ? maxBytes : UINT64_MAX;
	uint64_t unpackedBytes = 0;
	auto archiveFiles = zip->getAllFiles();
	if (maxFiles && archiveFiles.size() > maxFiles) { callback(false); return; }
	for (const auto& file : archiveFiles) {
		bool safe = !file.empty() && file.front() != '/' && file.find('\\') == std::string::npos
			&& file.find(':') == std::string::npos && file.find('\0') == std::string::npos;
		for (const auto& part : fs::path(file)) {
			if (part == ".." || part == ".") safe = false;
		}
		auto size = zip->getFileSize(file);
		if (!safe || !size || *size > maxUnpackedBytes - unpackedBytes) {
			Error("unsafe or oversized zip entry in {}", zipFile.toString());
			callback(false);
			return;
		}
		unpackedBytes += *size;
	}
	std::string rootDir;
	BLOCK_START
	auto entries = zip->getDirEntries(""s, false);
	bool hasRootFiles = false;
	for (const auto& file : entries) {
		if (filter(file)) {
			hasRootFiles = true;
			break;
		}
	}
	BREAK_IF(hasRootFiles);
	auto dirs = zip->getDirEntries(""s, true);
	std::list<std::string> rootDirs;
	for (const auto& dir : dirs) {
		if (filter(dir)) {
			rootDirs.push_back(dir);
		}
	}
	BREAK_IF(rootDirs.size() != 1);
	rootDir = Path::getName(fullZipPath);
	if (rootDirs.front() != rootDir) {
		rootDir.clear();
	}
	BLOCK_END
	auto files = zip->getAllFiles();
	std::list<std::string> filtered;
	for (const auto& file : files) {
		if (filter(file)) {
			filtered.push_back(file);
		}
	}
	SharedAsyncThread.run([zip = std::move(zip), folderPath = std::move(fullFolderPath), files = std::move(filtered), zipFile = std::move(fullZipPath), rootDir, this]() {
		for (const auto& file : files) {
			auto path = Path::concat({folderPath, rootDir.empty() ? file : Path::getRelative(file, rootDir)});
			if (auto parent = Path::getPath(path); !exist(parent)) {
				createFolder(parent);
			}
			SDL_IOStream* io = SDL_IOFromFile(path.c_str(), "wb+");
			if (io) {
				DEFER(SDL_CloseIO(io));
				if (!zip->getFileDataByChunks(file, [&io](uint8_t* data, size_t size) {
						size_t written = SDL_WriteIO(io, data, size);
						if (written == size) {
							return false;
						}
						return true;
					})) {
					Error("failed to unzip file \"{}\" from \"{}\"", file, zipFile);
					return Values::alloc(false);
				}
			} else {
				Error("failed to unzip file \"{}\" from \"{}\"", file, zipFile);
				return Values::alloc(false);
			}
		}
		return Values::alloc(true);
	},
		[callback](Own<Values> values) {
			bool success = false;
			values->get(success);
			callback(success);
		});
}

bool Content::exist(String filename) {
	if (filename.trimSpace().empty()) {
		return true;
	}
	auto res = getFullPathAndPackage(filename);
	if (res.zipFile) {
		return true;
	}
	return Content::isFileExist(res.fullPath.empty() ? filename.toString() : res.fullPath);
}

bool Content::isFolder(String path) {
	return Content::isPathFolder(Content::getFullPath(path));
}

std::optional<Content::FileAttr> Content::getAttr(String filename) {
	if (filename.empty()) {
		return std::nullopt;
	}
	auto fullPathAndPackage = Content::getFullPathAndPackage(filename);
	FileAttr attr;
	if (fullPathAndPackage.zipFile) {
		auto size = fullPathAndPackage.zipFile->getFileSize(fullPathAndPackage.zipRelativePath);
		if (!size) return std::nullopt;
		attr.size = s_cast<int64_t>(*size);
		size_t readTotal = 0;
		fullPathAndPackage.zipFile->getFileDataByChunks(fullPathAndPackage.zipRelativePath, [&](uint8_t* buffer, int size) {
			size_t readSize = std::min(s_cast<size_t>(size), s_cast<size_t>(DORA_BINARY_CHECK_SIZE) - readTotal);
			attr.isBinary = isBinaryData(buffer, readSize);
			readTotal += readSize;
			return attr.isBinary || readTotal >= DORA_BINARY_CHECK_SIZE;
		});
		return attr;
	}
	std::string fullPath = fullPathAndPackage.fullPath;
#if BX_PLATFORM_ANDROID
	if (isAndroidAsset(fullPath)) {
		std::string assetName = getAndroidAssetName(fullPath);
		auto size = _apkFile->getFileSize(assetName);
		if (!size) return std::nullopt;
		attr.size = s_cast<int64_t>(*size);
		size_t readTotal = 0;
		_apkFile->getFileDataByChunks(assetName, [&](uint8_t* buffer, int size) {
			size_t readSize = std::min(s_cast<size_t>(size), s_cast<size_t>(DORA_BINARY_CHECK_SIZE) - readTotal);
			attr.isBinary = isBinaryData(buffer, readSize);
			readTotal += readSize;
			return attr.isBinary || readTotal >= DORA_BINARY_CHECK_SIZE;
		});
		return attr;
	}
#endif // BX_PLATFORM_ANDROID
	std::error_code err;
	if (!fs::is_regular_file(fullPath, err) || err) {
		return std::nullopt;
	}
	auto fileSize = fs::file_size(fullPath, err);
	if (err) {
		return std::nullopt;
	}
	attr.size = s_cast<int64_t>(fileSize);
	SDL_IOStream* io = SDL_IOFromFile(fullPath.c_str(), "rb");
	if (!io) {
		return std::nullopt;
	}
	DEFER(SDL_CloseIO(io));
	uint8_t buffer[DORA_BINARY_CHECK_SIZE];
	size_t readSize = SDL_ReadIO(io, buffer, DORA_BINARY_CHECK_SIZE);
	attr.isBinary = isBinaryData(buffer, readSize);
	return attr;
}

std::list<std::string> Content::getDirEntries(String path, bool isFolder) {
	std::string searchName = path.empty() ? _assetPath : path.toString();
	auto fullPathAndPackage = Content::getFullPathAndPackage(searchName);
	if (fullPathAndPackage.zipFile) {
		return fullPathAndPackage.zipFile->getDirEntries(fullPathAndPackage.zipRelativePath, isFolder);
	}
	std::string fullPath = fullPathAndPackage.fullPath;
#if BX_PLATFORM_ANDROID
	if (isAndroidAsset(fullPath)) {
		return _apkFile->getDirEntries(getAndroidAssetName(fullPath), isFolder);
	}
#endif // BX_PLATFORM_ANDROID
	std::list<std::string> files;
	if (Content::isFileExist(fullPath)) {
		fs::path parentPath = fullPath;
		std::error_code err;
		for (const auto& item : fs::directory_iterator(parentPath, err)) {
			bool isDir = item.is_directory(err);
			if (err) {
				Warn("failed to get entry of \"{}\" due to \"{}\".", item.path().string(), err.message());
				err.clear();
				continue;
			}
			if (isFolder == isDir) {
				files.push_back(item.path().lexically_relative(parentPath).string());
			}
		}
		if (err) {
			Error("Content failed to get entry of \"{}\"", fullPath);
		}
	} else {
		Error("Content failed to get entry of \"{}\"", fullPath);
	}
	return files;
}

uint8_t* Content::loadInMainUnsafe(String filename, int64_t& size) {
	PROFILE("FileIO"_slice);
	uint8_t* data = nullptr;
	_thread->runInMainSync([&]() {
		data = Content::loadUnsafe(filename, size);
	});
	return data;
}

std::string Content::loadInMainUnsafe(String filename) {
	PROFILE("FileIO"_slice);
	std::string data;
	_thread->runInMainSync([&]() {
		data = Content::loadUnsafe(filename);
	});
	return data;
}

void Content::clearPathCache() {
	std::scoped_lock<std::mutex> lock(pathCacheMutex);
	_fullPathCache.clear();
}

static std::string getPrefPath() {
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
	const auto& gameId = windowsGameId();
	const auto appName = gameId.empty() ? DORA_DEFAULT_APP_NAME : "DoraGame-" + gameId;
	char* prefPath = SDL_GetPrefPath(DORA_DEFAULT_ORG_NAME, appName.c_str());
#else
	char* prefPath = SDL_GetPrefPath(DORA_DEFAULT_ORG_NAME, DORA_DEFAULT_APP_NAME);
#endif
	if (!prefPath) {
		// Content is still being constructed, so the file logger is unavailable.
		char message[1024];
		std::snprintf(message, sizeof(message), "Dora could not open its preferences directory.\n\n%s", SDL_GetError());
		std::fprintf(stderr, "%s\n", message);
		std::fflush(stderr);
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
		SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "Dora SSR", message, nullptr);
#endif
		std::_Exit(EXIT_FAILURE);
	}
	std::string appPath = prefPath;
	trimTrailingSlashes(appPath);
	SDL_free(prefPath);
	return appPath;
}

#if BX_PLATFORM_ANDROID
Content::Content()
	: _thread(SharedAsyncThread.newThread())
	, _appPath(getPrefPath()) {
	_apkFilter = "assets/"s;
	_assetPath = SharedApplication.getAPKPath() + '/' + _apkFilter;
	trimTrailingSlashes(_assetPath);
	_apkFile = New<ZipFile>(SharedApplication.getAPKPath(), _apkFilter);
	_writablePath = _appPath;
}

uint8_t* Content::loadUnsafe(String filename, int64_t& size, std::string* error) {
	size = 0;
	if (error) *error = "Resource data could not be read through Content";
	uint8_t* data = nullptr;
	if (filename.empty()) {
		return data;
	}
	auto fullPathAndPackage = Content::getFullPathAndPackage(filename);
	if (fullPathAndPackage.zipFile) {
		size_t s = 0;
		auto res = fullPathAndPackage.zipFile->getFileDataUnsafe(fullPathAndPackage.zipRelativePath, &s);
		size = s_cast<int64_t>(s);
		return res;
	}
	std::string fullPath = fullPathAndPackage.fullPath;
	if (isAndroidAsset(fullPath)) {
		data = _apkFile->getFileDataUnsafe(getAndroidAssetName(fullPath), r_cast<size_t*>(&size));
	} else {
		BLOCK_START {
			FILE* fp = fopen(fullPath.c_str(), "rb");
			BREAK_IF(!fp);
			fseek(fp, 0, SEEK_END);
			unsigned long dataSize = ftell(fp);
			fseek(fp, 0, SEEK_SET);
			data = new unsigned char[dataSize];
			dataSize = fread(data, sizeof(data[0]), dataSize, fp);
			fclose(fp);
			if (dataSize) {
				size = dataSize;
			}
		}
		BLOCK_END
	}
	if (!data) {
		Error("failed to load file: \"{}\"", fullPath);
	}
	return data;
}

std::string Content::loadUnsafe(String filename) {
	if (filename.empty()) {
		return {};
	}
	auto fullPathAndPackage = Content::getFullPathAndPackage(filename);
	if (fullPathAndPackage.zipFile) {
		return fullPathAndPackage.zipFile->getFileDataAsString(fullPathAndPackage.zipRelativePath);
	}
	std::string fullPath = fullPathAndPackage.fullPath;
	if (isAndroidAsset(fullPath)) {
		return _apkFile->getFileDataAsString(getAndroidAssetName(fullPath));
	} else {
		std::string data;
		bool loaded = false;
		BLOCK_START {
			FILE* fp = fopen(fullPath.c_str(), "rb");
			BREAK_IF(!fp);
			fseek(fp, 0, SEEK_END);
			unsigned long dataSize = ftell(fp);
			fseek(fp, 0, SEEK_SET);
			data.resize(dataSize);
			dataSize = fread(data.data(), sizeof(data[0]), dataSize, fp);
			fclose(fp);
			loaded = true;
		}
		BLOCK_END
		if (!loaded) {
			Error("failed to load file: \"{}\"", fullPath);
		}
		return data;
	}
}

bool Content::loadByChunks(String filename, const std::function<bool(uint8_t*, int)>& handler) {
	if (filename.empty()) {
		return false;
	}
	auto fullPathAndPackage = getFullPathAndPackage(filename);
	if (fullPathAndPackage.zipFile) {
		return fullPathAndPackage.zipFile->getFileDataByChunks(fullPathAndPackage.zipRelativePath, handler);
	}
	std::string fullPath = fullPathAndPackage.fullPath;
	if (isAndroidAsset(fullPath)) {
		if (_apkFile->getFileDataByChunks(getAndroidAssetName(fullPath), handler)) {
			return true;
		}
	} else {
		BLOCK_START {
			FILE* file = fopen(fullPath.c_str(), "rb");
			BREAK_IF(!file);
			uint8_t buffer[DORA_COPY_BUFFER_SIZE];
			int size = 0;
			do {
				size = s_cast<int>(fread(buffer, sizeof(uint8_t), DORA_COPY_BUFFER_SIZE, file));
				if (size > 0) {
					if (handler(buffer, size)) {
						return false;
					}
				}
			} while (size > 0);
			fclose(file);
			return true;
		}
		BLOCK_END
	}
	return false;
}

bool Content::isFileExist(String filename) {
	if (filename.empty()) {
		return false;
	}
	if (isAndroidAsset(filename)) {
		if (_apkFile->fileExists(getAndroidAssetName(filename))) {
			return true;
		}
	} else if (!isAbsolutePath(filename) && _apkFile->fileExists("assets/"s + filename)) {
		return true;
	}
	bool found = false;
	FILE* file = fopen(filename.c_str(), "r");
	if (file) {
		found = true;
		fclose(file);
	}
	return found;
}

bool Content::isPathFolder(String path) {
	if (isAndroidAsset(path)) {
		if (_apkFile->isFolder(getAndroidAssetName(path))) {
			return true;
		}
	} else if (!isAbsolutePath(path) && _apkFile->isFolder("assets/"s + path)) {
		return true;
	}
	return fs::is_directory(path.toString());
}
#endif // BX_PLATFORM_ANDROID

#if BX_PLATFORM_ANDROID || BX_PLATFORM_LINUX || BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_EMSCRIPTEN
bool Content::isAbsolutePath(String strPath) {
	if (strPath.empty()) return false;
	return strPath.front() == '/';
}
#endif // BX_PLATFORM_ANDROID || BX_PLATFORM_LINUX || BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_EMSCRIPTEN

#if BX_PLATFORM_WINDOWS
bool Content::isAbsolutePath(String strPath) {
	if (strPath.size() > 2
		&& ((strPath[0] >= 'a' && strPath[0] <= 'z') || (strPath[0] >= 'A' && strPath[0] <= 'Z'))
		&& strPath[1] == ':') {
		return true;
	}
	return false;
}
#endif // BX_PLATFORM_WINDOWS

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN
Content::Content()
	: _thread(SharedAsyncThread.newThread())
	, _appPath(getPrefPath()) {
#if BX_PLATFORM_EMSCRIPTEN
	_assetPath = "/game";
	_writablePath = "/user";
	std::error_code writableError;
	for (const auto* directory : {"/user/saves", "/user/settings", "/user/projects"}) {
		fs::create_directories(directory, writableError);
		if (writableError) break;
	}
	if (writableError) {
		_writablePath = _appPath;
	}
#else
#if BX_PLATFORM_WINDOWS && !defined(DORA_AS_LIB)
	_assetPath = windowsGameId().empty() ? fs::current_path().string() : windowsGameRoot();
#else
	_assetPath = fs::current_path().string();
#endif
	trimTrailingSlashes(_assetPath);
	_writablePath = _appPath;
#endif // BX_PLATFORM_EMSCRIPTEN
}

bool Content::isFileExist(String filePath) {
	std::string strPath = filePath.toString();
	if (!Content::isAbsolutePath(strPath)) {
		strPath.insert(0, _assetPath);
	}
	std::error_code err;
	return fs::exists(strPath, err);
}
#endif // BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN

#if BX_PLATFORM_OSX || BX_PLATFORM_IOS
Content::Content()
	: _thread(SharedAsyncThread.newThread())
	, _appPath(getPrefPath()) {
	const char* currentPath = SDL_GetBasePath();
	_assetPath = currentPath ? currentPath : "";
	trimTrailingSlashes(_assetPath);
	_writablePath = _appPath;
}
#endif // BX_PLATFORM_OSX || BX_PLATFORM_IOS

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN
uint8_t* Content::loadUnsafe(String filename, int64_t& size, std::string* error) {
	size = 0;
	if (error) error->clear();
	if (filename.empty()) {
		if (error) *error = "Resource path is empty";
		return nullptr;
	}
	auto fullPathAndPackage = Content::getFullPathAndPackage(filename);
	if (fullPathAndPackage.zipFile) {
		size_t s = 0;
		auto res = fullPathAndPackage.zipFile->getFileDataUnsafe(fullPathAndPackage.zipRelativePath, &s);
		size = s_cast<int64_t>(s);
		if (!res && error) *error = "Resource data could not be read from the ZIP package";
		return res;
	}
	if (fullPathAndPackage.fullPath.empty()) {
		size = 0;
		Error("failed to load file: \"{}\", due to: can not locate full path", filename.toString());
		if (error) *error = "Content could not locate a full path for the resource";
		return nullptr;
	}
	SDL_IOStream* io = SDL_IOFromFile(fullPathAndPackage.fullPath.c_str(), "rb");
	if (!io) {
		size = 0;
		if (error) *error = SDL_GetError();
		Error("failed to load file: \"{}\", due to: {}", filename.toString(), SDL_GetError());
		return nullptr;
	}
	DEFER(SDL_CloseIO(io));
	size = SDL_GetIOSize(io);
	if (size < 0) {
		if (error) *error = SDL_GetError();
		size = 0;
		return nullptr;
	}
	uint8_t* buffer = new uint8_t[s_cast<size_t>(size)];
	int64_t offset = 0;
	while (offset < size) {
		SDL_ClearError();
		auto read = SDL_ReadIO(io, buffer + offset, s_cast<size_t>(size - offset));
		if (read == 0) {
			if (error) {
				*error = SDL_GetError();
				if (error->empty()) *error = "Resource read ended before the expected number of bytes";
			}
			delete[] buffer;
			size = 0;
			return nullptr;
		}
		offset += s_cast<int64_t>(read);
	}
	return buffer;
}

std::string Content::loadUnsafe(String filename) {
	if (filename.empty()) return {};
	auto fullPathAndPackage = Content::getFullPathAndPackage(filename);
	if (fullPathAndPackage.zipFile) {
		return fullPathAndPackage.zipFile->getFileDataAsString(fullPathAndPackage.zipRelativePath);
	}
	if (fullPathAndPackage.fullPath.empty()) {
		Error("failed to load file: \"{}\", due to: can not locate full path", filename.toString());
		return {};
	}
	SDL_IOStream* io = SDL_IOFromFile(fullPathAndPackage.fullPath.c_str(), "rb");
	if (!io) {
		Error("failed to load file: \"{}\", due to: {}", filename.toString(), SDL_GetError());
		return {};
	}
	DEFER(SDL_CloseIO(io));
	size_t size = s_cast<size_t>(SDL_GetIOSize(io));
	std::string buffer;
	buffer.resize(size);
	SDL_ReadIO(io, buffer.data(), size);
	return buffer;
}

bool Content::loadByChunks(String filename, const std::function<bool(uint8_t*, int)>& handler) {
	if (filename.empty()) return false;
	auto fullPathAndPackage = getFullPathAndPackage(filename);
	if (fullPathAndPackage.zipFile) {
		return fullPathAndPackage.zipFile->getFileDataByChunks(fullPathAndPackage.zipRelativePath, handler);
	}
	SDL_IOStream* io = SDL_IOFromFile(fullPathAndPackage.fullPath.c_str(), "rb");
	if (!io) {
		Error("failed to load file: \"{}\"", filename.toString());
		return false;
	}
	DEFER(SDL_CloseIO(io));
	uint8_t buffer[DORA_COPY_BUFFER_SIZE];
	int size = 0;
	while ((size = s_cast<int>(SDL_ReadIO(io, buffer, DORA_COPY_BUFFER_SIZE)))) {
		if (handler(buffer, size)) {
			return false;
		}
	}
	return true;
}

bool Content::isPathFolder(String path) {
	return fs::is_directory(path.toString());
}
#endif // BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_IOS || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_ANDROID || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN
std::string Content::getFullPathForDirectoryAndFilename(String directory, String filename) {
	auto rootPath = fs::path(Content::isAbsolutePath(directory) ? Slice::Empty : _assetPath);
	std::string fullPath = (rootPath / directory.toString() / filename.toString()).string();
	if (!Content::isFileExist(fullPath)) {
		fullPath.clear();
	}
	return fullPath;
}
#endif // BX_PLATFORM_WINDOWS || BX_PLATFORM_ANDROID || BX_PLATFORM_LINUX || BX_PLATFORM_EMSCRIPTEN

NS_DORA_END
