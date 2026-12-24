/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#pragma once

#include "SDL.h"

class ZipFile;

NS_DORA_BEGIN

class Async;

class Content : public NonCopyable {
public:
	PROPERTY_STRING(AssetPath);
	PROPERTY_STRING(WritablePath);
	PROPERTY_CREF(std::string, AppPath);
	PROPERTY_CREF(std::vector<std::string>, SearchPaths);
	PROPERTY_READONLY(Async*, Thread);
	virtual ~Content();
	bool exist(String filename);
	bool isFolder(String path);
	bool isAbsolutePath(String strPath);
	struct FileAttr {
		int64_t size = 0;
		bool isBinary = false;
	};
	std::optional<FileAttr> getAttr(String filename);
	std::string getFullPath(String filename);
	// Module lookup must not implicitly search user data.
	std::string getModulePath(String filename);
	// Resolve a write target, falling back to WritablePath; ZIP entries are read-only.
	std::string getFullPathForWriting(String filename);
	std::list<std::string> getFullPathsToTry(String filename);
	std::pair<OwnArray<uint8_t>, size_t> load(String filename);
	std::string loadStr(String filename);
	// Read at most length bytes at a zero-based offset in the uncompressed file.
	// Returns an empty string at EOF, for an empty range, or on failure.
	std::string read(String filename, int64_t offset, int64_t length);
	const bgfx::Memory* loadBX(String filename);
	bool copy(String src, String dst);
	bool move(String src, String dst);
	bool remove(String filename);
	bool save(String filename, String content);
	bool save(String filename, const uint8_t* content, int64_t size);
	bool createFolder(String path);
	std::list<std::string> getDirs(String path);
	std::list<std::string> getFiles(String path);
	std::list<std::string> getAllFiles(String path);
	std::list<std::string> glob(String path, std::vector<std::string>&& globs, std::unordered_map<std::string, int>&& extensionLevels, bool followSymlinks = true);
	struct SearchResult {
		std::string file;
		size_t pos = 0;
		int line = 0;
		int column = 0;
		std::string content;
	};
	void searchFilesAsync(String path, std::vector<std::string>&& exts, std::unordered_map<std::string, int>&& extensionLevels, std::vector<std::string>&& globs, String pattern, bool useRegex, bool caseSensitive, bool includeContent, int contentWindow, const std::function<bool(SearchResult&&)>& callback);
	bool visitDir(String path, const std::function<bool(String, String)>& func);
	void insertSearchPath(int index, String path);
	void addSearchPath(String path);
	void removeSearchPath(String path);
	void loadAsync(String filename, const std::function<void(String)>& callback);
	void loadAsyncBX(String filename, const std::function<void(const bgfx::Memory*)>& callback);
	void loadAsyncData(String filename, const std::function<void(OwnArray<uint8_t>&&, size_t)>& callback);
	void copyAsync(String src, String dst, const std::function<void(bool)>& callback);
	void saveAsync(String filename, String content, const std::function<void(bool)>& callback);
	void saveAsync(String filename, OwnArray<uint8_t> content, size_t size, const std::function<void(bool)>& callback);
	void zipAsync(String folderPath, String zipFile, const std::function<bool(String)>& filter, const std::function<void(bool)>& callback);
	void unzipAsync(String zipFile, String folderPath, const std::function<bool(String)>& filter, const std::function<void(bool)>& callback, uint64_t maxBytes = 0, uint32_t maxFiles = 0);
	void clearPathCache();

public:
	void loadAsyncUnsafe(String filename, const std::function<void(uint8_t*, int64_t)>& callback);
	void loadAsyncUnsafe(String filename, const std::function<void(uint8_t*, int64_t, std::string)>& callback);
	uint8_t* loadInMainUnsafe(String filename, int64_t& size);
	std::string loadInMainUnsafe(String filename);
	uint8_t* loadUnsafe(String filename, int64_t& size, std::string* error = nullptr);
	std::string loadUnsafe(String filename);
	// Open an ordinary file resolved through Content. The caller owns the
	// handle. ZIP and APK entries must use the packaged asset readers.
	SDL_IOStream* openReadFile(String filename);
	// Only ordinary, read-only installation paths qualify for direct use.
	static bool isInstalledAsset(const std::string& path, bool directory);

protected:
	Content();
	void insertSearchPath(int index, String path, bool withLock);
	std::string getFullPathForDirectoryAndFilename(String directory, String filename);
	bool copyUnsafe(String srcFile, String dstFile);
	bool loadByChunks(String filename, const std::function<bool(uint8_t*, int)>& handler);
	void saveUnsafe(String filename, String content);
	void saveUnsafe(String filename, uint8_t* content, int64_t size);
	bool isFileExist(String filePath);
	bool isPathFolder(String filePath);
	std::list<std::string> getDirEntries(String path, bool isFolder);
	struct SearchedPath {
		std::string fullPath;
		ZipFile* zipFile;
		std::string zipRelativePath;
	};
	SearchedPath getFullPathAndPackage(String filename, bool includeWritable = true);

private:
	const std::string _appPath;
	std::string _assetPath;
	std::string _writablePath;
#if BX_PLATFORM_ANDROID
	bool isAndroidAsset(String fullPath) const;
	std::string getAndroidAssetName(String fullPath) const;
	Own<ZipFile> _apkFile;
	std::string _apkFilter;
#endif
	std::vector<std::string> _searchPaths;
	StringMap<Own<ZipFile>> _searchZipPaths;
	StringMap<std::pair<std::string, ZipFile*>> _fullPathCache;
	Async* _thread;
	SINGLETON_REF(Content, Application);
};

#define SharedContent \
	Dora::Singleton<Dora::Content>::shared()

NS_DORA_END
