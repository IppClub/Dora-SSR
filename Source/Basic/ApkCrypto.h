/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
#pragma once

#include <cstddef>
#include <cstdint>

extern "C" {
using ApkCryptoEntropy = int (*)(void*, unsigned char*, size_t);
struct ApkCryptoBuffer {
	unsigned char* data;
	size_t capacity;
	size_t size;
};

struct ApkCryptoAPI {
	uint32_t size;
	uint32_t version;
	void* (*create)(ApkCryptoEntropy);
	void (*destroy)(void*);
	int (*load)(void*, const unsigned char*, size_t, const unsigned char*, size_t);
	int (*generate)(void*, const char*, const char*, ApkCryptoBuffer*, ApkCryptoBuffer*, ApkCryptoBuffer*);
	int (*sha256)(const unsigned char*, size_t, unsigned char*);
	int (*sign)(void*, const unsigned char*, ApkCryptoBuffer*);
	void (*zeroize)(void*, size_t);
};

}

inline constexpr uint32_t ApkCryptoVersion = 1;
