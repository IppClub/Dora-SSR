#pragma once

namespace bgfx { namespace gl
{
	struct SwapChainGL;
	// SDL owns the window and its OpenGL context on the Cocoa render thread.
	struct GlContext
	{
		void create(uint32_t, uint32_t, uint32_t flags);
		void destroy();
		void resize(uint32_t, uint32_t, uint32_t flags);
		uint64_t getCaps() const { return 0; }
		SwapChainGL* createSwapChain(void*, int, int) { return nullptr; }
		void destroySwapChain(SwapChainGL*) {}
		void swap(SwapChainGL* = nullptr);
		void makeCurrent(SwapChainGL* = nullptr);
		bool isValid() const { return m_context != nullptr; }

		void* m_context = nullptr;
		bool m_msaaContext = false;
	};
} }
