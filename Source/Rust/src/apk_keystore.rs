/* Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
 * SPDX-License-Identifier: MIT */

use p12_keystore::{
	Certificate, KeyStore, KeyStoreEntry, Pkcs12Archive, PrivateKey, PrivateKeyChain,
};
use pkcs8::der::{asn1::OctetStringRef, Encode};
use pkcs8::{AlgorithmIdentifierRef, ObjectIdentifier, PrivateKeyInfoRef};
use std::{ffi::c_void, ptr, slice, str};
use x509_parser::parse_x509_certificate;
use zeroize::Zeroizing;

#[repr(C)]
pub struct KeystoreResult {
	owner: *mut Zeroizing<Vec<u8>>,
	data: *const u8,
	size: usize,
}

impl KeystoreResult {
	fn new(result: Option<Zeroizing<Vec<u8>>>) -> Self {
		match result {
			Some(bytes) => {
				let data = bytes.as_ptr();
				let size = bytes.len();
				Self {
					owner: Box::into_raw(Box::new(bytes)),
					data,
					size,
				}
			}
			None => Self {
				owner: ptr::null_mut(),
				data: ptr::null(),
				size: 0,
			},
		}
	}
}

fn write(key: &[u8], cert: &[u8], password: &str) -> Option<Zeroizing<Vec<u8>>> {
	// Mbed TLS serializes RSA private keys as PKCS#1. The keystore uses PKCS#8.
	let algorithm = AlgorithmIdentifierRef {
		oid: ObjectIdentifier::new_unwrap("1.2.840.113549.1.1.1"),
		parameters: Some(pkcs8::der::asn1::AnyRef::NULL),
	};
	let key = PrivateKeyInfoRef::new(algorithm, OctetStringRef::new(key).ok()?);
	let key = Zeroizing::new(key.to_der().ok()?);
	let key = PrivateKey::from_der(&key).ok()?;
	let cert = Certificate::from_der(cert).ok()?;
	let mut store = KeyStore::new();
	store.add_entry(
		"game",
		KeyStoreEntry::PrivateKeyChain(PrivateKeyChain::new("game", key, [cert])),
	);
	Some(Zeroizing::new(store.writer(password).write().ok()?))
}

type ReadIdentity =
	unsafe extern "C" fn(*mut c_void, *const u8, usize, *const u8, usize, *const u8, usize) -> bool;

#[no_mangle]
pub unsafe extern "C" fn dora_apk_keystore_read(
	store: *const u8,
	store_size: usize,
	password: *const u8,
	password_size: usize,
	context: *mut c_void,
	read_identity: ReadIdentity,
) -> bool {
	let store = slice::from_raw_parts(store, store_size);
	let Ok(password) = str::from_utf8(slice::from_raw_parts(password, password_size)) else {
		return false;
	};
	let Ok(archive) = Pkcs12Archive::from_pkcs12(store, password) else {
		return false;
	};
	// Preserve bag order and allow stores without a local key ID. The native
	// signer verifies that the chosen certificate actually matches the key.
	let Some(key) = archive.keys.first() else {
		return false;
	};
	let key = key.key.as_der();
	archive.certs.iter().any(|bag| {
		let cert = bag.cert.as_der();
		let Ok(([], parsed)) = parse_x509_certificate(cert) else {
			return false;
		};
		let public_key = parsed.public_key().raw;
		read_identity(
			context,
			key.as_ptr(),
			key.len(),
			cert.as_ptr(),
			cert.len(),
			public_key.as_ptr(),
			public_key.len(),
		)
	})
}

// Dora supplies valid spans for the duration of this call. The returned span
// stays valid until the caller frees the opaque owner.
#[no_mangle]
pub unsafe extern "C" fn dora_apk_keystore_write(
	key: *const u8,
	key_size: usize,
	cert: *const u8,
	cert_size: usize,
	password: *const u8,
	password_size: usize,
) -> KeystoreResult {
	let key = slice::from_raw_parts(key, key_size);
	let cert = slice::from_raw_parts(cert, cert_size);
	let password = str::from_utf8(slice::from_raw_parts(password, password_size));
	KeystoreResult::new(
		password
			.ok()
			.and_then(|password| write(key, cert, password)),
	)
}

#[no_mangle]
pub unsafe extern "C" fn dora_apk_keystore_free(owner: *mut Zeroizing<Vec<u8>>) {
	drop(Box::from_raw(owner));
}

// Called by the native signer before an optional Godot runtime is initialized.
#[no_mangle]
pub unsafe extern "C" fn dora_apk_entropy(
	_context: *mut c_void,
	data: *mut u8,
	size: usize,
) -> std::ffi::c_int {
	if getrandom::fill_uninit(slice::from_raw_parts_mut(
		data.cast::<std::mem::MaybeUninit<u8>>(),
		size,
	))
	.is_ok()
	{
		0
	} else {
		-1
	}
}
