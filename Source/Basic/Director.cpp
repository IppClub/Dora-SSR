/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"

#include "Basic/Director.h"
#if BX_PLATFORM_EMSCRIPTEN
#include <emscripten.h>
#endif

#include "Audio/Audio.h"
#include "Basic/Application.h"
#include "Basic/Content.h"
#include "Basic/Scheduler.h"
#include "Cache/FontCache.h"
#include "Common/PathPolicy.h"
#include "Effect/Effect.h"
#include "Entity/Entity.h"
#include "Event/Event.h"
#include "Event/Listener.h"
#include "GUI/ImGuiDora.h"
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
#include "Godot/GodotNode.h"
#endif
#include "imgui/imgui.h"
#include "Http/HttpServer.h"
#include "Input/Controller.h"
#include "Input/Keyboard.h"
#include "Input/TouchDispather.h"
#include "Input/VirtualPointer.h"
#if !defined(DORA_WEB_NO_LOVE)
#include "Love/LoveNode.h"
#endif
#include "Node/Node.h"
#include "Node/Sprite.h"
#if !BX_PLATFORM_EMSCRIPTEN
#include "Node/TIC80Node.h"
#endif
#include "Render/RenderTarget.h"
#include "Node/Node3D.h"
#include "Node/View3D.h"
#include "Render/Camera.h"
#include "Render/Renderer.h"
#include "Render/VGRender.h"
#include "Render/View.h"
#include "Support/Dictionary.h"
#include "Support/Value.h"
#include "Test/Test.h"

#include "bx/timer.h"

#include "SDL.h"

#include <charconv>
#include <cmath>

#include "rapidjson/stringbuffer.h"
#include "rapidjson/writer.h"

#if !defined(DORA_NO_RUST) && (!defined(DORA_WEB_MINIMAL) || defined(DORA_WEB_MODEL_3D))
extern "C" int32_t dora_rust_init();
extern "C" void dora_3d_begin_visibility_frame();
#endif

NS_DORA_BEGIN

static Dictionary* makeAppWSMessage(String type, const std::string& msg = std::string{}) {
	auto payload = Dictionary::create();
	payload->set("type"_slice, Value::alloc(type.toString()));
	payload->set("msg"_slice, Value::alloc(msg));
	return payload;
}

Director::Director()
	: _systemScheduler(Scheduler::create())
	, _scheduler(Scheduler::create())
	, _postScheduler(Scheduler::create())
	, _camStack(Array::create())
	, _clearColor(0xff1a1a1a)
	, _nvgDirty(false)
	, _paused(false)
	, _stoped(false)
	, _nvgContext(nullptr) {
	if (SDL_GetHintBoolean("DORA_VIRTUAL_POINTER", false)) _virtualPointer = New<VirtualPointer>();
}

Director::~Director() {
	cleanup();
	clearSystemUI();
#if !BX_PLATFORM_EMSCRIPTEN && !defined(DORA_NO_WA)
	// Release Git callbacks while their Lua references can still be removed.
	Git::shutdown();
#endif
	if (_retiredNVGContext) nvgDelete(_retiredNVGContext);
}

void Director::setScheduler(Scheduler* scheduler) {
	_scheduler = scheduler ? scheduler : Scheduler::create();
}

Scheduler* Director::getScheduler() const noexcept {
	return _scheduler;
}

Node* Director::getUI() {
	if (!_ui) {
		_ui = Node::create(false);
		_ui->onEnter();
		_uiCamera = CameraUI::create("UI"_slice);
	}
	return _ui;
}

Node* Director::getUI3D() {
	if (!_ui3D) {
		_ui3D = Node::create(false);
		_ui3D->onEnter();
		_ui3DCamera = CameraUI3D::create("UI3D"_slice);
	}
	return _ui3D;
}

Node* Director::getSystemUI() {
	if (!_systemUI) {
		_systemUI = Node::create(false);
		_systemUI->onEnter();
		_systemUICamera = CameraUI::create("SystemUI"_slice);
#if BX_PLATFORM_ANDROID
		SDL_SetHint(SDL_HINT_ANDROID_TRAP_BACK_BUTTON, "1");
#endif
	}
	return _systemUI;
}

#if defined(DORA_WEB_MINIMAL) && !defined(DORA_WEB_MODEL_3D)
Node* Director::getEntry() {
	if (!_entry) {
		_root = Node::create(false);
		_root->setAnchor(Vec2::zero);
		_root->onEnter();
		// Keep the public scene entry unbounded, as on native platforms. The
		// viewport-sized root remains internal for render targets and layout.
		_entry = Node::create(false);
		_root->addChild(_entry);
		markDirty();
	}
	return _entry;
}
#else
View3D* Director::getEntry() {
	if (!_entry) {
		_root = Node::create(false);
		_root->setAnchor(Vec2::zero);
		_root->onEnter();
		_entry = View3D::create();
		_root->addChild(_entry);
		markDirty();
	}
	return _entry;
}
#endif

Node* Director::getPostNode() {
	if (!_postNode) {
		_postNode = Node::create(false);
		_postNode->onEnter();
	}
	return _postNode;
}

UITouchHandler* Director::getUITouchHandler() {
	if (!_uiTouchHandler) {
		_uiTouchHandler = New<UITouchHandler>();
	}
	return _uiTouchHandler.get();
}

void Director::setClearColor(Color var) {
	_clearColor = var;
}

Color Director::getClearColor() const noexcept {
	return _clearColor;
}

Scheduler* Director::getSystemScheduler() const noexcept {
	return _systemScheduler;
}

Scheduler* Director::getPostScheduler() const noexcept {
	return _postScheduler;
}

void Director::pushCamera(NotNull<Camera, 1> var) {
	Camera* lastCamera = getCurrentCamera();
	lastCamera->Updated -= std::make_pair(this, &Director::markDirty);
	var->Updated += std::make_pair(this, &Director::markDirty);
	_camStack->add(Value::alloc(var.get()));
	markDirty();
}

void Director::popCamera() {
	Camera* lastCamera = getCurrentCamera();
	lastCamera->Updated -= std::make_pair(this, &Director::markDirty);
	_camStack->removeLast();
	if (_camStack->isEmpty()) {
		_camStack->add(Value::alloc(Camera2D::create("Default"_slice)));
	}
	getCurrentCamera()->Updated += std::make_pair(this, &Director::markDirty);
	markDirty();
}

bool Director::removeCamera(NotNull<Camera, 1> camera) {
	Camera* lastCamera = getCurrentCamera();
	if (camera == lastCamera) {
		popCamera();
		return true;
	} else {
		auto cam = Value::alloc(camera.get());
		return _camStack->remove(cam.get());
	}
}

void Director::clearCamera() {
	Camera* lastCamera = getCurrentCamera();
	lastCamera->Updated -= std::make_pair(this, &Director::markDirty);
	_camStack->clear();
	markDirty();
}

Camera* Director::getCurrentCamera() {
	if (_camStack->isEmpty()) {
		Camera* defaultCamera = Camera2D::create("Default"_slice);
		defaultCamera->Updated += std::make_pair(this, &Director::markDirty);
		_camStack->add(Value::alloc(defaultCamera));
	}
	return _camStack->getLast()->to<Camera>();
}

const Matrix& Director::getCurrentViewProjection() {
	Camera* camera = getCurrentCamera();
	if (camera->hasProjection()) {
		_currentViewProj = camera->getView();
	} else {
		Matrix::mulMtx(_currentViewProj, SharedView.getProjection(), camera->getView());
	}
	return _currentViewProj;
}

const Matrix& Director::getViewProjection() {
	if (_viewProjs.empty()) {
		return getCurrentViewProjection();
	}
	return _viewProjs.top()->matrix;
}

static bool registerTouchHandler(Node* target, TouchDispatcher& dispatcher = SharedTouchDispatcher) {
	if (target && dispatcher.hasEvents()) {
		target->traverseVisible([&](Node* node) {
			if (node->isTouchEnabled()) {
				dispatcher.add(node->getTouchHandler()->ref());
			}
			return false;
		});
		return true;
	}
	return false;
}

