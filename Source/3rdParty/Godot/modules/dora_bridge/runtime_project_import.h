// Directory discovery and isolated project caches for the embedded importer.
#pragma once

#include <algorithm>
#include <chrono>
#include <fstream>
#include <iterator>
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

// A project at the requested root takes precedence. Stop descending on a
// project boundary so subprojects do not count as competing candidates.
inline void find_projects(const fs::path &directory, std::vector<fs::path> &projects, std::error_code &error) {
	if (fs::is_regular_file(fs::symlink_status(directory / "project.godot", error))) {
		projects.push_back(directory);
		return;
	}
	if (error == std::errc::no_such_file_or_directory) error.clear();
	for (fs::directory_iterator it(directory, error), end; !error && it != end; it.increment(error)) {
		if (fs::is_directory(it->symlink_status(error)) && !hidden_directory(it->path())) {
			find_projects(it->path(), projects, error);
		}
	}
}

struct ProjectAsset {
	fs::path relative;
	Dictionary settings;
	String uid;
	bool model = false;
};

inline const char *project_reply(const fs::path &source, const fs::path &prepared, int imported, bool cached) {
	Dictionary value;
	value["success"] = true;
	value["sourceProject"] = resource_path(source);
	value["project"] = resource_path(prepared);
	value["imported"] = imported;
	value["cached"] = cached;
	result = JSON::stringify(value).utf8().get_data();
	return result.c_str();
}

