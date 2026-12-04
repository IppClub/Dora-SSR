/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
#include "Basic/ApkCryptoMbedTLS.h"
#include "Godot/GodotApkCryptoABI.h"

void godot_initialize_mbedtls_threading();

int godot_get_apk_crypto_api(uint32_t requested, DoraGodotAPI* header) {
	if (requested != DoraGodotApkCryptoRequest || !header || header->size < sizeof(DoraGodotApkCrypto)) return 0;
	godot_initialize_mbedtls_threading();
	reinterpret_cast<DoraGodotApkCrypto*>(header)->crypto = DoraApkMbedTLS::api();
	return 1;
}
