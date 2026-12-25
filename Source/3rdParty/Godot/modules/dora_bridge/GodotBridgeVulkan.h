// Copyright (c) 2026 Dora SSR contributors. MIT license.
#pragma once
#include <stdint.h>

// Borrowed dispatchable handles remain valid until native shutdown.
// Queue submission is serialized across both libraries.
struct DoraGodotVulkan {
    uint32_t size;
    void *instance, *physical, *device;
    uint32_t family;
    void (*lock)();
    void (*unlock)();
};
using DoraGodotBindVulkan = int (*)(void *, uint32_t, uint32_t, const uint64_t *, uint32_t);
