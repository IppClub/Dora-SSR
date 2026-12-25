// Copyright (c) 2026 Dora SSR contributors. MIT license (see repository LICENSE).
#include "Const/Header.h"
#include "SDL.h"
#include "imgui.h"

#include "Godot/GodotNode.h"
#include "Godot/GodotRuntime.h"
#include "Basic/Content.h"
#if defined(DORA_GODOT_WINDOWS_D3D12_BACKEND) && defined(DORA_GODOT_WINDOWS_GL_BACKEND) && !defined(DORA_AS_LIB)
#include "Basic/Database.h"
#include "Basic/WindowsRenderer.h"
#define DORA_GODOT_RENDERER_RESTART
#endif
#include "Basic/Application.h"
#include "Basic/Director.h"
#include "Basic/Scheduler.h"
#include "Cache/ShaderCache.h"
#include "Shader/ShaderCompiler.h"
#include "Effect/Effect.h"
#include "Event/Event.h"
#include "Input/TouchDispather.h"
#include "Input/Keyboard.h"
#include "Input/Controller.h"
#include <atomic>
#include <chrono>
#include <filesystem>
#include <map>
#include <unordered_map>
#include "rapidjson/document.h"
#include "Godot/GodotRuntimeServices.h"

#if BX_PLATFORM_OSX || BX_PLATFORM_LINUX || BX_PLATFORM_WINDOWS
std::string GodotRuntimeServices::defaultLibraryPath(const char* filename) {
    // The asset directory can be a foreign project passed to --asset.
    if (const auto* base = SDL_GetBasePath()) {
        auto bundled = Dora::Path::concat({base, filename});
        std::error_code error;
        if (std::filesystem::is_regular_file(std::filesystem::u8path(bundled), error)) return bundled;
#if BX_PLATFORM_WINDOWS
        auto staged = Dora::Path::concat({base, "Assets", filename});
        if (std::filesystem::is_regular_file(std::filesystem::u8path(staged), error)) return staged;
#endif
    }
    return Dora::Path::concat({SharedContent.getAssetPath(), filename});
}
#endif

NS_DORA_BEGIN


namespace {
// Logic-thread setting. Snapshot the literal before dispatching asynchronous work.
const char* renderingMethod = "auto";
const GodotRuntime* activeRuntime() {
    switch (bgfx::getRendererType()) {
#if (BX_PLATFORM_OSX && !defined(DORA_MACOS_GL)) || BX_PLATFORM_IOS
        case bgfx::RendererType::Metal: return &godotMetalRuntime();
#endif
#if BX_PLATFORM_WINDOWS && defined(DORA_GODOT_WINDOWS_D3D12_BACKEND)
        case bgfx::RendererType::Direct3D12: return &godotD3D12Runtime();
#endif
#if (BX_PLATFORM_WINDOWS && defined(DORA_GODOT_WINDOWS_GL_BACKEND)) || defined(DORA_MACOS_GL) || BX_PLATFORM_LINUX || BX_PLATFORM_ANDROID || (BX_PLATFORM_EMSCRIPTEN && !defined(DORA_WEB_NO_GODOT))
#if !BX_PLATFORM_WINDOWS
#if BX_PLATFORM_ANDROID
        case bgfx::RendererType::Vulkan:
#endif
        case bgfx::RendererType::OpenGLES:
#endif
        case bgfx::RendererType::OpenGL: return &godotGLRuntime();
#endif
        default: return nullptr;
    }
}

// bgfx may have already destroyed the device at final shutdown.
std::atomic<const GodotRuntime*> runtimeToShutdown{nullptr};
// Prepared paths belong to a Dora scene. A late import must not configure a
// project after Stop or another entry has taken ownership of the scene.
std::map<std::filesystem::path, std::string> preparedGodotProjects;
uint64_t preparedGodotGeneration = 0;
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
// Claim node startup before the importer has its first scheduler turn. Once
// startup reaches the renderer, the backend owns the reservation until close.
std::weak_ptr<bool> pendingRuntimeStart;
struct ProjectImportRequest {
    std::string directory;
    std::function<void(bool, std::string)> callback;
    GodotNode::ImportProgress progress;
    uint64_t generation;
    bool forRuntime = false;
    std::function<bool()> cancelled;
    std::chrono::steady_clock::time_point lastProgress{};
    bool started = false;
    bool waiting = false;
    bool finished = false;
    bool isCancelled() const {
        return generation != preparedGodotGeneration || (cancelled && cancelled());
    }
};
// The logic scheduler owns the request and its Lua callback.
std::weak_ptr<ProjectImportRequest> activeProjectImport;
#endif
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
GodotNode *capturedMouseNode=nullptr; // Dora logic thread.
WRef<GodotNode> hoveredGodotNode;
WRef<GodotNode> cursorMotionTarget;
SDL_MouseMotionEvent cursorMotion{};
bool cursorMotionPending = false;
std::shared_ptr<const GodotCursor> requestedGodotCursor;
SDL_Cursor* displayedGodotCursor = nullptr; // SDL thread.
bool godotOwnsSDLRelativeMode=false; // SDL thread.
#if BX_PLATFORM_WINDOWS
bool godotOwnsSDLWarpHint = false; // SDL thread.
#endif
#endif
bool validateGodotProject(std::string &project, int width, int height, int buffers) {
    if (width < 1 || height < 1 || width > 8192 || height > 8192 || buffers < 2 || buffers > DORA_GODOT_MAX_BUFFERS) {
        Error("GodotNode: invalid viewport dimensions or buffer count"); return false;
    }
    project = SharedContent.getFullPath(project);
    const bool packaged=Path::getExt(project)=="pck"_slice && SharedContent.exist(project);
    if (project.empty() || (!SharedContent.isFolder(project) && !packaged)) {
        Error("GodotNode: project directory or .pck bundle was not found"); return false;
    }
    return true;
}

std::string preparedProjectPath(std::string project) {
    if (!preparedGodotProjects.empty()) {
        std::error_code error;
        const auto path = std::filesystem::weakly_canonical(std::filesystem::u8path(project), error);
        if (!error) {
            const auto prepared = preparedGodotProjects.find(path);
            if (prepared != preparedGodotProjects.end()) return prepared->second;
        }
    }
    return project;
}
}
struct GodotCursor {
    uint32_t shape = 0;
    int width = 0;
    int height = 0;
    int hotspotX = 0;
    int hotspotY = 0;
    std::vector<uint8_t> rgba8;
};

