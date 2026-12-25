// Windows D3D12 prototype: host-owned shared textures, Godot direct rendering,
// and deliberately conservative CPU fence waits before bgfx samples a slot.
#include "Const/Header.h"
#include "Godot/GodotNode.h"
#include "Godot/GodotRuntime.h"
#include "Godot/GodotRuntimeServices.h"
#include "Godot/GodotRuntimeLog.h"
#include "Godot/GodotAudio.h"
#include "Godot/GodotBridgeD3D12.h"
#include "Godot/GodotBridgeOutput.h"
#include "Godot/GodotBridgeIME.h"
#include "Godot/GodotBridgeProject.h"
#include "Godot/GodotRenderBootQueue.h"
#include "Basic/Application.h"
#include "Basic/Content.h"
#include "Other/utf8.h"
#include <d3d12.h>
#include <dxgi1_4.h>
#include <windows.h>
#include <atomic>
#include <unordered_set>

NS_DORA_BEGIN
namespace {
class D3D12Session;
std::shared_ptr<D3D12Session> activeSession;
GodotRenderBootQueue bootQueue;
GodotRenderBootQueue retirementQueue;
std::vector<std::pair<uint32_t, std::shared_ptr<D3D12Session>>> closingSessions;
DoraGodotAPI api{};
DoraGodotD3D12TargetsAPI targetsAPI{};
DoraGodotAudioAPI audioAPI{};
DoraGodotOutputAPI outputAPI{};
DoraGodotIMEAPI imeAPI{};
DoraGodotProjectAPI projectAPI{};
HMODULE library = nullptr;
void* activeHandle = nullptr;
std::atomic<bool> clientReserved{false};
std::string loaderError;
GodotRuntimeLog runtimeLog{showGodotRendererNotice};
std::atomic<bool> interopStopped{false};
// The render thread owns the COM references. Texture wrappers and queued
// callbacks only borrow them; they may outlive the D3D12 renderer at shutdown.
std::unordered_set<ID3D12Resource*> liveResources;

using SharedResource = std::shared_ptr<ID3D12Resource>;
struct SharedBinding {
	bgfx::TextureHandle wrapper;
	SharedResource resource;
};
std::vector<std::weak_ptr<SharedBinding>> sharedBindings;
void retireResource(ID3D12Resource* resource) {
	if (interopStopped) return;
	// The last Texture2D owner may disappear on either thread. Its base
	// destructor still has to enqueue DestroyTexture on the API thread.
	SharedApplication.invokeInLogic([resource] {
		if (interopStopped) return;
		const uint32_t completedFrame = SharedApplication.getFrame() + 2;
		SharedApplication.invokeInRender([resource, completedFrame] {
			if (interopStopped) return;
			retirementQueue.schedule(completedFrame, [resource] {
				liveResources.erase(resource);
				resource->Release();
			});
		});
	});
}

class SharedTexture final : public Texture2D {
public:
	SharedTexture(bgfx::TextureHandle wrapper, const bgfx::TextureInfo& info, SharedResource resource)
		: Texture2D(wrapper, info, BGFX_SAMPLER_U_CLAMP | BGFX_SAMPLER_V_CLAMP)
		, _binding(std::make_shared<SharedBinding>(SharedBinding{wrapper, std::move(resource)})) {
		SharedApplication.invokeInRender([binding = std::weak_ptr<SharedBinding>(_binding)] {
			sharedBindings.push_back(binding);
		});
	}
	CREATE_FUNC_NOT_NULL(SharedTexture);

private:
	std::shared_ptr<SharedBinding> _binding;
};

void encodeFrame(bgfx::RendererType::Enum, uint32_t, void*, bool, void*);
void shutdownInterop(bgfx::RendererType::Enum, void*);

template <class T>
bool loadExtension(HMODULE module, const char* name, uint32_t abi, T& result) {
	using Getter = int (*)(uint32_t, T*);
	auto getter = reinterpret_cast<Getter>(GetProcAddress(module, name));
	result = {};
	result.size = sizeof(result);
	return getter && getter(abi, &result) && result.size >= sizeof(result) && result.abi_version == abi;
}
bool loadAPI() {
    if (api.open) return true;
    SetLastError(ERROR_SUCCESS);
    const DWORD length=GetEnvironmentVariableW(L"DORA_GODOT_LIBRARY",nullptr,0);
    std::wstring path;
    if (length) {
        path.resize(length);
        const DWORD copied=GetEnvironmentVariableW(L"DORA_GODOT_LIBRARY",path.data(),length);
        if (!copied || copied>=length) { loaderError="cannot read DORA_GODOT_LIBRARY consistently";return false; }
        path.resize(copied);
    } else if (GetLastError()==ERROR_ENVVAR_NOT_FOUND) {
        const auto utf16=CodeCvt::utf8to16(GodotRuntimeServices::defaultLibraryPath("dora_godot.dll"));
        path.assign(utf16.begin(),utf16.end());
    } else { loaderError="DORA_GODOT_LIBRARY is empty or unreadable";return false; }
    library=LoadLibraryW(path.c_str());
    if (!library) { loaderError="cannot load Dora/Godot D3D12 runtime DLL, Win32 error "+std::to_string(GetLastError());return false; }
    auto getAPI=reinterpret_cast<DoraGodotGetAPI>(GetProcAddress(library,"dora_godot_get_api"));
    DoraGodotAPI candidate{};candidate.size=sizeof(candidate);
    if (!getAPI || !getAPI(DORA_GODOT_ABI_VERSION,&candidate) || candidate.size<sizeof(candidate)
        || candidate.abi_version!=DORA_GODOT_ABI_VERSION || !candidate.open || !candidate.last_error
        || !candidate.get_slot || !candidate.advance || !candidate.input || !candidate.set_paused
        || !candidate.restart_scene || !candidate.close || !candidate.shutdown
        || !loadExtension(library,"dora_godot_get_d3d12_targets_api",DORA_GODOT_D3D12_TARGETS_ABI_VERSION,targetsAPI)
        || !targetsAPI.bind) {
        loaderError="incompatible or incomplete Dora/Godot D3D12 ABI";return false;
    }
    if (GetProcAddress(library,"dora_godot_get_project_api") &&
        (!loadExtension(library,"dora_godot_get_project_api",DORA_GODOT_PROJECT_ABI_VERSION,projectAPI) || !projectAPI.get_state)) {
        loaderError="incompatible Dora/Godot project lifecycle extension";return false;
    }
    api=candidate;interopStopped=false;
    loadExtension(library,"dora_godot_get_audio_api",DORA_GODOT_AUDIO_ABI_VERSION,audioAPI);
    loadExtension(library,"dora_godot_get_output_api",DORA_GODOT_OUTPUT_ABI_VERSION,outputAPI);
    loadExtension(library,"dora_godot_get_ime_api",DORA_GODOT_IME_ABI_VERSION,imeAPI);
    runtimeLog.connect([](const char *name) {return GetProcAddress(library,name);});
    bgfx::setNativeFrameCallback(encodeFrame,nullptr);
    bgfx::setNativeShutdownCallback(shutdownInterop,nullptr);
    return true;
}

struct SharedSlot {
    SharedResource resource;
    HANDLE handle=nullptr;
    bgfx::TextureHandle wrapper=BGFX_INVALID_HANDLE;
    bool published=false;
};

class D3D12Session final : public GodotSession,public std::enable_shared_from_this<D3D12Session> {
    GodotAudioStream _audio;
    std::vector<SharedSlot> _slots;
    std::vector<Ref<Texture2D>> _textures;
    void *_handle=nullptr;
    uint32_t _width=0,_height=0,_buffers=0,_next=0,_generation=0;
    bool _ownsReservation=false,_ready=false,_started=false;
    bool _openAttempted = false;
    std::atomic<bool> _closing{false},_paused{false};