namespace {

using ProjectKind = Director::ProjectKind;
using ProjectEntry = Director::ProjectEntry;

struct StartupStatus {
	std::string failure;
	int imported = 0;
	int total = 0;
};

enum class ProjectTier {
	DoraInit,
	WaSource,
	NamedPackage,
	Package,
	LoveProject,
	GodotProject
};

struct ProjectCandidate {
	ProjectKind kind;
	ProjectTier tier;
	size_t priority = 0;
	bool needsBuild = false;
};

std::optional<ProjectCandidate> classifyProjectFile(const std::string& file, bool includeSource) {
	const auto extension = Path::getExt(file);
	const bool namedInit = Slice{Path::getName(file)}.toLower() == "init";
	constexpr std::array scriptExtensions{"lua"sv, "yue"sv, "tl"sv, "wasm"sv, "xml"sv};
	constexpr std::array sourceExtensions{"ts"sv, "tsx"sv, "vs"sv, "bl"sv};
	constexpr std::array packageExtensions{"tic"sv, "love"sv, "pck"sv};
	constexpr std::array packageKinds{ProjectKind::TIC80, ProjectKind::Love, ProjectKind::Godot};
	if (namedInit) {
		for (size_t i = 0; i < scriptExtensions.size(); ++i) {
			if (extension == scriptExtensions[i]) {
				return ProjectCandidate{ProjectKind::Dora, ProjectTier::DoraInit, i};
			}
		}
		if (includeSource) {
			for (size_t i = 0; i < sourceExtensions.size(); ++i) {
				if (extension == sourceExtensions[i]) {
					return ProjectCandidate{ProjectKind::Dora, ProjectTier::DoraInit, scriptExtensions.size() + i, true};
				}
			}
		}
	}
	if (includeSource && file == "wa.mod") return ProjectCandidate{ProjectKind::Dora, ProjectTier::WaSource, 0, true};
	for (size_t i = 0; i < packageExtensions.size(); ++i) {
		if (extension == packageExtensions[i]) {
			if (namedInit) return ProjectCandidate{packageKinds[i], ProjectTier::NamedPackage, i};
			return ProjectCandidate{packageKinds[i], ProjectTier::Package};
		}
	}
#if !defined(DORA_WEB_NO_LOVE)
	if (file == "main.lua") return ProjectCandidate{ProjectKind::Love, ProjectTier::LoveProject};
#endif
	if (file == "project.godot") return ProjectCandidate{ProjectKind::Godot, ProjectTier::GodotProject};
	return std::nullopt;
}

bool isProjectSearchPath(const PathPolicy::fs::path& relative) {
	for (const auto& component : relative) {
		const auto name = component.string();
		if (name.starts_with('.') || Slice{name}.toLower() == "node_modules") return false;
	}
	return true;
}

const char* startupFailureTitle(ProjectKind game) {
	switch (game) {
		case ProjectKind::TIC80: return "TIC-80 could not start";
		case ProjectKind::Love: return "LÖVE could not start";
		case ProjectKind::Godot: return "Godot could not start";
		default: return "Dora project could not start";
	}
}

void drawStartupStatus(const std::string& project, const char* title, String detail,
	bool failed, float progress = -1.0f) {
	const auto* viewport = ImGui::GetMainViewport();
	ImGui::SetNextWindowPos(viewport->GetWorkCenter(), ImGuiCond_Always, {0.5f, 0.5f});
	const auto width = std::clamp(viewport->WorkSize.x - 24.0f, 80.0f, 440.0f);
	ImGui::SetNextWindowSize({width, 0.0f});
	ImGui::SetNextWindowSizeConstraints({width, 0.0f}, {width, std::max(48.0f, viewport->WorkSize.y - 24.0f)});
	auto flags = ImGuiWindowFlags_NoTitleBar | ImGuiWindowFlags_NoMove
		| ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_AlwaysAutoResize;
	if (!failed) flags |= ImGuiWindowFlags_NoInputs;
	if (ImGui::Begin("##DoraStartupStatus", nullptr, flags)) {
		ImGui::TextWrapped("%s", project.c_str());
		ImGui::TextUnformatted(title);
		if (failed) {
			ImGui::TextWrapped("%s", detail.c_str().get());
		} else {
			const auto fraction = progress < 0 ? -static_cast<float>(ImGui::GetTime()) : progress;
			ImGui::ProgressBar(fraction, {-1.0f, 0.0f}, detail.c_str().get());
		}
	}
	ImGui::End();
}

#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
std::pair<int, int> godotDesignSize(String path) {
	// Project settings expose the design aspect for source projects.
	if (!SharedContent.isFolder(path)) return {16, 9};
	auto [data, size] = SharedContent.load(Path::concat({path, "project.godot"_slice}));
	int width = 1152, height = 648;
	if (!data) return {width, height};
	auto trim = [](std::string_view line) {
		const auto first = line.find_first_not_of(" \t\r");
		if (first == line.npos) return std::string_view{};
		return line.substr(first, line.find_last_not_of(" \t\r") - first + 1);
	};
	std::string_view config(reinterpret_cast<const char*>(data.get()), size);
	bool display = false;
	while (!config.empty()) {
		const auto end = config.find('\n');
		const auto line = trim(config.substr(0, end));
		config.remove_prefix(end == config.npos ? config.size() : end + 1);
		if (line.starts_with('[')) display = line == "[display]";
		if (!display) continue;
		const auto separator = line.find('=');
		if (separator == line.npos) continue;
		const auto key = trim(line.substr(0, separator));
		const auto value = trim(line.substr(separator + 1));
		if (value.empty()) continue;
		int pixels = 0;
		const auto parsed = std::from_chars(value.data(), value.data() + value.size(), pixels);
		if (parsed.ec != std::errc{} || parsed.ptr != value.data() + value.size() || pixels < 1 || pixels > 8192) continue;
		if (key == "window/size/viewport_width") width = pixels;
		if (key == "window/size/viewport_height") height = pixels;
	}
	return {width, height};
}

GodotNode* createGodotStartupGame(String path) {
	const auto [designWidth, designHeight] = godotDesignSize(path);
	auto buffer = SharedApplication.getBufferSize();
	if (buffer.width <= 0 || buffer.height <= 0) buffer = SharedApplication.getVisualSize();
	const auto limit = std::min(8192.0f, static_cast<float>(bgfx::getCaps()->limits.maxTextureSize));
	const auto scale = std::min(std::min(buffer.width, limit) / designWidth,
		std::min(buffer.height, limit) / designHeight);
	const auto width = std::max(1, static_cast<int>(std::lround(designWidth * scale)));
	const auto height = std::max(1, static_cast<int>(std::lround(designHeight * scale)));
	Info("Godot startup viewport: {}x{}", width, height);
	return GodotNode::create(path, Slice::Empty, width, height);
}
#endif

void fitProjectKind(Node* game) {
	const auto surface = game->getSize();
	const auto buffer = SharedApplication.getBufferSize();
	if (surface.width > 0 && surface.height > 0 && buffer.width > 0 && buffer.height > 0) {
		const auto scale = std::min(buffer.width / surface.width, buffer.height / surface.height);
		if (game->getScaleX() != scale || game->getScaleY() != scale) {
			game->setScaleX(scale);
			game->setScaleY(scale);
		}
	}
}

} // namespace