#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
namespace {
// DisplayServerEnums::CursorShape order, shared by the embedded Godot builds.
constexpr SDL_SystemCursor systemCursors[] = {
	SDL_SYSTEM_CURSOR_DEFAULT,
	SDL_SYSTEM_CURSOR_TEXT,
	SDL_SYSTEM_CURSOR_POINTER,
	SDL_SYSTEM_CURSOR_CROSSHAIR,
	SDL_SYSTEM_CURSOR_WAIT,
	SDL_SYSTEM_CURSOR_PROGRESS,
	SDL_SYSTEM_CURSOR_MOVE,
	SDL_SYSTEM_CURSOR_POINTER,
	SDL_SYSTEM_CURSOR_NOT_ALLOWED,
	SDL_SYSTEM_CURSOR_NS_RESIZE,
	SDL_SYSTEM_CURSOR_EW_RESIZE,
	SDL_SYSTEM_CURSOR_NESW_RESIZE,
	SDL_SYSTEM_CURSOR_NWSE_RESIZE,
	SDL_SYSTEM_CURSOR_MOVE,
	SDL_SYSTEM_CURSOR_NS_RESIZE,
	SDL_SYSTEM_CURSOR_EW_RESIZE,
	SDL_SYSTEM_CURSOR_DEFAULT,
};

SDL_Cursor* createSDLCursor(const GodotCursor& cursor) {
    if (!cursor.rgba8.empty()) {
		auto* surface = SDL_CreateSurfaceFrom(cursor.width, cursor.height, SDL_PIXELFORMAT_RGBA32,
			const_cast<uint8_t*>(cursor.rgba8.data()), cursor.width * 4);
		if (surface) {
            auto* custom = SDL_CreateColorCursor(surface, cursor.hotspotX, cursor.hotspotY);
			SDL_DestroySurface(surface);
			if (custom) return custom;
        }
    }
	const auto shape = cursor.shape < std::size(systemCursors) ? systemCursors[cursor.shape] : SDL_SYSTEM_CURSOR_DEFAULT;
	return shape == SDL_SYSTEM_CURSOR_DEFAULT ? nullptr : SDL_CreateSystemCursor(shape);
}

void applySDLCursor(const GodotCursor* cursor) {
    auto* next = cursor ? createSDLCursor(*cursor) : nullptr;
    if (next) {
        SDL_SetCursor(next);
    } else if (displayedGodotCursor && SDL_GetCursor() == displayedGodotCursor) {
        SDL_SetCursor(SDL_GetDefaultCursor());
    }
	if (displayedGodotCursor) SDL_DestroyCursor(displayedGodotCursor);
	displayedGodotCursor = next;
}

void requestHostCursor(const std::shared_ptr<const GodotCursor>& cursor) {
    if (requestedGodotCursor == cursor) return;
    requestedGodotCursor = cursor;
    SharedApplication.invokeInRender([cursor] { applySDLCursor(cursor.get()); });
}
}
#endif

namespace {
std::string actualRenderingMethod;
unsigned noticeGeneration = 0;

std::string methodLabel(const std::string& method) {
    if (method == "forward_plus") return "Forward+";
    if (method == "mobile") return "Mobile";
    if (method == "gl_compatibility") return "Compatibility";
    return method;
}

#ifdef DORA_GODOT_RENDERER_RESTART
struct RendererRestart {
    bool checking = false;
    bool saved = false;
    double retry = 0;
    double timeout = 3;

    // Config flushes asynchronously. Confirm both committed values before
    // handing off to a child process, without blocking a game frame.
    void check(const std::shared_ptr<RendererRestart>& self, std::string backend, std::string method) {
        checking = true;
        SharedDB.queryAsync("SELECT value_str FROM Config WHERE name IN ('windowsRenderer','godotRenderingMethod') ORDER BY name"_slice,
            {}, false, [self, backend, method](std::optional<DB::Rows>& rows) {
                self->checking = false;
                self->saved = rows && rows->size() == 2 && rows->front().front() == DB::Col(method)
                    && rows->back().front() == DB::Col(backend);
            });
    }
};
#endif
}

const char* activeGodotRenderingMethod() {
    return actualRenderingMethod.empty() ? nullptr : actualRenderingMethod.c_str();
}

// Status arrives on the render thread. Keep all editor state on the logic thread.
void showGodotRendererNotice(std::string active, std::string requested) {
    SharedApplication.invokeInLogic([active = std::move(active), requested = std::move(requested)] {
        if (!active.empty()) actualRenderingMethod = active;
        const auto generation = ++noticeGeneration;
        if (requested.empty() || requested == active) return;
        // Keep the renderer diagnostic in the log. Only interrupt play when
        // the active method may lack features requested by the project.
        if ((requested == "gl_compatibility" && (active == "mobile" || active == "forward_plus"))
            || (requested == "mobile" && active == "forward_plus")) return;
        const bool zh = SharedApplication.getLocale().compare(0, 2, "zh") == 0;
        const bool gl = requested == "gl_compatibility";
        const bool known = gl || requested == "forward_plus" || requested == "mobile";
#if !BX_PLATFORM_ANDROID
        const bool sameBackend = (active == "gl_compatibility") == gl;
#endif
        std::string action;
        std::string message = active.empty() ? requested : fmt::format(
            fmt::runtime(zh ? "请求使用 {}，游戏正以 {} 运行。" : "Requested {}. The game is running in {}."),
            methodLabel(requested), methodLabel(active));
        if (!active.empty()) {
            if (!known) message += zh ? "请检查工程的渲染模式。" : " Check the project rendering method.";
#if BX_PLATFORM_ANDROID
            else message += zh ? "部分画面效果可能不同。" : " Some visual effects may differ.";
#else
            else if (sameBackend) message += zh ? "请重启 Dora 并先打开此工程。" : " Restart Dora and open this project first.";
            else message += zh ? "请切换到支持该模式的后端并重启 Dora。" : " Switch to a compatible backend and restart Dora.";
#endif
        }
#ifdef DORA_GODOT_RENDERER_RESTART
        const std::string backend = gl ? "opengl" : "d3d12";
        if (known && !active.empty() && SharedApplication.isDevMode()) {
            action = fmt::format(fmt::runtime(zh ? "保存 {} / {} 并重启 Dora" : "Save {} / {} and restart Dora"),
                gl ? "OpenGL" : "D3D12", methodLabel(requested));
        }
        std::shared_ptr<RendererRestart> pending;
#endif
        auto* notice = Node::create(false);
        SharedDirector.getUI()->addChild(notice);
        notice->schedule([=, remaining = action.empty() ? 3.0 : 12.0](double dt) mutable {
            remaining -= dt;
            if (generation != noticeGeneration || remaining <= 0) {
                notice->removeFromParent();
                return true;
            }
#ifdef DORA_GODOT_RENDERER_RESTART
            if (pending) {
                pending->timeout -= dt;
                pending->retry -= dt;
                if (pending->saved || pending->timeout <= 0) {
                    if (pending->saved && WindowsRenderer::restart(*WindowsRenderer::parse(backend))) {
                        notice->removeFromParent();
                        return true;
                    }
                    message = zh ? "无法保存设置或重启 Dora，请在设置中检查后重试。" : "Could not save settings or restart Dora. Check Settings and retry.";
                    pending.reset();
                } else if (!pending->checking && pending->retry <= 0) {
                    pending->retry = 0.1;
                    pending->check(pending, backend, requested);
                }
            }
#endif
            const auto* viewport = ImGui::GetMainViewport();
            const float width = std::clamp(viewport->WorkSize.x - 24.0f, 80.0f, 480.0f);
            ImGui::SetNextWindowPos({viewport->WorkPos.x + viewport->WorkSize.x - 12.0f,
                viewport->WorkPos.y + 12.0f}, ImGuiCond_Always, {1.0f, 0.0f});
            ImGui::SetNextWindowSize({width, 0.0f});
            if (ImGui::Begin("##GodotRendererNotice", nullptr, ImGuiWindowFlags_NoDecoration |
                ImGuiWindowFlags_NoNav | ImGuiWindowFlags_NoMove | ImGuiWindowFlags_NoFocusOnAppearing |
                (action.empty() ? ImGuiWindowFlags_NoMouseInputs : 0) |
                ImGuiWindowFlags_NoSavedSettings | ImGuiWindowFlags_AlwaysAutoResize)) {
                ImGui::TextUnformatted("Godot");
                ImGui::TextWrapped("%s", message.c_str());
#ifdef DORA_GODOT_RENDERER_RESTART
                if (!action.empty() && !pending && ImGui::Button(action.c_str())) {
                    pending = std::make_shared<RendererRestart>();
                    remaining = 10;
                    Event::send("GodotRendererSwitch"_slice, backend, requested);
                }
#endif
            }
            ImGui::End();
            return false;
        });
    });
}

