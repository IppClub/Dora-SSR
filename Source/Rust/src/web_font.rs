// Copyright (c) 2026 Li Jin <dragon-fly@qq.com>
// SPDX-License-Identifier: MIT

use std::collections::HashSet;
use ttf_parser::Face;

fn escaped_number(text: &str, delimiter: u8) -> Option<&str> {
	// A malformed escape should not trigger a scan of the rest of a large file.
	let end = text
		.as_bytes()
		.iter()
		.take(12)
		.position(|&c| c == delimiter)?;
	text.get(..end)
}

// Lua may serialize a UTF-8 scalar as several decimal or hex byte escapes.
// Read at most one scalar, including mixed forms such as \xE4\184\173.
fn escaped_utf8(mut text: &str) -> Option<char> {
	let mut bytes = [0u8; 4];
	for i in 0..bytes.len() {
		text = text.strip_prefix('\\')?;
		let (digits, radix) = if let Some(hex) = text.strip_prefix('x') {
			text = hex;
			(2, 16)
		} else {
			(
				text.bytes().take(3).take_while(u8::is_ascii_digit).count(),
				10,
			)
		};
		bytes[i] = u8::from_str_radix(text.get(..digits)?, radix).ok()?;
		text = &text[digits..];
		match std::str::from_utf8(&bytes[..=i]) {
			Ok(s) => return s.chars().next(),
			Err(err) if err.error_len().is_some() => return None,
			Err(_) => {}
		}
	}
	None
}

fn characters(text: &str) -> HashSet<char> {
	let mut chars: HashSet<char> = (' '..='~')
		.chain("　，。！？：；、“”‘’（）《》【】…—·±×÷−％★☆♥♡✓→←↑↓".chars())
		.collect();
	chars.extend(text.chars().filter(|c| !c.is_control()));
	// Keep ordinary UTF-8 as well as Lua/JSON escapes and decimal/hex XML entities.
	for (i, ch) in text
		.char_indices()
		.filter(|(_, ch)| *ch == '\\' || *ch == '&')
	{
		let tail = &text[i + ch.len_utf8()..];
		let code = if let Some(s) = tail.strip_prefix("u{") {
			escaped_number(s, b'}').and_then(|v| u32::from_str_radix(v, 16).ok())
		} else if let Some(s) = tail.strip_prefix('u') {
			let first = s.get(..4).and_then(|v| u16::from_str_radix(v, 16).ok());
			if let Some(hi @ 0xd800..=0xdbff) = first {
				let low = s
					.get(4..10)
					.and_then(|v| v.strip_prefix("\\u"))
					.and_then(|v| u16::from_str_radix(v, 16).ok());
				low.and_then(|lo| char::decode_utf16([hi, lo]).next()?.ok())
					.map(u32::from)
			} else {
				first.map(u32::from)
			}
		} else if ch == '\\' {
			escaped_utf8(&text[i..]).map(u32::from)
		} else if let Some(s) = tail.strip_prefix('#') {
			escaped_number(s, b';').and_then(|v| match v.strip_prefix('x') {
				Some(hex) => u32::from_str_radix(hex, 16).ok(),
				None => v.parse::<u32>().ok(),
			})
		} else {
			None
		};
		if let Some(c) = code.and_then(char::from_u32) {
			chars.insert(c);
		}
	}
	chars
}

// Subset only the verified bundled faces. A format or coverage failure must
// leave the original font in place, including its name and license records.
fn compact(font: &[u8], text: &str) -> Option<Vec<u8>> {
	let original = Face::parse(font, 0).ok()?;
	let mut points = characters(text);
	points.retain(|&c| original.glyph_index(c).is_some());
	let bytes = fontcull::subset_font_data(font, &points, &[]).ok()?;
	if bytes.len() >= font.len() {
		return None;
	}
	let face = Face::parse(&bytes, 0).ok()?;
	if points.iter().any(|&c| face.glyph_index(c).is_none()) {
		return None;
	}
	Some(bytes)
}

/// # Safety
/// The C++ packager owns the writable font slice and the independent UTF-8
/// corpus for the duration of this call. The Emscripten offsets stay fixed.
#[no_mangle]
pub unsafe extern "C" fn dora_web_subset_font(
	font: *mut u8,
	len: usize,
	text: *const u8,
	size: usize,
) -> usize {
	if font.is_null() || text.is_null() || len == 0 {
		return len;
	}
	let buf = std::slice::from_raw_parts_mut(font, len);
	if let Ok(source) = std::str::from_utf8(std::slice::from_raw_parts(text, size)) {
		if let Some(bytes) = compact(buf, source) {
			buf[..bytes.len()].copy_from_slice(&bytes);
			buf[bytes.len()..].fill(0);
			return bytes.len();
		}
	}
	len
}

#[cfg(test)]
mod tests {
	use super::*;

	#[test]
	fn escaped_text() {
		let chars = characters(r"龙\u6e38\u620f\u{7cd6}&#x754C;&#20013;\ud83c\udf53");
		assert!("龙游戏糖界中🍓".chars().all(|c| chars.contains(&c)));
		let bytes = characters(r"\xE4\xB8\xAD\230\150\135");
		assert!(bytes.contains(&'中') && bytes.contains(&'文'));
	}

	#[test]
	fn invalid_input_preserves_font() {
		let mut buf = vec![7u8; 128];
		let original = buf.clone();
		for text in [&b"test"[..], &[0xff][..]] {
			let size = unsafe {
				dora_web_subset_font(buf.as_mut_ptr(), buf.len(), text.as_ptr(), text.len())
			};
			assert_eq!(size, original.len());
			assert_eq!(buf, original);
		}
	}

	#[test]
	fn bundled_faces() {
		for (name, text) in [
			("sarasa-mono-sc-regular.ttf", "果糖工坊护雏中文瓯龘"),
			("NotoEmoji.ttf", "🍓"),
		] {
			let mut font = std::fs::read(format!(
				"{}/../../Assets/Font/{name}",
				env!("CARGO_MANIFEST_DIR")
			))
			.unwrap();
			let size = unsafe {
				dora_web_subset_font(font.as_mut_ptr(), font.len(), text.as_ptr(), text.len())
			};
			assert!(size < font.len() / 5, "{name} size {size}");
			let face = Face::parse(&font[..size], 0).unwrap();
			assert!(text.chars().all(|c| face.glyph_index(c).is_some()));
			assert!(font[size..].iter().all(|&b| b == 0));
		}
	}
}
