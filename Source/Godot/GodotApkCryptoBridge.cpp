/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
#include "Basic/ApkCryptoMbedTLS.h"
#include "Godot/GodotApkCryptoABI.h"

int godot_initialize_shared_psa();

int godot_get_apk_crypto_api(uint32_t requested, DoraGodotAPI* header) {
	if (requested != DoraGodotApkCryptoRequest || !header || header->size < sizeof(DoraGodotApkCrypto)) return 0;
	if (godot_initialize_shared_psa() != PSA_SUCCESS) return 0;
	reinterpret_cast<DoraGodotApkCrypto*>(header)->crypto = DoraApkMbedTLS::api();
	return 1;
}
