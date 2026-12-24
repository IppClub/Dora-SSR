// Directory discovery and isolated project caches for the embedded importer.
#pragma once

#include "core/io/resource_format_binary.h"
#include "core/version.h"
#include "scene/resources/resource_format_text.h"

#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <deque>
#include <fstream>
#include <future>
#include <iomanip>
#include <iterator>
#include <map>
#include <memory>
#include <set>
#include <thread>
#include <vector>

namespace DoraGodotAssetImport {
namespace fs = std::filesystem;

inline String resource_path(const fs::path &path) {
	const auto utf8 = path.generic_u8string();
	return String::utf8(reinterpret_cast<const char *>(utf8.c_str()));
}

inline bool hidden_directory(const fs::path &path) {
	const auto name = path.filename().native();
	return (!name.empty() && name.front() == '.') || path.filename() == "node_modules";
}

inline bool ignores_godot_imports(const fs::path &directory) {
	std::error_code error;
	return fs::is_regular_file(fs::symlink_status(directory / ".gdignore", error));
}

// A project at the requested root takes precedence. Stop descending on a
// project boundary so subprojects do not count as competing candidates.
inline void find_projects(const fs::path &directory, std::vector<fs::path> &projects, std::error_code &error) {
	if (fs::is_regular_file(fs::symlink_status(directory / "project.godot", error))) {
		projects.push_back(directory);
		return;
	}
	if (error == std::errc::no_such_file_or_directory) error.clear();
	for (fs::directory_iterator it(directory, error), end; !error && it != end; it.increment(error)) {
		if (fs::is_directory(it->symlink_status(error)) && !hidden_directory(it->path()) &&
				!ignores_godot_imports(it->path())) {
			find_projects(it->path(), projects, error);
		}
	}
}

struct ProjectAsset {
	fs::path relative;
	Dictionary settings;
	String uid;
	bool model = false;
	String cached_output;
};

inline constexpr const char *cache_version = "Dora project cache v2 " GODOT_VERSION_FULL_CONFIG " source-uids-ctex";
inline constexpr const char *inputs_name = ".dora-import-inputs";
using ImportClock = std::chrono::steady_clock;

inline bool is_model_asset(const String &ext) {
	return ext == ".gltf" || ext == ".glb";
}

// Godot's texture importer only decodes still WebP images. Animated sources
// carry the animation flag (bit 1) in the first, extended VP8X chunk.
inline bool is_animated_webp(const fs::path &path) {
	std::ifstream stream(path, std::ios::binary);
	std::array<char, 21> header;
	return stream.read(header.data(), header.size()) &&
			std::equal(header.begin(), header.begin() + 4, "RIFF") &&
			std::equal(header.begin() + 8, header.begin() + 20, "WEBPVP8X\x0a\x00\x00\x00") &&
			(header[20] & 0x02) != 0;
}

inline bool is_import_asset(const String &ext) {
	return is_model_asset(ext) || is_image_asset(ext.trim_prefix(".")) || ext == ".wav" || ext == ".ogg" ||
			ext == ".mp3" || ext == ".ttf" || ext == ".otf" || ext == ".woff" || ext == ".woff2" || ext == ".fnt";
}

inline bool is_import_output(const fs::path &root, const fs::path &relative) {
	std::error_code error;
	const auto file = fs::canonical(root / relative, error);
	return !error && inside(root, file) && fs::is_regular_file(file, error) &&
			fs::file_size(file, error) > 0 && !error;
}

inline bool has_import_outputs(const fs::path &source, const ConfigFile &metadata) {
	const String importer = metadata.get_value("remap", "importer", String());
	if (importer == "keep" || importer == "skip") return true;
	if (!metadata.has_section("remap") || !bool(metadata.get_value("remap", "valid", true))) return false;
	const auto valid_output = [&](const String &path) {
		return path.begins_with("res://") && is_import_output(source, fs::u8path(path.substr(6).utf8().get_data()));
	};
	bool has_remap = false;
	for (const String &key : metadata.get_section_keys("remap")) {
		if (key != "path" && !key.begins_with("path.")) continue;
		if (!valid_output(metadata.get_value("remap", key))) return false;
		has_remap = true;
	}
	if (!has_remap) return false;
	const Array outputs = metadata.get_value("deps", "dest_files", Array());
	for (int i = 0; i < outputs.size(); ++i) {
		if (!valid_output(outputs[i])) return false;
	}
	return true;
}

struct ProjectImport {
	struct TextureEncoding {
		size_t asset;
		String output;
		Error decode_error;
		std::future<Error> encoding;
	};

