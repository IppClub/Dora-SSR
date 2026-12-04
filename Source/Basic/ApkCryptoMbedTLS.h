/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
#pragma once

#include "ApkCrypto.h"
#include <mbedtls/ctr_drbg.h>
#include <mbedtls/platform_util.h>
#include <mbedtls/rsa.h>
#include <mbedtls/sha256.h>
#include <mbedtls/x509_crt.h>
#include <cstring>
#include <new>

namespace DoraApkMbedTLS {
struct Key {
	mbedtls_ctr_drbg_context random;
	mbedtls_pk_context key;

	Key() {
		mbedtls_ctr_drbg_init(&random);
		mbedtls_pk_init(&key);
	}
	~Key() {
		mbedtls_pk_free(&key);
		mbedtls_ctr_drbg_free(&random);
	}
};

inline void* create(ApkCryptoEntropy entropy) {
	auto* key = new (std::nothrow) Key;
	if (key && mbedtls_ctr_drbg_seed(&key->random, entropy, nullptr, nullptr, 0) != 0) {
		delete key;
		return nullptr;
	}
	return key;
}

inline void destroy(void* context) {
	delete static_cast<Key*>(context);
}

inline int load(void* context, const unsigned char* key, size_t keySize,
	const unsigned char* publicKey, size_t publicKeySize) {
	auto& identity = *static_cast<Key*>(context);
	mbedtls_pk_free(&identity.key);
	mbedtls_pk_init(&identity.key);
	if (mbedtls_pk_parse_key(&identity.key, key, keySize, nullptr, 0, mbedtls_ctr_drbg_random, &identity.random) != 0
		|| mbedtls_pk_get_type(&identity.key) != MBEDTLS_PK_RSA) return 0;

	mbedtls_pk_context publicContext;
	mbedtls_pk_init(&publicContext);
	bool matches = mbedtls_pk_parse_public_key(&publicContext, publicKey, publicKeySize) == 0
		&& mbedtls_pk_check_pair(&publicContext, &identity.key, mbedtls_ctr_drbg_random, &identity.random) == 0;
	mbedtls_pk_free(&publicContext);
	return matches;
}

struct CertificateWriter {
	mbedtls_x509write_cert context;
	CertificateWriter() { mbedtls_x509write_crt_init(&context); }
	~CertificateWriter() { mbedtls_x509write_crt_free(&context); }
};

inline bool finishDER(ApkCryptoBuffer* buffer, int size) {
	if (size <= 0) return false;
	buffer->size = static_cast<size_t>(size);
	std::memmove(buffer->data, buffer->data + buffer->capacity - buffer->size, buffer->size);
	return true;
}

inline int generate(void* context, const char* from, const char* until,
	ApkCryptoBuffer* privateKey, ApkCryptoBuffer* certDER, ApkCryptoBuffer* publicKey) {
	auto& identity = *static_cast<Key*>(context);
	if (mbedtls_pk_setup(&identity.key, mbedtls_pk_info_from_type(MBEDTLS_PK_RSA)) != 0
		|| mbedtls_rsa_gen_key(mbedtls_pk_rsa(identity.key), mbedtls_ctr_drbg_random, &identity.random, 3072, 65537) != 0) return 0;
	CertificateWriter writer;
	auto* cert = &writer.context;
	mbedtls_x509write_crt_set_subject_key(cert, &identity.key);
	mbedtls_x509write_crt_set_issuer_key(cert, &identity.key);
	mbedtls_x509write_crt_set_md_alg(cert, MBEDTLS_MD_SHA256);
	unsigned char serial[16];
	if (mbedtls_ctr_drbg_random(&identity.random, serial, sizeof(serial)) != 0) return 0;
	serial[0] = (serial[0] & 0x7f) | 1;
	return mbedtls_x509write_crt_set_serial_raw(cert, serial, sizeof(serial)) == 0
		&& mbedtls_x509write_crt_set_subject_name(cert, "CN=Dora Game") == 0
		&& mbedtls_x509write_crt_set_issuer_name(cert, "CN=Dora Game") == 0
		&& mbedtls_x509write_crt_set_validity(cert, from, until) == 0
		&& finishDER(certDER, mbedtls_x509write_crt_der(cert, certDER->data, certDER->capacity,
			mbedtls_ctr_drbg_random, &identity.random))
		&& finishDER(publicKey, mbedtls_pk_write_pubkey_der(&identity.key, publicKey->data, publicKey->capacity))
		&& finishDER(privateKey, mbedtls_pk_write_key_der(&identity.key, privateKey->data, privateKey->capacity));
}

inline int sha256(const unsigned char* data, size_t size, unsigned char* digest) {
	return mbedtls_sha256(data, size, digest, 0) == 0;
}

inline int sign(void* context, const unsigned char* hash, ApkCryptoBuffer* signature) {
	auto& identity = *static_cast<Key*>(context);
	return mbedtls_pk_sign(&identity.key, MBEDTLS_MD_SHA256, hash, 32, signature->data,
		signature->capacity, &signature->size, mbedtls_ctr_drbg_random, &identity.random) == 0;
}

inline ApkCryptoAPI api() {
	return {sizeof(ApkCryptoAPI), ApkCryptoVersion, create, destroy, load, generate, sha256, sign, mbedtls_platform_zeroize};
}
}
