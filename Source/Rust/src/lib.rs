#[macro_use]
extern crate bitflags;

pub use dora_ssr::*;
#[cfg(any(target_os = "macos", target_os = "linux", target_os = "windows", target_os = "ios"))]
mod apk_keystore;
mod bgfx_rs;
#[cfg(not(target_arch = "wasm32"))]
mod web_font;
pub mod dora_3d;
#[cfg(feature = "music")]
pub mod music;
#[cfg(feature = "music")]
mod soundfont;
pub use bgfx_rs::*;

use clap::Parser;

#[cfg(test)]
#[no_mangle]
extern "C" fn str_new(_len: i32) -> i64 {
	0
}

#[cfg(test)]
#[no_mangle]
extern "C" fn str_write(_string: i64, _data: *const u8) {}

#[cfg(test)]
#[no_mangle]
extern "C" fn dora_print_error(_message: i64) {}

#[derive(Parser)]
#[command(
	disable_help_flag = true,
	disable_version_flag = true,
	disable_help_subcommand = true,
	ignore_errors = true,
	override_usage = "dora [OPTIONS]

Options:
      --asset <asset>  Set the asset path"
)]
struct Cli {
	#[arg(long)]
	asset: Option<String>,
	// Consumed by the native host. Keep parsing --asset after this option.
	#[arg(long = "renderer")]
	_renderer: Option<String>,
}

#[no_mangle]
pub extern "C" fn dora_rust_init() -> i32 {
	match Cli::try_parse() {
		Ok(cli) => {
			if let Some(asset) = cli.asset {
				Content::set_asset_path(&asset);
			}
		}
		Err(e) => {
			print_error(&e.to_string());
		}
	}
	return 1;
}