std::optional<Director::ProjectEntry> Director::findProjectEntry(String path, bool recursive, bool includeSource) {
	if (path.empty() || !SharedContent.exist(path)) return std::nullopt;
	const auto fullPath = SharedContent.getFullPath(path);
	if (!SharedContent.isFolder(fullPath)) {
		const auto candidate = classifyProjectFile(Path::getFilename(fullPath), includeSource);
		auto root = Path::getPath(fullPath);
		if (!candidate) {
			if (Path::getExt(fullPath) == "wasm") return ProjectEntry{fullPath, root, ProjectKind::Dora};
			return std::nullopt;
		}
		if (candidate->tier == ProjectTier::DoraInit && Path::getFilename(root) == "Script") root = Path::getPath(root);
		return ProjectEntry{fullPath, root, candidate->kind, candidate->needsBuild};
	}

	const auto scriptDir = Path::concat({fullPath, "Script"_slice});
	auto files = recursive ? SharedContent.getAllFiles(fullPath) : SharedContent.getFiles(fullPath);
	if (!recursive && SharedContent.isFolder(scriptDir)) {
		for (const auto& name : SharedContent.getFiles(scriptDir)) {
			files.push_back(Path::concat({"Script"_slice, name}));
		}
	}
	std::optional<ProjectEntry> result;
	ProjectTier tier = ProjectTier::GodotProject;
	size_t priority = 0;
	size_t projectOrder = 0;
	bool resultInScriptDir = false;
	std::unordered_map<std::string, size_t> directoryOrder;
	for (const auto& relative : files) {
		// Content returns UTF-8 paths even when Windows uses a legacy code page.
		const PathPolicy::fs::path relativePath(relative);
		if (!isProjectSearchPath(relativePath)) continue;
		// The file listing can visit a subdirectory before returning its parent's files.
		// Record parent directories first so entry selection follows directory order.
		const auto directory = relativePath.parent_path();
		PathPolicy::fs::path visited;
		size_t order = 0;
		for (const auto& part : directory) {
			visited /= part;
			order = directoryOrder.try_emplace(visited.string(), directoryOrder.size() + 1).first->second;
		}
		const auto candidate = classifyProjectFile(Path::getFilename(relative), includeSource);
		if (!candidate || candidate->tier > tier) continue;
		const bool inScriptDir = candidate->tier == ProjectTier::DoraInit && directory.filename() == "Script";
		const auto projectDirectory = inScriptDir ? directory.parent_path() : directory;
		if (inScriptDir) {
			order = projectDirectory.empty() ? 0 : directoryOrder.at(projectDirectory.string());
		}
		if (result && candidate->tier == tier) {
			const bool namedEntry = tier == ProjectTier::DoraInit || tier == ProjectTier::NamedPackage;
			if (namedEntry && order != projectOrder) {
				if (order > projectOrder) continue;
			} else if (candidate->priority > priority || (candidate->priority == priority && (!resultInScriptDir || inScriptDir))) {
				continue;
			}
		}
		const auto file = Path::concat({fullPath, relative});
		result = ProjectEntry{file, projectDirectory.empty() ? fullPath : Path::concat({fullPath, projectDirectory.string()}), candidate->kind, candidate->needsBuild};
		tier = candidate->tier;
		priority = candidate->priority;
		projectOrder = order;
		resultInScriptDir = inScriptDir;
		if (tier == ProjectTier::DoraInit && priority == 0 && order == 0 && !inScriptDir) break;
	}
	return result;
}

bool Director::runProjectGame(String file, std::string& error) {
	error.clear();
	const auto entry = findProjectEntry(file, false);
	if (!entry || (entry->kind == ProjectKind::Dora && Path::getExt(entry->path) != "wasm")) {
		error = "No embedded game or WebAssembly entry was found.";
		return false;
	}
	return startProjectEntry(*entry, false, &error);
}

bool Director::init() {
	_profilerInfo.init();
	SharedView.reset();
	if (!SharedImGui.init()) {
		Error("failed to initialize ImGui.");
		return false;
	}
	if (!SharedKeyboard.init()) {
		Error("failed to initialize Keyboard.");
		return false;
	}
	if (!SharedAudio.init()) {
		Warn("audio function is not available.");
	}
#if !defined(DORA_NO_RUST) && (!defined(DORA_WEB_MINIMAL) || defined(DORA_WEB_MODEL_3D))
	if (!dora_rust_init()) {
		Error("failed to initialize Rust runtime.");
		return false;
	}
#endif
#if BX_PLATFORM_EMSCRIPTEN
	// The manifest is owned by the page even when main runs on a pthread.
	const auto entryPointer = MAIN_THREAD_EM_ASM_PTR({
		const entry = Module['doraManifest']?.entry;
		if (!entry) return 0;
		const bytes = new TextEncoder().encode(entry);
		const pointer = _malloc(bytes.length + 1);
		HEAPU8.set(bytes, pointer);
		HEAPU8[pointer + bytes.length] = 0;
		return pointer;
	});
	if (entryPointer) {
		const std::string entry(static_cast<const char*>(entryPointer));
		free(entryPointer);
		// Studio owns a dedicated page: establish the tool-UI baseline before
		// executing game code, so game-created system UI remains in captures.
		if (MAIN_THREAD_EM_ASM_INT({ return Module['doraStudioCapture'] === true; })) {
			beginGameCapture();
		}
		return SharedLuaEngine.executeModule(Path::concat({"/game"_slice, entry}));
	}
#endif
	const auto entry = findProjectEntry(SharedContent.getAssetPath());
	if (!entry) {
		Info("Dora SSR started without a project entry.");
		return true;
	}
	return startProjectEntry(*entry, true);
}

bool Director::startProjectEntry(const ProjectEntry& entry, bool standalone, std::string* error) {
	if (entry.kind != ProjectKind::Dora) Info("Starting game: {}", entry.path);
	Node* game = nullptr;
	std::string startupError;
	constexpr auto logDetails = "Check the Dora log for details."_slice;
	switch (entry.kind) {
		case ProjectKind::Dora: {
			if (standalone) {
				SharedContent.insertSearchPath(0, entry.root);
				const auto scriptDir = Path::concat({entry.root, "Script"_slice});
				if (SharedContent.isFolder(scriptDir)) SharedContent.insertSearchPath(0, scriptDir);
			}
#ifndef DORA_WEB_MINIMAL
			if (Path::getExt(entry.path) == "wasm") {
				if (SharedWasmRuntime.executeMainFile(entry.path)) return true;
				startupError = "Unable to load or start the WebAssembly entry. Check the Dora log for details.";
				break;
			}
#endif
			if (SharedLuaEngine.executeProjectScript(entry.path)) return true;
			break;
		}
#if !BX_PLATFORM_EMSCRIPTEN
		case ProjectKind::TIC80:
			game = TIC80Node::create(entry.path);
			break;
#endif
#if !defined(DORA_WEB_NO_LOVE)
		case ProjectKind::Love:
			game = LoveNode::createWithError(entry.path, startupError);
			break;
#endif
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
		case ProjectKind::Godot:
			game = createGodotStartupGame(Path::getFilename(entry.path) == "project.godot" ? entry.root : entry.path);
			if (!game) startupError = GodotNode::getUnsupportedReason();
			break;
#endif
		default:
			startupError = "This Dora build does not include the runtime for this game format.";
			break;
	}
	setClearColor(Color{0xff000000});
	if (game) {
		game->setAnchor({0.5f, 0.5f});
		fitProjectKind(game);
		getUI()->addChild(game);
		game->schedule([game](double) {
			fitProjectKind(game);
			return false;
		});
	} else {
		if (startupError.empty()) startupError = logDetails.toString();
		Error("Failed to start game: {}", entry.path);
		if (error) *error = startupError;
		if (!standalone) return false;
	}

	auto* status = Node::create(false);
	getUI()->addChild(status);
	const auto state = std::make_shared<StartupStatus>(StartupStatus{std::move(startupError)});
	if (game && entry.kind == ProjectKind::Godot) {
		status->gslot("GodotProjectImportProgress"_slice, [state](Event* event) {
			event->get(state->imported, state->total);
		});
	} else if (!game && entry.kind == ProjectKind::Dora) {
		status->gslot("ScriptError"_slice, [state](Event* event) {
			std::string message;
			if (event->get(message) && !message.empty()) state->failure = std::move(message);
		});
	}
	const auto project = Path::getFilename(entry.path);
	status->schedule([status, state, project, kind = entry.kind, game = WRef<Node>(game)](double) {
		if (!state->failure.empty()) {
			drawStartupStatus(project, startupFailureTitle(kind), state->failure, true);
			return false;
		}
		auto* node = game.get();
		if (!node) {
			status->removeFromParent();
			return true;
		}
		Slice error;
		switch (kind) {
#if !BX_PLATFORM_EMSCRIPTEN
			case ProjectKind::TIC80:
				error = static_cast<TIC80Node*>(node)->_lastError;
				break;
#endif
#if !defined(DORA_WEB_NO_LOVE)
			case ProjectKind::Love: {
				auto* love = static_cast<LoveNode*>(node);
				if (!love->isRunning()) error = love->getLastError();
				break;
			}
#endif
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
			case ProjectKind::Godot: {
				auto* godot = static_cast<GodotNode*>(node);
				if (godot->isRunning()) {
					status->removeFromParent();
					return true;
				}
				error = godot->getLastError();
				if (!error.empty()) break;
				const int total = state->total;
				if (godot->_projectStartCancelled && total > 0) {
					const auto count = std::clamp(state->imported, 0, total);
					const auto label = fmt::format("{} / {} resources", count, total);
					drawStartupStatus(project, "Importing Godot project", label, false,
						static_cast<float>(count) / total);
				} else {
					drawStartupStatus(project,
						godot->_projectStartCancelled ? "Preparing Godot project" : "Starting Godot",
						""_slice, false);
				}
				break;
			}
#endif
			default: break;
		}
		if (!error.empty()) drawStartupStatus(project, startupFailureTitle(kind), error, true);
		return false;
	});
	return standalone || game != nullptr;
}

