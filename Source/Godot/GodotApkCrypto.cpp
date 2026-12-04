/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
#include "Const/Header.h"
#include "Godot/GodotApkCryptoABI.h"
#include "Basic/Content.h"
#include "Basic/GamePackage.h"
#include "Other/utf8.h"
#include "Common/Utils.h"

#if BX_PLATFORM_WINDOWS
#include <windows.h>
#else
#include <dlfcn.h>
#endif

namespace Dora::GamePackage {
const ApkCryptoAPI& godotApkCrypto() {
	// Keep the provider loaded for the lifetime of the process. This path can
	// run from the export worker without starting a Godot render session.
	static const ApkCryptoAPI api = [] {
#if BX_PLATFORM_WINDOWS
		SetLastError(ERROR_SUCCESS);
		const DWORD length = GetEnvironmentVariableW(L"DORA_GODOT_LIBRARY", nullptr, 0);
		std::wstring path;
		if (length) {
			path.resize(length);
			const DWORD copied = GetEnvironmentVariableW(L"DORA_GODOT_LIBRARY", path.data(), length);
			require(copied && copied < length, "Cannot read DORA_GODOT_LIBRARY");
			path.resize(copied);
		} else {
			require(GetLastError() == ERROR_ENVVAR_NOT_FOUND, "DORA_GODOT_LIBRARY is empty or unreadable");
			auto utf16 = CodeCvt::utf8to16(Path::concat({SharedContent.getAssetPath(), "dora_godot.dll"_slice}));
			path.assign(utf16.begin(), utf16.end());
		}
		auto library = LoadLibraryW(path.c_str());
		require(library, "Cannot load the bundled Godot runtime for APK signing");
		auto getter = reinterpret_cast<DoraGodotGetAPI>(GetProcAddress(library, "dora_godot_get_api"));
#else
#if BX_PLATFORM_OSX
		const auto filename = "libdora_godot.dylib"_slice;
		constexpr int flags = RTLD_NOW | RTLD_LOCAL | RTLD_FIRST;
#else
		const auto filename = "libdora_godot.so"_slice;
		constexpr int flags = RTLD_NOW | RTLD_LOCAL;
#endif
		const char* configured = std::getenv("DORA_GODOT_LIBRARY");
		auto path = configured ? std::string(configured) : Path::concat({SharedContent.getAssetPath(), filename});
		auto library = dlopen(path.c_str(), flags);
		require(library, "Cannot load the bundled Godot runtime for APK signing");
		auto getter = reinterpret_cast<DoraGodotGetAPI>(dlsym(library, "dora_godot_get_api"));
#endif
		DoraGodotApkCrypto reply{};
		reply.header.size = sizeof(reply);
		const bool available = getter && getter(DoraGodotApkCryptoRequest, &reply.header);
		const auto& candidate = reply.crypto;
		const bool compatible = available
			&& candidate.size >= sizeof(candidate) && candidate.version == ApkCryptoVersion
			&& candidate.create && candidate.destroy && candidate.load && candidate.generate
			&& candidate.sha256 && candidate.sign && candidate.zeroize;
		if (!compatible) {
#if BX_PLATFORM_WINDOWS
			FreeLibrary(library);
#else
			dlclose(library);
#endif
		}
		require(compatible, "Bundled Godot runtime has no compatible APK signing API; rebuild the runtime library");
		return candidate;
	}();
	return api;
}
}
