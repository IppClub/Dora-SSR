#pragma once

// LLVM-MinGW provides WRL ComPtr, but not WRL event handlers or RuntimeClass.
// Preserve MIDL UUIDs for QueryInterface on the SDK's COM interfaces.
#include <wrl/client.h>
#include <WebView2.h>
#include <atomic>

// MinGW's MIDL_INTERFACE discards the UUID. Register the SDK IIDs used
// by callbacks and ComPtr::As with MinGW's __uuidof implementation.
__CRT_UUID_DECL(ICoreWebView2NavigationCompletedEventHandler, 0xd33a35bf, 0x1c49, 0x4f98, 0x93, 0xab, 0x00, 0x6e, 0x05, 0x33, 0xfe, 0x1c)
__CRT_UUID_DECL(ICoreWebView2NavigationStartingEventHandler, 0x9adbe429, 0xf36d, 0x432b, 0x9d, 0xdc, 0xf8, 0x88, 0x1f, 0xbd, 0x76, 0xe3)
__CRT_UUID_DECL(ICoreWebView2NewWindowRequestedEventHandler, 0xd4c185fe, 0xc81c, 0x4989, 0x97, 0xaf, 0x2d, 0x3f, 0xa7, 0xab, 0x56, 0x51)
__CRT_UUID_DECL(ICoreWebView2ProcessFailedEventHandler, 0x79e0aea4, 0x990b, 0x42d9, 0xaa, 0x1d, 0x0f, 0xcc, 0x2e, 0x5b, 0xc7, 0xf1)
__CRT_UUID_DECL(ICoreWebView2WebMessageReceivedEventHandler, 0x57213f19, 0x00e6, 0x49fa, 0x8e, 0x07, 0x89, 0x8e, 0xa0, 0x1e, 0xcb, 0xd2)
__CRT_UUID_DECL(ICoreWebView2CallDevToolsProtocolMethodCompletedHandler, 0x5c4889f0, 0x5ef6, 0x4c5a, 0x95, 0x2c, 0xd8, 0xf1, 0xb9, 0x2d, 0x05, 0x74)
__CRT_UUID_DECL(ICoreWebView2_4, 0x20d02d59, 0x6df2, 0x42dc, 0xbd, 0x06, 0xf9, 0x8a, 0x69, 0x4b, 0x13, 0x02)
__CRT_UUID_DECL(ICoreWebView2DownloadStartingEventHandler, 0xefedc989, 0xc396, 0x41ca, 0x83, 0xf7, 0x07, 0xf8, 0x45, 0xa5, 0x57, 0x24)
__CRT_UUID_DECL(ICoreWebView2AcceleratorKeyPressedEventHandler, 0xb29c7e28, 0xfa79, 0x41a8, 0x8e, 0x44, 0x65, 0x81, 0x1c, 0x76, 0xdc, 0xb2)
__CRT_UUID_DECL(ICoreWebView2CreateCoreWebView2ControllerCompletedHandler, 0x6c4819f3, 0xc9b7, 0x4260, 0x81, 0x27, 0xc9, 0xf5, 0xbd, 0xe7, 0xf6, 0x8c)
__CRT_UUID_DECL(ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler, 0x4e8a3389, 0xc9d8, 0x4bd2, 0xb6, 0xb5, 0x12, 0x4f, 0xee, 0x6c, 0xc1, 0x4d)
__CRT_UUID_DECL(ICoreWebView2EnvironmentOptions, 0x2fde08a8, 0x1e9a, 0x4766, 0x8c, 0x05, 0x95, 0xa9, 0xce, 0xb9, 0xd1, 0xc5)
__CRT_UUID_DECL(ICoreWebView2EnvironmentOptions7, 0xc48d539f, 0xe39f, 0x441c, 0xae, 0x68, 0x1f, 0x66, 0xe5, 0x70, 0xbd, 0xc5)
__CRT_UUID_DECL(ICoreWebView2Settings3, 0xfdb5ab74, 0xaf33, 0x4854, 0x84, 0xf0, 0x0a, 0x63, 0x1d, 0xeb, 0x5e, 0xba)
namespace {
using Microsoft::WRL::ComPtr;

template <class T>
HRESULT queryWebViewInterface(IUnknown* object, ComPtr<T>& out) {
	return object->QueryInterface(__uuidof(T), reinterpret_cast<void**>(out.ReleaseAndGetAddressOf()));
}

template <class Derived, class First, class... Other>
class WebViewObject : public First, public Other... {
	std::atomic<ULONG> refs{1};

public:
	HRESULT STDMETHODCALLTYPE QueryInterface(REFIID iid, void** out) override {
		if (!out) return E_POINTER;
		*out = nullptr;
		if (iid == IID_IUnknown || iid == __uuidof(First)) *out = static_cast<First*>(this);
		((iid == __uuidof(Other) ? *out = static_cast<Other*>(this) : nullptr), ...);
		if (!*out) return E_NOINTERFACE;
		AddRef();
		return S_OK;
	}
	ULONG STDMETHODCALLTYPE AddRef() override { return ++refs; }
	ULONG STDMETHODCALLTYPE Release() override {
		auto count = --refs;
		if (!count) delete static_cast<Derived*>(this);
		return count;
	}
};

template <class I, class F, class Signature = decltype(&I::Invoke)>
class WebViewHandler;

template <class I, class F, class... Args>
class WebViewHandler<I, F, HRESULT (STDMETHODCALLTYPE I::*)(Args...)> final
	: public WebViewObject<WebViewHandler<I, F>, I> {
	F fn;

public:
	explicit WebViewHandler(F callback)
		: fn(std::move(callback)) { }
	HRESULT STDMETHODCALLTYPE Invoke(Args... args) override { return fn(args...); }
};

template <class I, class F>
ComPtr<I> Callback(F fn) {
	ComPtr<I> result;
	result.Attach(new WebViewHandler<I, F>(std::move(fn)));
	return result;
}

// Read-only options for the installed stable Evergreen runtime.
class StableOptions final : public WebViewObject<StableOptions, ICoreWebView2EnvironmentOptions, ICoreWebView2EnvironmentOptions7> {
public:
	HRESULT STDMETHODCALLTYPE get_AdditionalBrowserArguments(LPWSTR* out) override { *out = nullptr; return S_OK; }
	HRESULT STDMETHODCALLTYPE get_Language(LPWSTR* out) override { *out = nullptr; return S_OK; }
	HRESULT STDMETHODCALLTYPE get_TargetCompatibleBrowserVersion(LPWSTR* out) override {
		return SHStrDupW(L"131.0.2903.40", out);
	}
	HRESULT STDMETHODCALLTYPE get_AllowSingleSignOnUsingOSPrimaryAccount(BOOL* out) override { *out = FALSE; return S_OK; }
	HRESULT STDMETHODCALLTYPE get_ChannelSearchKind(COREWEBVIEW2_CHANNEL_SEARCH_KIND* out) override {
		*out = COREWEBVIEW2_CHANNEL_SEARCH_KIND_MOST_STABLE;
		return S_OK;
	}
	HRESULT STDMETHODCALLTYPE get_ReleaseChannels(COREWEBVIEW2_RELEASE_CHANNELS* out) override {
		*out = COREWEBVIEW2_RELEASE_CHANNELS_STABLE;
		return S_OK;
	}
	HRESULT STDMETHODCALLTYPE put_AdditionalBrowserArguments(LPCWSTR) override { return E_NOTIMPL; }
	HRESULT STDMETHODCALLTYPE put_Language(LPCWSTR) override { return E_NOTIMPL; }
	HRESULT STDMETHODCALLTYPE put_TargetCompatibleBrowserVersion(LPCWSTR) override { return E_NOTIMPL; }
	HRESULT STDMETHODCALLTYPE put_AllowSingleSignOnUsingOSPrimaryAccount(BOOL) override { return E_NOTIMPL; }
	HRESULT STDMETHODCALLTYPE put_ChannelSearchKind(COREWEBVIEW2_CHANNEL_SEARCH_KIND) override { return E_NOTIMPL; }
	HRESULT STDMETHODCALLTYPE put_ReleaseChannels(COREWEBVIEW2_RELEASE_CHANNELS) override { return E_NOTIMPL; }
};

ComPtr<ICoreWebView2EnvironmentOptions> stableWebViewOptions() {
	ComPtr<ICoreWebView2EnvironmentOptions> options;
	options.Attach(new StableOptions());
	return options;
}
}
