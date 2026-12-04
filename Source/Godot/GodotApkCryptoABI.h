/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
#pragma once

#include "Basic/ApkCrypto.h"
#include "GodotBridge.h"

inline constexpr uint32_t DoraGodotApkCryptoRequest = 2;

struct DoraGodotApkCrypto {
	DoraGodotAPI header;
	ApkCryptoAPI crypto;
};
