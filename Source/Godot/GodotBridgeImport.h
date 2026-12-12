// Additive embedded asset service. Call on the runtime owner/render thread.
#pragma once
#include "GodotBridge.h"
#ifdef __cplusplus
extern "C" {
#endif
#define DORA_GODOT_IMPORT_ABI_VERSION 2u
#define DORA_GODOT_PROJECT_IMPORT_ABI_VERSION 3u
#define DORA_GODOT_STEPPED_IMPORT_ABI_VERSION 4u
#define DORA_GODOT_RUNTIME_IMPORT_ABI_VERSION 5u
typedef struct DoraGodotImportAPI {
	uint32_t size, abi_version;
	// v2 requires per-file settings support; v1 callers remain compatible.
	// In v3 a null file imports the source project identified by config->project_path.
	// In v4 a null file accepts "begin", "step" or "cancel" in options.
	// v5 also accepts "begin-runtime", which reuses runnable source directories.
	// A pending reply means another step (or cancellation poll) is needed.
	// options: {"force":false,"settings":{"mipmaps":true}}. JSON is library-owned.
	const char* (*import_asset)(const DoraGodotConfig*, const char* file, const char* options);
} DoraGodotImportAPI;
typedef int (*DoraGodotGetImportAPI)(uint32_t, DoraGodotImportAPI*);
DORA_GODOT_EXPORT int dora_godot_get_import_api(uint32_t, DoraGodotImportAPI*);
#ifdef __cplusplus
}
#endif