	std::string request;
	fs::path source, prepared, staging, marker;
	String digest;
	std::map<fs::path, String> hashes;
	std::vector<ProjectAsset> assets;
	std::vector<fs::path> source_uid_files;
	std::vector<String> outputs;
	std::vector<String> skipped_formats;
	std::atomic<bool> cancelled{false};
	std::future<String> planning;
	std::deque<TextureEncoding> textures;
	std::unique_ptr<PreparedModel> model;
	std::array<std::future<void>, 2> mesh_workers;
	size_t texture_scan = 0;
	String conversion_error;
	bool owned = false;
	bool cached = false;
	bool runtime_start = false;
	bool source_ready = false;
	bool loaded = false;
	size_t next = 0;
	int imported = 0;

	explicit ProjectImport(std::string path, bool for_runtime) : request(std::move(path)), runtime_start(for_runtime) {}

	~ProjectImport() {
		if (planning.valid()) {
			cancelled = true;
			planning.wait();
		}
		wait_for_workers();
		if (!staging.empty()) {
			std::error_code error;
			fs::remove_all(staging, error);
		}
	}

	void wait_for_workers() const {
		for (const auto &texture : textures) {
			if (texture.encoding.valid()) texture.encoding.wait();
		}
		for (const auto &worker : mesh_workers) {
			if (worker.valid()) worker.wait();
		}
	}

	static bool texture_ready(const TextureEncoding &texture) {
		return !texture.encoding.valid() || texture.encoding.wait_for(std::chrono::seconds(0)) == std::future_status::ready;
	}

	bool mesh_ready() const {
		return std::all_of(mesh_workers.begin(), mesh_workers.end(), [](const auto &worker) {
			return !worker.valid() || worker.wait_for(std::chrono::seconds(0)) == std::future_status::ready;
		});
	}

	bool workers_ready() const {
		return std::all_of(textures.begin(), textures.end(), texture_ready) && mesh_ready();
	}

	String queue_mesh_decode() {
#ifndef WEB_ENABLED
		const auto &asset = assets[next];
		if (model || !asset.model || resource_path(asset.relative.extension()).to_lower() != ".glb") return {};
		// Models are last. All preceding texture jobs have been collected before
		// starting mesh workers, so both phases share the same concurrency limit.
		model = std::make_unique<PreparedModel>();
		model->document.instantiate();
		model->state.instantiate();
		model->state->set_handle_binary_image(GLTFState::HANDLE_BINARY_EMBED_AS_UNCOMPRESSED);
		const String path = "res://" + resource_path(asset.relative);
		const Error error = model->document->begin_file_mesh_decode(path, model->state, model->decoded);
		if (error != OK) return vformat("Godot model preparation failed (%d): %s", error, path);
		const int64_t count = model->decoded.size();
		if (count == 0) return {};
		auto *jobs = model->decoded.ptrw();
		const int64_t lanes = std::min<int64_t>(mesh_workers.size(), count);
		for (int64_t lane = 0; lane < lanes; ++lane) {
			mesh_workers[lane] = std::async(std::launch::async, [state = model->state, jobs, count, lane, lanes] {
				for (int64_t i = lane; i < count; i += lanes) {
					GLTFDocument::decode_mesh_accessor(state, jobs[i]);
				}
			});
		}
#endif
		return {};
	}

