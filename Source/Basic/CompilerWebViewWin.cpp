/* Copyright (c) 2016-2026 Li Jin <dragon-fly@qq.com>

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE. */

#include "Const/Header.h"
#if BX_PLATFORM_WINDOWS && !defined(__MINGW32__)
#include "Basic/Application.h"
#include "Basic/Content.h"
#include "Basic/IDEInput.h"
#include "Event/Event.h"
#include "SDL.h"
// The engine's lean Windows headers do not expose MIDL's interface macro.
#pragma push_macro("interface")
#ifndef interface
#define interface struct
#endif
#include <WebView2.h>
#include <WebView2EnvironmentOptions.h>
#include <wrl.h>
#include <shellapi.h>
#include <imm.h>
// Older Windows SDK headers reference unqualified min and max with NOMINMAX.
namespace Gdiplus {
using std::max;
using std::min;
}
#include <gdiplus.h>
#include <shobjidl.h>
#pragma pop_macro("interface")
#include <filesystem>
#include <deque>

namespace {
using Microsoft::WRL::Callback;
using Microsoft::WRL::ComPtr;
ComPtr<ICoreWebView2Controller> compilerController;
ComPtr<ICoreWebView2> compilerView;
uint64_t compilerGeneration = 0;
bool compilerRequested = false;
bool compilerCOM = false;

void compilerFailure(const std::string& message) {
	Dora::Singleton<Dora::Application>::shared().invokeInLogic([message]() {
		Dora::Event::send(std::string_view("AppCompilerFailure"), message);
	});
}
}

NS_DORA_BEGIN
void Application::closeCompilerWebView() {
	++compilerGeneration;
	compilerRequested = false;
	if (compilerController) compilerController->Close();
	compilerView.Reset();
	compilerController.Reset();
	if (compilerCOM) { CoUninitialize(); compilerCOM = false; }
	Info("TypeScript compiler WebView closed");
}

void Application::setCompilerWebView(const std::string& path, bool enabled) {
	if (path != "/compiler.html") return;
	if (!enabled) { closeCompilerWebView(); return; }
	if (compilerRequested) return;
	const HRESULT initialized = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
	if (FAILED(initialized)) {
		compilerFailure("Cannot initialize WebView2 on the window STA thread");
		return;
	}
	compilerCOM = true;
	auto options = Microsoft::WRL::Make<CoreWebView2EnvironmentOptions>();
	options->put_ReleaseChannels(COREWEBVIEW2_RELEASE_CHANNELS_STABLE);
	LPWSTR version = nullptr;
	const HRESULT available = GetAvailableCoreWebView2BrowserVersionStringWithOptions(nullptr, options.Get(), &version);
	CoTaskMemFree(version);
	if (FAILED(available)) {
		closeCompilerWebView();
		compilerFailure("WebView2 Runtime is not installed. Install Microsoft Evergreen WebView2 Runtime or connect Web IDE.");
		return;
	}
	const HWND parent = static_cast<HWND>(SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_WIN32_HWND_POINTER, nullptr));
	if (!parent) {
		closeCompilerWebView();
		compilerFailure("Cannot find compiler WebView2 host window");
		return;
	}
	// Workspace paths may point at network shares. WebView2's user data stays
	// in the local application profile independently of the current project.
	const auto profile = (std::filesystem::u8path(SharedContent.getAppPath()) / "compiler-webview2").wstring();
	compilerRequested = true;
	const uint64_t generation = ++compilerGeneration;
	// Null browserExecutableFolder selects the installed shared Runtime. Never
	// distribute a browser or search private Edge installation directories.
	const HRESULT started = CreateCoreWebView2EnvironmentWithOptions(nullptr, profile.c_str(), options.Get(),
		Callback<ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler>(
			[generation, parent](HRESULT result, ICoreWebView2Environment* environment) -> HRESULT {
				if (generation != compilerGeneration) return S_OK;
				if (FAILED(result) || !environment) {
					compilerFailure("Failed to initialize the installed WebView2 Runtime");
					return S_OK;
				}
				const HRESULT creating = environment->CreateCoreWebView2Controller(parent,
					Callback<ICoreWebView2CreateCoreWebView2ControllerCompletedHandler>(
						[generation](HRESULT result, ICoreWebView2Controller* controller) -> HRESULT {
							if (generation != compilerGeneration) {
								if (controller) controller->Close();
								return S_OK;
							}
							if (FAILED(result) || !controller) {
								compilerFailure("Failed to create compiler WebView2 controller");
								return S_OK;
							}
							compilerController = controller;
							if (FAILED(controller->get_CoreWebView2(&compilerView)) || !compilerView) {
								compilerFailure("Cannot obtain compiler WebView2 instance");
								return S_OK;
							}
							controller->put_Bounds(RECT{0, 0, 1, 1});
							controller->put_IsVisible(FALSE);
							ComPtr<ICoreWebView2Settings> settings;
							if (SUCCEEDED(compilerView->get_Settings(&settings)) && settings) {
								settings->put_AreDevToolsEnabled(FALSE);
								settings->put_AreDefaultContextMenusEnabled(FALSE);
							}
							EventRegistrationToken token;
							compilerView->add_NavigationStarting(Callback<ICoreWebView2NavigationStartingEventHandler>(
								[](ICoreWebView2*, ICoreWebView2NavigationStartingEventArgs* args) -> HRESULT {
									LPWSTR uri = nullptr;
									args->get_Uri(&uri);
									const bool allowed = uri && std::wstring(uri) == L"http://localhost:8866/compiler.html";
									CoTaskMemFree(uri);
									args->put_Cancel(!allowed);
									return S_OK;
								}).Get(), &token);
							compilerView->add_NavigationCompleted(Callback<ICoreWebView2NavigationCompletedEventHandler>(
								[generation](ICoreWebView2*, ICoreWebView2NavigationCompletedEventArgs* args) -> HRESULT {
									if (generation != compilerGeneration) return S_OK;
									BOOL success = FALSE;
									args->get_IsSuccess(&success);
									if (!success) compilerFailure("Failed to load TypeScript compiler page");
									return S_OK;
								}).Get(), &token);
							compilerView->add_ProcessFailed(Callback<ICoreWebView2ProcessFailedEventHandler>(
								[generation](ICoreWebView2*, ICoreWebView2ProcessFailedEventArgs*) -> HRESULT {
									if (generation == compilerGeneration) compilerFailure("TypeScript compiler WebView2 process failed");
									return S_OK;
								}).Get(), &token);
							const HRESULT navigated = compilerView->Navigate(L"http://localhost:8866/compiler.html");
							if (FAILED(navigated)) compilerFailure("Cannot navigate to TypeScript compiler page");
							Info("TypeScript compiler WebView started");
							return S_OK;
						}).Get());
				if (FAILED(creating)) compilerFailure("Cannot create compiler WebView2 controller");
				return S_OK;
			}).Get());
	if (FAILED(started)) compilerFailure("Cannot start the installed WebView2 Runtime");
}
NS_DORA_END