    void fail(std::string message) {
        if (message.empty()) message="Godot D3D12 operation failed without a runtime diagnostic";
        auto unreported=runtimeLog.failureText(message);
        auto self=shared_from_this();
        SharedApplication.invokeInLogic([self,message=std::move(message),unreported=std::move(unreported)] {
            if (self->_closing || self->shutdownIfRequested(message)) return;
            self->error(message);if (!unreported.empty()) Error("GodotNode: {}",unreported);self->close();
        });
    }
    bool allocateShared(ID3D12Device *device,std::vector<SharedSlot> &slots,uint32_t width,uint32_t height) {
        slots.resize(_buffers);
        D3D12_HEAP_PROPERTIES heap{};heap.Type=D3D12_HEAP_TYPE_DEFAULT;
        D3D12_RESOURCE_DESC desc{};
        desc.Dimension=D3D12_RESOURCE_DIMENSION_TEXTURE2D;
        desc.Width=width;desc.Height=height;desc.DepthOrArraySize=1;desc.MipLevels=1;
        desc.Format=DXGI_FORMAT_R8G8B8A8_UNORM;desc.SampleDesc.Count=1;
        desc.Layout=D3D12_TEXTURE_LAYOUT_UNKNOWN;
        // The allocation is opened by independent bgfx and Godot devices.
        // Simultaneous-access resources can be promoted by either queue and
        // decay back to COMMON after command-list execution.
        desc.Flags=D3D12_RESOURCE_FLAG_ALLOW_RENDER_TARGET|D3D12_RESOURCE_FLAG_ALLOW_SIMULTANEOUS_ACCESS;
        D3D12_CLEAR_VALUE clear{};clear.Format=desc.Format;
        for (auto &slot:slots) {
            ID3D12Resource *resource=nullptr;
            if (FAILED(device->CreateCommittedResource(&heap,D3D12_HEAP_FLAG_SHARED,&desc,
                    D3D12_RESOURCE_STATE_COMMON,&clear,IID_PPV_ARGS(&resource)))) return false;
            liveResources.insert(resource);
            slot.resource=SharedResource(resource,retireResource);
            if (FAILED(device->CreateSharedHandle(resource,nullptr,GENERIC_ALL,nullptr,&slot.handle))) {
                return false;
            }
        }
        return true;
    }
    void retireSlots(std::vector<SharedSlot> &slots) {
        std::vector<bgfx::TextureHandle> wrappers;
        for (auto &slot:slots) {
            if (slot.handle) CloseHandle(slot.handle);
            if (!slot.published && bgfx::isValid(slot.wrapper)) wrappers.push_back(slot.wrapper);
        }
        // Published wrappers belong to Texture2D, including external aliases.
        if (!wrappers.empty()) SharedApplication.invokeInLogic([wrappers=std::move(wrappers)] {
            for (auto wrapper:wrappers) bgfx::destroy(wrapper);
        });
        slots.clear();
    }
    void discardSlots(std::vector<SharedSlot> &slots) {
        retireSlots(slots);
    }
    void retireShared() { retireSlots(_slots); }
    bool produce(uint32_t slot,bool publishToLogic=true) {
        const uint64_t sequence=api.advance(_handle,slot,0);
        if (!sequence) return false;
        // The simultaneous-access texture decays to COMMON after Godot's list.
        // Re-applying the pointer resets bgfx's private state tracker.
        if (bgfx::overrideInternal(_slots[slot].wrapper,(uintptr_t)_slots[slot].resource.get())!=(uintptr_t)_slots[slot].resource.get())
            return false;
        if (!publishToLogic) return true;
        GodotWindowInputSnapshot ime{};const bool imeChanged=readWindowInput(imeAPI,_handle,ime);
        auto self=shared_from_this();
        const std::string diagnostic=api.last_error(_handle);
        SharedApplication.invokeInLogic([self,slot,ime,imeChanged,diagnostic] {
            if (self->_closing || !self->_ready) return;
            self->runtimeDiagnostic(diagnostic);
            if (imeChanged) self->applyWindowInput(ime);
            if (auto *target=self->node()) target->setTexture(self->_textures[slot]);
        });
        return true;
    }
    void boot(const std::string &project,const std::string &scene) {
        if (_closing) return;
        activeSession=shared_from_this();
        auto *device=reinterpret_cast<ID3D12Device *>(bgfx::getInternalData()->context);
        if (!device || !allocateShared(device,_slots,_width,_height)) { fail("Dora D3D12 shared texture allocation failed");return; }
        for (auto &slot:_slots) {
            if (bgfx::overrideInternal(slot.wrapper,(uintptr_t)slot.resource.get())!=(uintptr_t)slot.resource.get()) {
                fail("bgfx D3D12 shared texture override failed");return;
            }
        }
        DoraGodotRendererConfig options{{sizeof(options),DORA_GODOT_D3D12,_width,_height,_buffers,
            project.c_str(),scene.c_str(),device}, _requestedMethod};
        auto& config = options.base;
        runtimeLog.beginProject();
        _openAttempted = true;
        _handle=api.open(&config);
        if (!_handle) { fail(api.last_error(nullptr));return; }
        activeHandle=_handle;
        uint64_t handles[DORA_GODOT_MAX_BUFFERS]{};
        for (uint32_t i=0;i<_buffers;++i) handles[i]=(uint64_t)(uintptr_t)_slots[i].handle;
        if (!targetsAPI.bind(_handle,_width,_height,handles,_buffers)) {
            fail("Godot D3D12 shared resource import failed: "+std::string(api.last_error(_handle)));return;
        }
        api.set_paused(_handle,_paused.load());
        if (!produce(0,false)) { fail(api.last_error(_handle));return; }
        GodotWindowInputSnapshot initialIME{};const bool hasInitialIME=readWindowInput(imeAPI,_handle,initialIME);
        if (audioAPI.read_pcm && !_audio.configure(audioAPI,_handle)) { fail("Godot D3D12 audio configuration failed");return; }
        auto self=shared_from_this();
        const std::string diagnostic=api.last_error(_handle);
        SharedApplication.invokeInLogic([self,initialIME,hasInitialIME,diagnostic] {
            if (self->_closing) return;
            auto *target=self->node();if (!target) { self->close();return; }
            self->runtimeDiagnostic(diagnostic);
            bgfx::TextureInfo info{};bgfx::calcTextureSize(info,self->_width,self->_height,1,false,false,1,bgfx::TextureFormat::RGBA8);
            for (auto &slot:self->_slots) {
                self->_textures.emplace_back(SharedTexture::create(slot.wrapper,info,slot.resource));slot.published=true;
            }
            self->_ready=true;self->_next=1%self->_buffers;
            target->setTexture(self->_textures[0]);target->setTextureRect({0,0,float(self->_width),float(self->_height)});
            if (hasInitialIME) self->applyWindowInput(initialIME);
            if (!self->_audio.start()) { self->fail("Dora host audio mixer could not start Godot D3D12 stream");return; }
            self->_started=true;self->running(true);
        });
    }
public:
    explicit D3D12Session(GodotNode *node):GodotSession(node) {}
    bool start(const std::string &project,const std::string &scene,int width,int height,int buffers) override {
        bool free=false;
        if (!clientReserved.compare_exchange_strong(free,true)) { error("Godot already has an active node");return false; }
        if (bgfx::getRendererType()!=bgfx::RendererType::Direct3D12) { clientReserved=false;error("Godot D3D12 requires bgfx D3D12");return false; }
        _ownsReservation=true;_width=width;_height=height;_buffers=buffers;
        for (int i=0;i<buffers;++i) {
            auto wrapper=bgfx::createTexture2D(width,height,false,1,bgfx::TextureFormat::RGBA8,BGFX_SAMPLER_U_CLAMP|BGFX_SAMPLER_V_CLAMP);
            if (!bgfx::isValid(wrapper)) { error("cannot allocate D3D12 texture wrapper");return false; }
            _slots.push_back({nullptr,nullptr,wrapper});
        }
        const uint32_t resourceFrame=SharedApplication.getFrame()+1;
        auto self=shared_from_this();
        SharedApplication.invokeInRender([self,project,scene,resourceFrame] {
            if (self->_closing) return;
            if (!loadAPI()) { self->fail(loaderError);return; }
            bootQueue.schedule(resourceFrame,[self,project,scene] { self->boot(project,scene); });
        });
        return true;
    }
    bool resize(int width,int height) override {
        if (!_ready || _closing || width<=0 || height<=0 || width>8192 || height>8192) return false;
        if (uint32_t(width)==_width && uint32_t(height)==_height) return true;
        std::vector<SharedSlot> next;next.reserve(_buffers);
        for (uint32_t i=0;i<_buffers;++i) {
            const auto wrapper=bgfx::createTexture2D(width,height,false,1,bgfx::TextureFormat::RGBA8,
                BGFX_SAMPLER_U_CLAMP|BGFX_SAMPLER_V_CLAMP);
            if (!bgfx::isValid(wrapper)) { discardSlots(next);return false; }
            next.push_back({nullptr,nullptr,wrapper});
        }
        _ready=false;const uint32_t generation=++_generation;
        const uint32_t resourceFrame=SharedApplication.getFrame()+1;
        auto self=shared_from_this();
        SharedApplication.invokeInRender([self,next=std::move(next),width,height,generation,resourceFrame]() mutable {
            // As at boot, wait until bgfx has executed the wrappers' create
            // commands before overriding their native resources.
            bootQueue.schedule(resourceFrame,[self,next=std::move(next),width,height,generation]() mutable {
                if (self->_closing || self->_generation!=generation) { self->discardSlots(next);return; }
                auto *device=reinterpret_cast<ID3D12Device *>(bgfx::getInternalData()->context);
                if (!device || !self->allocateShared(device,next,width,height)) {
                    self->discardSlots(next);self->fail("resized D3D12 shared texture allocation failed");return;
                }
                for (auto &slot:next) {
                    if (bgfx::overrideInternal(slot.wrapper,(uintptr_t)slot.resource.get())!=(uintptr_t)slot.resource.get()) {
                        self->discardSlots(next);self->fail("resized bgfx D3D12 texture override failed");return;
                    }
                }
                auto previous=std::move(self->_slots);
                const uint32_t previousWidth=self->_width,previousHeight=self->_height;
                self->_slots=std::move(next);self->_width=width;self->_height=height;
                uint64_t handles[DORA_GODOT_MAX_BUFFERS]{};
                for (uint32_t i=0;i<self->_buffers;++i) handles[i]=(uint64_t)(uintptr_t)self->_slots[i].handle;
                if (!targetsAPI.bind(self->_handle,width,height,handles,self->_buffers) || !self->produce(0)) {
                    auto failed=std::move(self->_slots);self->_slots=std::move(previous);
                    self->_width=previousWidth;self->_height=previousHeight;self->discardSlots(failed);
                    self->fail("resized Godot D3D12 target binding failed: "+std::string(api.last_error(self->_handle)));return;
                }
                self->retireSlots(previous);
                SharedApplication.invokeInLogic([self,width,height,generation] {
                    if (self->_closing || self->_generation!=generation) return;
                    bgfx::TextureInfo info{};bgfx::calcTextureSize(info,width,height,1,false,false,1,bgfx::TextureFormat::RGBA8);
                    std::vector<Ref<Texture2D>> textures;textures.reserve(self->_buffers);
                    for (auto &slot:self->_slots) {
                        textures.emplace_back(SharedTexture::create(slot.wrapper,info,slot.resource));slot.published=true;
                    }
                    self->_textures=std::move(textures);self->_next=1%self->_buffers;self->_ready=true;
                    if (auto *target=self->node()) {
                        target->setTexture(self->_textures[0]);self->resized(width,height);
                    }
                    Info("GodotRuntime resized: width={}, height={}, generation={}",width,height,generation);
                });
            });
        });
        return true;
    }
    void step() override {}
    void encode(bool end) {
        if (end) return;
        if (_ready && !_closing && _handle) {
            const uint32_t slot=_next;_next=(_next+1)%_buffers;
            if (!produce(slot)) fail(api.last_error(_handle));
        }
    }
	void finishClose() {
		_audio.finish();
		if (_handle && activeHandle == _handle) {
			DoraGodotStats stats{};
			stats.size = sizeof(stats);
			api.close(_handle, &stats);
			Info("GodotRuntime D3D12 CPU fence: buffers={}, waits={}, produced={}, completed={}, gpuErrors={}",
				_buffers, stats.reuse_waits, stats.produced, stats.completed, stats.gpu_errors);
			Info("GodotRuntime client closed: produced={}, completed={}, gpuErrors={}", stats.produced, stats.completed, stats.gpu_errors);
			activeHandle = nullptr;
		}
		if (activeSession.get() == this) activeSession.reset();
		_handle = nullptr;
		retireShared();
		clientReserved = false;
		const bool unloaded = !_openAttempted || (projectAPI.get_state && projectAPI.get_state() == DORA_GODOT_PROJECT_UNLOADED);
		std::string reason;
		if (!unloaded) {
			const char* message = api.last_error ? api.last_error(nullptr) : nullptr;
			reason = message && *message ? message : "project unload requires a compatible runtime with the project lifecycle extension";
		}
		completeClose(unloaded, std::move(reason));
	}
	void close() override {
		if (_closing.exchange(true) || !_ownsReservation) return;
		releaseWindowInput();
		_audio.stop();
		running(false);
		_textures.clear();
		// App.frame is the last sealed API frame. The next begin callback
		// strictly after the current API frame has already drained its fence.
		const uint32_t completedFrame = SharedApplication.getFrame() + 2;
		auto self = shared_from_this();
		SharedApplication.invokeInRender([self, completedFrame] {
			if (!api.open)
				self->finishClose();
			else
				closingSessions.emplace_back(completedFrame, self);
		});
	}
    void pause(bool value) override {
        _paused=value;auto self=shared_from_this();
        SharedApplication.invokeInRender([self,value] { if (!self->_closing && self->_handle) api.set_paused(self->_handle,value); });
    }
    bool restart(const std::string &scene) override {
        if (!_ready || _closing) return false;
        auto self=shared_from_this();SharedApplication.invokeInRender([self,scene] {
            if (!self->_closing && !api.restart_scene(self->_handle,scene.c_str())) self->fail(api.last_error(self->_handle));
        });return true;
    }
    void input(DoraGodotInput event,std::string text) override {
        auto self=shared_from_this();SharedApplication.invokeInRender([self,event,text=std::move(text)]() mutable {
            event.text=text.c_str();if (!self->_closing && self->_handle) api.input(self->_handle,&event);
        });
    }
    void closeForShutdown() {
        _audio.finish();
        if (!activeHandle) return;
        DoraGodotStats stats{};stats.size=sizeof(stats);api.close(activeHandle,&stats);
        Info("GodotRuntime D3D12 CPU fence: buffers={}, waits={}, produced={}, completed={}, gpuErrors={}",
            _buffers,stats.reuse_waits,stats.produced,stats.completed,stats.gpu_errors);
        Info("GodotRuntime shutdown: produced={}, completed={}, gpuErrors={}",stats.produced,stats.completed,stats.gpu_errors);
        activeHandle=nullptr;
    }
    void retireForShutdown() { retireShared(); }
};

void encodeFrame(bgfx::RendererType::Enum renderer,uint32_t frame,void *,bool end,void *) {
    if (renderer!=bgfx::RendererType::Direct3D12) return;
	if (!end) {
		// Simultaneous-access resources decay to COMMON after submission,
		// including frozen textures retained after their project unloads.
		for (auto it = sharedBindings.begin(); it != sharedBindings.end();) {
			if (auto binding = it->lock()) {
				bgfx::overrideInternal(binding->wrapper, (uintptr_t)binding->resource.get());
				++it;
			} else
				it = sharedBindings.erase(it);
		}
		const auto liveBefore = liveResources.size();
		retirementQueue.drain(frame);
		if (liveResources.size() < liveBefore) Info("GodotRuntime D3D12 shared resources: live={}", liveResources.size());
		std::vector<std::shared_ptr<D3D12Session>> ready;
		for (auto it = closingSessions.begin(); it != closingSessions.end();) {
			if (int32_t(frame - it->first) >= 0) {
				ready.push_back(std::move(it->second));
				it = closingSessions.erase(it);
			} else
				++it;
		}
		for (auto& closing : ready) closing->finishClose();
		bootQueue.drain(frame);
	}
	auto session = activeSession;
	if (session) session->encode(end);
	runtimeLog.pump();
}
void shutdownInterop(bgfx::RendererType::Enum renderer, void*) {
	if (renderer != bgfx::RendererType::Direct3D12) return;
	interopStopped = true;
	for (auto& closing : closingSessions) closing.second->finishClose();
	closingSessions.clear();
	retirementQueue.clear();
	sharedBindings.clear();
	bootQueue.clear();
	bgfx::setNativeFrameCallback(nullptr, nullptr);
	bgfx::setNativeShutdownCallback(nullptr, nullptr);
	if (api.shutdown) {
		if (activeHandle) {
			if (activeSession) activeSession->closeForShutdown();
            else { DoraGodotStats stats{};stats.size=sizeof(stats);api.close(activeHandle,&stats);activeHandle=nullptr; }
		}
		if (activeSession) activeSession->retireForShutdown();
        api.shutdown();
        runtimeLog.disconnect();
	}
	activeSession.reset();api={};targetsAPI={};audioAPI={};outputAPI={};imeAPI={};projectAPI={};clientReserved=false;

	// bgfx has drained its command queue and Godot has closed its device.
	// Release even the resources whose wrappers are still held by Lua.
	for (auto* resource : liveResources) resource->Release();
	liveResources.clear();

    if (library) FreeLibrary(library);
    library=nullptr;
}
}
std::shared_ptr<GodotSession> createGodotD3D12Session(GodotNode *node) { return std::make_shared<D3D12Session>(node); }
bool isGodotD3D12ClientReserved() { return clientReserved.load(); }
std::pair<bool,std::string> callGodotD3D12Service(int operation,const std::string &project,const std::string &file,const std::string &content,const char* method) {
    if(!loadAPI()) return {false,loaderError};
    DoraGodotRendererConfig options{{sizeof(options),DORA_GODOT_D3D12,1,1,2,project.c_str(),"",bgfx::getInternalData()->context}, method};
    DEFER(runtimeLog.pump());
    auto& config = options.base;
    return GodotRuntimeServices::call(operation,config,file,content,[](const char *name) {
        return GetProcAddress(library,name);
    });
}
void shutdownGodotD3D12Runtime() { /* Native teardown runs through bgfx before its D3D12 device is released. */ }

const GodotRuntime& godotD3D12Runtime() {
    static const GodotRuntime runtime{createGodotD3D12Session, isGodotD3D12ClientReserved,
        callGodotD3D12Service, shutdownGodotD3D12Runtime};
    return runtime;
}
NS_DORA_END
