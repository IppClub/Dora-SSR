#pragma once
#include "GodotBridgeCheck.h"
#include "GodotBridgeImport.h"
#include "GodotBridgeScene.h"
#include "GodotBridgeRuntimeScene.h"
#include <string>
#include <utility>
namespace GodotRuntimeServices {
std::string defaultLibraryPath(const char* filename);
enum Operation { Check = 0,
	Import = 1,
	InspectScene = 2, InspectRuntimeScene = 3, ImportProject = 4 };
template <class Resolve>
inline std::pair<bool, std::string> call(int operation, const DoraGodotConfig& config, const std::string& file, const std::string& content, Resolve resolve) {
	const char* reply = nullptr;
	if (operation == InspectRuntimeScene) {
        const auto getter = reinterpret_cast<DoraGodotGetRuntimeSceneAPI>(resolve("dora_godot_get_runtime_scene_api"));
        DoraGodotRuntimeSceneAPI api{};api.size=sizeof(api);
        if(!getter || !getter(DORA_GODOT_RUNTIME_SCENE_ABI_VERSION,&api) || api.size<sizeof(api) || api.abi_version!=DORA_GODOT_RUNTIME_SCENE_ABI_VERSION || !api.inspect)
            return {false,"Bundled Godot runtime has no live scene inspection API; rebuild the runtime library"};
        reply=api.inspect(&config,content.c_str());
    } else if (operation == InspectScene) {
		const auto getter = reinterpret_cast<DoraGodotGetSceneAPI>(resolve("dora_godot_get_scene_api"));
		DoraGodotSceneAPI api{};
		api.size = sizeof(api);
		if (!getter || !getter(DORA_GODOT_SCENE_ABI_VERSION, &api) || api.size < sizeof(api) || api.abi_version != DORA_GODOT_SCENE_ABI_VERSION || !api.inspect)
			return {false, "Bundled Godot runtime has no static scene inspection API; rebuild the runtime library"};
		reply = api.inspect(&config, file.c_str(), content.c_str());
	} else if (operation == Import || operation == ImportProject) {
		const auto getter = reinterpret_cast<DoraGodotGetImportAPI>(resolve("dora_godot_get_import_api"));
		DoraGodotImportAPI api{};
		api.size = sizeof(api);
		const bool prepareRuntime = operation == ImportProject && content == "begin-runtime";
		auto version = prepareRuntime ? DORA_GODOT_RUNTIME_IMPORT_ABI_VERSION :
			(operation == ImportProject ? DORA_GODOT_STEPPED_IMPORT_ABI_VERSION : DORA_GODOT_IMPORT_ABI_VERSION);
		bool supported = getter && getter(version, &api);
		// Older runtime libraries still load already-runnable projects directly.
		if (!supported && prepareRuntime) return {true, R"({"success":true})"};
		if (!supported && getter && operation == ImportProject) {
			version = DORA_GODOT_PROJECT_IMPORT_ABI_VERSION;
			api = {};
			api.size = sizeof(api);
			supported = getter(version, &api);
		}
		if (!supported ||
				api.size < sizeof(api) || api.abi_version != version || !api.import_asset)
			return {false, "Bundled Godot runtime has no asset-import settings API; rebuild the runtime library"};
		reply = api.import_asset(&config, operation == ImportProject ? nullptr : file.c_str(),
			version == DORA_GODOT_PROJECT_IMPORT_ABI_VERSION ? "{}" : content.c_str());
	} else {
		const auto getter = reinterpret_cast<DoraGodotGetCheckAPI>(resolve("dora_godot_get_check_api"));
		DoraGodotCheckAPI api{};
		api.size = sizeof(api);
		if (!getter || !getter(DORA_GODOT_CHECK_ABI_VERSION, &api) || api.size < sizeof(api) || api.abi_version != DORA_GODOT_CHECK_ABI_VERSION || !api.check)
			return {false, "Bundled Godot runtime has no compiler-check API; rebuild the runtime library"};
		reply = api.check(&config, file.c_str(), content.c_str());
	}
	return {reply != nullptr, reply ? reply : "Godot service returned no result"};
}
} // namespace GodotRuntimeServices