namespace {
HWND ideWindow = nullptr, ideHandle = nullptr, ideMenu = nullptr, ideStatus = nullptr;
HWND ideBrowserHost = nullptr;
WNDPROC ideOriginalProc = nullptr;
bool ideVisible = false;
bool ideHandleHovered = false, ideHandlePressed = false;
bool ideHandleDragging = false;
POINT ideHandlePressPoint{};
int ideHandlePressTop = 0;
double ideHandleRatio = 0.5;
RECT ideControlArea{};
bool ideRestoreClipChildren = false;
bool ideToggleHeld = false;
uint64_t ideSwitchSerial = 0;
std::wstring idePendingRun;
constexpr UINT_PTR ideMenuTimer = 0xD04A;
constexpr int ideHandleWidth = 26, ideHandleHeight = 44;
constexpr int ideMenuOffset = 20, ideMenuWidth = 122;
constexpr int ideMenuInset = 5, ideMenuRowHeight = 32, ideMenuRowPitch = 34;
constexpr int ideMenuRows = 3;
constexpr int ideMenuHeight = 2 * ideMenuInset + ideMenuRowPitch * (ideMenuRows - 1) + ideMenuRowHeight;
ULONG_PTR ideGraphicsToken = 0;
HFONT ideFont = nullptr;
ComPtr<ICoreWebView2Controller> ideController;
ComPtr<ICoreWebView2> ideView;
uint64_t ideGeneration = 0;
bool ideCOM = false, ideStarting = false, ideLoaded = false, ideSessionRequested = false;
constexpr UINT ideDownloadMessage = WM_APP + 61;
constexpr UINT ideResetMessage = WM_APP + 62;
uint64_t ideResetGeneration = 0;
struct IDEDownload {
	ComPtr<ICoreWebView2DownloadStartingEventArgs> args;
	ComPtr<ICoreWebView2Deferral> deferral;
};
std::deque<IDEDownload> ideDownloads;
UINT ideWindowDPI(HWND window) {
	using GetDPI = UINT(WINAPI*)(HWND);
	static auto getDPI = reinterpret_cast<GetDPI>(GetProcAddress(GetModuleHandleW(L"user32.dll"), "GetDpiForWindow"));
	const UINT dpi = getDPI ? getDPI(window) : 96;
	return dpi ? dpi : 96;
}
bool ideUsesChinese() {
 return std::string(Dora::Singleton<Dora::Application>::shared().getLocale()).starts_with("zh");
}

void ideRoundedRect(Gdiplus::GraphicsPath& path, float x, float y, float width, float height, float radius) {
 const float diameter = 2 * radius;
 path.AddArc(x, y, diameter, diameter, 180, 90);
 path.AddArc(x + width - diameter, y, diameter, diameter, 270, 90);
 path.AddArc(x + width - diameter, y + height - diameter, diameter, diameter, 0, 90);
 path.AddArc(x, y + height - diameter, diameter, diameter, 90, 90);
 path.CloseFigure();
}

void ideDrawOverlay(HWND window, bool menu, UINT dpi) {
 using namespace Gdiplus;
 RECT bounds{};
 GetClientRect(window, &bounds);
 SIZE size{bounds.right, bounds.bottom};
 if (!size.cx || !size.cy) return;
 BITMAPINFO info{};
 info.bmiHeader.biSize = sizeof(BITMAPINFOHEADER);
 info.bmiHeader.biWidth = size.cx;
 info.bmiHeader.biHeight = -size.cy;
 info.bmiHeader.biPlanes = 1;
 info.bmiHeader.biBitCount = 32;
 info.bmiHeader.biCompression = BI_RGB;
 void* pixels = nullptr;
 HBITMAP surface = CreateDIBSection(nullptr, &info, DIB_RGB_COLORS, &pixels, nullptr, 0);
 if (!surface) return;
 {
  Bitmap bitmap(size.cx, size.cy, size.cx * 4, PixelFormat32bppPARGB, static_cast<BYTE*>(pixels));
  Graphics graphics(&bitmap);
  // A nearly transparent backing keeps the full 26 × 44 hit area active.
  graphics.Clear(menu ? Color(0, 0, 0, 0) : Color(1, 0, 0, 0));
  graphics.SetSmoothingMode(SmoothingModeAntiAlias);
  graphics.SetTextRenderingHint(TextRenderingHintAntiAliasGridFit);
  const float scale = dpi / 96.0f;
  graphics.ScaleTransform(scale, scale);
  StringFormat format;
  format.SetAlignment(StringAlignmentCenter);
  format.SetLineAlignment(StringAlignmentCenter);
  format.SetFormatFlags(StringFormatFlagsNoWrap);
  const SolidBrush gold(Color(255, 250, 192, 61));
  if (menu) {
   GraphicsPath panel;
   ideRoundedRect(panel, 0.5f, 0.5f, ideMenuWidth - 1, ideMenuHeight - 1, 8);
   const SolidBrush background(Color(255, 35, 35, 35));
   const Pen border(Color(255, 66, 66, 66));
   graphics.FillPath(&background, &panel);
   graphics.DrawPath(&border, &panel);
   GraphicsPath selection;
   ideRoundedRect(selection, ideMenuInset, ideMenuInset, ideMenuWidth - 2 * ideMenuInset, ideMenuRowHeight, 6);
   const SolidBrush selected(Color(255, 56, 48, 35));
   graphics.FillPath(&selected, &selection);
   const Font font(L"Segoe UI", 12, FontStyleRegular, UnitPixel);
   const SolidBrush white(Color(255, 255, 255, 255));
   const bool zh = ideUsesChinese();
   const wchar_t* labels[] = {
    zh ? L"返回引擎" : L"Return to Engine",
    zh ? L"重载 IDE" : L"Reload IDE",
    zh ? L"关闭 IDE" : L"Close IDE",
   };
   for (int row = 0; row < ideMenuRows; ++row) {
    const RectF text(ideMenuInset, static_cast<float>(ideMenuInset + row * ideMenuRowPitch),
     ideMenuWidth - 2 * ideMenuInset, ideMenuRowHeight);
    graphics.DrawString(labels[row], -1, &font, text, &format, row == 0 ? &gold : &white);
   }
  } else {
   constexpr float faceWidth = 13;
   const bool emphasized = ideHandleHovered || ideHandlePressed;
   const BYTE shade = emphasized ? 49 : 22;
   const SolidBrush background(Color(emphasized ? 245 : 153, shade, shade, shade));
   const Pen border(Color(emphasized ? 179 : 97, 250, 192, 61));
   GraphicsPath tab;
   ideRoundedRect(tab, -4.5f, 1.5f, faceWidth + 4, ideHandleHeight - 3, 5);
   graphics.FillPath(&background, &tab);
   graphics.DrawPath(&border, &tab);
   const Font font(L"Consolas", 8, FontStyleBold, UnitPixel);
   const wchar_t* label = ideVisible ? L"MENU" : L"IDE";
   const int letters = ideVisible ? 4 : 3;
   const float top = (ideHandleHeight - letters * 9) / 2.0f;
   for (int i = 0; i < letters; ++i) {
    graphics.DrawString(label + i, 1, &font, RectF(0, top + i * 9, faceWidth, 9), &format, &gold);
   }
  }
 }
 HDC dc = CreateCompatibleDC(nullptr);
 if (dc) {
  HGDIOBJ previous = SelectObject(dc, surface);
  POINT origin{};
  BLENDFUNCTION blend{AC_SRC_OVER, 0, 255, AC_SRC_ALPHA};
  UpdateLayeredWindow(window, nullptr, nullptr, &size, dc, &origin, 0, &blend, ULW_ALPHA);
  SelectObject(dc, previous);
  DeleteDC(dc);
 }
 DeleteObject(surface);
}

void ideState(const std::string& state, const std::string& message = {}) {
	Dora::Singleton<Dora::Application>::shared().setIDEWebViewVisible(ideVisible);
	Dora::Singleton<Dora::Application>::shared().invokeInLogic([state, message]() {
		Dora::Event::send(std::string_view("AppIDEState"), state, message);
	});
	if (message.empty() && ideStatus) { SetWindowTextW(ideStatus, L""); ShowWindow(ideStatus, SW_HIDE); }
	if (!message.empty()) {
		std::wstring text = std::filesystem::u8path(message).wstring();
		if (ideStatus) { SetWindowTextW(ideStatus, text.c_str()); ShowWindow(ideStatus, ideVisible ? SW_SHOW : SW_HIDE); }
		Error("Web IDE: {}", message);
	}
}
void idePositionControls(UINT dpi, bool moving) {
 const auto dip = [dpi](int value) { return MulDiv(value, dpi, 96); };
 const auto& area = ideControlArea;
 const int handleHeight = dip(ideHandleHeight), menuHeight = dip(ideMenuHeight);
 const int travel = std::max<int>(0, area.bottom - area.top - handleHeight);
 const int handleTop = area.top + static_cast<int>(std::lround(travel * ideHandleRatio));
 const int menuTop = std::clamp<int>(handleTop + (handleHeight - menuHeight) / 2,
  area.top, std::max<int>(area.top, area.bottom - menuHeight));
 const int menuWidth = dip(ideMenuWidth);
 const int menuX = std::clamp<int>(area.left + dip(ideMenuOffset), area.left,
  std::max<int>(area.left, area.right - menuWidth));
 const UINT flags = SWP_NOACTIVATE | (moving ? SWP_NOSIZE | SWP_NOZORDER : 0);
 SetWindowPos(ideHandle, HWND_TOP, area.left, handleTop, dip(ideHandleWidth), handleHeight, flags);
 SetWindowPos(ideMenu, HWND_TOP, menuX, menuTop, menuWidth, menuHeight, flags);
}

void ideDragHandle(POINT point, UINT dpi) {
 const int dx = point.x - ideHandlePressPoint.x;
 const int dy = point.y - ideHandlePressPoint.y;
 if (!ideHandleDragging && std::hypot(dx, dy) <= MulDiv(5, dpi, 96)) return;
 ideHandleDragging = true;
 const int travel = ideControlArea.bottom - ideControlArea.top - MulDiv(ideHandleHeight, dpi, 96);
 if (travel > 0) {
  ideHandleRatio = std::clamp(double(ideHandlePressTop - ideControlArea.top + dy) / travel, 0.0, 1.0);
  idePositionControls(dpi, true);
 }
}

void ideLayout() {
 if (!ideWindow) return;
 const UINT dpi = ideWindowDPI(ideWindow);
 const auto dip = [dpi](int value) { return MulDiv(value, dpi, 96); };
 RECT bounds; GetClientRect(ideWindow, &bounds);
 if (ideBrowserHost) {
  SetWindowPos(ideBrowserHost, nullptr, 0, 0, bounds.right, bounds.bottom, SWP_NOACTIVATE | SWP_NOZORDER);
  if (ideController) ideController->put_Bounds(bounds);
 }
 // Keep the switching entry reachable when a saved window size extends
 // beyond the current monitor, without changing the user's window settings.
 RECT visible = bounds, screen = bounds;
 MapWindowPoints(ideWindow, nullptr, reinterpret_cast<POINT*>(&screen), 2);
 MONITORINFO monitor{sizeof(MONITORINFO)};
 if (GetMonitorInfoW(MonitorFromWindow(ideWindow, MONITOR_DEFAULTTONEAREST), &monitor)) {
  RECT clipped;
  if (IntersectRect(&clipped, &screen, &monitor.rcWork)) {
   MapWindowPoints(nullptr, ideWindow, reinterpret_cast<POINT*>(&clipped), 2);
   visible = clipped;
  }
 }
 ideControlArea = visible;
 idePositionControls(dpi, false);
 const bool zh = ideUsesChinese();
 SetWindowTextW(ideHandle, ideVisible ? (zh ? L"IDE 菜单" : L"IDE Menu") : (zh ? L"打开 Web IDE" : L"Open Web IDE"));
 SetWindowPos(ideStatus, HWND_TOP, dip(24), dip(12), std::max(1L, bounds.right - dip(48)), dip(32), SWP_NOACTIVATE);
 if (ideFont) DeleteObject(ideFont);
 ideFont = CreateFontW(-dip(12), 0, 0, 0, FW_NORMAL, FALSE, FALSE, FALSE, DEFAULT_CHARSET,
  OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, DEFAULT_QUALITY, DEFAULT_PITCH, L"Segoe UI");
 SendMessageW(ideStatus, WM_SETFONT, (WPARAM)ideFont, TRUE);
 ideDrawOverlay(ideHandle, false, dpi);
 ideDrawOverlay(ideMenu, true, dpi);
}
void ideAction(const std::string& action);
void ideCollapseMenu() {
 KillTimer(ideWindow, ideMenuTimer); ShowWindow(ideMenu, SW_HIDE);
 if (ideVisible && ideController) ideController->MoveFocus(COREWEBVIEW2_MOVE_FOCUS_REASON_PROGRAMMATIC);
 else if (ideWindow) SetFocus(ideWindow);
}
void ideResetHandleHover(bool cancelPress = true) {
 if (!ideHandle || (!ideHandleHovered && !ideHandlePressed)) return;
 TRACKMOUSEEVENT tracking{sizeof(TRACKMOUSEEVENT), TME_CANCEL | TME_LEAVE, ideHandle, 0};
 TrackMouseEvent(&tracking);
 ideHandleHovered = false;
 if (cancelPress) {
  ideHandlePressed = ideHandleDragging = false;
  if (GetCapture() == ideHandle) ReleaseCapture();
 }
 ideDrawOverlay(ideHandle, false, ideWindowDPI(ideHandle));
}
LRESULT CALLBACK ideOverlayProc(HWND window, UINT message, WPARAM wParam, LPARAM lParam) {
 const bool menu = window == ideMenu;
 const UINT dpi = ideWindowDPI(window);
 const auto dip = [dpi](int value) { return MulDiv(value, dpi, 96); };
 switch (message) {
  case WM_MOUSEMOVE:
   if (!menu && ideHandlePressed && GetCapture() == window) {
    POINT point{static_cast<short>(LOWORD(lParam)), static_cast<short>(HIWORD(lParam))};
    ClientToScreen(window, &point);
    ideDragHandle(point, dpi);
   }
   if (!menu && !ideHandleHovered) {
    TRACKMOUSEEVENT tracking{sizeof(TRACKMOUSEEVENT), TME_LEAVE, window, 0};
    if (TrackMouseEvent(&tracking)) {
     ideHandleHovered = true;
     ideDrawOverlay(window, false, dpi);
    }
   }
   return 0;
  case WM_MOUSELEAVE:
   if (!menu) ideResetHandleHover(false);
   return 0;
  case WM_LBUTTONDOWN:
   if (!menu) {
    ideHandlePressPoint = {static_cast<short>(LOWORD(lParam)), static_cast<short>(HIWORD(lParam))};
    ClientToScreen(window, &ideHandlePressPoint);
    POINT top{};
    MapWindowPoints(window, ideWindow, &top, 1);
    ideHandlePressTop = top.y;
    ideHandleDragging = false;
    ideHandlePressed = true;
    SetCapture(window);
    ideDrawOverlay(window, false, dpi);
   }
   return 0;
  case WM_LBUTTONUP:
   if (!menu) {
    if (!ideHandlePressed) return 0;
    POINT point{static_cast<short>(LOWORD(lParam)), static_cast<short>(HIWORD(lParam))};
    RECT bounds{};
    GetClientRect(window, &bounds);
    const bool inside = PtInRect(&bounds, point);
    ClientToScreen(window, &point);
    ideDragHandle(point, dpi);
    const bool click = inside && !ideHandleDragging;
    ideHandlePressed = false;
    if (GetCapture() == window) ReleaseCapture();
    if (click) {
     if (!ideVisible) Dora::Singleton<Dora::Application>::shared().setIDEWebView("show");
     else if (IsWindowVisible(ideMenu)) ideCollapseMenu();
     else { ideLayout(); ShowWindow(ideMenu, SW_SHOWNOACTIVATE); SetTimer(ideWindow, ideMenuTimer, 3500, nullptr); }
    }
    ideDrawOverlay(window, false, dpi);
   } else {
    const int x = static_cast<short>(LOWORD(lParam));
    const int y = static_cast<short>(HIWORD(lParam));
    const char* actions[] = {"hide", "reload", "stop"};
    if (ideVisible && x >= dip(ideMenuInset) && x < dip(ideMenuWidth - ideMenuInset)) {
     for (int row = 0; row < ideMenuRows; ++row) {
      const int top = ideMenuInset + row * ideMenuRowPitch;
      if (y >= dip(top) && y < dip(top + ideMenuRowHeight)) {
       Dora::Singleton<Dora::Application>::shared().setIDEWebView(actions[row]);
       break;
      }
     }
    }
    ideCollapseMenu();
   }
   return 0;
  case WM_CAPTURECHANGED:
   if (!menu && ideHandlePressed) ideResetHandleHover();
   return 0;
 }
 return DefWindowProcW(window, message, wParam, lParam);
}

void ideSaveDownload(IDEDownload& task) {
	ComPtr<IFileSaveDialog> dialog;
	HRESULT result = CoCreateInstance(CLSID_FileSaveDialog, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&dialog));
	LPWSTR suggested = nullptr;
	task.args->get_ResultFilePath(&suggested);
	if (SUCCEEDED(result)) {
		std::wstring filename = suggested ? std::filesystem::path(suggested).filename().wstring() : L"download";
		dialog->SetFileName(filename.c_str());
		dialog->SetOptions(FOS_OVERWRITEPROMPT | FOS_FORCEFILESYSTEM | FOS_PATHMUSTEXIST);
		result = dialog->Show(ideWindow);
		if (SUCCEEDED(result)) {
			ComPtr<IShellItem> item;
			LPWSTR path = nullptr;
			result = dialog->GetResult(&item);
			if (SUCCEEDED(result)) result = item->GetDisplayName(SIGDN_FILESYSPATH, &path);
			if (SUCCEEDED(result)) task.args->put_ResultFilePath(path);
			CoTaskMemFree(path);
		}
	}
	CoTaskMemFree(suggested);
	if (FAILED(result)) task.args->put_Cancel(TRUE);
	task.args->put_Handled(TRUE);
	task.deferral->Complete();
}
bool ideToggleKey(UINT key, bool down, bool repeated) {
 if (!Dora::Singleton<Dora::Application>::shared().isWebIDEEnabled()) return false;
 if (key != 'H') return false;
 if (ideToggleHeld) { if (!down) ideToggleHeld = false; return true; }
 if (!down || !(GetKeyState(VK_CONTROL) & 0x8000) || !(GetKeyState(VK_SHIFT) & 0x8000)
  || (GetKeyState(VK_MENU) & 0x8000) || (GetKeyState(VK_LWIN) & 0x8000) || (GetKeyState(VK_RWIN) & 0x8000)) return false;
 if (!repeated) { ideToggleHeld = true; PostMessageW(ideWindow, WM_COMMAND, 101, 0); }
 return true;
}
void ideCancelNativeIME() {
 HWND focused = GetFocus();
 if (!focused || (focused != ideWindow && !IsChild(ideWindow, focused))) return;
 HIMC context = ImmGetContext(focused);
 if (context) {
  ImmNotifyIME(context, NI_COMPOSITIONSTR, CPS_CANCEL, 0);
  ImmNotifyIME(context, NI_CLOSECANDIDATE, 0, 0);
  ImmReleaseContext(focused, context);
 }
}
LRESULT CALLBACK ideWindowProc(HWND window, UINT message, WPARAM wParam, LPARAM lParam) {
 switch (message) {
  case WM_KEYDOWN: case WM_SYSKEYDOWN: case WM_KEYUP: case WM_SYSKEYUP:
   if (ideToggleKey(static_cast<UINT>(wParam), message == WM_KEYDOWN || message == WM_SYSKEYDOWN, (lParam & (1L << 30)) != 0)) return 0;
   break;
  case WM_ACTIVATEAPP:
   if (!wParam) { ideToggleHeld = false; ideResetHandleHover(); }
   break;
  case WM_TIMER: if (wParam == ideMenuTimer) { ideCollapseMenu(); return 0; } break;
  case WM_COMMAND:
   if (LOWORD(wParam) == 101) { Dora::Singleton<Dora::Application>::shared().setIDEWebView("toggle"); return 0; }
   if (LOWORD(wParam) == 103) { Dora::Singleton<Dora::Application>::shared().setIDEWebView("reload"); return 0; }
   break;
  case WM_SIZE: case WM_DPICHANGED: {
   LRESULT result = CallWindowProcW(ideOriginalProc, window, message, wParam, lParam);
   ideLayout(); return result;
  }
  case WM_MOVE: {
   LRESULT result = CallWindowProcW(ideOriginalProc, window, message, wParam, lParam);
   if (ideController) ideController->NotifyParentWindowPositionChanged();
   ideLayout(); return result;
  }
  case WM_SETFOCUS:
   if (ideVisible && ideController) { ideController->MoveFocus(COREWEBVIEW2_MOVE_FOCUS_REASON_PROGRAMMATIC); return 0; }
   break;
  case ideDownloadMessage:
   if (!ideDownloads.empty()) { auto task = std::move(ideDownloads.front()); ideDownloads.pop_front(); ideSaveDownload(task); }
   return 0;
  case ideResetMessage:
   if (ideResetGeneration == ideGeneration) {
    ++ideGeneration;
    for (auto& task : ideDownloads) { task.args->put_Cancel(TRUE); task.deferral->Complete(); }
    ideDownloads.clear();
    if (ideController) ideController->Close();
    ideView.Reset(); ideController.Reset(); ideStarting = false; ideLoaded = false;
   }
   return 0;
 }
 return CallWindowProcW(ideOriginalProc, window, message, wParam, lParam);
}
void ideAction(const std::string& action) {
 idePendingRun.clear();
 if (!ideWindow) return;
 const auto serial = ++ideSwitchSerial;
 if (action == "hide" || action == "stop" || action == "disable") {
  const bool changing = ideVisible;
  if (changing) ideResetHandleHover();
  ideVisible = false;
  if (action == "stop" || action == "disable") { ideSessionRequested = false; ideLoaded = false; }
  ideCancelNativeIME();
  const auto generation = ideGeneration;
  auto finish = [serial, generation, changing, action]() {
   if (serial != ideSwitchSerial || generation != ideGeneration || !ideWindow) return;
   if (action == "stop" && ideView) { ideView->Stop(); ideView->Navigate(L"about:blank"); }
   if (ideController) ideController->put_IsVisible(FALSE);
   ShowWindow(ideBrowserHost, SW_HIDE);
   ShowWindow(ideStatus, SW_HIDE);
   SetFocus(ideWindow);
   if (changing) Dora::notifyIDEInputFocus(false);
   if (action == "disable") {
    auto& app = Dora::Singleton<Dora::Application>::shared();
    app.closeIDEWebView();
    ideState("stopped");
    if (app.isWebIDEEnabled()) app.setIDEWebView("attach");
    return;
   }
   ideLayout(); ideCollapseMenu(); ideState(action == "stop" ? "stopped" : "hidden");
  };
  // Cancel Chromium's TSF composition BEFORE blur, which otherwise may commit it.
  // No remote debugging listener or browser kernel is needed for this API.
  if (ideView && changing) {
   auto failed = [serial, generation, action]() {
    if (serial != ideSwitchSerial || generation != ideGeneration) return;
    if (action == "disable") {
     Dora::notifyIDEInputFocus(false);
     auto& app = Dora::Singleton<Dora::Application>::shared();
     HWND parent = ideWindow;
     app.closeIDEWebView(); SetFocus(parent);
     ideState("stopped");
     if (app.isWebIDEEnabled()) app.setIDEWebView("attach");
     return;
    }
    ideVisible = true;
    ideLayout();
    ideState("failed", "Cannot cancel Web IDE composition; reload the IDE before switching.");
   };
   HRESULT result = ideView->CallDevToolsProtocolMethod(L"Input.imeSetComposition",
    LR"({"text":"","selectionStart":0,"selectionEnd":0})",
    Callback<ICoreWebView2CallDevToolsProtocolMethodCompletedHandler>([finish, failed](HRESULT result, LPCWSTR) -> HRESULT {
     // Closing the controller or uninitializing COM inside its completion
     // callback can tear down WebView2 while the Runtime is still on the stack.
     Dora::Singleton<Dora::Application>::shared().invokeInRender([finish, failed, result]() {
      if (SUCCEEDED(result)) finish(); else failed();
     });
     return S_OK;
    }).Get());
   if (FAILED(result)) failed();
   return;
  }
  finish(); return;
 }
 if (action == "show" || action == "reload") {
  if (!ideVisible) { ideResetHandleHover(); ideCancelNativeIME(); Dora::notifyIDEInputFocus(true); }
  ideSessionRequested = true; ideVisible = true;
  ShowWindow(ideWindow, SW_SHOW); SetForegroundWindow(ideWindow);
  if (ideController) {
   SetWindowPos(ideBrowserHost, HWND_BOTTOM, 0, 0, 0, 0, SWP_NOACTIVATE | SWP_NOMOVE | SWP_NOSIZE | SWP_SHOWWINDOW);
   ideController->put_IsVisible(TRUE);
   ideController->MoveFocus(COREWEBVIEW2_MOVE_FOCUS_REASON_PROGRAMMATIC);
  }
  if (ideView && (!ideLoaded || action == "reload")) { ideLoaded = true; ideView->Navigate(L"http://localhost:8866/"); }
  ideLayout(); ideCollapseMenu(); ideState("visible");
 }
}
bool ideLocalURL(const std::wstring& url) {
	return url == L"about:blank" || url == L"http://localhost:8866" || url.starts_with(L"http://localhost:8866/") || url.starts_with(L"blob:http://localhost:8866/");
}
void ideExternalURL(const std::wstring& url) {
	if (url.starts_with(L"https://") || url.starts_with(L"http://")) ShellExecuteW(ideWindow, L"open", url.c_str(), nullptr, nullptr, SW_SHOWNORMAL);
}
}
NS_DORA_BEGIN
void Application::pumpIDEWebViewEvents() {
	// Yield without consuming messages; the next SDL poll dispatches them.
	MsgWaitForMultipleObjectsEx(0, nullptr, 1, QS_ALLINPUT, MWMO_INPUTAVAILABLE);
}
void Application::closeIDEWebView() {
 idePendingRun.clear();
 ++ideSwitchSerial; ideToggleHeld = false;
	++ideGeneration;
	for (auto& task : ideDownloads) { task.args->put_Cancel(TRUE); task.deferral->Complete(); }
	ideDownloads.clear();
	if (ideController) ideController->Close();
	ideView.Reset(); ideController.Reset();
	if (ideWindow) {
  KillTimer(ideWindow, ideMenuTimer);
  if (ideOriginalProc) SetWindowLongPtrW(ideWindow, GWLP_WNDPROC, reinterpret_cast<LONG_PTR>(ideOriginalProc));
  if (ideRestoreClipChildren) {
   SetWindowLongPtrW(ideWindow, GWL_STYLE, GetWindowLongPtrW(ideWindow, GWL_STYLE) | WS_CLIPCHILDREN);
   ideRestoreClipChildren = false;
  }
 }
 if (ideHandle) DestroyWindow(ideHandle);
 if (ideMenu) DestroyWindow(ideMenu);
 if (ideStatus) DestroyWindow(ideStatus);
 if (ideBrowserHost) DestroyWindow(ideBrowserHost);
 ideBrowserHost = nullptr;
 ideHandle = ideMenu = ideStatus = nullptr; ideOriginalProc = nullptr; ideVisible = false;
 if (ideGraphicsToken) { Gdiplus::GdiplusShutdown(ideGraphicsToken); ideGraphicsToken = 0; }
	setIDEWebViewVisible(false);
	if (ideFont) DeleteObject(ideFont);
	ideFont = nullptr;
	ideWindow = nullptr; ideStarting = false; ideLoaded = false; ideSessionRequested = false;
	if (ideCOM) { CoUninitialize(); ideCOM = false; }
}
void Application::setIDEWebView(const std::string& requestedAction) {
 if (requestedAction == "disable") {
  if (ideVisible) ideAction("disable"); else { closeIDEWebView(); ideState("stopped"); }
  return;
 }
 if (!isWebIDEEnabled()) return;
 const std::string action = requestedAction == "toggle" ? (ideVisible ? "hide" : "show") : requestedAction;
	if (action != "attach" && action != "show" && action != "reload") { ideAction(action); return; }
	if (!ideWindow) {
		if (FAILED(CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED))) { ideState("failed", "Cannot initialize Web IDE on the window STA thread"); return; }
		ideCOM = true;
		ideWindow = static_cast<HWND>(SDL_GetPointerProperty(SDL_GetWindowProperties(_sdlWindow), SDL_PROP_WINDOW_WIN32_HWND_POINTER, nullptr));
		if (!ideWindow) {
			closeIDEWebView();
			return;
		}
		if (bgfx::getRendererType() == bgfx::RendererType::OpenGL) {
			const auto style = GetWindowLongPtrW(ideWindow, GWL_STYLE);
			// WGL must update the parent drawable even while WebView2 covers it.
			if (style & WS_CLIPCHILDREN) {
				ideRestoreClipChildren = SetWindowLongPtrW(ideWindow, GWL_STYLE, style & ~WS_CLIPCHILDREN) != 0;
			}
		}
  ideOriginalProc = reinterpret_cast<WNDPROC>(SetWindowLongPtrW(ideWindow, GWLP_WNDPROC, reinterpret_cast<LONG_PTR>(ideWindowProc)));
  // Keep WebView2's HWNDs in their own subtree so changes to their z-order
  // cannot put a browser window above Dora's native switching controls.
  ideBrowserHost = CreateWindowExW(0, L"STATIC", nullptr, WS_CHILD | WS_CLIPCHILDREN | WS_CLIPSIBLINGS,
   0, 0, 0, 0, ideWindow, nullptr, GetModuleHandleW(nullptr), nullptr);
  if (!ideBrowserHost) {
   const DWORD error = GetLastError();
   closeIDEWebView();
   ideState("failed", "Cannot create Web IDE browser host: " + std::to_string(error));
   return;
  }
  Gdiplus::GdiplusStartupInput graphicsInput;
  if (Gdiplus::GdiplusStartup(&ideGraphicsToken, &graphicsInput, nullptr) != Gdiplus::Ok) {
   closeIDEWebView();
   ideState("failed", "Cannot initialize Web IDE switching controls");
   return;
  }
  WNDCLASSW type{}; type.lpfnWndProc = ideOverlayProc; type.hInstance = GetModuleHandleW(nullptr);
  type.hCursor = LoadCursor(nullptr, IDC_HAND); type.lpszClassName = L"DoraWebIDESidePane";
  RegisterClassW(&type);
  ideHandle = CreateWindowExW(WS_EX_LAYERED | WS_EX_NOACTIVATE, type.lpszClassName, L"IDE", WS_CHILD | WS_VISIBLE,
   0, 0, ideHandleWidth, ideHandleHeight, ideWindow, nullptr, type.hInstance, nullptr);
  DWORD overlayError = ideHandle ? ERROR_SUCCESS : GetLastError();
  ideMenu = CreateWindowExW(WS_EX_LAYERED | WS_EX_NOACTIVATE, type.lpszClassName, L"IDE Menu", WS_CHILD,
   0, 0, ideMenuWidth, ideMenuHeight, ideWindow, nullptr, type.hInstance, nullptr);
  if (!ideMenu && !overlayError) overlayError = GetLastError();
  if (!ideHandle || !ideMenu) {
   closeIDEWebView();
   ideState("failed", "Cannot create Web IDE switching controls: " + std::to_string(overlayError));
   return;
  }
  ideHandleHovered = ideHandlePressed = false;
  ideStatus = CreateWindowW(L"STATIC",L"",WS_CHILD,24,12,400,32,ideWindow,nullptr,type.hInstance,nullptr);
  ideLayout();
 }
	if (action == "attach") return;
	ideAction(action);
	if (ideView || ideStarting) return;
	ideStarting = true;
	const uint64_t generation = ++ideGeneration;
	auto options = Microsoft::WRL::Make<CoreWebView2EnvironmentOptions>();
	options->put_ReleaseChannels(COREWEBVIEW2_RELEASE_CHANNELS_STABLE);
	const auto profile = (std::filesystem::u8path(SharedContent.getAppPath()) / ".ide-webview2").wstring();
	const HRESULT started = CreateCoreWebView2EnvironmentWithOptions(nullptr, profile.c_str(), options.Get(),
		Callback<ICoreWebView2CreateCoreWebView2EnvironmentCompletedHandler>([generation](HRESULT result, ICoreWebView2Environment* environment) -> HRESULT {
			if (generation != ideGeneration) return S_OK;
			if (FAILED(result) || !environment) { ideStarting = false; ideState("failed", "Cannot start the installed WebView2 Runtime. Install Evergreen Runtime or use an external browser."); return S_OK; }
			const HRESULT creating = environment->CreateCoreWebView2Controller(ideBrowserHost,
				Callback<ICoreWebView2CreateCoreWebView2ControllerCompletedHandler>([generation](HRESULT result, ICoreWebView2Controller* controller) -> HRESULT {
					if (generation != ideGeneration) { if (controller) controller->Close(); return S_OK; }
					ideStarting = false;
					if (FAILED(result) || !controller) { ideState("failed", "Cannot create Web IDE WebView2 controller"); return S_OK; }
					ideController = controller;
					if (FAILED(controller->get_CoreWebView2(&ideView)) || !ideView) { ideState("failed", "Cannot obtain Web IDE WebView2"); return S_OK; }
					ComPtr<ICoreWebView2Settings> settings;
					if (SUCCEEDED(ideView->get_Settings(&settings)) && settings) {
						ComPtr<ICoreWebView2Settings3> keys;
						if (SUCCEEDED(settings.As(&keys))) keys->put_AreBrowserAcceleratorKeysEnabled(FALSE);
					}
					ideLayout();
					EventRegistrationToken token;
                    ideView->add_WebMessageReceived(Callback<ICoreWebView2WebMessageReceivedEventHandler>([generation](ICoreWebView2*, ICoreWebView2WebMessageReceivedEventArgs* args) -> HRESULT {
                     LPWSTR source = nullptr, value = nullptr;
                     args->get_Source(&source); args->TryGetWebMessageAsString(&value);
                     std::wstring url = source ? source : L"", message = value ? value : L"";
                     CoTaskMemFree(source); CoTaskMemFree(value);
                     if (generation != ideGeneration || !url.starts_with(L"http://localhost:8866/")) return S_OK;
                     const std::wstring prefix = L"dora-ide-run:";
                     if (!message.starts_with(prefix)) return S_OK;
                     auto separator = message.find(L':', prefix.size());
                     if (separator == std::wstring::npos || separator + 1 == message.size()) return S_OK;
                     auto action = message.substr(prefix.size(), separator - prefix.size()), id = message.substr(separator + 1);
                     if (action == L"start") { idePendingRun = ideVisible ? id : L""; return S_OK; }
                     if (id != idePendingRun) return S_OK;
                     if (action == L"cancel") { idePendingRun.clear(); return S_OK; }
                     if (action == L"success") {
                      const auto serial = ideSwitchSerial;
                      Dora::Singleton<Dora::Application>::shared().invokeInRender([generation, serial, id]() {
                       if (generation == ideGeneration && serial == ideSwitchSerial && id == idePendingRun && ideVisible
                        && Dora::Singleton<Dora::Application>::shared().isWebIDEEnabled()) ideAction("hide");
                      });
                     }
                     return S_OK;
                    }).Get(), &token);
					ideView->add_NavigationStarting(Callback<ICoreWebView2NavigationStartingEventHandler>([generation](ICoreWebView2*, ICoreWebView2NavigationStartingEventArgs* args) -> HRESULT {
						if (generation != ideGeneration) { args->put_Cancel(TRUE); return S_OK; }
						LPWSTR uri = nullptr; args->get_Uri(&uri); std::wstring url = uri ? uri : L""; CoTaskMemFree(uri);
						if (!ideLocalURL(url)) { args->put_Cancel(TRUE); ideExternalURL(url); }
                        else idePendingRun.clear();
						return S_OK;
					}).Get(), &token);
					ideView->add_NewWindowRequested(Callback<ICoreWebView2NewWindowRequestedEventHandler>([generation](ICoreWebView2*, ICoreWebView2NewWindowRequestedEventArgs* args) -> HRESULT {
						args->put_Handled(TRUE);
						if (generation != ideGeneration) return S_OK;
						LPWSTR uri = nullptr; args->get_Uri(&uri); std::wstring url = uri ? uri : L""; CoTaskMemFree(uri);
						if (ideLocalURL(url)) ideView->Navigate(url.c_str()); else ideExternalURL(url); return S_OK;
					}).Get(), &token);
					ideView->add_ProcessFailed(Callback<ICoreWebView2ProcessFailedEventHandler>([generation](ICoreWebView2*, ICoreWebView2ProcessFailedEventArgs* args) -> HRESULT {
						if (generation == ideGeneration) {
							ideLoaded = false; ideState("failed", "Web IDE process failed; reload to reconnect.");
							COREWEBVIEW2_PROCESS_FAILED_KIND kind;
							if (SUCCEEDED(args->get_ProcessFailedKind(&kind)) && kind == COREWEBVIEW2_PROCESS_FAILED_KIND_BROWSER_PROCESS_EXITED) {
								ideResetGeneration = generation; PostMessageW(ideWindow, ideResetMessage, 0, 0);
							}
						}
						return S_OK;
					}).Get(), &token);
					ideController->add_AcceleratorKeyPressed(Callback<ICoreWebView2AcceleratorKeyPressedEventHandler>([generation](ICoreWebView2Controller*, ICoreWebView2AcceleratorKeyPressedEventArgs* args) -> HRESULT {
						if (generation != ideGeneration) return S_OK;
						COREWEBVIEW2_KEY_EVENT_KIND kind; UINT key;
						args->get_KeyEventKind(&kind); args->get_VirtualKey(&key);
                        const bool down = kind == COREWEBVIEW2_KEY_EVENT_KIND_KEY_DOWN || kind == COREWEBVIEW2_KEY_EVENT_KIND_SYSTEM_KEY_DOWN;
                        COREWEBVIEW2_PHYSICAL_KEY_STATUS status{}; args->get_PhysicalKeyStatus(&status);
                        if (ideToggleKey(key, down, status.WasKeyDown != 0)) { args->put_Handled(TRUE); return S_OK; }
						if ((kind == COREWEBVIEW2_KEY_EVENT_KIND_KEY_DOWN || kind == COREWEBVIEW2_KEY_EVENT_KIND_SYSTEM_KEY_DOWN) && (GetKeyState(VK_CONTROL) & 0x8000) && !(GetKeyState(VK_MENU) & 0x8000)) {
							const bool shift = (GetKeyState(VK_SHIFT) & 0x8000) != 0;
							if (shift && key == 'L' && !status.WasKeyDown) { args->put_Handled(TRUE); PostMessageW(ideWindow, WM_COMMAND, 103, 0); }
						}
						return S_OK;
					}).Get(), &token);
					ComPtr<ICoreWebView2_4> downloads;
					if (SUCCEEDED(ideView.As(&downloads))) downloads->add_DownloadStarting(Callback<ICoreWebView2DownloadStartingEventHandler>([generation](ICoreWebView2*, ICoreWebView2DownloadStartingEventArgs* args) -> HRESULT {
						if (generation != ideGeneration) { args->put_Cancel(TRUE); return S_OK; }
						IDEDownload task; task.args = args; args->GetDeferral(&task.deferral);
						if (task.deferral) { ideDownloads.push_back(std::move(task)); PostMessageW(ideWindow, ideDownloadMessage, 0, 0); }
						return S_OK;
					}).Get(), &token);
					// Native browser child HWND owns text/IME input. Only host window
					// commands are intercepted; editing/save/run shortcuts reach the IDE.
					if (ideSessionRequested) {
						ideLoaded = true;
						ideView->Navigate(L"http://localhost:8866/");
					}
					if (ideVisible) ideAction("show");
					return S_OK;
				}).Get());
			if (FAILED(creating)) { ideStarting = false; ideState("failed", "Cannot create Web IDE controller"); }
			return S_OK;
		}).Get());
	if (FAILED(started)) { ideStarting = false; ideState("failed", "Cannot initialize installed WebView2 Runtime"); }
}
NS_DORA_END
#elif BX_PLATFORM_WINDOWS
#include "Basic/Application.h"

NS_DORA_BEGIN
void Application::closeCompilerWebView() { }
void Application::setCompilerWebView(const std::string&, bool enabled) {
	WarnIf(enabled, "WebView2 integration is unavailable in MinGW builds");
}
void Application::pumpIDEWebViewEvents() { }
void Application::closeIDEWebView() {
	setIDEWebViewVisible(false);
}
void Application::setIDEWebView(const std::string&) {
	Warn("WebView2 integration is unavailable in MinGW builds");
}
NS_DORA_END
#endif
