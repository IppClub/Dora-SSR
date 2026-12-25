#include "bgfx_p.h"
#if BX_PLATFORM_OSX && BGFX_CONFIG_RENDERER_OPENGL
#include "renderer_gl.h"
#define GL_SILENCE_DEPRECATION
#include <OpenGL/OpenGL.h>
#include <dlfcn.h>
#include <SDL3/SDL_video.h>

namespace bgfx { namespace gl
{
#define GL_IMPORT(_optional, _proto, _func, _import) _proto _func
#include "glimports.h"
#undef GL_IMPORT

	void GlContext::create(uint32_t width, uint32_t height, uint32_t flags)
	{
		m_context = CGLGetCurrentContext();
		if (!m_context) return;
#define GL_EXTENSION(_optional, _proto, _func, _import) \
		if (!_func) _func = reinterpret_cast<_proto>(dlsym(RTLD_DEFAULT, #_import)); \
		BGFX_FATAL(_optional || _func, Fatal::UnableToInitialize, "Missing OpenGL function %s", #_import)
#include "glimports.h"
#undef GL_EXTENSION
		g_internalData.context = m_context;
		resize(width, height, flags);
	}

	void GlContext::resize(uint32_t, uint32_t, uint32_t flags)
	{
		SDL_GL_SetSwapInterval((flags & BGFX_RESET_VSYNC) ? 1 : 0);
	}

	void GlContext::makeCurrent(SwapChainGL*)
	{
		if (CGLGetCurrentContext() != m_context)
			CGLSetCurrentContext(static_cast<CGLContextObj>(m_context));
	}

	void GlContext::swap(SwapChainGL*)
	{
		// Cocoa updates the drawable for window and backing-scale changes on swap.
		SDL_GL_SwapWindow(SDL_GL_GetCurrentWindow());
	}

	void GlContext::destroy()
	{
		g_internalData.context = m_context = nullptr;
	}
} }
#endif