String GodotNode::getRenderingMethod() {
    return renderingMethod;
}

void GodotNode::setRenderingMethod(String method) {
    for (auto value : {"auto", "forward_plus", "mobile", "gl_compatibility"}) {
        if (method == Slice(value)) {
            renderingMethod = value;
            return;
        }
    }
    Warn("GodotNode.renderingMethod expects auto, forward_plus, mobile or gl_compatibility");
}

std::string GodotNode::getUnsupportedReason() {
    const auto* runtime = activeRuntime();
    if (!runtime) return "No Godot bridge for the active renderer";
    return runtime->unsupportedReason ? runtime->unsupportedReason() : std::string{};
}
namespace {
void callGodotService(int operation,String project,String file,String content,const std::function<void(bool,std::string)> &callback, const char* method = renderingMethod) {
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
    if (!activeProjectImport.expired() && operation != GodotRuntimeServices::ImportProject) {
        callback(false, "A Godot project import is in progress");
        return;
    }
#endif
    const auto reason=GodotNode::getUnsupportedReason();
    if(!reason.empty()) {callback(false,reason);return;}
    const auto* runtime = activeRuntime();
    runtimeToShutdown.store(runtime, std::memory_order_release);
    SharedApplication.invokeInRender([runtime,operation,method,project=project.toString(),file=file.toString(),content=content.toString(),callback] {
        auto result = runtime->service(operation,project,file,content,method);
        SharedApplication.invokeInLogic([callback,result=std::move(result)] {callback(result.first,result.second);});
    });

}
}
void GodotNode::checkCodeAsync(String project,String file,String content,const std::function<void(bool,std::string)> &callback) {
    callGodotService(GodotRuntimeServices::Check,project,file,content,callback);
}
void GodotNode::importAssetAsync(String project,String file,String options,const std::function<void(bool,std::string)> &callback) {
#if BX_PLATFORM_OSX || BX_PLATFORM_WINDOWS || BX_PLATFORM_LINUX
    callGodotService(GodotRuntimeServices::Import,project,file,options,callback);
#else
    callback(false,"Embedded Godot asset importing is available on desktop only");
#endif
}

#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
namespace {
void importProject(String directory, const std::function<void(bool, std::string)>& callback,
    const GodotNode::ImportProgress& progress, bool forRuntime, const char* method, std::function<bool()> cancelled = {}) {
    auto request = std::make_shared<ProjectImportRequest>(ProjectImportRequest{
        SharedContent.getFullPath(directory), callback, progress, preparedGodotGeneration, forRuntime, std::move(cancelled)});
    SharedDirector.getSystemScheduler()->schedule([request,method](double) {
        if (request->finished) return true;
        if (request->waiting) return false;
        const bool cancelled = request->isCancelled();
        if (cancelled && !request->started) {
            request->callback(false, "Godot project import cancelled");
            return true;
        }
        if (auto active = activeProjectImport.lock(); active && active != request) {
            if (active->isCancelled()) return false;
            request->callback(false, "A Godot project import is in progress");
            return true;
        }
        activeProjectImport = request;
        const char* action = cancelled ? "cancel" : request->started ? "step" : request->forRuntime ? "begin-runtime" : "begin";
        request->started = true;
        request->waiting = true;
        callGodotService(GodotRuntimeServices::ImportProject, request->directory, "", action,
            [request](bool available, std::string reply) {
                request->waiting = false;
                rapidjson::Document response;
                if (available) response.Parse(reply.c_str());
                const bool current = !request->isCancelled();
                if (response.IsObject() && response.HasMember("status") && response["status"].IsString() &&
                    Slice(response["status"].GetString()) == "pending"_slice) {
                    const auto now = std::chrono::steady_clock::now();
                    if (current && response.HasMember("completed") && response["completed"].IsInt() &&
                        response.HasMember("total") && response["total"].IsInt() &&
                        now - request->lastProgress >= std::chrono::milliseconds(200)) {
                        request->lastProgress = now;
                        const int completed = response["completed"].GetInt();
                        const int total = response["total"].GetInt();
                        if (request->progress) {
                            request->progress(completed, total);
                        } else {
                            Event::send("GodotProjectImportProgress"_slice, completed, total);
                        }
                    }
                    return;
                }
                request->finished = true;
                activeProjectImport.reset();
                if (current && response.IsObject() && response.HasMember("sourceProject") && response["sourceProject"].IsString() &&
                    response.HasMember("project") && response["project"].IsString()) {
                    preparedGodotProjects[std::filesystem::u8path(response["sourceProject"].GetString())] = response["project"].GetString();
                }
                if (current) request->callback(available, std::move(reply));
                else request->callback(false, "Godot project import cancelled");
            }, method);
        return false;
    });
}
}
#endif

void GodotNode::importProjectAsync(String directory, const std::function<void(bool, std::string)>& callback, const ImportProgress& progress) {
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
    importProject(directory, callback, progress, false, renderingMethod);
#else
    DORA_UNUSED_PARAM(progress);
    callback(false, "This Dora build does not include the Web Godot runtime");
#endif
}