	void queue_texture() {
#ifndef WEB_ENABLED
		// Limit in-flight images (including completed jobs) to bound memory and
		// keep the cache publisher from falling behind the encoders.
		constexpr size_t max_queued_textures = 2;
		if (textures.size() >= max_queued_textures) return;
		texture_scan = std::max(texture_scan, next);
		while (texture_scan < assets.size()) {
			const size_t index = texture_scan++;
			const auto &asset = assets[index];
			if (!asset.cached_output.is_empty() || !is_image_asset(resource_path(asset.relative.extension()).trim_prefix(".").to_lower())) continue;
			const String source_path = resource_path(staging / asset.relative);
			const String output = resource_path(staging / ".godot") + "/dora-encoding-" + itos(int64_t(index)) + ".ctex";
			Ref<Image> pixels;
			pixels.instantiate();
			const Error error = ImageLoader::load_image(source_path, pixels);
			auto &job = textures.emplace_back(TextureEncoding{ index, output, error, {} });
			if (error == OK) {
				const bool mipmaps = asset.settings.get("mipmaps", false);
				// The worker owns the decoded image and only accesses absolute paths.
				// Godot resource metadata and UIDs are published on the import thread.
				job.encoding = std::async(std::launch::async, [pixels, source_path, output, mipmaps] {
					return encode_imported_texture(pixels, source_path, output, mipmaps);
				});
			}
			return;
		}
#endif
	}

	bool load_cached_metadata(const fs::path &sidecar, ConfigFile &metadata) const {
		std::error_code error;
		const auto previous_sidecar = prepared / sidecar;
		if (!fs::is_regular_file(fs::symlink_status(previous_sidecar, error))) return false;
		const auto resolved_sidecar = fs::canonical(previous_sidecar, error);
		return !error && inside(prepared, resolved_sidecar) && metadata.load(resource_path(resolved_sidecar)) == OK &&
				int(metadata.get_value("dora", "import_version", 0)) == 1;
	}

	String seed_cached_asset(const fs::path &relative, const fs::path &sidecar, const fs::path &destination_cache,
			ConfigFile &metadata) const {
		if (String(metadata.get_value("dora", "source_sha256", String())) != hashes.at(relative) ||
				metadata.get_value("dora", "settings", Dictionary()).get_type() != Variant::DICTIONARY) return {};
		const String path = metadata.get_value("remap", "path", String());
		const String local = "res://" + resource_path(relative);
		const String ext = local.get_extension().to_lower();
		const String suffix = is_image_asset(ext) ? "ctex" : ext == "ogg" ? "oggvorbisstr" : ext == "mp3" ? "mp3str" : "res";
		const String expected = "res://.godot/imported/" + local.get_file() + "-" + local.md5_text() + "." + suffix;
		if (path != expected || ResourceUID::get_singleton()->text_to_id(metadata.get_value("remap", "uid", String())) ==
				ResourceUID::INVALID_ID) return {};
		std::error_code error;
		const auto output = fs::u8path(path.get_file().utf8().get_data());
		const auto previous_output = prepared / ".godot" / "imported" / output;
		if (!fs::is_regular_file(fs::symlink_status(previous_output, error))) return {};
		const auto resolved_output = fs::canonical(previous_output, error);
		if (error || !inside(prepared, resolved_output)) return {};
		const auto staged_output = destination_cache / output;
		if (!fs::copy_file(resolved_output, staged_output, error)) return {};
		const auto output_hash = FileAccess::get_sha256(resource_path(staged_output));
		if (output_hash.is_empty() || String(metadata.get_value("dora", "output_sha256", String())) != output_hash) return {};
		if (metadata.save(resource_path(staging / sidecar)) != OK) return {};
		return path.trim_prefix("res://");
	}

	String resolve_source() {
		std::error_code error;
		const auto root = fs::canonical(fs::u8path(request), error);
		if (error || !fs::is_directory(root, error)) return "Invalid project directory";

		std::vector<fs::path> projects;
		find_projects(root, projects, error);
		if (error) return "Cannot scan directory for Godot projects";
		if (projects.empty()) return "No project.godot found";
		const auto depth = [](const fs::path &path) { return std::distance(path.begin(), path.end()); };
		const auto nearest = depth(*std::min_element(projects.begin(), projects.end(),
				[&](const fs::path &a, const fs::path &b) { return depth(a) < depth(b); }));
		projects.erase(std::remove_if(projects.begin(), projects.end(),
				[&](const fs::path &path) { return depth(path) > nearest; }), projects.end());
		if (projects.size() != 1) {
			std::sort(projects.begin(), projects.end());
			String message = "Multiple Godot projects found. Choose one directory:";
			for (const auto &project : projects) message += "\n" + resource_path(project.lexically_relative(root));
			return message;
		}

		source = projects.front();
		return {};
	}