template <class Runtime, class Boot>
inline const char *import_project(Runtime &runtime, const DoraGodotConfig *config, Boot boot) {
	const String input = String::utf8(config->project_path);
	if (runtime.active || runtime.terminated) {
		return reply(input, "failed", "Stop the running Godot project or restart a terminated runtime before importing");
	}
	std::error_code error;
	const auto root = fs::canonical(fs::u8path(config->project_path), error);
	if (error || !fs::is_directory(root, error)) return reply(input, "failed", "Invalid project directory");

	std::vector<fs::path> projects;
	find_projects(root, projects, error);
	if (error) return reply(input, "failed", "Cannot scan directory for Godot projects");
	if (projects.empty()) return reply(input, "failed", "No project.godot found");
	const auto depth = [](const fs::path &path) { return std::distance(path.begin(), path.end()); };
	const auto nearest = depth(*std::min_element(projects.begin(), projects.end(),
			[&](const fs::path &a, const fs::path &b) { return depth(a) < depth(b); }));
	projects.erase(std::remove_if(projects.begin(), projects.end(),
			[&](const fs::path &path) { return depth(path) > nearest; }), projects.end());
	if (projects.size() != 1) {
		std::sort(projects.begin(), projects.end());
		String message = "Multiple Godot projects found. Choose one directory:";
		for (const auto &project : projects) message += "\n" + resource_path(project.lexically_relative(root));
		return reply(input, "failed", message);
	}

	const auto &source = projects.front();
	if (!runtime.instance && !boot(config)) return reply(input, "failed", String::utf8(runtime.error.c_str()));

	const auto cache = source / ".godot";
	const auto prepared = cache / "dora-project";
	const auto marker = prepared / ".dora-source-snapshot";
	for (const auto &path : {cache, prepared, marker}) {
		if (fs::is_symlink(fs::symlink_status(path, error))) return reply(input, "failed", "Godot cache path is a symlink");
		if (error && error != std::errc::no_such_file_or_directory) return reply(input, "failed", "Cannot inspect Godot cache");
		error.clear();
	}

	std::vector<fs::path> files;
	for (fs::recursive_directory_iterator it(source, error), end; !error && it != end; it.increment(error)) {
		const auto status = it->symlink_status(error);
		if (fs::is_directory(status) && hidden_directory(it->path())) it.disable_recursion_pending();
		if (fs::is_regular_file(status)) files.push_back(it->path().lexically_relative(source));
	}
	if (error) return reply(input, "failed", "Cannot scan Godot project files");
	std::sort(files.begin(), files.end());
	String signature = "Dora project import v1\n";
	for (const auto &relative : files) {
		const auto hash = FileAccess::get_sha256(resource_path(source / relative));
		if (hash.is_empty()) return reply(resource_path(relative), "failed", "Cannot read source file");
		signature += resource_path(relative) + ":" + hash + "\n";
	}
	const auto digest = signature.sha256_text();
	// The snapshot is published last. Its output list lets a missing generated
	// resource invalidate the cache even when the original inputs stayed intact.
	bool owned = false;
	if (fs::is_regular_file(marker, error)) {
		std::ifstream snapshot(marker);
		std::string version;
		std::getline(snapshot, version);
		owned = version == "Dora project cache v1";
	}
	if (owned) {
		std::ifstream snapshot(marker);
		std::string line;
		std::getline(snapshot, line);
		std::getline(snapshot, line);
		bool complete = line == digest.utf8().get_data();
		while (complete && std::getline(snapshot, line)) {
			const auto file = fs::weakly_canonical(prepared / fs::u8path(line), error);
			complete = !error && inside(prepared, file) && fs::is_regular_file(file, error);
		}
		for (const auto &relative : files) {
			if (!complete || relative.extension() == ".import") continue;
			complete = fs::is_regular_file(fs::symlink_status(prepared / relative, error));
		}
		if (complete && snapshot.eof()) return project_reply(source, prepared, 0, true);
	}
	error.clear();
	if (fs::exists(prepared, error) && !owned) return reply(input, "failed", "The Dora project cache directory is already in use");
	error.clear();
	fs::create_directories(cache, error);
	const auto staging = cache / ("dora-project-" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
	if (error || !fs::create_directory(staging, error)) return reply(input, "failed", "Cannot create an isolated Godot project cache");
	struct Cleanup {
		const fs::path &directory;
		~Cleanup() { std::error_code error; fs::remove_all(directory, error); }
	} cleanup{ staging };

	std::vector<ProjectAsset> assets;
	for (const auto &relative : files) {
		if (relative.extension() == ".import") continue;
		const auto destination = staging / relative;
		fs::create_directories(destination.parent_path(), error);
		if (error || !fs::copy_file(source / relative, destination, error)) return reply(resource_path(relative), "failed", "Cannot copy project file");

		const String ext = resource_path(relative.extension()).to_lower();
		const bool model = ext == ".gltf" || ext == ".glb";
		const bool supported = model || ext == ".png" || ext == ".jpg" || ext == ".jpeg" || ext == ".webp" ||
				ext == ".svg" || ext == ".bmp" || ext == ".tga" || ext == ".wav" || ext == ".ogg" || ext == ".mp3" ||
				ext == ".ttf" || ext == ".otf" || ext == ".woff" || ext == ".woff2" || ext == ".fnt";
		auto sidecar = relative;
		sidecar += ".import";
		Ref<ConfigFile> metadata;
		metadata.instantiate();
		const auto sidecarStatus = fs::symlink_status(source / sidecar, error);
		const bool has_metadata = fs::is_regular_file(sidecarStatus);
		if (has_metadata && metadata->load(resource_path(source / sidecar)) != OK) return reply(resource_path(relative), "failed", "Cannot read Godot import settings");
		const String importer = metadata->get_value("remap", "importer", String());
		if (importer == "skip" || importer == "keep") {
			if (!fs::copy_file(source / sidecar, staging / sidecar, error)) return reply(resource_path(relative), "failed", "Cannot copy Godot import settings");
			continue;
		}
		if (!supported) {
			if (has_metadata) return reply(resource_path(relative), "failed", "This Godot import format is not supported by Dora");
			continue;
		}
		Dictionary settings;
		if (bool(metadata->get_value("params", "mipmaps/generate", false))) settings["mipmaps"] = true;
		if (bool(metadata->get_value("params", "loop", false)) || int(metadata->get_value("params", "edit/loop_mode", 0)) == 2) {
			settings["loop"] = true;
			if (ext != ".wav") settings["loopOffsetSeconds"] = metadata->get_value("params", "loop_offset", 0.0);
		}
		assets.push_back({ relative, settings, metadata->get_value("remap", "uid", String()), model });
	}
	std::stable_partition(assets.begin(), assets.end(), [](const ProjectAsset &asset) { return !asset.model; });

	const auto staged = staging.u8string();
	fs::create_directories(staging / ".godot" / "imported", error);
	if (error) return reply(input, "failed", "Cannot create Godot import cache");
	if (!DoraGodotProject::load(runtime.instance, reinterpret_cast<const char *>(staged.c_str()), "", 1, 1, runtime.error, false)) {
		DoraGodotProject::unload(runtime.instance);
		return reply(input, "failed", String::utf8(runtime.error.c_str()));
	}
	std::string failure;
	std::vector<String> outputs;
	for (const auto &asset : assets) {
		const auto destination = resource_path(staging / asset.relative);
		if (!asset.uid.is_empty()) {
			ConfigFile seed;
			seed.set_value("remap", "uid", asset.uid);
			seed.set_value("dora", "import_version", 1);
			if (seed.save(destination + ".import") != OK) {
				failure = reply(destination, "failed", "Cannot preserve Godot resource UID");
				break;
			}
		}
		Dictionary options;
		options["settings"] = asset.settings;
		const auto encoded = JSON::stringify(options).utf8();
		const auto converted = convert(reinterpret_cast<const char *>(staged.c_str()), destination.utf8().get_data(), encoded.get_data(), false);
		const Dictionary response = JSON::parse_string(String::utf8(converted));
		if (!bool(response["success"])) {
			failure = converted;
			break;
		}
		outputs.push_back(String(response["output"]).trim_prefix("res://"));
		outputs.push_back(resource_path(asset.relative) + ".import");
	}
	if (failure.empty() && !assets.empty() && ResourceUID::get_singleton()->save_to_cache() != OK) {
		failure = reply(input, "failed", "Cannot persist imported resource UID cache");
	}
	DoraGodotProject::unload(runtime.instance);
	if (!failure.empty()) {
		result = std::move(failure);
		return result.c_str();
	}

	{
		std::ofstream snapshot(staging / marker.filename());
		snapshot << "Dora project cache v1\n" << digest.utf8().get_data() << "\n";
		if (!assets.empty()) snapshot << ".godot/uid_cache.bin\n";
		for (const auto &output : outputs) snapshot << output.utf8().get_data() << "\n";
		snapshot.close();
		if (!snapshot) return reply(input, "failed", "Cannot save Dora project snapshot");
	}
	if (owned) fs::remove_all(prepared, error);
	if (!error) fs::rename(staging, prepared, error);
	if (error) return reply(input, "failed", "Cannot publish Dora project cache");
	return project_reply(source, prepared, int(assets.size()), false);
}
} // namespace DoraGodotAssetImport