void GodotNode::clearPreparedProjects() {
    renderingMethod = "auto";
    ++preparedGodotGeneration;
    preparedGodotProjects.clear();
}

void GodotNode::inspectRuntimeSceneAsync(String project,String options,const std::function<void(bool,std::string)> &callback) {
    callGodotService(GodotRuntimeServices::InspectRuntimeScene,preparedProjectPath(project.toString()),"",options,callback);
}
void GodotNode::inspectSceneAsync(String project,String file,String options,const std::function<void(bool,std::string)> &callback) {
    callGodotService(GodotRuntimeServices::InspectScene,project,file,options,callback);
}

GodotNode *GodotNode::create(String projectPath, String sceneFile, int width, int height, int buffers) {
    const auto unsupported=getUnsupportedReason();
    if (!unsupported.empty()) { Error("GodotNode: {}",unsupported); return nullptr; }
    // Reject invalid requests before Sprite construction creates GPU effects.
    // A Wasm startup failure may exit before any Sprite is rendered, so those
    // effects must not introduce a renderer singleton during failed creation.
    std::string project=projectPath.toString();
    if (!validateGodotProject(project,width,height,buffers)) return nullptr;
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
    if (auto pending = pendingRuntimeStart.lock(); pending && !*pending) return nullptr;
    if (auto active = activeProjectImport.lock(); active && !active->isCancelled()) {
        Error("GodotNode: a Godot project import is in progress");
        return nullptr;
    }
#endif
    if (activeRuntime()->clientReserved()) return nullptr;
    return Object::create<GodotNode>(project,sceneFile,width,height,buffers);
}
GodotNode::GodotNode(String project, String scene, int width, int height, int buffers)
    : _project(project.toString()), _scene(scene.toString()), _requestedMethod(renderingMethod), _pixelWidth(width), _pixelHeight(height), _buffers(buffers) {}
GodotNode::~GodotNode() {
    if (_projectStartCancelled) *_projectStartCancelled = true;
    setMouseCaptured(false);
    if (_session) _session->close();
}

namespace {
void finishGodotUnload(const std::shared_ptr<GodotUnloadState>& state, bool success, std::string error = {}) {
    if (state->notified.exchange(true)) return;
    SharedApplication.invokeInLogic([state, success, error = std::move(error)] {
        state->completed = true;
        state->success = success;
        state->error = error;
        auto callbacks = std::move(state->callbacks);
        for (const auto& callback : callbacks) if (callback) callback(success, error);
    });
}
}

bool GodotNode::init() {
    bool initialized=false;
    DEFER(if (!initialized) {
        // Node construction registers an unmanaged reference with Director.
        // Failed nodes must not be adopted into the scene on the next frame.
        setAsManaged();
        cleanup();
    });
    if (!Sprite::init()) return false;
    if (!validateGodotProject(_project,_pixelWidth,_pixelHeight,_buffers)) return false;
    // Godot transparent viewports contain premultiplied RGBA, including
    // additive pixels whose RGB can exceed alpha. Preserve that encoding and
    // apply Sprite opacity to both RGB and alpha before premultiplied blending.
    // This stays in the consumer draw: no CPU transfer or extra texture copy.
    std::string shaderError;
    const char *alphaSource=R"SHADER($input v_color0, v_texcoord0
#include <bgfx_shader.sh>
SAMPLER2D(s_texColor, 0);
void main() {
    vec4 color=texture2D(s_texColor,v_texcoord0);
    gl_FragColor=vec4(color.rgb*v_color0.rgb*v_color0.a,color.a*v_color0.a);
}
)SHADER";
#if defined(DORA_GODOT_NODE_TEST)
    // Exercise the real compiler failure and node cleanup, only in test hosts.
    const char *shaderFailure=std::getenv("DORA_GODOT_TEST_SHADER_FAILURE");
    if (shaderFailure && std::strcmp(shaderFailure,"1")==0)
        alphaSource="DORA_GODOT_INJECTED_INVALID_SHADER\n";
#endif
    auto bytecode=SharedShaderCompiler.compile(alphaSource,ShaderStage::Fragment,false,shaderError,"/__dora_godot__/resolve.sc",nullptr,R"VARYING(
vec4 v_color0 : COLOR0 = vec4(1.0, 1.0, 1.0, 1.0);
vec2 v_texcoord0 : TEXCOORD0 = vec2(0.0, 0.0);
vec4 a_position : POSITION;
vec2 a_texcoord0 : TEXCOORD0;
vec4 a_color0 : COLOR0;
)VARYING");
    if (bytecode.empty()) { Error("GodotNode: alpha shader compilation failed: {}",shaderError); return false; }
    auto fragment=bgfx::createShader(bgfx::copy(bytecode.data(),uint32_t(bytecode.size())));
    if (!bgfx::isValid(fragment)) { Error("GodotNode: alpha shader creation failed"); return false; }
    auto *vertex=SharedShaderCache.load("builtin:vs_sprite"_slice);
    if (!vertex) { bgfx::destroy(fragment); return false; }
    auto *effect=SpriteEffect::create(vertex,Shader::create(fragment));
    if (effect->getPasses().empty()) return false;
    setEffect(effect);
    setBlendFunc(BlendFunc{BlendFunc::One,BlendFunc::InvSrcAlpha,BlendFunc::One,BlendFunc::InvSrcAlpha});
    setSize({static_cast<float>(_pixelWidth), static_cast<float>(_pixelHeight)});
#if !BX_PLATFORM_EMSCRIPTEN || !defined(DORA_WEB_NO_GODOT)
    if (SharedContent.isFolder(_project)) {
        auto cancelled = _projectStartCancelled = std::make_shared<bool>(false);
        pendingRuntimeStart = cancelled;
        importProject(_project, [node = WRef<GodotNode>(this), cancelled, unload = _unload](bool available, std::string reply) {
            auto* target = node.get();
            if (target) target->_projectStartCancelled.reset();
            if (*cancelled || !target) {
                finishGodotUnload(unload, true);
                return;
            }
            rapidjson::Document response;
            if (available) response.Parse(reply.c_str());
            if (!response.IsObject() || !response.HasMember("success") || response["success"] != true) {
                target->_lastError = response.IsObject() && response.HasMember("message") && response["message"].IsString()
                    ? response["message"].GetString() : reply;
                if (target->_lastError.empty()) target->_lastError = "Could not import the Godot project";
                LogError(fmt::format("GodotNode: {}", target->_lastError));
                return;
            }
            if (response.HasMember("project") && response["project"].IsString()) {
                target->_project = response["project"].GetString();
            } else {
                // An older bridge cannot probe import outputs. Preserve the explicit
                // import result if the caller already prepared this source directory.
                target->_project = preparedProjectPath(std::move(target->_project));
            }
            if (!target->startRuntime() && target->_lastError.empty()) {
                target->_lastError = "Could not start the Godot runtime";
                LogError(fmt::format("GodotNode: {}", target->_lastError));
            }
        }, {}, true, _requestedMethod, [cancelled] { return *cancelled; });
        initialized = true;
        return true;
    }
    if (!activeProjectImport.expired()) {
        // A cancelled source import still owns the runtime until its callback settles.
        auto cancelled = _projectStartCancelled = std::make_shared<bool>(false);
        pendingRuntimeStart = cancelled;
        SharedDirector.getSystemScheduler()->schedule([node = WRef<GodotNode>(this), cancelled, unload = _unload](double) {
            auto* target = node.get();
            if (*cancelled || !target) {
                finishGodotUnload(unload, true);
                return true;
            }
            if (!activeProjectImport.expired()) return false;
            target->_projectStartCancelled.reset();
            if (!target->startRuntime() && target->_lastError.empty()) {
                target->_lastError = "Could not start the Godot runtime";
                LogError(fmt::format("GodotNode: {}", target->_lastError));
            }
            return true;
        });
        initialized = true;
        return true;
    }