void Director::handleTouchEvents() {
	/* handle system ui touch before every other layer */
	if (registerTouchHandler(_systemUI)) {
		pushViewProjection(_systemUICamera->getView(), []() {
			SharedTouchDispatcher.dispatch();
		});
	}

	/* handle ImGui touch */
	SharedTouchDispatcher.add(SharedImGui.getTarget()->getTouchHandler()->ref());
	SharedTouchDispatcher.dispatch();

	dispatchGameTouches(SharedTouchDispatcher);
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
	GodotNode::finishCursorMotion();
#endif
	SharedTouchDispatcher.clearEvents();
}

void Director::dispatchGameTouches(TouchDispatcher& dispatcher, const std::function<bool()>& active) {
	/* handle ui touch */
	if ((!active || active()) && registerTouchHandler(_ui, dispatcher)) {
		pushViewProjection(_uiCamera->getView(), [&]() {
			dispatcher.dispatch(active);
		});
	}

	/* handle ui3D touch */
	if ((!active || active()) && registerTouchHandler(_ui3D, dispatcher)) {
		pushViewProjection(_ui3DCamera->getView(), [&]() {
			dispatcher.dispatch(active);
		});
	}

	/* handle post node touch */
	if ((!active || active()) && registerTouchHandler(_postNode, dispatcher)) {
		dispatcher.dispatch(active);
	}

	/* handle scene tree touch */
	if ((!active || active()) && registerTouchHandler(_entry, dispatcher)) {
		dispatcher.dispatch(active);
	}
}

bool Director::isCaptureToolUI(Node* node) const {
	return std::any_of(_captureToolUI.begin(), _captureToolUI.end(),
		[node](const WRef<Node>& item) { return item == node; });
}

bool Director::dispatchCaptureTouch(uint32_t type, Vec2 point) {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
	if (_dispatchingCaptureTouch) return false;
	_dispatchingCaptureTouch = true;
	DEFER(_dispatchingCaptureTouch = false);
	const auto generation = _captureTouchGeneration;
	auto active = [&]() { return _gameCaptureScope && generation == _captureTouchGeneration; };
	SDL_Event event{};
	event.tfinger.type = static_cast<SDL_EventType>(type);
	// Private device ID outside SDL's physical and mouse-emulated device IDs.
	event.tfinger.touchID = TouchDispatcher::PreviewDevice;
	event.tfinger.fingerID = _captureFingerId;
	event.tfinger.x = point.x;
	event.tfinger.y = point.y;
	TouchDispatcher dispatcher;
	dispatcher.add(event);
	if (_systemUI && _captureSystemRoot == _systemUI && _systemUI->isVisible() && _systemUI->isChildrenVisible()) {
		_systemUI->eachChild([&](Node* child) {
			if (!isCaptureToolUI(child)) registerTouchHandler(child, dispatcher);
			return false;
		});
		pushViewProjection(_systemUICamera->getView(), [&]() { dispatcher.dispatch(active); });
	}
	dispatchGameTouches(dispatcher, active);
	// A release handler can legitimately rebuild the game scene (e.g. Restart).
	return type != SDL_EVENT_FINGER_DOWN || active();
#else
	DORA_UNUSED_PARAM(type);
	DORA_UNUSED_PARAM(point);
	return false;
#endif
}

bool Director::beginGameCaptureTouch(Vec2 point) {
	if (!_gameCaptureScope || _paused || _stoped || _captureTouch || _dispatchingCaptureTouch
		|| !std::isfinite(point.x) || !std::isfinite(point.y)
		|| point.x < 0 || point.x >= 1 || point.y < 0 || point.y >= 1) return false;
	++_captureFingerId;
	_captureTouch = point;
	if (dispatchCaptureTouch(SDL_EVENT_FINGER_DOWN, point)) return true;
	_captureTouch.reset();
	return false;
}

bool Director::endGameCaptureTouch(bool cancelled) {
	if (!_captureTouch) return false;
	const auto point = *_captureTouch;
	_captureTouch.reset();
	return dispatchCaptureTouch(cancelled ? SDL_EVENT_FINGER_CANCELED : SDL_EVENT_FINGER_UP, point);
}

void Director::handleUnmanagedNodes() {
	if (!_unmanagedNodes.empty()) {
		RefVector<Node> nodes;
		for (Node* node : _unmanagedNodes) {
			if (node->isUnManaged()) {
				nodes.push_back(node);
			}
		}
		_unmanagedNodes.clear();
		for (Node* node : nodes) {
			getEntry()->addChild(node);
		}
	}
#if !defined(DORA_WEB_MINIMAL) || defined(DORA_WEB_MODEL_3D)
	if (!_unmanagedNodes3D.empty()) {
		RefVector<Node3D> nodes;
		for (Node3D* node : _unmanagedNodes3D) {
			if (node->isUnManaged()) {
				nodes.push_back(node);
			}
		}
		_unmanagedNodes3D.clear();
		for (Node3D* node : nodes) {
			getEntry()->addChild(node);
		}
	}
#endif
}

void Director::doLogic() {
	if (_stoped) return;
#if !defined(DORA_NO_RUST) && (!defined(DORA_WEB_MINIMAL) || defined(DORA_WEB_MODEL_3D))
	dora_3d_begin_visibility_frame();
#endif

	double deltaTime = SharedApplication.getDeltaTime();

	_profilerInfo.update(deltaTime);

	/* update system logic */
	_systemScheduler->update(deltaTime);

	if (_paused) return;

	if (_virtualPointer) _virtualPointer->update(getSystemUI(), deltaTime);

	/* update game logic */
	SharedImGui.begin();

	handleTouchEvents();

	_scheduler->update(deltaTime);
	_postScheduler->update(deltaTime);

	handleUnmanagedNodes();
	Event::handlePostEvents();

	SharedKeyboard.clearChanges();
	SharedController.clearChanges();

	SharedImGui.end();
}

bool Director::beginGameCapture() {
	if (_gameCaptureScope || _gameCaptureBusy) return false;
	_gameCaptureScope = true;
	_captureSystemRoot = getSystemUI();
	_captureToolUI.clear();
	if (_systemUI) {
		ARRAY_START(Node, child, _systemUI->getChildren())
			_captureToolUI.emplace_back(child);
		ARRAY_END
	}
	return true;
}

void Director::endGameCapture() {
	endGameCaptureTouch(true);
	++_captureTouchGeneration;
	if (_gameCaptureScope && _systemUI && _captureSystemRoot == _systemUI) {
		RefVector<Node> owned;
		ARRAY_START(Node, child, _systemUI->getChildren())
			if (!isCaptureToolUI(child)) owned.push_back(child);
		ARRAY_END
		for (Node* child : owned) child->removeFromParent(true);
	}
	_gameCaptureScope = false;
	_captureSystemRoot = nullptr;
	_captureToolUI.clear();
	if (_captureCallback) {
		auto callback = std::move(_captureCallback);
		_captureCallback = nullptr;
		_gameCaptureBusy = false;
		callback(false, 0, Size{0, 0});
	}
}