	String prepare() {
		if (source.empty()) {
			const String failure = resolve_source();
			if (!failure.is_empty()) return failure;
		}
		std::error_code error;

		const auto cache = source / ".godot";
		prepared = cache / "dora-project";
		marker = prepared / ".dora-source-snapshot";
		for (const auto &path : {cache, prepared, marker}) {
			if (fs::is_symlink(fs::symlink_status(path, error))) return "Godot cache path is a symlink";
			if (error && error != std::errc::no_such_file_or_directory) return "Cannot inspect Godot cache";
			error.clear();
		}

		std::vector<fs::path> files;
		std::set<fs::path> ignored_import_directories;
		for (fs::recursive_directory_iterator it(source, error), end; !error && it != end; it.increment(error)) {
			const auto status = it->symlink_status(error);
			if (fs::is_directory(status)) {
				if (hidden_directory(it->path())) it.disable_recursion_pending();
				else if (ignores_godot_imports(it->path())) ignored_import_directories.insert(it->path().lexically_relative(source));
			}
			if (fs::is_regular_file(status)) files.push_back(it->path().lexically_relative(source));
		}
		if (error) return "Cannot scan Godot project files";
		const auto imports_allowed = [&](const fs::path &relative) {
			for (auto directory = relative.parent_path(); !directory.empty(); directory = directory.parent_path()) {
				if (ignored_import_directories.count(directory) != 0) return false;
			}
			return true;
		};
		std::sort(files.begin(), files.end());
		const std::set<fs::path> source_files(files.begin(), files.end());
		for (const auto &relative : files) {
			if (!imports_allowed(relative)) continue;
			const String ext = resource_path(relative.extension()).to_lower();
			if (ext == ".uid" && source_files.count(fs::path(relative).replace_extension()) != 0) {
				source_uid_files.push_back(relative);
			} else if (ext == ".tscn" || ext == ".tres" || ext == ".scn" || ext == ".res") {
				source_uid_files.push_back(relative);
			}
		}
		if (runtime_start) {
			bool needs_import = false;
			for (const auto &relative : files) {
				if (cancelled) return "Godot project import cancelled";
				if (needs_import) break;
				if (!imports_allowed(relative) || relative.extension() == ".import") continue;
				auto sidecar = relative;
				sidecar += ".import";
				if (source_files.count(sidecar) == 0) {
					needs_import = is_import_asset(resource_path(relative.extension()).to_lower());
				} else {
					Ref<ConfigFile> metadata;
					metadata.instantiate();
					needs_import = metadata->load(resource_path(source / sidecar)) != OK ||
							!has_import_outputs(source, **metadata);
				}
			}
			if (!needs_import) {
				source_ready = true;
				prepared = source;
				return {};
			}
		}
		String signature = "Dora project import v1\n";
		for (const auto &relative : files) {
			if (cancelled) return "Godot project import cancelled";
			const auto hash = FileAccess::get_sha256(resource_path(source / relative));
			if (hash.is_empty()) return "Cannot read source file: " + resource_path(relative);
			hashes.emplace(relative, hash);
			signature += resource_path(relative) + ":" + hash + "\n";
		}
		const String legacy_digest = signature.sha256_text();
		const String import_policy = ignored_import_directories.empty() ? String() : String("Respect .gdignore\n");
		digest = (String(cache_version) + "\n" + import_policy + legacy_digest).sha256_text();
		// The snapshot is published last. Its output list lets a missing generated
		// resource invalidate the cache even when the original inputs stayed intact.
		bool reusable = false;
		if (fs::is_regular_file(marker, error)) {
			std::ifstream snapshot(marker);
			std::string version;
			std::getline(snapshot, version);
			reusable = version == cache_version;
			owned = version.rfind("Dora project cache v2 ", 0) == 0 || version == "Dora project cache v1";
		}
		if (reusable) {
			std::ifstream snapshot(marker);
			std::string line;
			std::getline(snapshot, line);
			std::getline(snapshot, line);
			bool complete = line == digest.utf8().get_data();
			while (complete && std::getline(snapshot, line)) {
				complete = is_import_output(prepared, fs::u8path(line));
			}
			for (const auto &relative : files) {
				if (!complete || relative.extension() == ".import") continue;
				complete = fs::is_regular_file(fs::symlink_status(prepared / relative, error));
			}
			if (complete && snapshot.eof()) {
				cached = true;
				return {};
			}
		}
		error.clear();
		if (fs::exists(prepared, error) && !owned) return "The Dora project cache directory is already in use";
		error.clear();
		fs::create_directories(cache, error);
		staging = cache / ("dora-project-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
		if (error || !fs::create_directory(staging, error)) {
			staging.clear();
			return "Cannot create an isolated Godot project cache";
		}
		if (cancelled) return "Godot project import cancelled";
		const auto destination_cache = staging / ".godot" / "imported";
		fs::create_directories(destination_cache, error);
		if (error) return "Cannot create Godot import cache";

		std::map<fs::path, String> previous;
		if (reusable && fs::is_regular_file(fs::symlink_status(prepared / inputs_name, error))) {
			std::ifstream inputs(prepared / inputs_name);
			std::string path, hash;
			while (inputs >> std::quoted(path) >> hash) {
				previous.emplace(fs::u8path(path), String::utf8(hash.c_str()));
			}
		}
		const auto unchanged = [&](const fs::path &path) {
			const auto current = hashes.find(path);
			const auto old = previous.find(path);
			if (current == hashes.end()) return old == previous.end();
			return old != previous.end() && current->second == old->second;
		};
		for (const auto &relative : files) {
			if (cancelled) return "Godot project import cancelled";
			if (relative.extension() == ".import") continue;
			const auto destination = staging / relative;
			fs::create_directories(destination.parent_path(), error);
			if (error || !fs::copy_file(source / relative, destination, error)) return "Cannot copy project file" ": " + resource_path(relative);

			// Antivirus scanners can briefly hold a freshly written copy; a failed
			// read yields an empty hash, which must not be reported as a source
			// change. Retry a few times before comparing.
			const auto staged_hash = [&]() {
				for (int attempt = 0; attempt < 4; ++attempt) {
					const String hash = FileAccess::get_sha256(resource_path(destination));
					if (!hash.is_empty()) return hash;
					std::this_thread::sleep_for(std::chrono::milliseconds(25 << attempt));
				}
				return String();
			};
			if (staged_hash() != hashes.at(relative)) {
				// A mismatch either means the source really changed mid-import, or
				// (on very large trees) reading the fresh copy failed transiently -
				// the failing file differs between runs in that case. Check the
				// source before retrying the copy. After a successful retry,
				// warn if the staged hash still cannot be confirmed.
				if (FileAccess::get_sha256(resource_path(source / relative)) != hashes.at(relative)) {
					return "Source file changed during Godot import: " + resource_path(relative);
				}
				fs::remove(destination, error);
				error.clear();
				if (!fs::copy_file(source / relative, destination, error)) {
					return "Cannot copy project file" ": " + resource_path(relative);
				}
				if (staged_hash() != hashes.at(relative)) {
					WARN_PRINT(vformat("Could not verify copied Godot project file: %s", resource_path(relative)));
				}
				error.clear();
			}

			// Keep source files available to scripts, but do not convert resources
			// in directories the Godot editor excludes from its import scan.
			if (!imports_allowed(relative)) continue;

			const String ext = resource_path(relative.extension()).to_lower();
			const bool model = is_model_asset(ext);
			const bool supported = is_import_asset(ext);
			auto sidecar = relative;
			sidecar += ".import";
			Ref<ConfigFile> metadata;
			metadata.instantiate();
			const auto sidecarStatus = fs::symlink_status(source / sidecar, error);
			const bool has_metadata = fs::is_regular_file(sidecarStatus);
			if (has_metadata && metadata->load(resource_path(source / sidecar)) != OK) return "Cannot read Godot import settings" ": " + resource_path(relative);
			if (has_metadata != (hashes.count(sidecar) != 0) ||
					(has_metadata && FileAccess::get_sha256(resource_path(source / sidecar)) != hashes.at(sidecar))) {
				return "Import settings changed during Godot import: " + resource_path(relative);
			}
			const String importer = metadata->get_value("remap", "importer", String());
			if (importer == "skip" || importer == "keep") {
				if (!fs::copy_file(source / sidecar, staging / sidecar, error)) return "Cannot copy Godot import settings" ": " + resource_path(relative);
				continue;
			}
			if (ext == ".webp" && is_animated_webp(destination)) {
				skipped_formats.push_back(resource_path(relative));
				continue;
			}
			if (!supported) {
				if (!has_metadata) continue;
				// CSV translation sources can be skipped when the project ships
				// standalone translations. Blender authoring files can coexist with
				// exported GLB assets, and importing them would require Blender.
				if (!(ext == ".csv" && importer == "csv_translation") && !(ext == ".blend" && importer == "scene")) {
					return "This Godot import format is not supported by Dora" ": " + resource_path(relative);
				}
				skipped_formats.push_back(resource_path(relative));
				continue;
			}
			Dictionary settings;
			if (bool(metadata->get_value("params", "mipmaps/generate", false))) settings["mipmaps"] = true;
			if (bool(metadata->get_value("params", "loop", false)) || int(metadata->get_value("params", "edit/loop_mode", 0)) == 2) {
				settings["loop"] = true;
				if (ext != ".wav") settings["loopOffsetSeconds"] = metadata->get_value("params", "loop_offset", 0.0);
			}
			String uid = metadata->get_value("remap", "uid", String());
			String cached_output;
			ConfigFile previous_metadata;
			if (owned && load_cached_metadata(sidecar, previous_metadata)) {
				const String previous_uid = previous_metadata.get_value("remap", "uid", String());
				// Models and bitmap fonts may read other files during conversion.
				if ((uid.is_empty() || uid == previous_uid) && !model && ext != ".fnt" &&
						unchanged(relative) && unchanged(sidecar)) {
					cached_output = seed_cached_asset(relative, sidecar, destination_cache, previous_metadata);
				}
				if (uid.is_empty()) uid = previous_uid;
			}
			assets.push_back({ relative, settings, uid, model, cached_output });
		}
		std::stable_partition(assets.begin(), assets.end(), [](const ProjectAsset &asset) { return !asset.model; });
		return {};
	}

	const char *progress() const {
		Dictionary value;
		value["success"] = true;
		value["status"] = "pending";
		value["completed"] = int64_t(next);
		value["total"] = int64_t(assets.size());
		result = JSON::stringify(value).utf8().get_data();
		return result.c_str();
	}

	const char *success() const {
		Dictionary value;
		value["success"] = true;
		value["sourceProject"] = resource_path(source);
		value["project"] = resource_path(prepared);
		value["imported"] = imported;
		value["reused"] = int64_t(next) - imported;
		value["cached"] = cached;
		Array skipped;
		for (const String &path : skipped_formats) skipped.push_back(path);
		value["skippedFormats"] = skipped;
		if (!skipped_formats.empty()) {
			String listing;
			for (const String &path : skipped_formats) {
				if (!listing.is_empty()) listing += ", ";
				if (listing.length() > 400) {
					listing += "...";
					break;
				}
				listing += path;
			}
			WARN_PRINT(vformat("Dora Godot import skipped %d unsupported source file(s): %s",
					static_cast<int64_t>(skipped_formats.size()), listing));
		}
		result = JSON::stringify(value).utf8().get_data();
		return result.c_str();
	}

	String convert_next() {
		const auto &asset = assets[next];
		if (!asset.cached_output.is_empty()) {
			const String relative = resource_path(asset.relative);
			register_import_uid(ResourceUID::get_singleton()->text_to_id(asset.uid), "res://" + relative);
			outputs.push_back(asset.cached_output);
			outputs.push_back(relative + ".import");
			++next;
			return {};
		}
		const auto destination = resource_path(staging / asset.relative);
		if (!asset.uid.is_empty()) {
			ConfigFile seed;
			seed.set_value("remap", "uid", asset.uid);
			seed.set_value("dora", "import_version", 1);
			if (seed.save(destination + ".import") != OK) return "Cannot preserve Godot resource UID: " + destination;
		}
		Dictionary options;
		options["settings"] = asset.settings;
		const auto encoded = JSON::stringify(options).utf8();
		String encoded_texture;
		if (!textures.empty() && textures.front().asset == next) {
			auto &texture = textures.front();
			const Error error = texture.encoding.valid() ? texture.encoding.get() : texture.decode_error;
			if (error != OK) return vformat("Godot texture encoding failed (%d): %s", error, destination);
			encoded_texture = texture.output;
			textures.pop_front();
		}
		for (auto &worker : mesh_workers) {
			if (worker.valid()) worker.get();
		}
		const char *converted = convert(staging.u8string().c_str(), destination.utf8().get_data(), encoded.get_data(), false, encoded_texture, model.get());
		model.reset();
		if (!encoded_texture.is_empty()) DirAccess::remove_absolute(encoded_texture);
		const Dictionary response = JSON::parse_string(String::utf8(converted));
		if (!bool(response["success"])) return response["message"];
		if (String(response["status"]) == "imported") ++imported;
		outputs.push_back(String(response["output"]).trim_prefix("res://"));
		outputs.push_back(resource_path(asset.relative) + ".import");
		++next;
		return {};
	}

	void register_source_uids() const {
		Ref<ResourceFormatLoaderBinary> binary_loader;
		binary_loader.instantiate();
		auto *uids = ResourceUID::get_singleton();
		for (const auto &relative : source_uid_files) {
			String path = "res://" + resource_path(relative);
			const String ext = path.get_extension().to_lower();
			ResourceUID::ID uid;
			if (ext == "uid") {
				uid = uids->text_to_id(FileAccess::get_file_as_string(path).strip_edges());
				path = path.get_basename();
			} else if (ext == "tscn" || ext == "tres") {
				uid = ResourceFormatLoaderText::singleton->get_resource_uid(path);
			} else {
				uid = binary_loader->get_resource_uid(path);
			}
			if (uid != ResourceUID::INVALID_ID && !uids->has_id(uid)) uids->add_id(uid, path);
		}
	}

	bool needs_uid_cache() const {
		return !assets.empty() || !source_uid_files.empty();
	}

	String publish() const {
		std::ofstream inputs(staging / inputs_name);
		for (const auto &[path, hash] : hashes) {
			inputs << std::quoted(path.generic_u8string()) << " " << hash.utf8().get_data() << "\n";
		}
		inputs.close();
		if (!inputs) return "Cannot save Godot source fingerprints";

		std::ofstream snapshot(staging / marker.filename());
		snapshot << cache_version << "\n" << digest.utf8().get_data() << "\n";
		if (needs_uid_cache()) snapshot << ".godot/uid_cache.bin\n";
		snapshot << inputs_name << "\n";
		for (const auto &output : outputs) snapshot << output.utf8().get_data() << "\n";
		snapshot.close();
		if (!snapshot) return "Cannot save Dora project snapshot";

		// Keep the last complete snapshot available if promotion fails.
		std::error_code error;
		auto backup = staging;
		backup += ".previous";
		if (owned) {
			fs::rename(prepared, backup, error);
			if (error) return "Cannot preserve previous Dora project cache";
		}
		fs::rename(staging, prepared, error);
		if (error) {
			if (owned) {
				std::error_code restore_error;
				fs::rename(backup, prepared, restore_error);
				if (restore_error) return "Cannot publish cache; previous cache remains at " + resource_path(backup);
			}
			return "Cannot publish Dora project cache";
		}
		if (owned) fs::remove_all(backup, error);
		return {};
	}
};

inline std::unique_ptr<ProjectImport> project_import;

template <class Runtime>
inline void cancel_project_import(Runtime &runtime) {
	if (!project_import) return;
	project_import->wait_for_workers();
	if (project_import->loaded) DoraGodotProject::unload(runtime.instance);
	project_import.reset();
}

template <class Runtime, class Boot>
inline const char *import_project(Runtime &runtime, const DoraGodotConfig *config, const char *options, Boot boot) {
	const String input = String::utf8(config->project_path);
	const String action = String::utf8(options ? options : "");
	const bool runtime_start = action == "begin-runtime";
	const bool sliced = runtime_start || action == "begin" || action == "step" || action == "cancel";
	if (action == "cancel") {
		if (project_import) {
			project_import->cancelled = true;
			if ((project_import->planning.valid() &&
						project_import->planning.wait_for(std::chrono::seconds(0)) != std::future_status::ready) ||
					!project_import->workers_ready()) {
				// Keep staging and the runtime alive until their workers return.
				Dictionary value;
				value["status"] = "pending";
				result = JSON::stringify(value).utf8().get_data();
				return result.c_str();
			}
		}
		cancel_project_import(runtime);
		return reply(input, "failed", "Godot project import cancelled");
	}
	if (action != "step") {
		if (project_import || runtime.active || runtime.terminated) {
			return reply(input, "failed", "Stop the running Godot project or import before starting another import");
		}
		auto pending = std::make_unique<ProjectImport>(config->project_path, runtime_start);
		if (!runtime.instance) {
			// The first service fixes the process renderer. Resolve containers
			// before boot and reuse that same project during preparation.
			const String failure = pending->resolve_source();
			if (!failure.is_empty()) return reply(input, "failed", failure);
			const auto path = pending->source.u8string();
			const auto method = DoraGodotRenderer::override_method(config).utf8();
			DoraGodotRendererConfig resolved{*config, method.get_data()};
			resolved.base.size = sizeof(resolved);
			resolved.base.project_path = reinterpret_cast<const char *>(path.c_str());
			if (!boot(&resolved.base)) return reply(input, "failed", String::utf8(runtime.error.c_str()));
		}
		project_import = std::move(pending);
		if (sliced) {
#ifndef WEB_ENABLED
			auto *job = project_import.get();
			job->planning = std::async(std::launch::async, [job] { return job->prepare(); });
			// The worker owns preparation; only report its fields after joining.
#endif
			// On Web, prepare on the next render turn in the browser-owned file system.
			Dictionary value;
			value["status"] = "pending";
			result = JSON::stringify(value).utf8().get_data();
			return result.c_str();
		}
	}
	if (!project_import) return reply(input, "failed", "No Godot project import is pending");
	auto &job = *project_import;
	const auto finish = [&](const String &error) {
		const char *response = error.is_empty() ? job.success() : reply(input, "failed", error);
		cancel_project_import(runtime);
		return response;
	};
	if (!job.conversion_error.is_empty()) {
		if (!job.workers_ready()) return job.progress();
		return finish(job.conversion_error);
	}
	if (!job.loaded) {
		String error;
		if (job.planning.valid()) {
			if (job.planning.wait_for(std::chrono::seconds(0)) != std::future_status::ready) {
				Dictionary value;
				value["status"] = "pending";
				result = JSON::stringify(value).utf8().get_data();
				return result.c_str();
			}
			error = job.planning.get();
		} else {
			error = job.prepare();
		}
		if (!error.is_empty() || job.cached || job.source_ready) return finish(error);
		job.loaded = true;
		if (!DoraGodotProject::load(runtime.instance, reinterpret_cast<const char *>(job.staging.u8string().c_str()), "", 1, 1, runtime.error, false)) {
			return finish(String::utf8(runtime.error.c_str()));
		}
		job.register_source_uids();
		if (sliced) return job.progress();
	}
	const auto deadline = ImportClock::now() + std::chrono::milliseconds(6);
	while (job.next < job.assets.size()) {
		if (sliced) {
			job.queue_texture();
			const String model_error = job.queue_mesh_decode();
			if (!model_error.is_empty()) return finish(model_error);
			if (!job.mesh_ready()) return job.progress();
			if (!job.textures.empty() && job.textures.front().asset == job.next &&
					!ProjectImport::texture_ready(job.textures.front())) return job.progress();
		}
		const auto error = job.convert_next();
		if (!error.is_empty()) {
			job.conversion_error = error;
			if (!job.workers_ready()) return job.progress();
			return finish(error);
		}
		if (sliced && ImportClock::now() >= deadline) return job.progress();
	}
	if (job.needs_uid_cache() && ResourceUID::get_singleton()->save_to_cache() != OK) return finish("Cannot persist imported resource UID cache");
	DoraGodotProject::unload(runtime.instance);
	job.loaded = false;
	return finish(job.publish());
}
} // namespace DoraGodotAssetImport