#endif
    initialized = startRuntime();
    return initialized;
}

GodotSession::GodotSession(GodotNode* node)
    : _requestedMethod(node->_requestedMethod)
    , _node(node)
    , _unload(node->_unload) {
    // Only the logic thread may iterate Dora's controller map.
    for (auto id : SharedController.getControllerIds()) {
        _initialControllers.emplace_back(id, SharedController.getControllerName(id).toString());
    }
}

void* GodotSession::openProject(const DoraGodotAPI& api, DoraGodotRendererConfig options) const {
    std::vector<DoraGodotController> devices;
    for (const auto& [id, name] : _initialControllers) devices.push_back({id, name.c_str()});
    DoraGodotGameConfig game{options, devices.data(), static_cast<uint32_t>(devices.size())};
    game.renderer.base.size = sizeof(game);
    return api.open(&game.renderer.base);
}

bool GodotNode::startRuntime() {
    const auto* runtime = activeRuntime();
    if (!runtime) return false;
    _session = runtime->createSession(this);
    if (!_session) return false;
    if (!_session->start(_project, _scene, _pixelWidth, _pixelHeight, _buffers)) {
        _session->close();
        _session.reset();
        return false;
    }
    runtimeToShutdown.store(runtime, std::memory_order_release);
    if (_paused) _session->pause(true);
    setupInput(); scheduleUpdate();
    return true;
}
bool GodotNode::update(double deltaTime) {
    updateHostCursor();
    if (_session) _session->step();
    return Sprite::update(deltaTime);
}
void GodotNode::onExit() {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
    if (hoveredGodotNode.get() == this) clearCursorHover();
#endif
    Sprite::onExit();
}
void GodotNode::cleanup() {
    setMouseCaptured(false);
    if (_projectStartCancelled) {
        *_projectStartCancelled = true;
    } else if (_session) {
        _closingRuntime = true;
        _session->close();
        _session.reset();
    } else if (!_closingRuntime) {
        finishGodotUnload(_unload, true);
    }
    _running = false;
    Sprite::cleanup();
}
bool GodotSession::shutdownIfRequested(const std::string& message) {
	if (message != "Godot project requested quit") return false;
	if (const auto* target = node(); target && target->_session.get() == this) {
		close();
		SharedApplication.shutdown();
	}
	return true;
}

void GodotSession::completeClose(bool success, std::string error) {
    finishGodotUnload(_unload, success, std::move(error));
}
void GodotNode::unloadAsync(const std::function<void(bool,std::string)> &callback) {
    if (_unload->completed) {
        auto state=_unload;
        SharedApplication.invokeInLogic([state,callback] { if (callback) callback(state->success,state->error); });
        return;
    }
    if (callback) _unload->callbacks.push_back(callback);
    removeFromParent(); // cleanup closes the retained session asynchronously
}
void GodotNode::resume() { _paused = false; if (_session) { _session->refreshWindowInput(); _session->pause(false); } }
bool GodotNode::restart(String scene) {
    if (!_session || !_session->restart(scene.toString())) return false;
    if (!scene.empty()) _scene=scene.toString();
    return true;
}
bool GodotNode::resizeViewport(int width,int height) {
    if (!_session || width<1 || height<1 || width>8192 || height>8192) return false;
    return _session->resize(width,height);
}
static void godotInputModifiers(DoraGodotInput &event) {
    event.shift=SharedKeyboard.isKeyPressed("LShift"_slice) || SharedKeyboard.isKeyPressed("RShift"_slice);
    event.ctrl=SharedKeyboard.isKeyPressed("LCtrl"_slice) || SharedKeyboard.isKeyPressed("RCtrl"_slice);
    event.alt=SharedKeyboard.isKeyPressed("LAlt"_slice) || SharedKeyboard.isKeyPressed("RAlt"_slice);
    event.meta=SharedKeyboard.isKeyPressed("LGui"_slice) || SharedKeyboard.isKeyPressed("RGui"_slice);
}
void GodotNode::sendPointer(double x, double y, int button, bool pressed) {
    sendPointerButton(x, y, button, pressed, false);
}
void GodotNode::sendPointerButton(double x, double y, int button, bool pressed, bool doubleClick) {
    if (!_session || button < 1 || button > 9) return;
    DoraGodotInput event{}; event.size = sizeof(event); event.kind = DORA_GODOT_POINTER_BUTTON;
    godotInputModifiers(event);
    event.x = x;
    event.y = y;
    event.button = button;
    event.pressed = pressed ? DORA_GODOT_POINTER_PRESSED : 0;
    if (pressed && doubleClick) event.pressed |= DORA_GODOT_POINTER_DOUBLE_CLICK;
    _session->input(event);
}
void GodotNode::sendPointerMove(double x, double y) {
    if (!_session) return;
    DoraGodotInput event{}; event.size=sizeof(event); event.kind=DORA_GODOT_POINTER_MOVE;
    godotInputModifiers(event); event.x=x; event.y=y; _session->input(event);
}
void GodotNode::sendKey(String name, bool pressed) {
    if (!_session) return;
    DoraGodotInput event{}; event.size=sizeof(event); event.kind=DORA_GODOT_KEY; event.pressed=pressed;
    godotInputModifiers(event); _session->input(event, name.toString());
}
void GodotNode::sendText(String text) {
    if (!_session) return;
    DoraGodotInput event{}; event.size=sizeof(event); event.kind=DORA_GODOT_TEXT; _session->input(event, text.toString());
}
static int godotMouseButton(uint8_t button) {
    switch (button) {
        case SDL_BUTTON_LEFT: return 1;
        case SDL_BUTTON_RIGHT: return 2;
        case SDL_BUTTON_MIDDLE: return 3;
        case SDL_BUTTON_X1: return 8;
        case SDL_BUTTON_X2: return 9;
        default: return 0;
    }
}