bool Director::captureGameAsync(String filename, const std::function<void(bool, double, Size)>& callback) {
	if (!_gameCaptureScope || _gameCaptureBusy || !callback || filename.empty()) return false;
	_gameCaptureBusy = true;
	_captureFile = filename.toString();
	_captureCallback = callback;
	return true;
}

void Director::bindGameCaptureView(bgfx::ViewId viewId) {
	if (_captureTarget && RenderTarget::getCurrent() == nullptr) {
		_captureTarget->bind(viewId);
	}
}

void Director::doRender() {
	if (_paused || _stoped) return;
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
	// The opaque native IDE covers the engine. Keep logic and GPU resource
	// processing alive. Draw behind the IDE for captures or an upcoming reveal.
	const bool covered = SharedApplication.isIDEWebViewVisible();
	SharedView.setPresentationVSyncSuppressed(covered);
	if (covered && !_captureCallback && _ideGameFrames == 0) return;
	if (_ideGameFrames > 0) --_ideGameFrames;
#endif

	// Capture only the requested frame. All ordinary scene passes keep their
	// original projections and traversal order; nested game render targets remain independent.
	Ref<RenderTarget> capture;
	Size sourceSize{0, 0};
	if (_captureCallback) {
		sourceSize = SharedApplication.getBufferSize();
		const auto size = sourceSize;
		const float scale = std::min(1.0f, 1280.0f / std::max(size.width, size.height));
		capture = RenderTarget::create(std::max(1, int(size.width * scale)),
			std::max(1, int(size.height * scale)));
		if (!capture) {
			auto callback = std::move(_captureCallback);
			_captureCallback = nullptr;
			_gameCaptureBusy = false;
			callback(false, 0, Size{0, 0});
		}
	}
	_captureTarget = capture;
	auto bindCapture = [&](bgfx::ViewId id) { if (capture) capture->bind(id); };

	/* push default view projection */
	const auto& defaultViewProj = getCurrentViewProjection();

	/* push default view projection */
	pushViewProjection(defaultViewProj, [&]() {
		/* do render */
		if (SharedView.isPostProcessNeeded()) {
			/* initialize RT */
			if (_root) {
				auto grabber = _root->grab(1, 1);
				grabber->setBlendFunc({BlendFunc::One, BlendFunc::Zero});
				grabber->setEffect(SharedView.getPostEffect());
				grabber->setCamera(getCurrentCamera());
				grabber->setClearColor(_clearColor);
				Size viewSize = SharedView.getSize();
				float w = viewSize.width / 2.0f;
				float h = viewSize.height / 2.0f;
				grabber->setPos(0, 0, {-w, h});
				grabber->setPos(1, 0, {w, h});
				grabber->setPos(0, 1, {-w, -h});
				grabber->setPos(1, 1, {w, -h});
			}

			/* render RT, post node and ui node */
			SharedView.pushBack("Main"_slice, [&]() {
				bgfx::ViewId viewId = SharedView.getId();
				bindCapture(viewId);
				/* RT */
				if (_root) {
					bgfx::setViewClear(viewId, BGFX_CLEAR_DEPTH | BGFX_CLEAR_STENCIL);
					Size viewSize = SharedView.getSize();
					Matrix ortho;
					Matrix::ortho(ortho,
						0.0f, viewSize.width, 0.0f, viewSize.height,
						-1000.0f, 1000.0f, 0.0f,
						bgfx::getCaps()->homogeneousDepth);
					pushViewProjection(ortho, [&]() {
						bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
						_root->visit();
						SharedRendererManager.flush();
					});
				} else {
					bgfx::setViewClear(viewId,
						BGFX_CLEAR_COLOR | BGFX_CLEAR_DEPTH | BGFX_CLEAR_STENCIL,
						_clearColor.toRGBA());
				}
				/* post node */
				if (_postNode) {
					bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
					_postNode->visit();
					SharedRendererManager.flush();
				}
				/* ui 3D node */
				if (_ui3D) {
					pushViewProjection(_ui3DCamera->getView(), [&]() {
						bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
						_ui3D->visit();
						SharedRendererManager.flush();
					});
				}
				/* ui node */
				if (_ui) {
					pushViewProjection(_uiCamera->getView(), [&]() {
						bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
						_ui->visit();
						SharedRendererManager.flush();
					});
				}
			});
		} else {
			/* release unused RT */
			if (_root) _root->grab(false);

			/* render scene tree and post node */
			SharedView.pushBack("Main"_slice, [&]() {
				bgfx::ViewId viewId = SharedView.getId();
				bindCapture(viewId);
				bgfx::setViewClear(viewId,
					BGFX_CLEAR_COLOR | BGFX_CLEAR_DEPTH | BGFX_CLEAR_STENCIL,
					_clearColor.toRGBA());
				bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
				/* scene tree */
				if (_root) _root->visit();
				/* post node */
				if (_postNode) _postNode->visit();
				SharedRendererManager.flush();
			});
			/* ui 3D node */
			if (_ui3D) {
				SharedView.pushBack("UI3D"_slice, [&]() {
					bgfx::ViewId viewId = SharedView.getId();
					bindCapture(viewId);
					pushViewProjection(_ui3DCamera->getView(), [&]() {
						bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
						_ui3D->visit();
						SharedRendererManager.flush();
					});
				});
			}
			/* render ui node */
			if (_ui) {
				SharedView.pushBack("UI"_slice, [&]() {
					bgfx::ViewId viewId = SharedView.getId();
					bindCapture(viewId);
					/* ui node */
					if (_ui) {
						pushViewProjection(_uiCamera->getView(), [&]() {
							bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
							_ui->visit();
							SharedRendererManager.flush();
						});
					}
				});
			}
		}

		/* render NanoVG */
		if (_nvgContext && _nvgDirty) {
			_nvgDirty = false;
			SharedView.pushBack("NanoVG"_slice, [&]() {
				bindCapture(SharedView.getId());
				nvgSetViewId(_nvgContext, SharedView.getId());
				nvgEndFrame(_nvgContext);
			});
		}

		// Preview-created HUD nodes belong to the game, not the persistent tools.
		if (_gameCaptureScope && _systemUI && _systemUI->isVisible() && _systemUI->isChildrenVisible()) {
			SharedView.pushBack("GameSystemUI-NanoVG"_slice, [&]() {
				const auto nvgViewId = SharedView.getId();
				bindCapture(nvgViewId);
				SharedView.pushBack("GameSystemUI"_slice, [&]() {
					const auto id = SharedView.getId();
					bindCapture(id);
					pushViewProjection(_systemUICamera->getView(), [&]() {
						bgfx::setViewTransform(id, nullptr, getViewProjection().m);
						_systemUI->eachChild([&](Node* child) {
							if (!isCaptureToolUI(child)) child->visit();
							return false;
						});
						SharedRendererManager.flush();
					});
				});
				if (_nvgContext && _nvgDirty) {
					_nvgDirty = false;
					nvgSetViewId(_nvgContext, nvgViewId);
					nvgEndFrame(_nvgContext);
				}
			});
		}
		_captureTarget = nullptr;
		if (capture) {
			const bool flipY = bgfx::getCaps()->originBottomLeft;
			SharedView.pushBack("GameCapturePresent"_slice, [&]() {
				const auto size = SharedView.getSize();
				Matrix ortho;
				Matrix::ortho(ortho, 0.0f, size.width, 0.0f, size.height, -1000.0f, 1000.0f, 0.0f,
					bgfx::getCaps()->homogeneousDepth);
				pushViewProjection(ortho, [&]() {
					bgfx::setViewTransform(SharedView.getId(), nullptr, ortho.m);
					auto sprite = Sprite::create(capture->getTexture());
					sprite->setAsManaged();
					sprite->setPosition({size.width / 2, size.height / 2});
					sprite->setScaleX(size.width / capture->getWidth());
					sprite->setScaleY((flipY ? -1 : 1) * size.height / capture->getHeight());
					sprite->setBlendFunc({BlendFunc::One, BlendFunc::Zero});
					sprite->visit();
					SharedRendererManager.flush();
				});
			});
			auto callback = std::move(_captureCallback);
			_captureCallback = nullptr;
			const double capturedAt = SharedApplication.getRunningTime();
			capture->saveAsync(_captureFile, flipY, [this, capture, callback, capturedAt, sourceSize](bool success) {
				_gameCaptureBusy = false;
				callback(success, capturedAt, sourceSize);
			});
		}

		/* render imgui */
		SharedImGui.render();

		/* render the persistent system ui above every regular layer */
		if (_systemUI) {
			// Reserve the background view before SystemUI, but submit NanoVG after
			// visiting its nodes. Their onRender callbacks generate this frame's
			// paths; leaving them pending here would display last frame's geometry.
			SharedView.pushBack("SystemUI-NanoVG"_slice, [&]() {
				const auto nvgViewId = SharedView.getId();
				SharedView.pushBack("SystemUI"_slice, [&]() {
					bgfx::ViewId viewId = SharedView.getId();
					pushViewProjection(_systemUICamera->getView(), [&]() {
						bgfx::setViewTransform(viewId, nullptr, getViewProjection().m);
						if (_gameCaptureScope) {
							if (_systemUI->isVisible()) {
								bool renderedSelf = false;
								auto renderSelf = [&]() {
									if (!renderedSelf && _systemUI->isSelfVisible()) _systemUI->render();
									renderedSelf = true;
								};
								if (_systemUI->isChildrenVisible()) {
									_systemUI->eachChild([&](Node* child) {
										if (child->getOrder() >= 0) renderSelf();
									if (isCaptureToolUI(child)) child->visit();
										return false;
									});
								}
								renderSelf();
							}
						} else {
							_systemUI->visit();
						}
						SharedRendererManager.flush();
					});
				});
				if (_nvgContext && _nvgDirty) {
					_nvgDirty = false;
					nvgSetViewId(_nvgContext, nvgViewId);
					nvgEndFrame(_nvgContext);
				}
			});
		}

		if (_uiTouchHandler) {
			_uiTouchHandler->clear();
		}
	});
}

