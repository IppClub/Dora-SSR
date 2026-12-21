#pragma once

// Dora extensions in the high bits of bgfx::Caps::supported. Backends may
// advertise this only when a readable MSAA depth target resolves on pass end.
#define DORA_BGFX_CAPS_DEPTH_RESOLVE UINT64_C(0x8000000000000000)
