#pragma once
#include "display_server_dora.h"
#include "vulkan_host.h"
#include "drivers/vulkan/vulkan_hooks.h"
#include "platform/android/rendering_context_driver_vulkan_android.h"
#include "servers/rendering/renderer_rd/renderer_compositor_rd.h"
#include "servers/rendering/rendering_device.h"

// The Android embedder owns both the swapchain and the only physical device.
// Keep the virtual display name used by Android JNI and manual render-loop checks.
class DisplayServerDoraVulkan final : public DisplayServerDora, private VulkanHooks {
    RenderingContextDriverVulkanAndroid *context = nullptr;
    RenderingDevice *device = nullptr;

    bool create_vulkan_instance(const VkInstanceCreateInfo *, VkInstance *out) override {
        *out = static_cast<VkInstance>(DoraVulkan::host->instance);
        return *out != nullptr;
    }
    bool get_physical_device(VkPhysicalDevice *out) override {
        *out = static_cast<VkPhysicalDevice>(DoraVulkan::host->physical);
        return *out != nullptr;
    }
    bool create_vulkan_device(const VkDeviceCreateInfo *info, VkDevice *out) override {
        if (info->queueCreateInfoCount != 1 || info->pQueueCreateInfos->queueFamilyIndex != DoraVulkan::host->family) return false;
        *out = static_cast<VkDevice>(DoraVulkan::host->device);
        return *out != nullptr;
    }
    void set_direct_queue_family_and_index(uint32_t, uint32_t) override {}
    bool use_fragment_density_offsets() override { return false; }
    bool use_subsampled_images() override { return false; }
    void get_fragment_density_offsets(LocalVector<VkOffset2D> &, const Vector2i &) override {}

public:
    String get_name() const override { return "dora-gl"; }
    static DisplayServer *create(const Vector2i &resolution, Error &error) {
        auto *server = memnew(DisplayServerDoraVulkan);
        if (resolution.x > 0 && resolution.y > 0) server->virtual_size = resolution;
        server->context = memnew(RenderingContextDriverVulkanAndroid);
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
    ~DisplayServerDoraVulkan() {
        if (device) memdelete(device);
        if (context) memdelete(context);
    }
};