void Director::pushViewProjection(const Matrix& viewProj) {
	auto viewProject = New<ViewProject>();
	viewProject->matrix = viewProj;
	Matrix::toFrustum(viewProject->frustum, viewProj);
	_viewProjs.push(std::move(viewProject));
}

void Director::popViewProjection() {
	_viewProjs.pop();
}

void Director::cleanup() {
	endGameCaptureTouch(true);
	++_captureTouchGeneration;
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
	GodotNode::clearPreparedProjects();
#endif
	if (!_unmanagedNodes.empty()) {
		for (Node* node : _unmanagedNodes) {
			bool belongsToSystemUI = false;
			for (Node* current = node; current; current = current->getParent()) {
				if (current == _systemUI) {
					belongsToSystemUI = true;
					break;
				}
			}
			if (belongsToSystemUI) continue;
			node->cleanup();
		}
	}
	_unmanagedNodes.clear();
#if !defined(DORA_WEB_MINIMAL) || defined(DORA_WEB_MODEL_3D)
	if (!_unmanagedNodes3D.empty()) {
		for (Node3D* node : _unmanagedNodes3D) {
			node->cleanup();
		}
	}
	_unmanagedNodes3D.clear();
#endif
	if (!_waitingList.empty()) {
		for (Node* node : _waitingList) {
			if (node) {
				node->cleanup();
			}
		}
	}
	_waitingList.clear();
	if (_ui3D) {
		_ui3D->removeAllChildren();
		_ui3D->onExit();
		_ui3D->cleanup();
		_ui3D = nullptr;
		_ui3DCamera = nullptr;
	}
	if (_ui) {
		_ui->removeAllChildren();
		_ui->onExit();
		_ui->cleanup();
		_ui = nullptr;
		_uiCamera = nullptr;
	}
	if (_root) {
		_root->removeAllChildren();
		_root->onExit();
		_root->cleanup();
		_root = nullptr;
		_entry = nullptr;
	}
	if (_postNode) {
		_postNode->removeAllChildren();
		_postNode->onExit();
		_postNode->cleanup();
		_postNode = nullptr;
	}
	Event::handlePostEvents();
	if (_nvgContext) {
		// Keep the old renderer alive until its replacement acquires the shared
		// bgfx shader/uniform handles. Destroying and recreating those handles in
		// one frame makes the first persistent-UI frame lose its paint uniforms.
		if (_nvgDirty) nvgCancelFrame(_nvgContext);
		_retiredNVGContext = _nvgContext;
		_nvgContext = nullptr;
	}
	_nvgDirty = false;
	_camStack->clear();
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS
	// The IDE skips ordinary draws while covering the window. Present the
	// cleared scene once so an early /ide/hide cannot reveal the old game.
	if (!_stoped && SharedApplication.isIDEWebViewVisible()) {
		_ideGameFrames = std::max(_ideGameFrames, 1);
	}
#endif
}

void Director::clearSystemUI() {
	if (_systemUI) {
		_systemUI->removeAllChildren();
		_systemUI->onExit();
		_systemUI->cleanup();
		_systemUI = nullptr;
		_systemUICamera = nullptr;
	}
#if BX_PLATFORM_ANDROID
	SDL_SetHint(SDL_HINT_ANDROID_TRAP_BACK_BUTTON, "0");
#endif
}

void Director::addUnManagedNode(Node* node) {
	_unmanagedNodes.push_back(node);
}

void Director::addUnManagedNode(Node3D* node) {
#if !defined(DORA_WEB_MINIMAL) || defined(DORA_WEB_MODEL_3D)
	_unmanagedNodes3D.push_back(node);
#else
	(void)node;
#endif
}

void Director::addToWaitingList(Node* node) {
	WRef<Node> wref(node);
	_waitingList.push_back(wref);
}

void Director::removeFromWaitingList(Node* node) {
	_waitingList.erase(std::remove_if(_waitingList.begin(), _waitingList.end(), [node](const auto& wref) {
		return wref == node;
	}),
		_waitingList.end());
}

bool Director::isInFrustum(const AABB& aabb) const {
	if (_viewProjs.empty()) return false;
	return _viewProjs.top()->frustum.intersect(aabb);
}

void Director::markDirty() {
	if (_ui) _ui->markDirty();
	if (_systemUI) _systemUI->markDirty();
	if (_root) {
		auto viewSize = SharedView.getSize();
		_root->setSize(viewSize);
	}
	if (_postNode) _postNode->markDirty();
}

NVGcontext* Director::markNVGDirty() {
	if (!_nvgContext) {
		_nvgContext = nvgCreate(1, 0);
		AssertUnless(_nvgContext, "failed to init NanoVG context!");
		if (_retiredNVGContext) {
			nvgDelete(_retiredNVGContext);
			_retiredNVGContext = nullptr;
		}
	}
	if (!_nvgDirty) {
		_nvgDirty = true;
		Size visualSize = SharedApplication.getVisualSize();
		float devicePixelRatio = SharedApplication.getDevicePixelRatio();
		nvgBeginFrame(_nvgContext, visualSize.width, visualSize.height, devicePixelRatio);
	}
	return _nvgContext;
}

