// Decoder only. Reuse the bundled BSD-licensed Zstandard sources.
#define ZSTD_DISABLE_ASM 1
#define ZSTD_LEGACY_SUPPORT 0

#define XXH_INLINE_ALL
#define ZSTD_STRIP_ERROR_STRINGS
#define ZSTD_TRACE 0
#include "../3rdParty/Godot/thirdparty/zstd/common/debug.c"
#include "../3rdParty/Godot/thirdparty/zstd/common/entropy_common.c"
#include "../3rdParty/Godot/thirdparty/zstd/common/error_private.c"
#include "../3rdParty/Godot/thirdparty/zstd/common/fse_decompress.c"
#include "../3rdParty/Godot/thirdparty/zstd/common/zstd_common.c"
#include "../3rdParty/Godot/thirdparty/zstd/decompress/huf_decompress.c"
#include "../3rdParty/Godot/thirdparty/zstd/decompress/zstd_ddict.c"
#include "../3rdParty/Godot/thirdparty/zstd/decompress/zstd_decompress.c"
#include "../3rdParty/Godot/thirdparty/zstd/decompress/zstd_decompress_block.c"
