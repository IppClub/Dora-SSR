/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */
#pragma once

#include "ApkCrypto.h"
#include <mbedtls/pk.h>
#include <mbedtls/platform_util.h>
#include <mbedtls/x509_crt.h>
#include <psa/crypto.h>
#include <cstring>
#include <new>

namespace DoraApkMbedTLS {
struct Key {
	mbedtls_pk_context key;

	Key() { mbedtls_pk_init(&key); }
	~Key() { mbedtls_pk_free(&key); }
};

// PSA uses its own platform entropy source. Keep the callback in the ABI so
// hosts can also load an older provider that seeds its DRBG from the callback.
inline void* create(ApkCryptoEntropy) {
	return new (std::nothrow) Key;
}

inline void destroy(void* context) {
	delete static_cast<Key*>(context);
}

inline int load(void* context, const unsigned char* key, size_t keySize,
	const unsigned char* publicKey, size_t publicKeySize) {
	auto& identity = *static_cast<Key*>(context);
	mbedtls_pk_free(&identity.key);
	mbedtls_pk_init(&identity.key);
	if (mbedtls_pk_parse_key(&identity.key, key, keySize, nullptr, 0) != 0
		|| !mbedtls_pk_can_do_psa(&identity.key, PSA_ALG_RSA_PKCS1V15_SIGN(PSA_ALG_SHA_256), PSA_KEY_USAGE_SIGN_HASH)) return 0;

	mbedtls_pk_context publicContext;
	mbedtls_pk_init(&publicContext);
	bool matches = mbedtls_pk_parse_public_key(&publicContext, publicKey, publicKeySize) == 0
		&& mbedtls_pk_check_pair(&publicContext, &identity.key) == 0;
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
	psa_key_attributes_t attributes = PSA_KEY_ATTRIBUTES_INIT;
	psa_set_key_type(&attributes, PSA_KEY_TYPE_RSA_KEY_PAIR);
	psa_set_key_bits(&attributes, 3072);
	psa_set_key_usage_flags(&attributes, PSA_KEY_USAGE_EXPORT);
	psa_key_id_t slot = PSA_KEY_ID_NULL;
	if (psa_generate_key(&attributes, &slot) != PSA_SUCCESS) return 0;
	int copied = mbedtls_pk_copy_from_psa(slot, &identity.key);
	if (psa_destroy_key(slot) != PSA_SUCCESS || copied != 0) return 0;
	CertificateWriter writer;
	auto* cert = &writer.context;
	mbedtls_x509write_crt_set_subject_key(cert, &identity.key);
	mbedtls_x509write_crt_set_issuer_key(cert, &identity.key);
	mbedtls_x509write_crt_set_md_alg(cert, MBEDTLS_MD_SHA256);
	unsigned char serial[16];
	if (psa_generate_random(serial, sizeof(serial)) != PSA_SUCCESS) return 0;
	serial[0] = (serial[0] & 0x7f) | 1;
	return mbedtls_x509write_crt_set_serial_raw(cert, serial, sizeof(serial)) == 0
		&& mbedtls_x509write_crt_set_subject_name(cert, "CN=Dora Game") == 0
		&& mbedtls_x509write_crt_set_issuer_name(cert, "CN=Dora Game") == 0
		&& mbedtls_x509write_crt_set_validity(cert, from, until) == 0
		&& finishDER(certDER, mbedtls_x509write_crt_der(cert, certDER->data, certDER->capacity))
		&& finishDER(publicKey, mbedtls_pk_write_pubkey_der(&identity.key, publicKey->data, publicKey->capacity))
		&& finishDER(privateKey, mbedtls_pk_write_key_der(&identity.key, privateKey->data, privateKey->capacity));
}

inline int sha256(const unsigned char* data, size_t size, unsigned char* digest) {
	size_t length = 0;
	return psa_hash_compute(PSA_ALG_SHA_256, data, size, digest, 32, &length) == PSA_SUCCESS && length == 32;
}

inline int sign(void* context, const unsigned char* hash, ApkCryptoBuffer* signature) {
	auto& identity = *static_cast<Key*>(context);
	return mbedtls_pk_sign(&identity.key, MBEDTLS_MD_SHA256, hash, 32, signature->data,
		signature->capacity, &signature->size) == 0;
}

inline ApkCryptoAPI api() {
	return {sizeof(ApkCryptoAPI), ApkCryptoVersion, create, destroy, load, generate, sha256, sign, mbedtls_platform_zeroize};
}
}