void Director::handleSDLEvent(const SDL_Event& event) {
	switch (event.type) {
		// User-requested quit
		case SDL_EVENT_QUIT:
			_stoped = true;
			Event::send("AppEvent"_slice, "Quit"s);
			cleanup();
			clearSystemUI();
			if (Singleton<HttpServer>::isInitialized()) {
				SharedHttpServer.stop();
			}
			if (Singleton<HttpClient>::isInitialized()) {
				SharedHttpClient.stop();
			}
			if (Singleton<AsyncThread>::isInitialized()) {
				SharedAsyncThread.cancel();
			}
#ifndef DORA_WEB_MINIMAL
			if (Singleton<WasmRuntime>::isInitialized()) {
				SharedWasmRuntime.clear();
			}
#endif
			break;
		// The application is being terminated by the OS.
		case SDL_EVENT_TERMINATING:
			Event::send("AppEvent"_slice, "Quit"s);
			break;
		// The application is low on memory, free memory if possible.
		case SDL_EVENT_LOW_MEMORY:
			Event::send("AppEvent"_slice, "LowMemory"s);
			break;
		// The application is about to enter the background.
		case SDL_EVENT_WILL_ENTER_BACKGROUND:
			_paused = true;
			Event::send("AppEvent"_slice, "WillEnterBackground"s);
			break;
		case SDL_EVENT_DID_ENTER_BACKGROUND:
#if !BX_PLATFORM_ANDROID
			bgfx::reset(0, 0);
#endif
			Event::send("AppEvent"_slice, "DidEnterBackground"s);
			break;
		case SDL_EVENT_WILL_ENTER_FOREGROUND:
			Event::send("AppEvent"_slice, "WillEnterForeground"s);
			break;
		case SDL_EVENT_DID_ENTER_FOREGROUND:
			_paused = false;
			SharedView.reset();
			Event::send("AppEvent"_slice, "DidEnterForeground"s);
			Event::send("AppChange"_slice, "Size"s);
			break;
		case SDL_EVENT_WINDOW_FOCUS_LOST:
			Event::send("AppEvent"_slice, "WindowFocusLost"s);
			SharedKeyboard.clearStates();
			break;
		case SDL_EVENT_WINDOW_FOCUS_GAINED:
			Event::send("AppEvent"_slice, "WindowFocusGained"s);
			break;
		case SDL_EVENT_WINDOW_HIDDEN:
			Event::send("AppEvent"_slice, "WindowHidden"s);
			SharedKeyboard.clearStates();
			_paused = true;
			break;
		case SDL_EVENT_WINDOW_SHOWN:
			_paused = false;
			Event::send("AppEvent"_slice, "WindowShown"s);
			break;
		case SDL_EVENT_WINDOW_RESIZED:
		case SDL_EVENT_WINDOW_PIXEL_SIZE_CHANGED:
#if BX_PLATFORM_WINDOWS
		case SDL_EVENT_WINDOW_DISPLAY_CHANGED:
		case SDL_EVENT_WINDOW_DISPLAY_SCALE_CHANGED:
#endif
			SharedView.reset();
			Event::send("AppChange"_slice, "Size"s);
			break;
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
		case SDL_EVENT_WINDOW_MOUSE_LEAVE:
			GodotNode::clearCursorHover();
			break;
#endif
		case SDL_EVENT_WINDOW_MOVED:
			Event::send("AppChange"_slice, "Position"s);
			break;
		case SDL_EVENT_MOUSE_BUTTON_DOWN:
		case SDL_EVENT_FINGER_DOWN:
			SharedKeyboard.handleEvent(event);
			[[fallthrough]];
		case SDL_EVENT_MOUSE_MOTION:
		case SDL_EVENT_MOUSE_BUTTON_UP:
		case SDL_EVENT_FINGER_CANCELED:
		case SDL_EVENT_FINGER_UP:
		case SDL_EVENT_FINGER_MOTION:
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
			if (GodotNode::dispatchCapturedPointer(event)) break;
			GodotNode::trackCursorMotion(event);
#endif
			SharedTouchDispatcher.add(event);
			break;
		case SDL_EVENT_MOUSE_WHEEL:
			SharedTouchDispatcher.add(event);
			break;
		case SDL_EVENT_KEY_DOWN:
			if ((event).key.scancode == SDL_SCANCODE_AC_BACK && event.key.repeat == 0) {
				Event::send("AppEvent"_slice, "BackButton"s);
			}
			[[fallthrough]];
		case SDL_EVENT_KEY_UP:
		case SDL_EVENT_TEXT_INPUT:
		case SDL_EVENT_TEXT_EDITING:
			SharedKeyboard.handleEvent(event);
			break;
		default:
			break;
	}
}

Director::ProfilerInfo* Director::getProfilerInfo() {
	return &_profilerInfo;
}

void Director::ProfilerInfo::init() {
	loaderCostListener = Listener::create(Profiler::EventName, [&](Event* e) {
		std::string name;
		if (e->getArgsCount() == 1) {
			if (e->get(name) && name == "ClearLoader"sv) {
				loaderCosts.clear();
				loaderTotalTime = 0;
				return;
			}
		}
		std::string msg;
		int level = 0;
		double cost = 0;
		if (!e->get(name, msg, level, cost)) {
			return;
		}
		if (name == "Loader"_slice) {
			const auto& assetPath = SharedContent.getAssetPath();
			auto relative = Path::getRelative(msg, assetPath);
			if (!relative.empty() && !relative.starts_with(".."sv)) {
				msg = Path::concat({"assets"_slice, relative});
			} else {
				const auto& writablePath = SharedContent.getWritablePath();
				auto relative = Path::getRelative(msg, writablePath);
				if (!relative.empty() && !relative.starts_with(".."sv)) {
					msg = relative;
				}
			}
			if (level == 0) loaderTotalTime += cost;
			loaderCosts.push_front({s_cast<int>(loaderCosts.size()),
				level,
				msg + '\t',
				cost,
				std::string(level, ' ') + std::to_string(level),
				fmt::format("{:.2f} ms", cost * 1000.0)});
			loaderCostDirty = true;
		}
		if (level == 0 && !timeCosts.insert({name, cost}).second) {
			timeCosts[name] += cost;
		}
	});
	const char* rendererNames[] = {
		"Noop", //!< No rendering.
		"Agc", //!< AGC
		"Direct3D11", //!< Direct3D 11.0
		"Direct3D12", //!< Direct3D 12.0
		"Gnm", //!< GNM
		"Metal", //!< Metal
		"Nvn", //!< NVN
		"OpenGLES", //!< OpenGL ES 2.0+
		"OpenGL", //!< OpenGL 2.1+
		"Vulkan", //!< Vulkan
	};
	renderer = rendererNames[bgfx::getCaps()->rendererType];
	multiThreaded = (bgfx::getCaps()->supported & BGFX_CAPS_RENDERER_MULTITHREADED) != 0;
}

