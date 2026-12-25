// Copyright (c) 2026 Dora SSR contributors. MIT license (see repository LICENSE).
#pragma once
#include "GodotBridge.h"
#include <array>
#include <optional>

namespace Dora {
// Logic-thread display publication protocol. This records the node's logical
// reads; GPU backends additionally use GodotGpuReads to protect every actual
// host frame, including independent aliases of previously displayed textures.
class GodotFrameRing {
public:
    struct Read { uint32_t slot; uint64_t sequence, frame; };
    struct Reservation { uint32_t slot; uint64_t last_read, token; };
    bool configure(uint32_t buffers) {
        if (buffers < 2 || buffers > DORA_GODOT_MAX_BUFFERS) return false;
        _buffers=buffers; _current=0; _sequence=0; _lastFrame=0; _count=0;
        _lastReads.fill(0); _active=true;
        return true;
    }
    bool seed(uint32_t slot, uint64_t sequence) {
        if (!_active || _sequence || slot>=_buffers || !sequence) return false;
        _current=slot; _sequence=sequence; return true;
    }
    std::optional<Read> read(uint64_t frame) {
        if (!_active || !_sequence || frame<=_lastFrame) return std::nullopt;
        _lastFrame=frame; _lastReads[_current]=frame;
        return Read{_current,_sequence,frame};
    }
    // With three slots Vulkan can prepare the next two frames while the
    // logic thread displays the current one. Other backends keep one request.
    std::optional<Reservation> reserve(bool pipeline=false) {
        if (!_active || !_sequence || _count>=(pipeline && _buffers>=3 ? 2u : 1u)) return std::nullopt;
        uint32_t slot=(_count ? _pending[_count-1].slot : _current);
        do { slot=(slot+1)%_buffers; } while (slot==_current);
        const Reservation request{slot,_lastReads[slot],++_token};
        _pending[_count++]=request;
        return request;
    }
    bool publish(const Reservation &reservation, uint64_t sequence) {
        if (sequence<=_sequence || !defer(reservation)) return false;
        _current=reservation.slot; _sequence=sequence; return true;
    }
    bool defer(const Reservation &reservation) {
        if (!_active || !_count || reservation.token!=_pending[0].token
            || reservation.slot!=_pending[0].slot || reservation.last_read!=_pending[0].last_read) return false;
        if (--_count) _pending[0]=_pending[1];
        return true;
    }
    void close() { _active=false; _count=0; }
private:
    std::array<uint64_t,DORA_GODOT_MAX_BUFFERS> _lastReads{};
    std::array<Reservation,2> _pending{};
    uint32_t _count=0;
    uint32_t _buffers=0, _current=0;
    uint64_t _sequence=0, _lastFrame=0, _token=0;
    bool _active=false;
};
}
