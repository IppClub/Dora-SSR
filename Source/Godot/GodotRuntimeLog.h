#pragma once
#include "GodotBridgeLog.h"
#include "Common/Debug.h"
#include <deque>
#include <string>
#include <string_view>

namespace Dora {
// Owner/render-thread bridge shared by Metal, GL, D3D12 and the Web thunks.
class GodotRuntimeLog {
    using Notice = void (*)(std::string, std::string);
    bool _hasRendererStatus = false;
    Notice _notice;
    DoraGodotLogAPI _api{};
    std::deque<std::string> _errors;
public:
    explicit GodotRuntimeLog(Notice notice = nullptr) : _notice(notice) {}
    template <class Resolve> void connect(Resolve resolve) {
        auto getter = reinterpret_cast<DoraGodotGetLogAPI>(resolve("dora_godot_get_log_api"));
        DoraGodotLogAPI api{}; api.size = sizeof(api);
        if (getter && getter(DORA_GODOT_LOG_ABI_VERSION, &api) && api.size >= sizeof(api)
            && api.abi_version == DORA_GODOT_LOG_ABI_VERSION && api.set_enabled && api.pop) connect(api);
    }
    void connect(DoraGodotLogAPI api) { _api = api; _hasRendererStatus = false; _api.set_enabled(_notice ? DORA_GODOT_LOG_WITH_RENDERER : 1); }
    void beginProject() { pump(); _errors.clear(); }
    void pump() {
        if (!_api.pop) return; // Older libraries retain lastError behavior.
        for (int i = 0; i < 129; ++i) {
            uint32_t level = 0;
            const char *text = _api.pop(&level);
            if (!text) break;
            if (level == DORA_GODOT_LOG_RENDERER) {
                _hasRendererStatus = true;
                const std::string status(text);
                const auto split = status.find('\n');
                if (_notice) _notice(status.substr(0, split), split == std::string::npos ? "" : status.substr(split + 1));
            } else if (level == DORA_GODOT_LOG_WARNING) {
                Warn("[Godot] {}", text);
                constexpr std::string_view prefix = "[Renderer] ";
                if (_notice && !_hasRendererStatus && std::string_view(text).substr(0, prefix.size()) == prefix)
                    _notice({}, text + prefix.size());
            } else {
                Error("[Godot] {}", text);
                if (_errors.size() == 128) _errors.pop_front();
                _errors.emplace_back(text);
            }
        }
    }
    // Return only unreported failure lines. Keep lastError itself unchanged.
    std::string failureText(const std::string &message) {
        pump();
        std::string remaining = message;
        for (const auto &text : _errors) {
            if (remaining == text) return {};
            if (remaining.size() > text.size() && remaining.compare(0, text.size(), text) == 0
                && remaining[text.size()] == '\n') remaining.erase(0, text.size() + 1);
        }
        return remaining;
    }
    void disconnect() { pump(); if (_api.set_enabled) _api.set_enabled(0); _api = {}; _errors.clear(); }
};
}