void Director::ProfilerInfo::update(double deltaTime) {
	if (skipOneFrame) {
		skipOneFrame = false;
		return;
	}

	frames++;
	elapsedTime += deltaTime;

	cpuTime += SharedApplication.getCPUTime();
	gpuTime += SharedApplication.getGPUTime();

	maxCppObjects = std::max(maxCppObjects, Object::getCount());
	maxLuaObjects = std::max(maxLuaObjects, Object::getLuaRefCount());
	maxCallbacks = std::max(maxCallbacks, Object::getLuaCallbackCount());

	memPoolSize = std::max(MemoryPool::getTotalCapacity(), memPoolSize);
	memLua = std::max(SharedLuaEngine.getRuntimeMemory(), memLua);
	memTeal = std::max(SharedLuaEngine.getTealMemory(), memTeal);
#ifndef DORA_WEB_MINIMAL
	if (Singleton<WasmRuntime>::isInitialized()) {
		memWASM = std::max(s_cast<int>(SharedWasmRuntime.getMemorySize()), memWASM);
	}
#endif

	maxCPU = std::max(maxCPU, SharedApplication.getCPUTime());
	maxGPU = std::max(maxGPU, SharedApplication.getGPUTime());
	maxDelta = std::max(maxDelta, deltaTime);
	targetTime = 1000.0 / std::max(SharedApplication.getTargetFPS(), 1u);
	logicTime += SharedApplication.getLogicTime();
	renderTime += SharedApplication.getRenderTime();

	if (elapsedTime >= 1.0) {
		lastAvgCPUTime = 1000.0 * cpuTime / frames;
		lastAvgGPUTime = 1000.0 * gpuTime / frames;
		lastAvgDeltaTime = 1000.0 * elapsedTime / frames;
		cpuTime = gpuTime = 0.0;

		lastMaxCppObjects = maxCppObjects;
		lastMaxLuaObjects = maxLuaObjects;
		lastMaxCallbacks = maxCallbacks;
		maxCppObjects = maxLuaObjects = maxCallbacks = 0;

		lastMemPoolSize = memPoolSize;
		lastMemLua = memLua;
		lastMemTeal = memTeal;
		lastMemWASM = memWASM;
		memPoolSize = memLua = memTeal = memWASM = 0;

		cpuValues.push_back(maxCPU * 1000.0);
		gpuValues.push_back(maxGPU * 1000.0);
		dtValues.push_back(maxDelta * 1000.0);
		maxCPU = maxGPU = maxDelta = 0;

		if (cpuValues.size() > PlotCount + 1) cpuValues.erase(cpuValues.begin());
		if (gpuValues.size() > PlotCount + 1) gpuValues.erase(gpuValues.begin());
		if (dtValues.size() > PlotCount + 1) {
			dtValues.erase(dtValues.begin());
		} else {
			seconds.push_back(dtValues.size() - 1);
		}
		yLimit = 0;
		for (auto v : cpuValues) {
			if (v > yLimit) yLimit = v;
		}
		for (auto v : gpuValues) {
			if (v > yLimit) yLimit = v;
		}
		for (auto v : dtValues) {
			if (v > yLimit) yLimit = v;
		}
		updateCosts.clear();

		double time = 0;
		for (const auto& item : timeCosts) {
			time += item.second;
			double mx = std::max(0.0, item.second * 1000.0 / frames);
			updateCosts[item.first] = mx;
		}
		timeCosts.clear();
		double mx = std::max(0.0, (logicTime - time) * 1000.0 / frames);
		updateCosts["Logic"s] = mx;
		mx = std::max(0.0, renderTime * 1000.0 / frames);
		updateCosts["Render"s] = mx;
		logicTime = renderTime = 0;

		elapsedTime = 0.0;
		frames = 0;

		if (profilerSending && Event::hasListener("AppWS"sv)) {
			rapidjson::StringBuffer buf;
			rapidjson::Writer<rapidjson::StringBuffer> writer(buf);
			writer.SetMaxDecimalPlaces(2);
			writer.StartObject();
			writer.Key("name");
			writer.String("Profiler");
			writer.Key("info");
			writer.StartObject();
			writer.Key("renderer");
			writer.String(renderer);
			writer.Key("multiThreaded");
			writer.Bool(multiThreaded);
			{
				auto size = SharedView.getSize();
				writer.Key("backBufferX");
				writer.Int(s_cast<int>(size.width));
				writer.Key("backBufferY");
				writer.Int(s_cast<int>(size.height));
			}
			writer.Key("drawCall");
			writer.Int(s_cast<int>(bgfx::getStats()->numDraw));
			writer.Key("drawCallCapacity");
			writer.Uint(bgfx::getCaps()->limits.maxDrawCalls);
			writer.Key("transientVertexBytes");
			writer.Int(std::max(bgfx::getStats()->transientVbUsed, 0));
			writer.Key("transientVertexCapacity");
			writer.Uint(bgfx::getCaps()->limits.transientVbSize);
			writer.Key("transientIndexBytes");
			writer.Int(std::max(bgfx::getStats()->transientIbUsed, 0));
			writer.Key("transientIndexCapacity");
			writer.Uint(bgfx::getCaps()->limits.transientIbSize);
			writer.Key("tri");
			writer.Int(s_cast<int>(bgfx::getStats()->numPrims[bgfx::Topology::TriStrip] + bgfx::getStats()->numPrims[bgfx::Topology::TriList]));
			writer.Key("line");
			writer.Int(s_cast<int>(bgfx::getStats()->numPrims[bgfx::Topology::LineStrip] + bgfx::getStats()->numPrims[bgfx::Topology::LineList]));
			{
				auto size = SharedApplication.getVisualSize();
				writer.Key("visualSizeX");
				writer.Int(s_cast<int>(size.width));
				writer.Key("visualSizeY");
				writer.Int(s_cast<int>(size.height));
			}
			writer.Key("vSync");
			writer.Bool(SharedView.isVSync());
			writer.Key("fpsLimited");
			writer.Bool(SharedApplication.isFPSLimited());
			writer.Key("targetFPS");
			writer.Int(SharedApplication.getTargetFPS());
			writer.Key("maxTargetFPS");
			writer.Int(SharedApplication.getMaxFPS());
			writer.Key("fixedFPS");
			writer.Int(SharedDirector.getScheduler()->getFixedFPS());
			writer.Key("currentFPS");
			writer.Double(lastAvgDeltaTime > 0 ? 1000.0 / lastAvgDeltaTime : 0);
			writer.Key("avgCPU");
			writer.Double(lastAvgCPUTime);
			writer.Key("avgGPU");
			writer.Double(lastAvgGPUTime);
			writer.Key("plotCount");
			writer.Int(PlotCount);
			writer.Key("cpuTimePeeks");
			writer.StartArray();
			for (auto v : cpuValues) {
				writer.Double(v);
			}
			writer.EndArray();
			writer.Key("gpuTimePeeks");
			writer.StartArray();
			for (auto v : gpuValues) {
				writer.Double(v);
			}
			writer.EndArray();
			writer.Key("deltaTimePeeks");
			writer.StartArray();
			for (auto v : dtValues) {
				writer.Double(v);
			}
			writer.EndArray();
			writer.Key("updateCosts");
			writer.StartArray();
			for (const auto& v : updateCosts) {
				writer.StartObject();
				writer.Key("name");
				writer.String(v.first.c_str(), v.first.size());
				writer.Key("value");
				writer.Double(v.second);
				writer.EndObject();
			}
			writer.EndArray();
			writer.Key("cppObject");
			writer.Int(lastMaxCppObjects);
			writer.Key("luaObject");
			writer.Int(lastMaxLuaObjects);
			writer.Key("luaCallback");
			writer.Int(lastMaxCallbacks);
			writer.Key("textures");
			writer.Int(Texture2D::getCount());
			writer.Key("fonts");
			writer.Int(TrueTypeFile::getCount());
			writer.Key("audios");
			writer.Int(AudioFile::getCount());

			writer.Key("memoryPool");
			writer.Int(lastMemPoolSize);
			writer.Key("luaMemory");
			writer.Int(lastMemLua);
			writer.Key("tealMemory");
			writer.Int(lastMemTeal);
			writer.Key("wasmMemory");
			writer.Int(lastMemWASM);
			writer.Key("textureMemory");
			writer.Int(Texture2D::getStorageSize());
			writer.Key("fontMemory");
			writer.Int(TrueTypeFile::getStorageSize());
			writer.Key("audioMemory");
			writer.Int(AudioFile::getStorageSize());

			if (loaderCostDirty) {
				loaderCostDirty = false;
				writer.Key("loaderCosts");
				writer.StartArray();
				for (const auto& item : loaderCosts) {
					writer.StartObject();
					writer.Key("order");
					writer.Int(item.order);
					writer.Key("time");
					writer.Double(item.time * 1000);
					writer.Key("depth");
					writer.Int(item.depth);
					writer.Key("moduleName");
					writer.String(item.moduleName.c_str(), item.moduleName.size());
					writer.EndObject();
				}
				writer.EndArray();
			}
			writer.EndObject();
			writer.EndObject();
			Event::send("AppWS"sv, makeAppWSMessage("Send"_slice, std::string{buf.GetString(), buf.GetLength()}));
		}
	}
}

void Director::ProfilerInfo::clearLoaderInfo() {
	loaderCosts.clear();
	loaderTotalTime = 0;
}

void Director::setProfilerSending(bool var) {
	_profilerInfo.profilerSending = var;
}

bool Director::isProfilerSending() const noexcept {
	return _profilerInfo.profilerSending;
}

NS_DORA_END

#if DORA_TEST
#include "Native/Director.inc"
#endif // DORA_TEST
