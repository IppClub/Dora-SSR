// Copyright (c) 2026 Dora SSR contributors. MIT license (see repository LICENSE).
#pragma once
#include "Godot/GodotBridge.h"
#include "Godot/GodotBridgeIME.h"
#include "Node/Sprite.h"
#include <atomic>
#include <functional>
#include <memory>
#include <string>
#include <vector>

union SDL_Event;

NS_DORA_BEGIN
struct GodotUnloadState {
	std::atomic<bool> notified{false};
	bool completed = false, success = false;
	std::string error;
	std::vector<std::function<void(bool, std::string)>> callbacks;
};
class GodotSession;
struct GodotCursor;
struct GodotWindowInputSnapshot {
	DoraGodotWindowInputState input{};
	std::shared_ptr<const GodotCursor> cursor;
};
class GodotNode : public Sprite {
public:
	virtual ~GodotNode() override;
	virtual bool init() override;
	virtual bool update(double deltaTime) override;
	virtual void onExit() override;
	virtual void cleanup() override;
	String getProjectPath() const noexcept { return _project; }
	String getSceneFile() const noexcept { return _scene; }
	String getLastError() const noexcept { return _lastError; }
	bool isRunning() const noexcept { return _running; }
	bool isPaused() const noexcept { return _paused; }
	// Completion runs on the logic thread after native resource drain and
	// project reset. Multiple callers receive the same terminal result.
	void unloadAsync(const std::function<void(bool, std::string)>& callback);
	bool isUnloaded() const noexcept { return _unload->completed && _unload->success; }
	void pause();
	void resume();
	bool restart(String sceneFile = Slice::Empty);
	// Asynchronous native texture resize. False rejects unsupported/busy/invalid
	// requests. getViewportSize changes only after the new texture is published.
	bool resizeViewport(int width, int height);
	Size getViewportSize() const noexcept { return {float(_pixelWidth), float(_pixelHeight)}; }
	// Coordinates are output-window pixels, top-left origin. Godot applies its
	// native content-scale transform to obtain logical scene coordinates.
	void sendPointer(double x, double y, int button, bool pressed);
	void sendPointerMove(double x, double y);
	void sendKey(String name, bool pressed);
	void sendText(String text);
	static bool dispatchCapturedPointer(const SDL_Event& event);
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
	static void trackCursorMotion(const SDL_Event& event);
	static void finishCursorMotion();
	static void clearCursorHover();
#endif
	static void shutdownRuntime(); // Application render thread, after bgfx drain.
	// Once a session is accepted, process exit must drain the runtime even if
	// its node has already been removed. Thread-safe; does not load the library.
	static bool requiresRuntimeShutdown() noexcept;
	// GPU/backend capability only; does not load or validate the runtime library.
	static std::string getUnsupportedReason();
	static String getRenderingMethod();
	static void setRenderingMethod(String method);
	// In-process Godot compiler, completed on the Dora logic thread. JSON uses
	// the Web IDE check response schema; false reports a host/capability error.
	static void checkCodeAsync(String project, String file, String content, const std::function<void(bool, std::string)>& callback);
	static void importAssetAsync(String project, String file, String options, const std::function<void(bool, std::string)>& callback);
	using ImportProgress = std::function<void(int, int)>;
	static void importProjectAsync(String directory, const std::function<void(bool, std::string)>& callback, const ImportProgress& progress = {});
	static void clearPreparedProjects();
	static void inspectRuntimeSceneAsync(String project, String options, const std::function<void(bool, std::string)>& callback);
	static void inspectSceneAsync(String project, String file, String options, const std::function<void(bool, std::string)>& callback);
	static GodotNode* create(String projectPath, String sceneFile = Slice::Empty, int width = 640, int height = 360, int buffers = 3);
	friend class Object;

protected:
	GodotNode(String projectPath, String sceneFile, int width, int height, int buffers = 3);

private:
	bool startRuntime();
	void setupInput();
	void sendPointerButton(double x, double y, int button, bool pressed, bool doubleClick);
	void sendWheel(double x, double y, const SDL_Event& event);
	void setMouseCaptured(bool captured);
	void updateHostCursor();
	std::shared_ptr<const GodotCursor> _cursor;
	bool _inputFocused = true;
	uint32_t _capturedButtons = 0;

	std::string _project, _scene, _lastError;
	const char* _requestedMethod;
	int _pixelWidth, _pixelHeight, _buffers;
	bool _running = false, _paused = false, _closingRuntime = false;
	std::shared_ptr<bool> _projectStartCancelled;
	std::shared_ptr<GodotSession> _session;
	std::shared_ptr<GodotUnloadState> _unload = std::make_shared<GodotUnloadState>();
	friend class Director;
	friend class GodotSession;
	friend class GodotNodeTouchHandler;
	DORA_TYPE_OVERRIDE(GodotNode);
};

// Platform backends retain their state across queued callbacks; the node itself
// is weakly referenced so removing a node while booting cannot resurrect it.
class GodotSession {
public:
	explicit GodotSession(GodotNode* node);
	virtual ~GodotSession() = default;
	virtual bool start(const std::string& project, const std::string& scene, int width, int height, int buffers) = 0;
	virtual void step() = 0;
	virtual void close() = 0;
	virtual void pause(bool value) = 0;
	virtual bool restart(const std::string& scene) = 0;
	virtual bool resize(int, int) { return false; }
	virtual void input(DoraGodotInput event, std::string text = {}) = 0;
	// Called when another Dora node takes the singleton text-input service.
	void refreshWindowInput();
	void imeDetached() noexcept { _imeAttached = false; }

protected:
	const char* _requestedMethod;
	void* openProject(const DoraGodotAPI& api, DoraGodotRendererConfig options) const;
	void completeClose(bool success, std::string error = {});
	bool shutdownIfRequested(const std::string& message);
	GodotNode* node() const { return _node.get(); }
	void resized(int width, int height) {
		if (auto* target = node()) {
			target->_pixelWidth = width;
			target->_pixelHeight = height;
			target->setTextureRect({0, 0, float(width), float(height)});
			target->setSize({float(width), float(height)});
		}
	}
	void running(bool value) {
		if (auto* target = node()) target->_running = value;
	}
	// A script error is observable by Agent previews without stopping manual play.
	void runtimeDiagnostic(const std::string& message) {
		if (!message.empty()) {
			if (auto* target = node()) target->_lastError = message;
		}
	}
	void error(const std::string& message) {
		if (auto* target = node()) {
			target->_lastError = message;
			target->_running = false;
		}
	}
	bool readWindowInput(const DoraGodotIMEAPI& api, void* runtime, GodotWindowInputSnapshot& snapshot);
	void applyWindowInput(const GodotWindowInputSnapshot& snapshot);
	void releaseWindowInput();

private:
	std::vector<std::pair<uint32_t, std::string>> _initialControllers;
	WRef<GodotNode> _node;
	std::shared_ptr<GodotUnloadState> _unload;
	uint64_t _imeRevision = 0;
	uint64_t _cursorRevision = 0;
	std::shared_ptr<const GodotCursor> _readCursor;
	DoraGodotWindowInputState _windowInput{};
	bool _imeAttached = false, _inputReleased = false;
};
NS_DORA_END