void GodotNode::sendWheel(double x, double y, const SDL_Event& event) {
    const bool flipped = event.wheel.direction == SDL_MOUSEWHEEL_FLIPPED;
    const auto scroll = [&](int steps, int positive, int negative) {
        const int button = ((steps > 0) != flipped) ? positive : negative;
        for (int64_t i = 0; i < std::abs(int64_t(steps)); ++i) {
            sendPointer(x, y, button, true);
            sendPointer(x, y, button, false);
        }
    };
	scroll(event.wheel.integer_y, 4, 5);
	scroll(event.wheel.integer_x, 7, 6);
}

// Keep Dora's public Tap signals, but let Godot receive physical button edges.
// A Tap ends when a drag leaves the node and begins again when it re-enters.
class GodotNodeTouchHandler : public NodeTouchHandler {
public:
    explicit GodotNodeTouchHandler(GodotNode* target)
        : NodeTouchHandler(target)
        , _node(target) { }

    void reset() {
        _buttons = 0;
        _finger.reset();
        clearTouches();
    }

    void release() {
        for (int button = 1; button <= 9; ++button) {
            if (_buttons & (1u << (button - 1))) _node->sendPointer(_position.x, _position.y, button, false);
        }
        reset();
    }

    bool handle(const SDL_Event& event) override {
        Ref<GodotNode> target(_node.get());
        if (!isTargetActive()) return false;
        switch (event.type) {
			case SDL_EVENT_MOUSE_BUTTON_DOWN:
			case SDL_EVENT_MOUSE_BUTTON_UP:
				if (event.button.which == SDL_TOUCH_MOUSEID) return false;
				return handleTap(event, mouseTouchId(event.button.button));
			case SDL_EVENT_FINGER_DOWN:
			case SDL_EVENT_FINGER_CANCELED:
			case SDL_EVENT_FINGER_UP:
				if ((event).tfinger.touchID == SDL_MOUSE_TOUCHID) return false;
				return handleTap(event, {event.tfinger.touchID, event.tfinger.fingerID});
			case SDL_EVENT_MOUSE_MOTION: {
				if (event.motion.which == SDL_TOUCH_MOUSEID) return false;
				const bool dragging = forwardInput(event);
				mouseMove(event);
                bool moved = false;
                for (uint8_t button = SDL_BUTTON_LEFT; button <= SDL_BUTTON_X2 && isTargetActive(); ++button) {
                    moved |= moveTap(event, get(mouseTouchId(button)));
                }
                return (dragging || moved) && isSwallowTouches();
			}
			case SDL_EVENT_FINGER_MOTION: {
				if ((event).tfinger.touchID == SDL_MOUSE_TOUCHID) return false;
				const bool dragging = forwardInput(event);
				const bool moved = isTargetActive() && moveTap(event, get({event.tfinger.touchID, event.tfinger.fingerID}));
				return (moved || dragging) && isSwallowTouches();
			}
			case SDL_EVENT_MOUSE_WHEEL: {
				const bool scrolled = forwardInput(event);
				return (wheel(event) || scrolled) && isSwallowMouseWheel();
			}
			default:
				return NodeTouchHandler::handle(event);
		}
    }

private:
    static TouchKey mouseTouchId(uint8_t button) {
        return {0, button};
    }

    bool forwardInput(const SDL_Event& event) {
        return _node->_inputFocused && !_node->_paused && forward(event);
    }

    bool handleTap(const SDL_Event& event, TouchKey id) {
		if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN || event.type == SDL_EVENT_FINGER_DOWN) {
			const auto touch = filterTap(event, id);
			if (isTargetActive() && touch->isEnabled()) {
				forwardInput(event);
                if (isTargetActive()) _node->emit("TapBegan"_slice, touch.get());
			}
			return touch->isEnabled() && isSwallowTouches();
		}
		const bool released = forwardInput(event);
		const bool ended = isTargetActive() && finishTap(event, id);
		return (ended || released) && isSwallowTouches();
    }

    Vec2 position(const SDL_Event& event) {
        const Vec2 p = getPos(event);
        return {p.x, _node->_pixelHeight - p.y};
    }

    bool contains(const Vec2& p) const {
        return Rect(Vec2::zero, _node->getSize()).containsPoint(p);
    }

    bool forward(const SDL_Event& event) {
        switch (event.type) {
			case SDL_EVENT_MOUSE_BUTTON_DOWN:
			case SDL_EVENT_MOUSE_BUTTON_UP: {
				const int button = godotMouseButton(event.button.button);
				if (!button || (button == 1 && _finger)) return false;
				const uint32_t bit = 1u << (button - 1);
				const bool pressed = event.type == SDL_EVENT_MOUSE_BUTTON_DOWN;
				const Vec2 p = position(event);
				if (pressed == ((_buttons & bit) != 0)) return false;
				if (pressed)
                    _buttons |= bit;
                else
                    _buttons &= ~bit;
                _position = p;
                _node->sendPointerButton(p.x, p.y, button, pressed, event.button.clicks == 2);
                return true;
            }
            case SDL_EVENT_MOUSE_MOTION:
                if (_finger) return false;
                _position = position(event);
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
                if (cursorMotionPending && !cursorMotionTarget && contains(_position)
                    && event.motion.timestamp == cursorMotion.timestamp
                    && event.motion.x == cursorMotion.x && event.motion.y == cursorMotion.y) {
                    cursorMotionTarget = _node;
                }
#endif
                _node->sendPointerMove(_position.x, _position.y);
                return _buttons != 0;
			case SDL_EVENT_MOUSE_WHEEL: {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
                if (capturedMouseNode == _node.get()) {
                    _node->sendWheel(_node->_pixelWidth * 0.5, _node->_pixelHeight * 0.5, event);
                    // Leave the wheel's routing and swallowing to NodeTouchHandler.
                    return false;
                }
#endif
                SDL_Event pointer{};
				pointer.type = SDL_EVENT_MOUSE_MOTION;
				pointer.motion.x = (event).wheel.mouse_x;
				pointer.motion.y = (event).wheel.mouse_y;
				const Vec2 p = position(pointer);
				if (!contains(p)) return false;
				_node->sendWheel(p.x, p.y, event);
                return true;
			}
			case SDL_EVENT_FINGER_DOWN:
			case SDL_EVENT_FINGER_MOTION:
			case SDL_EVENT_FINGER_CANCELED:
			case SDL_EVENT_FINGER_UP: {
				const auto finger = std::pair{(event).tfinger.touchID, (event).tfinger.fingerID};
				const Vec2 p = position(event);
				if (event.type == SDL_EVENT_FINGER_DOWN) {
					if (_finger || (_buttons & 1u)) return false;
					_finger = finger;
					_buttons |= 1u;
                    _node->sendPointer(p.x, p.y, 1, true);
				} else {
					if (_finger != finger) return false;
					if (event.type == SDL_EVENT_FINGER_UP || event.type == SDL_EVENT_FINGER_CANCELED) {
						_finger.reset();
						_buttons &= ~1u;
						_node->sendPointer(p.x, p.y, 1, false);
					} else {
						_node->sendPointerMove(p.x, p.y);
					}
				}
				_position = p;
				return true;
			}
			default: return false;
		}
	}

    WRef<GodotNode> _node;
    uint32_t _buttons = 0;
    Vec2 _position = Vec2::zero;
    std::optional<std::pair<SDL_TouchID, SDL_FingerID>> _finger;
};

