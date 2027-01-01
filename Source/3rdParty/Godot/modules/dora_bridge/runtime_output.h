// Resolve native content stretch and HDR 2D into the host's RGBA8 output.
#pragma once
#include "scene/main/window.h"
#include "servers/rendering/rendering_server.h"
#include "servers/rendering/rendering_server_globals.h"
#include "servers/rendering/renderer_viewport.h"
#include "servers/rendering/storage/texture_storage.h"
class DoraGodotOutput {
    RID viewport,canvas,item,shader,material;
    bool resolving=false,active=false;
public:
    void prepare(Window *root) {
        root->update_dora_background();
        auto *rs=RenderingServer::get_singleton();
        rs->sync();
        const RID source=root->get_viewport_rid();
        const Size2i physical=root->get_size();
        const RID source_target=RSG::viewport->viewport_get_render_target(source);
        const Size2i raw=RSG::texture_storage->render_target_get_size(source_target);
        const bool hdr=RSG::texture_storage->render_target_is_using_hdr(source_target);
        // The texture already contains stretch/global canvas transforms. Only
        // the outer window transform (scaling/letterbox offset) remains.
        const Transform2D window=root->get_final_transform()*(root->get_stretch_transform()*root->get_global_canvas_transform()).affine_inverse();
        resolving=hdr || raw!=physical || window!=Transform2D();
        if (!resolving) {
            rs->viewport_set_parent_viewport(source,RID());
            if (active) { rs->viewport_set_active(viewport,false);active=false; }
            return;
        }
        if (viewport.is_null()) {
            viewport=rs->viewport_create();canvas=rs->canvas_create();item=rs->canvas_item_create();
            shader=rs->shader_create();material=rs->material_create();
            rs->shader_set_code(shader,R"(
                shader_type canvas_item;
                render_mode unshaded, blend_premul_alpha;
                uniform bool encode_srgb;

                void fragment() {
                    if (encode_srgb) {
                        vec3 linear = max(COLOR.rgb, vec3(0.0));
                        COLOR.rgb = mix(1.055 * pow(linear, vec3(1.0 / 2.4)) - 0.055,
                            12.92 * linear, lessThan(linear, vec3(0.0031308)));
                    }
                }
            )");
            rs->material_set_shader(material,shader);rs->canvas_item_set_material(item,material);
            rs->canvas_item_set_parent(item,canvas);rs->viewport_attach_canvas(viewport,canvas);
            rs->viewport_set_disable_3d(viewport,true);
            rs->viewport_set_transparent_background(viewport,true);
            rs->viewport_set_clear_mode(viewport,RSE::VIEWPORT_CLEAR_ALWAYS);
            rs->viewport_set_update_mode(viewport,RSE::VIEWPORT_UPDATE_ALWAYS);
            rs->canvas_item_set_default_texture_filter(item,RSE::CANVAS_ITEM_TEXTURE_FILTER_LINEAR);
        }
        rs->viewport_set_size(viewport,physical.x,physical.y);
        if (!active) { rs->viewport_set_active(viewport,true);active=true; }
        rs->viewport_set_parent_viewport(source,viewport);
        // RenderingDevice's screen blit encodes linear HDR as sRGB for SDR
        // displays. Compatibility already renders in sRGB, even in RGBA16F.
        bool encode_srgb=false;
#ifdef RD_ENABLED
        encode_srgb=hdr && rs->get_rendering_device()!=nullptr;
#endif
        rs->material_set_param(material,"encode_srgb",encode_srgb);
        rs->canvas_item_clear(item);rs->canvas_item_set_transform(item,window);
        rs->canvas_item_add_texture_rect(item,Rect2(Point2(),raw),rs->viewport_get_texture(source));
    }
    RID texture(Window *root) const {
        return RenderingServer::get_singleton()->viewport_get_texture(resolving?viewport:root->get_viewport_rid());
    }
    RID render_target(Window *root) const {
        return RSG::viewport->viewport_get_render_target(resolving?viewport:root->get_viewport_rid());
    }
    void close(Window *root) {
        auto *rs=RenderingServer::get_singleton();
        if (root) rs->viewport_set_parent_viewport(root->get_viewport_rid(),RID());
        for (RID resource:{item,canvas,viewport,material,shader}) if (resource.is_valid()) rs->free_rid(resource);
        viewport=canvas=item=shader=material=RID();resolving=false;active=false;
    }
};
