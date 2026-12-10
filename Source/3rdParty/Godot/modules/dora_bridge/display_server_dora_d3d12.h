#pragma once
#include "display_server_dora.h"
#include "drivers/d3d12/rendering_context_driver_d3d12.h"
#include "servers/rendering/renderer_rd/renderer_compositor_rd.h"
#include "servers/rendering/rendering_device.h"

class DisplayServerDoraD3D12 : public DisplayServerDora {
    RenderingContextDriverD3D12 *context = nullptr;
    RenderingDevice *device = nullptr;

public:
    inline static LUID host_adapter{};

    String get_name() const override { return "dora-d3d12"; }
    static Vector<String> drivers() {
        Vector<String> result;
        result.push_back("d3d12");
        return result;
    }
    static DisplayServer *create(const String &, DisplayServerEnums::WindowMode, DisplayServerEnums::VSyncMode, uint32_t,
            const Vector2i *, const Vector2i &resolution, int, DisplayServerEnums::Context, int64_t, Error &error) {
        auto *server = memnew(DisplayServerDoraD3D12);
        if (resolution.x > 0 && resolution.y > 0) server->virtual_size = resolution;
        server->context = memnew(RenderingContextDriverD3D12);
        server->context->set_required_adapter(host_adapter);
        error = server->context->initialize();
        if (error == OK) {
            server->device = memnew(RenderingDevice);
            error = server->device->initialize(server->context);
        }
        if (error != OK) {
            memdelete(server);
            return nullptr;
        }
        RendererCompositorRD::make_current();
        return server;
    }
    ~DisplayServerDoraD3D12() {
        if (device) memdelete(device);
        if (context) memdelete(context);
    }
};