void GodotNode::pause() {
    _paused = true;
    if (_session) {
        static_cast<GodotNodeTouchHandler*>(_touchHandler.get())->release();
        _session->refreshWindowInput();
        _session->pause(true);
    }
}

void GodotNode::setupInput() {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
    _inputFocused=SDL_GetKeyboardFocus()!=nullptr;
#endif
    auto pointer = std::make_shared<GodotNodeTouchHandler>(this);
    pointer->setSwallowTouches(isSwallowTouches());
    pointer->setSwallowMouseWheel(isSwallowMouseWheel());
    _touchHandler = pointer;
    auto focused=std::make_shared<bool>(_inputFocused);
    auto modifiers=std::make_shared<unsigned>(0);
    gslot("AppEvent"_slice, [this, focused, modifiers, pointer](Event* event) {
        std::string name;
        if (!event->get(name)) return;
        const bool lost=name=="WindowFocusLost" || name=="WindowHidden" || name=="WillEnterBackground";
        const bool gained=name=="WindowFocusGained" || name=="DidEnterForeground";
        if ((!lost && !gained) || *focused==gained) return;
        *focused=gained;
        _inputFocused=gained;
        if (lost) {
            *modifiers = 0;
            // The focus event releases held inputs in Godot, including captured buttons.
            pointer->reset();
            _capturedButtons = 0;
        }
        if (_session) {
            DoraGodotInput input{};
            input.size = sizeof(input);
            input.kind = DORA_GODOT_FOCUS;
            input.pressed = gained;
            _session->input(input);
            _session->refreshWindowInput();
        }
    });
    // Keyboard slots only receive host events after registering with Keyboard.
    // A newly launched game must accept keys before its first pointer click.
    setKeyboardEnabled(true);
    setTouchEnabled(true);
    setControllerEnabled(true);
    auto keyInput=[this,focused,modifiers](Event *event, bool pressed) {
        Slice key; if (!*focused || !event->get(key)) return;
        DoraGodotInput state{}; godotInputModifiers(state);
        unsigned bit=0; const char *name=nullptr; bool held=false;
        if (key=="LShift"_slice || key=="RShift"_slice) { bit=1; name="Shift"; held=state.shift; }
        else if (key=="LCtrl"_slice || key=="RCtrl"_slice) { bit=2; name="Ctrl"; held=state.ctrl; }
        else if (key=="LAlt"_slice || key=="RAlt"_slice) { bit=4; name="Alt"; held=state.alt; }
        else if (key=="LGui"_slice || key=="RGui"_slice) { bit=8; name="Meta"; held=state.meta; }
        if (!bit) { sendKey(key,pressed); return; }
        // Godot has one key per modifier; releasing one side must preserve the other.
        if (((*modifiers & bit)!=0)==held) return;
        if (held) *modifiers|=bit; else *modifiers&=~bit;
        sendKey(name,held);
    };
    slot("KeyDown"_slice, [keyInput](Event *event) { keyInput(event,true); });
    slot("KeyUp"_slice, [keyInput](Event *event) { keyInput(event,false); });
    slot("TextInput"_slice, [this,focused](Event *event) { Slice text; if (*focused && event->get(text)) sendText(text); });
    // Hotplug must also reach Godot while focus is lost.
    slot("ControllerAdded"_slice, [this](Event* event) {
        int id; Slice name;
        if (!_session || !event->get(id, name) || id < 0) return;
        DoraGodotInput input{};
        input.size = sizeof(input);
        input.kind = DORA_GODOT_CONTROLLER_CONNECTION;
        input.button = uint32_t(id);
        input.pressed = 1;
        _session->input(input, name.toString());
    });
    slot("ControllerRemoved"_slice, [this](Event* event) {
        int id;
        if (!_session || !event->get(id) || id < 0) return;
        DoraGodotInput input{};
        input.size = sizeof(input);
        input.kind = DORA_GODOT_CONTROLLER_CONNECTION;
        input.button = uint32_t(id);
        _session->input(input);
    });
    auto controllerButton=[this,focused](Event *event,bool pressed) {
        int id=0;Slice name;if (!*focused || !event->get(id,name) || id<0) return;
        DoraGodotInput input{};input.size=sizeof(input);input.kind=DORA_GODOT_CONTROLLER_BUTTON;
        input.button=uint32_t(id);input.pressed=pressed;_session->input(input,name.toString());
    };
    slot("ButtonDown"_slice,[controllerButton](Event *event) { controllerButton(event,true); });
    slot("ButtonUp"_slice,[controllerButton](Event *event) { controllerButton(event,false); });
    slot("Axis"_slice,[this,focused](Event *event) {
        int id=0;Slice name;float value=0;if (!*focused || !event->get(id,name,value) || id<0) return;
        DoraGodotInput input{};input.size=sizeof(input);input.kind=DORA_GODOT_CONTROLLER_AXIS;
        input.button=uint32_t(id);input.x=std::clamp(double(value),-1.0,1.0);_session->input(input,name.toString());
    });
    slot("DetachIME"_slice, [this](Event *) { if (_session) _session->imeDetached(); });
}
void GodotNode::setMouseCaptured(bool captured) {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
    if ((capturedMouseNode==this)==captured) return;
    capturedMouseNode=captured ? this : nullptr;
    if (captured) {
        static_cast<GodotNodeTouchHandler*>(_touchHandler.get())->release();
    } else {
        for (int button=1; button<=9; ++button) {
            if (_capturedButtons & (1u<<(button-1))) sendPointer(_pixelWidth*0.5,_pixelHeight*0.5,button,false);
        }
        _capturedButtons=0;
    }
	SharedApplication.invokeInRender([captured] {
		if (captured && !(
				SDL_GetWindowRelativeMouseMode(SharedApplication.getSDLWindow())
					)) {
			if (SDL_SetWindowRelativeMouseMode(SharedApplication.getSDLWindow(), true)) {
				godotOwnsSDLRelativeMode = true;
				return;
			}
            LogError(fmt::format("GodotNode could not capture the mouse: {}", SDL_GetError()));
		} else if (!captured && godotOwnsSDLRelativeMode) {
			SDL_SetWindowRelativeMouseMode(SharedApplication.getSDLWindow(), false);
			godotOwnsSDLRelativeMode = false;
		} else {
			return;
		}
	});
#endif
}
bool GodotNode::dispatchCapturedPointer(const SDL_Event &event) {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
    auto *target=capturedMouseNode;
    if (!target || !target->_session) return false;
	if ((event.type == SDL_EVENT_FINGER_DOWN || event.type == SDL_EVENT_FINGER_UP || event.type == SDL_EVENT_FINGER_CANCELED || event.type == SDL_EVENT_FINGER_MOTION)
		&& (event).tfinger.touchID == SDL_MOUSE_TOUCHID) return true;
	if (event.type == SDL_EVENT_MOUSE_MOTION) {
		if (event.motion.which != SDL_TOUCH_MOUSEID &&
			SDL_GetWindowRelativeMouseMode(SharedApplication.getSDLWindow())

			&& (event.motion.xrel || event.motion.yrel)) {
			DoraGodotInput input{};
			input.size = sizeof(input);
			input.kind = DORA_GODOT_POINTER_RELATIVE;
			input.x=event.motion.xrel; input.y=event.motion.yrel;
            godotInputModifiers(input); target->_session->input(input);
		}
		return true;
	}
	if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN || event.type == SDL_EVENT_MOUSE_BUTTON_UP) {
		if (event.button.which == SDL_TOUCH_MOUSEID) return true;
		const int godotButton = godotMouseButton(event.button.button);
		if (!godotButton) return true;
		const bool pressed = event.type == SDL_EVENT_MOUSE_BUTTON_DOWN;
		const uint32_t bit = 1u << (godotButton - 1);
		if (pressed == ((target->_capturedButtons & bit) != 0)) return true;
		if (pressed) target->_capturedButtons|=bit;
        else target->_capturedButtons&=~bit;
        target->sendPointerButton(target->_pixelWidth * 0.5, target->_pixelHeight * 0.5,
            godotButton, pressed, event.button.clicks == 2);
        return true;
	}
