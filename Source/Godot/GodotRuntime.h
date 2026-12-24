// Copyright (c) 2026 Dora SSR contributors. MIT license.
#pragma once
#include <memory>
#include <string>
#include <utility>

NS_DORA_BEGIN
class GodotNode;
class GodotSession;
void showGodotRendererNotice(std::string active, std::string requested);
const char* activeGodotRenderingMethod();

// The host device lives for the process. Services and sessions must share
// the same bridge, including when bgfx selected a fallback at startup.
struct GodotRuntime {
    std::shared_ptr<GodotSession> (*createSession)(GodotNode*);
    bool (*clientReserved)();
    std::pair<bool, std::string> (*service)(int, const std::string&, const std::string&, const std::string&, const char*);
    void (*shutdown)();
    std::string (*unsupportedReason)() = nullptr;
};

const GodotRuntime& godotMetalRuntime();
const GodotRuntime& godotD3D12Runtime();
const GodotRuntime& godotGLRuntime();
NS_DORA_END