#endif
    return false;
}
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
void GodotNode::trackCursorMotion(const SDL_Event& event) {
	if (event.type != SDL_EVENT_MOUSE_MOTION || event.motion.which == SDL_TOUCH_MOUSEID) return;
	// A frame can receive several moves. Only the newest can claim the cursor,
    // and only if it reaches the Godot handler after overlays dispatch.
    cursorMotion = event.motion;
    cursorMotionPending = true;
}

void GodotNode::finishCursorMotion() {
    if (!cursorMotionPending) return;
    cursorMotionPending = false;
    hoveredGodotNode = cursorMotionTarget;
    cursorMotionTarget = nullptr;
    if (auto* target = hoveredGodotNode.get()) target->updateHostCursor();
    else requestHostCursor(nullptr);
}

void GodotNode::clearCursorHover() {
    cursorMotionPending = false;
    cursorMotionTarget = nullptr;
    hoveredGodotNode = nullptr;
    requestHostCursor(nullptr);
}
#endif

void GodotNode::updateHostCursor() {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
    if (hoveredGodotNode.get() != this) return;
    if (!_cursor || !_inputFocused || _paused || !_running || capturedMouseNode == this || !isTouchEnabled()) {
        requestHostCursor(nullptr);
        return;
    }
    for (auto* node = static_cast<Node*>(this); node; node = node->getParent()) {
        if (!node->isVisible()) {
            requestHostCursor(nullptr);
            return;
        }
    }
    requestHostCursor(_cursor);
#endif
}

bool GodotSession::readWindowInput(const DoraGodotIMEAPI& api, void* runtime, GodotWindowInputSnapshot& snapshot) {
    DoraGodotWindowState state{};
    auto& ime = state.input.ime;
    ime.size = sizeof(state);
    if (!api.get_state || !api.get_state(runtime, &ime) || !ime.revision) return false;
    snapshot.input = state.input;
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
    const auto& source = state.cursor;
    if (ime.size >= sizeof(state) && source.revision && source.revision != _cursorRevision) {
        _cursorRevision = source.revision;
        auto cursor = std::make_shared<GodotCursor>();
        cursor->shape = source.shape;
        if (source.rgba8 && source.width && source.height && source.width <= 256 && source.height <= 256
            && source.hotspot_x < source.width && source.hotspot_y < source.height) {
            cursor->width = int(source.width);
            cursor->height = int(source.height);
            cursor->hotspotX = int(source.hotspot_x);
            cursor->hotspotY = int(source.hotspot_y);
            cursor->rgba8.assign(source.rgba8, source.rgba8 + size_t(source.width) * source.height * 4);
        }
        _readCursor = std::move(cursor);
    }
    // A viewport resize can discard a queued frame before logic receives it.
    // Keep the latest copy available for the next publication.
    snapshot.cursor = _readCursor;
#endif
    return true;
}

void GodotSession::applyWindowInput(const GodotWindowInputSnapshot& snapshot) {
    if (_inputReleased || snapshot.input.ime.revision == _imeRevision) return;
    _imeRevision = snapshot.input.ime.revision;
    _windowInput = snapshot.input;
    if (snapshot.cursor) {
        if (auto* target = node()) target->_cursor = snapshot.cursor;
    }
    refreshWindowInput();
}
void GodotSession::refreshWindowInput() {
    auto *target=node();
    if (!target || _inputReleased) return;
    const bool active=target->_inputFocused && !target->_paused;
    target->setMouseCaptured(active && _windowInput.ime.size>=sizeof(_windowInput) && _windowInput.mouse_captured);
    target->updateHostCursor();
    const auto &ime=_windowInput.ime;
    if (!active || !ime.active) {
        if (_imeAttached) target->detachIME();
        _imeAttached=false; return;
    }
    if (!_imeAttached) { target->attachIME(true); _imeAttached=true; }
    const Vec2 position{float(ime.x),float(target->_pixelHeight-ime.y)};
    target->convertToWindowSpace(position,[](const Vec2 &windowPosition) { SharedKeyboard.updateIMEPosHint(windowPosition); });
}
void GodotSession::releaseWindowInput() {
    _inputReleased=true;
    if (auto *target=node()) {
        target->setMouseCaptured(false);
        target->_cursor.reset();
        target->updateHostCursor();
        if (_imeAttached) target->detachIME();
    }
    _imeAttached=false;
}
bool GodotNode::requiresRuntimeShutdown() noexcept {
    return runtimeToShutdown.load(std::memory_order_acquire) != nullptr;
}
void GodotNode::shutdownRuntime() {
#if BX_PLATFORM_WINDOWS || BX_PLATFORM_OSX || BX_PLATFORM_LINUX
    applySDLCursor(nullptr);
#endif
    if (const auto* runtime = runtimeToShutdown.exchange(nullptr)) runtime->shutdown();
}
NS_DORA_END
