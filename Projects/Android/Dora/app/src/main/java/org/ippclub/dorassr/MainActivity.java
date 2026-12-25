package org.ippclub.dorassr;

import org.libsdl.app.DoraSDLActivity;
import org.libsdl.app.SDLActivity;

import android.Manifest;
import android.app.DownloadManager;
import android.animation.ValueAnimator;
import android.content.ActivityNotFoundException;
import android.content.BroadcastReceiver;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.PackageManager;
import android.content.res.ColorStateList;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Insets;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.RippleDrawable;
import android.media.AudioManager;
import android.media.MediaScannerConnection;
import android.net.Uri;
import android.os.Bundle;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.provider.MediaStore;
import android.provider.OpenableColumns;
import android.database.Cursor;
import android.provider.Settings;
import android.os.Build;
import android.text.TextUtils;
import android.util.Base64;
import android.util.Log;
import android.util.TypedValue;
import android.view.DisplayCutout;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.inputmethod.InputConnection;
import android.view.inputmethod.InputMethodManager;
import android.view.inputmethod.EditorInfo;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.view.WindowManager;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.webkit.ConsoleMessage;
import android.webkit.CookieManager;
import android.webkit.JavascriptInterface;
import android.webkit.PermissionRequest;
import android.webkit.WebChromeClient;
import android.webkit.ValueCallback;
import android.webkit.WebResourceError;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.URLUtil;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.RelativeLayout;
import android.widget.TextView;
import android.widget.Toast;

import androidx.core.content.FileProvider;
import androidx.annotation.Keep;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.InputStream;
import java.io.FileInputStream;
import java.util.concurrent.Executors;
import java.util.concurrent.ExecutorService;
import android.content.ClipData;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.net.URL;
import javax.net.ssl.HttpsURLConnection;

import org.json.JSONObject;

import wa.Wa;

public class MainActivity extends DoraSDLActivity {
	private static final String TAG = "DoraWebIDE";
	private static final String WEB_IDE_URL = "http://127.0.0.1:8866";
	private static final long SIDE_PANEL_AUTO_HIDE_MS = 3500L;
	private static final int REQUEST_FILE_CHOOSER = 2001;
	private static final int REQUEST_GAME_FILE = 2002;
	private static final int REQUEST_SAVE_GAME = 2003;
	private static final int REQUEST_IDE_MICROPHONE = 2004;
	private static final long MAX_GAME_BYTES = 256L * 1024 * 1024;
	private static final Map<Long, HttpsURLConnection> remixVoiceUploads = new ConcurrentHashMap<>();
	@Keep
	private static native boolean nativeRemixVoiceUploadCancelled(long requestId);

	@Keep
	private static byte[] postRemixVoice(long requestId, String authorization, String contentType, byte[] body) {
		HttpsURLConnection connection = null;
		try {
			connection = (HttpsURLConnection) new URL("https://api.deepseek.com/v1/tools/asr").openConnection();
			remixVoiceUploads.put(requestId, connection);
			if (nativeRemixVoiceUploadCancelled(requestId)) return null;
			connection.setInstanceFollowRedirects(false);
			connection.setUseCaches(false);
			connection.setConnectTimeout(15_000);
			connection.setReadTimeout(45_000);
			connection.setRequestMethod("POST");
			connection.setRequestProperty("Authorization", authorization);
			connection.setRequestProperty("Content-Type", contentType);
			connection.setFixedLengthStreamingMode(body.length);
			connection.setDoOutput(true);
			try (OutputStream output = connection.getOutputStream()) { output.write(body); }
			int status = connection.getResponseCode();
			if (status != 200) {
				Log.i(TAG, "DeepSeek Remix transcription failed: HTTP status " + status);
				return null;
			}
			try (InputStream input = connection.getInputStream()) {
				ByteArrayOutputStream response = new ByteArrayOutputStream();
				byte[] buffer = new byte[4096];
				for (int read; (read = input.read(buffer)) != -1;) {
					if (response.size() + read > 256 * 1024 || nativeRemixVoiceUploadCancelled(requestId)) return null;
					response.write(buffer, 0, read);
				}
				return response.toByteArray();
			}
		} catch (IOException error) {
			if (!nativeRemixVoiceUploadCancelled(requestId)) {
				Log.i(TAG, "DeepSeek Remix transcription failed: " + error.getClass().getSimpleName());
			}
			return null;
		} finally {
			remixVoiceUploads.remove(requestId);
			if (connection != null) connection.disconnect();
		}
	}

	@Keep
	private static void cancelRemixVoiceUpload(long requestId) {
		HttpsURLConnection connection = remixVoiceUploads.get(requestId);
		if (connection != null) connection.disconnect();
	}

	private static final ExecutorService gameFileWorker = Executors.newSingleThreadExecutor();
	private static native void nativeReceiveFile(String path, boolean picked);
	private static native boolean nativeOpenProjectLink(String link);
	private String pendingGameExport;
	private GameExportDialog gameApkExport;

	private static native void nativeSetPath(String path);
	private static native void nativeSetScreenDensity(float density);
	private static native void nativeSetSafeAreaInsets(int left, int top, int right, int bottom);
	private static native String nativeGetInstallFile();
	private static native void nativeIDEInputFocus(boolean ideFocused);
	private static native void nativeIDEState(String state, String message);
	private static native void nativeSetMainActivityClass(Class<?> cls);
	private IdeHandleButton sideHandleButton;
	private LinearLayout sideMenu;
	private FrameLayout ideContainer;
	private WebView ideWebView;
	private PermissionRequest pendingIdeMicrophoneRequest;
	private boolean requestingIdeMicrophone;
	private WebView compilerWebView;
	private String compilerWebViewPath;
	private TextView ideStatusView;
	private String pendingIdeRun;
	private boolean ideLoaded = false;
	private boolean ideVisible = false;
	private boolean ideRequestedVisible = false;
	private final java.util.ArrayDeque<Runnable> ideInputActions = new java.util.ArrayDeque<>();
	private boolean ideToggleHeld = false;
	private boolean ideEnabled = false;
	private boolean sideMenuExpanded = false;
	private float ideHandleRatio = 0.5f;
	private ValueCallback<Uri[]> fileChooserCallback;
	private final Map<String, String> pendingBlobFileNames = new HashMap<>();
	private final Map<Long, String> pendingDownloadNames = new HashMap<>();
	private final BroadcastReceiver downloadCompleteReceiver = new BroadcastReceiver() {
		@Override
		public void onReceive(Context context, Intent intent) {
			if (intent == null || !DownloadManager.ACTION_DOWNLOAD_COMPLETE.equals(intent.getAction())) {
				return;
			}
			long downloadId = intent.getLongExtra(DownloadManager.EXTRA_DOWNLOAD_ID, -1L);
			String fileName = pendingDownloadNames.remove(downloadId);
			if (fileName != null) {
				showToast("Downloaded " + fileName);
			}
		}
	};
	private final Handler uiHandler = new Handler(Looper.getMainLooper());
	private final Runnable autoHideSideMenu = this::collapseSideMenu;
	private Vibrator vibrator;
	private static final class WaSupport {
		static final boolean AVAILABLE = load();

		private static boolean load() {
			try {
				Wa.touch();
				return true;
			} catch (LinkageError error) {
				// Standalone games can run Wasm without the developer tool library.
				return false;
			}
		}
	}

	public static String waBuild(String path) {
		return WaSupport.AVAILABLE ? Wa.waBuild(path) : "Wa compilation is unavailable. Build the project in Dora before exporting.";
	}

	public static String waFormat(String path) {
		return WaSupport.AVAILABLE ? Wa.waFormat(path) : "";
	}

	public static long waGitStartClone(String url, String path, String branch, String token, long depth) {
		return WaSupport.AVAILABLE ? Wa.waGitStartClone(url, path, branch, token, depth) : 0;
	}

	public static long waGitStartPull(String path, String branch, String token, boolean force) {
		return WaSupport.AVAILABLE ? Wa.waGitStartPull(path, branch, token, force) : 0;
	}

	public static long waGitRun(String repoPath, String command, String optionsJSON) {
		return WaSupport.AVAILABLE ? Wa.waGitRun(repoPath, command, optionsJSON) : 0;
	}

	public static String waGitPoll(long jobId) {
		return WaSupport.AVAILABLE ? Wa.waGitPoll(jobId) : "{\"state\":\"error\",\"error\":\"Git is unavailable in this build\"}";
	}

	public static boolean waGitCancel(long jobId) {
		return WaSupport.AVAILABLE && Wa.waGitCancel(jobId);
	}

	public static boolean waGitDispose(long jobId) {
		return WaSupport.AVAILABLE && Wa.waGitDispose(jobId);
	}
	@Override
	protected void onCreate(final Bundle savedInstanceState) {
		Intent launchIntent = getIntent();
		// SDL treats the data URI's path as a dropped file during onCreate.
		// Project links belong to the import queue, not the ZIP/file inbox.
		if (launchIntent != null && Intent.ACTION_VIEW.equals(launchIntent.getAction())
			&& launchIntent.getData() != null && "dora-ssr".equals(launchIntent.getData().getScheme())) {
			setIntent(new Intent(this, MainActivity.class));
		}
		super.onCreate(savedInstanceState);
		// SDL reports loading or JNI version failures with its own dialog.
		if (mBrokenLibraries) return;
		vibrator = (Vibrator) getSystemService(Context.VIBRATOR_SERVICE);
		configureEdgeToEdgeWindow();
		IntentFilter downloadFilter = new IntentFilter(DownloadManager.ACTION_DOWNLOAD_COMPLETE);
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
			registerReceiver(downloadCompleteReceiver, downloadFilter, Context.RECEIVER_NOT_EXPORTED);
		} else {
			registerReceiver(downloadCompleteReceiver, downloadFilter);
		}
		MainActivity.nativeSetPath(this.getApplicationInfo().sourceDir);
		MainActivity.nativeSetScreenDensity(this.getResources().getDisplayMetrics().density);
		MainActivity.nativeSetMainActivityClass(MainActivity.class);
		hideSystemUI();
		receiveGameIntent(launchIntent);
	}

	@Override
	protected void onNewIntent(Intent intent) {
		super.onNewIntent(intent);
		setIntent(intent);
		receiveGameIntent(intent);
	}

	private void receiveGameIntent(Intent intent) {
		if (intent == null) return;
		Uri uri = null;
		if (Intent.ACTION_VIEW.equals(intent.getAction())) uri = intent.getData();
		else if (Intent.ACTION_SEND.equals(intent.getAction())) uri = intent.getParcelableExtra(Intent.EXTRA_STREAM);
		if (uri != null && Intent.ACTION_VIEW.equals(intent.getAction()) && "dora-ssr".equals(uri.getScheme())) {
			// Queue the original encoded URI: the shared native parser validates
			// and decodes it once, including during SDL's cold startup.
			if (!nativeOpenProjectLink(uri.toString())) {
				showToast(gameText("无法打开此项目链接", "Could not open this project link"));
			}
			// New clicks still arrive through onNewIntent; recreation must not
			// replay this delivery and unexpectedly restart the running program.
			setIntent(new Intent(this, MainActivity.class));
			return;
		}
		if (uri != null && ("content".equals(uri.getScheme()) || "file".equals(uri.getScheme()))) {
			copyGameFile(uri, false);
			// Do not replay the original delivery after activity recreation.
			setIntent(new Intent(this, MainActivity.class));
		}
	}

	private String gameText(String zh, String en) {
		return Locale.getDefault().getLanguage().equals("zh") ? zh : en;
	}

	private void copyGameFile(Uri uri, boolean picked) {
		gameFileWorker.execute(() -> {
			File target = null;
			try {
				File directory = new File(getCacheDir(), "game-inbox");
				if (!directory.isDirectory() && !directory.mkdirs()) throw new IOException("inbox");
				File[] oldDeliveries = directory.listFiles();
				if (oldDeliveries != null) for (File old : oldDeliveries) {
					if (old.lastModified() < System.currentTimeMillis() - 7L * 86400000L) {
						File[] children = old.listFiles();
						if (children != null) for (File child : children) child.delete();
						old.delete();
					}
				}
				String name = uri.getLastPathSegment();
				try (Cursor cursor = getContentResolver().query(uri, new String[] {OpenableColumns.DISPLAY_NAME}, null, null, null)) {
					if (cursor != null && cursor.moveToFirst()) name = cursor.getString(0);
				} catch (Exception ignored) { /* A provider may not expose a display name. */ }
				if (name == null || name.isEmpty()) name = "Game.zip";
				name = name.replaceAll("[\\\\/:*?\"<>|\\p{Cntrl}]", "_");
				File delivery = new File(directory, java.util.UUID.randomUUID().toString());
				if (!delivery.mkdir()) throw new IOException("delivery");
				target = new File(delivery, name);
				try (InputStream input = getContentResolver().openInputStream(uri);
					 OutputStream output = new FileOutputStream(target)) {
					if (input == null) throw new IOException("empty input");
					byte[] buffer = new byte[65536];
					long total = 0;
					int count;
					while ((count = input.read(buffer)) != -1) {
						total += count;
						if (total > MAX_GAME_BYTES) throw new IOException("package too large");
						output.write(buffer, 0, count);
					}
				}
				nativeReceiveFile(target.getAbsolutePath(), picked);
			} catch (Exception error) {
				if (target != null) target.delete();
				if (picked) nativeReceiveFile("", true);
				showToast(gameText("无法读取作品包（最大 256 MB）", "Could not read game package (maximum 256 MB)"));
			}
		});
	}

	@Keep
	public void pickGameFile(String unused) {
		runOnUiThread(() -> {
			try {
				Intent intent = new Intent(Intent.ACTION_OPEN_DOCUMENT);
				intent.addCategory(Intent.CATEGORY_OPENABLE);
				intent.setType("application/zip");
				intent.putExtra(Intent.EXTRA_MIME_TYPES, new String[] {"application/zip", "application/x-zip-compressed", "application/octet-stream"});
				startActivityForResult(intent, REQUEST_GAME_FILE);
			} catch (ActivityNotFoundException error) {
				nativeReceiveFile("", true);
				showToast(gameText("无法打开文件选择器", "Could not open file picker"));
			}
		});
	}

	@Keep
	public boolean hasGameApkTemplate(boolean needsGodot) {
		String[] splits = getApplicationInfo().splitSourceDirs;
		if (splits != null && splits.length > 0) return false;
		try {
			return GameApk.isTemplateAvailable(new File(getApplicationInfo().sourceDir), needsGodot);
		} catch (IOException error) {
			return false;
		}
	}

	@Keep // Called by name from the native Android export bridge.
	public void exportGameApk(String path, String id, String title, boolean needsGodot) {
		runOnUiThread(() -> {
			if (gameApkExport == null) gameApkExport = new GameExportDialog(this, gameFileWorker);
			gameApkExport.open(path, id, title, needsGodot);
		});
	}

	private static String gameFileMimeType(String path) {
		if (path.endsWith(".apk")) return "application/vnd.android.package-archive";
		if (path.endsWith(".p12")) return "application/x-pkcs12";
		return "application/zip";
	}

	@Keep
	public void shareGameFile(String path) {
		runOnUiThread(() -> {
			try {
				Uri uri = FileProvider.getUriForFile(this, getPackageName() + ".FileProvider", new File(path));
				Intent intent = new Intent(Intent.ACTION_SEND);
				intent.setType(gameFileMimeType(path));
				intent.putExtra(Intent.EXTRA_STREAM, uri);
				intent.setClipData(ClipData.newRawUri("Game package", uri));
				intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
				startActivity(Intent.createChooser(intent, gameText("分享作品", "Share game")));
			} catch (Exception error) {
				showToast(gameText("无法打开分享面板，请尝试保存作品包", "Could not share; try saving the package"));
			}
		});
	}

	@Keep
	public void saveGameFile(String path) {
		saveGameFile(path, new File(path).getName());
	}

	void saveGameFile(String path, String filename) {
		runOnUiThread(() -> {
			if (pendingGameExport != null) return;
			try {
				pendingGameExport = path;
				Intent intent = new Intent(Intent.ACTION_CREATE_DOCUMENT);
				intent.addCategory(Intent.CATEGORY_OPENABLE);
				intent.setType(gameFileMimeType(path));
				intent.putExtra(Intent.EXTRA_TITLE, filename);
				startActivityForResult(intent, REQUEST_SAVE_GAME);
			} catch (ActivityNotFoundException error) {
				pendingGameExport = null;
				showToast(gameText("无法打开保存面板", "Could not open save dialog"));
			}
		});
	}

	private void configureEdgeToEdgeWindow() {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
			WindowManager.LayoutParams attributes = getWindow().getAttributes();
			attributes.layoutInDisplayCutoutMode =
				WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
			getWindow().setAttributes(attributes);
		}
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
			getWindow().setDecorFitsSystemWindows(false);
		} else {
			getWindow().addFlags(WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS);
		}
		View decorView = getWindow().getDecorView();
		decorView.setOnApplyWindowInsetsListener((view, windowInsets) -> {
			updateSafeArea(view, windowInsets);
			return windowInsets;
		});
		// Insets can arrive before SurfaceView has its new bounds during rotation.
		if (mSurface != null) {
			mSurface.addOnLayoutChangeListener((view, l, t, r, b, oldL, oldT, oldR, oldB) -> {
				WindowInsets insets = decorView.getRootWindowInsets();
				if (insets != null) updateSafeArea(decorView, insets);
			});
		}
		decorView.requestApplyInsets();
	}

	private void updateSafeArea(View decor, WindowInsets insets) {
		if (mSurface == null || mSurface.getWidth() <= 0 || mSurface.getHeight() <= 0) return;
		int left, top, right, bottom;
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
			// The pull-down gesture survives immersive mode even when the status
			// bar is hidden. Only reserve the bottom gesture for the Home handle.
			Insets bars = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
			left = bars.left;
			top = bars.top;
			right = bars.right;
			bottom = Math.max(bars.bottom, insets.getInsets(WindowInsets.Type.mandatorySystemGestures()).bottom);
		} else {
			left = insets.getSystemWindowInsetLeft();
			top = insets.getSystemWindowInsetTop();
			right = insets.getSystemWindowInsetRight();
			// On API 28–29 the legacy bottom inset may also include the IME.
			bottom = Math.min(insets.getSystemWindowInsetBottom(), insets.getStableInsetBottom());
			if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
				bottom = Math.max(bottom, insets.getMandatorySystemGestureInsets().bottom);
			}
		}
		DisplayCutout cutout = insets.getDisplayCutout();
		if (cutout != null) {
			left = Math.max(left, cutout.getSafeInsetLeft());
			top = Math.max(top, cutout.getSafeInsetTop());
			right = Math.max(right, cutout.getSafeInsetRight());
			bottom = Math.max(bottom, cutout.getSafeInsetBottom());
		}
		// The insets already use the current window orientation. Subtract any
		// space the system has left outside the actual SDL drawing surface.
		int[] origin = new int[2];
		mSurface.getLocationInWindow(origin);
		int width = mSurface.getWidth(), height = mSurface.getHeight();
		left = Math.max(0, left - Math.max(0, origin[0]));
		top = Math.max(0, top - Math.max(0, origin[1]));
		right = Math.max(0, right - Math.max(0, decor.getWidth() - origin[0] - width));
		bottom = Math.max(0, bottom - Math.max(0, decor.getHeight() - origin[1] - height));
		nativeSetSafeAreaInsets(left, top, right, bottom);
	}

	@Keep
	public boolean isReducedMotion() {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
			return !ValueAnimator.areAnimatorsEnabled();
		}
		return Settings.Global.getFloat(
			getContentResolver(), Settings.Global.ANIMATOR_DURATION_SCALE, 1.0f) == 0.0f;
	}

	@Keep
	public void setAppWebView(String path, boolean visible) {
		runOnUiThread(() -> {
			if (path.startsWith("/ide/")) {
				if (path.equals("/ide/enable")) { setIdeEnabled(visible); return; }
				if (!ideEnabled) return;
				switch (path.substring(5)) {
					case "toggle": toggleIde(); break;
					case "show": showIde(); collapseSideMenu(); break;
					case "hide": showEngine(); collapseSideMenu(); break;
					case "stop": stopIdeSession(); collapseSideMenu(); break;
					case "reload": reloadIde(); collapseSideMenu(); break;
				}
				return;
			}
			if (!"/compiler.html".equals(path)) {
				Log.w(TAG, "ignored unsupported AppWebView path: " + path);
				return;
			}
			if (!visible) {
				if (path.equals(compilerWebViewPath)) {
					destroyCompilerWebView();
				}
				return;
			}
			if (compilerWebView != null && path.equals(compilerWebViewPath)) {
				return;
			}
			destroyCompilerWebView();
			View content = SDLActivity.getContentView();
			if (!(content instanceof RelativeLayout)) {
				Log.e(TAG, "failed to attach compiler WebView: SDL content is not a RelativeLayout");
				return;
			}
			WebView webView = new WebView(this);
			WebSettings settings = webView.getSettings();
			settings.setJavaScriptEnabled(true);
			settings.setDomStorageEnabled(true);
			settings.setAllowFileAccess(false);
			settings.setAllowContentAccess(false);
			webView.setBackgroundColor(Color.TRANSPARENT);
			webView.setAlpha(0.0f);
			webView.setClickable(false);
			webView.setFocusable(false);
			webView.setFocusableInTouchMode(false);
			webView.setWebChromeClient(new WebChromeClient() {
				@Override
				public boolean onConsoleMessage(ConsoleMessage consoleMessage) {
					Log.d(TAG, "compiler: " + consoleMessage.message()
						+ " @" + consoleMessage.lineNumber());
					return true;
				}
			});
			webView.setWebViewClient(new WebViewClient() {
				private boolean isCompilerUrl(String url) {
					return url != null && (url.equals(WEB_IDE_URL + "/compiler.html")
						|| url.startsWith(WEB_IDE_URL + "/compiler/"));
				}

				@Override
				public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
					return !isCompilerUrl(request.getUrl().toString());
				}

				@Override
				@SuppressWarnings("deprecation")
				public boolean shouldOverrideUrlLoading(WebView view, String url) {
					return !isCompilerUrl(url);
				}

				@Override
				public void onPageFinished(WebView view, String url) {
					Log.d(TAG, "compiler page finished: " + url);
				}

				@Override
				public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
					Log.e(TAG, "compiler load failed: " + request.getUrl() + ": " + error);
				}
			});
			RelativeLayout.LayoutParams params = new RelativeLayout.LayoutParams(1, 1);
			params.addRule(RelativeLayout.ALIGN_PARENT_LEFT);
			params.addRule(RelativeLayout.ALIGN_PARENT_BOTTOM);
			((RelativeLayout) content).addView(webView, params);
			compilerWebView = webView;
			compilerWebViewPath = path;
			Log.d(TAG, "loading compiler WebView: " + WEB_IDE_URL + path);
			webView.loadUrl(WEB_IDE_URL + path);
		});
	}

	private void destroyCompilerWebView() {
		if (compilerWebView == null) {
			compilerWebViewPath = null;
			return;
		}
		Log.d(TAG, "destroying compiler WebView: " + compilerWebViewPath);
		compilerWebView.stopLoading();
		compilerWebView.loadUrl("about:blank");
		ViewParent parent = compilerWebView.getParent();
		if (parent instanceof ViewGroup) {
			((ViewGroup) parent).removeView(compilerWebView);
		}
		compilerWebView.destroy();
		compilerWebView = null;
		compilerWebViewPath = null;
	}

	@Override
	public void onWindowFocusChanged(boolean hasFocus) {
		super.onWindowFocusChanged(hasFocus);
		if (!hasFocus) ideToggleHeld = false;
		if (hasFocus) {
			hideSystemUI();
		}
	}

	@Override
	protected void onResume() {
		super.onResume();
		if (ideWebView != null) {
			ideWebView.onResume();
		}
		if (compilerWebView != null) {
			compilerWebView.onResume();
		}
		hideSystemUI();
	}

	@Override
	protected void onPause() {
		if (vibrator != null) {
			vibrator.cancel();
		}
		if (ideWebView != null) {
			ideWebView.onPause();
		}
		if (compilerWebView != null) {
			compilerWebView.onPause();
		}
		super.onPause();
	}

	@Override
	protected void onDestroy() {
		finishIdeMicrophoneRequest(false);
		if (vibrator != null) {
			vibrator.cancel();
		}
		if (ideWebView != null) {
			ideWebView.destroy();
			ideWebView = null;
		}
		destroyCompilerWebView();
		try {
			unregisterReceiver(downloadCompleteReceiver);
		} catch (IllegalArgumentException ignored) {
		}
		uiHandler.removeCallbacks(autoHideSideMenu);
		super.onDestroy();
	}

	@Keep
	public void vibrate(double seconds) {
		if (vibrator == null) {
			return;
		}
		long duration = (long) (seconds * 1000.0);
		if (duration <= 0) {
			return;
		}
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
			vibrator.vibrate(VibrationEffect.createOneShot(duration, VibrationEffect.DEFAULT_AMPLITUDE));
		} else {
			vibrator.vibrate(duration);
		}
	}

	@Keep
	public boolean hasBackgroundMusic() {
		AudioManager audioManager = (AudioManager) getSystemService(Context.AUDIO_SERVICE);
		return audioManager != null && audioManager.isMusicActive();
	}

	private void hideSystemUI() {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
			WindowInsetsController controller = getWindow().getInsetsController();
			if (controller != null) {
				controller.hide(WindowInsets.Type.systemBars());
				controller.setSystemBarsBehavior(
					WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE);
			}
			return;
		}
		View decorView = getWindow().getDecorView();
		decorView.setSystemUiVisibility(
			View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
				// Set the content to appear under the system bars so that the
				// content doesn't resize when the system bars hide and show.
				| View.SYSTEM_UI_FLAG_LAYOUT_STABLE
				| View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
				| View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
				// Hide the nav bar and status bar
				| View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
				| View.SYSTEM_UI_FLAG_FULLSCREEN);
	}

	private void setIdeEnabled(boolean enabled) {
		pendingIdeRun = null;
		ideEnabled = enabled;
		if (enabled) {
			if (ideContainer == null) installIdeSwitcher();
			return;
		}
		ideRequestedVisible = false;
		ideToggleHeld = false;
		if (sideHandleButton != null) sideHandleButton.setVisibility(View.GONE);
		collapseSideMenu();
		enqueueIdeInputAction(() -> {
			showEngineAfterCancel();
			if (fileChooserCallback != null) { fileChooserCallback.onReceiveValue(null); fileChooserCallback = null; }
			if (ideWebView != null) {
				ideWebView.setWebViewClient(null); ideWebView.setWebChromeClient(null);
				ideWebView.stopLoading(); ideWebView.destroy();
			}
			for (View view : new View[] {ideContainer, sideHandleButton, sideMenu}) {
				if (view != null && view.getParent() instanceof android.view.ViewGroup)
					((android.view.ViewGroup)view.getParent()).removeView(view);
			}
			ideContainer = null; ideWebView = null; ideStatusView = null;
			sideHandleButton = null; sideMenu = null;
			ideLoaded = false; sideMenuExpanded = false;
			nativeIDEState("stopped", "");
			if (ideEnabled) installIdeSwitcher();
		});
	}
	private void installIdeSwitcher() {
		View content = SDLActivity.getContentView();
		if (!(content instanceof RelativeLayout)) {
			return;
		}
		RelativeLayout root = (RelativeLayout) content;

		ideContainer = new FrameLayout(this);
		ideContainer.setVisibility(View.GONE);
		ideContainer.setBackgroundColor(0x0);
		RelativeLayout.LayoutParams containerParams = new RelativeLayout.LayoutParams(
			RelativeLayout.LayoutParams.MATCH_PARENT,
			RelativeLayout.LayoutParams.MATCH_PARENT);
		root.addView(ideContainer, containerParams);

		ideStatusView = new TextView(this);
		ideStatusView.setTextColor(Color.WHITE);
		ideStatusView.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
		ideStatusView.setPadding(dp(12), dp(8), dp(12), dp(8));
		ideStatusView.setBackgroundColor(0x66000000);
		ideStatusView.setText("Connecting to Web IDE...");
		FrameLayout.LayoutParams statusParams = new FrameLayout.LayoutParams(
			FrameLayout.LayoutParams.WRAP_CONTENT,
			FrameLayout.LayoutParams.WRAP_CONTENT);
		statusParams.topMargin = dp(12);
		statusParams.gravity = android.view.Gravity.TOP | android.view.Gravity.CENTER_HORIZONTAL;
		ideContainer.addView(ideStatusView, statusParams);

		sideMenu = new LinearLayout(this);
		sideMenu.setOrientation(LinearLayout.VERTICAL);
		sideMenu.setVisibility(View.INVISIBLE);
		sideMenu.setPadding(dp(5), dp(5), dp(5), dp(5));
		GradientDrawable menuBg = new GradientDrawable();
		menuBg.setColor(0xff232323);
		menuBg.setStroke(dp(1), 0xff424242);
		menuBg.setCornerRadius(dp(8));
		sideMenu.setBackground(menuBg);
		RelativeLayout.LayoutParams menuParams = new RelativeLayout.LayoutParams(
			dp(122), RelativeLayout.LayoutParams.WRAP_CONTENT);
		menuParams.addRule(RelativeLayout.ALIGN_PARENT_LEFT);
		menuParams.addRule(RelativeLayout.CENTER_VERTICAL);
		menuParams.leftMargin = dp(20);

		Button switchModeButton = makeOverlayButton(gameText("返回引擎", "Return to Engine"), true);
		switchModeButton.setOnClickListener(v -> toggleIde());
		sideMenu.addView(switchModeButton);

		Button reloadButton = makeOverlayButton(gameText("重载 IDE", "Reload IDE"), false);
		reloadButton.setOnClickListener(v -> {
			reloadIde();
			collapseSideMenu();
		});
		Button stopIdeButton = makeOverlayButton(gameText("关闭 IDE", "Close IDE"), false);
		stopIdeButton.setOnClickListener(v -> {
			stopIdeSession();
			collapseSideMenu();
		});
		for (Button button : new Button[] {reloadButton, stopIdeButton}) {
			LinearLayout.LayoutParams params = (LinearLayout.LayoutParams) button.getLayoutParams();
			params.topMargin = dp(2);
			sideMenu.addView(button);
		}

		sideHandleButton = new IdeHandleButton();
		sideHandleButton.setOnClickListener(v -> toggleSideMenu());
		RelativeLayout.LayoutParams buttonParams = new RelativeLayout.LayoutParams(dp(26), dp(44));
		buttonParams.addRule(RelativeLayout.ALIGN_PARENT_LEFT);
		buttonParams.addRule(RelativeLayout.CENTER_VERTICAL);
		View.OnLayoutChangeListener positionControls = (v, l, t, r, b, oldL, oldT, oldR, oldB) -> layoutIdeControls(root);
		sideHandleButton.addOnLayoutChangeListener(positionControls);
		sideMenu.addOnLayoutChangeListener(positionControls);
		root.addView(sideHandleButton, buttonParams);
		root.addView(sideMenu, menuParams);
		updateSideControls();
	}

	private void layoutIdeControls(ViewGroup root) {
		if (sideHandleButton == null || sideMenu == null) return;
		final int top = root.getPaddingTop();
		final int bottom = root.getHeight() - root.getPaddingBottom();
		final int travel = Math.max(0, bottom - top - sideHandleButton.getHeight());
		final int handleTop = top + Math.round(travel * ideHandleRatio);
		// SurfaceView computes its transparent region from layout bounds.
		// A translation can leave the touch target outside the drawn overlay.
		sideHandleButton.offsetTopAndBottom(handleTop - sideHandleButton.getTop());
		final int centeredTop = handleTop + (sideHandleButton.getHeight() - sideMenu.getHeight()) / 2;
		final int menuTop = Math.max(top, Math.min(centeredTop, bottom - sideMenu.getHeight()));
		sideMenu.offsetTopAndBottom(menuTop - sideMenu.getTop());
		root.requestTransparentRegion(sideHandleButton);
	}

	private void configureIdeWebView() {
		WebSettings settings = ideWebView.getSettings();
		settings.setJavaScriptEnabled(true);
		settings.setDomStorageEnabled(true);
		settings.setAllowFileAccess(true);
		settings.setAllowContentAccess(true);
		settings.setMediaPlaybackRequiresUserGesture(false);
		settings.setSupportZoom(false);
		settings.setBuiltInZoomControls(false);
		settings.setDisplayZoomControls(false);
		settings.setSupportMultipleWindows(true);
		ideWebView.addJavascriptInterface(new BlobDownloadBridge(), "DoraBlobDownloader");
		final WebView runView = ideWebView;
		ideWebView.addJavascriptInterface(new Object() {
			@JavascriptInterface
			public void postMessage(String message) {
				runOnUiThread(() -> {
					if (runView != ideWebView || !ideEnabled || !(WEB_IDE_URL.equals(runView.getUrl()) || (WEB_IDE_URL + "/").equals(runView.getUrl()))) return;
					String[] parts = message.split(":", -1);
					if (parts.length != 3 || !parts[0].equals("dora-ide-run") || parts[2].isEmpty()) return;
					if (parts[1].equals("start")) { pendingIdeRun = ideVisible && ideRequestedVisible ? parts[2] : null; return; }
					if (!parts[2].equals(pendingIdeRun)) return;
					if (parts[1].equals("cancel")) pendingIdeRun = null;
					else if (parts[1].equals("success") && ideVisible && ideRequestedVisible) showEngine();
				});
			}
		}, "DoraIDERun");
		WebView.setWebContentsDebuggingEnabled(false);
		ideWebView.setWebChromeClient(new WebChromeClient() {
			@Override
			public void onPermissionRequest(PermissionRequest request) {
				String[] resources = request.getResources();
				if (!canGrantIdeMicrophone(request)
					|| resources.length != 1 || !PermissionRequest.RESOURCE_AUDIO_CAPTURE.equals(resources[0])) {
					request.deny();
					return;
				}
				if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
					request.grant(new String[] {PermissionRequest.RESOURCE_AUDIO_CAPTURE});
					return;
				}
				if (requestingIdeMicrophone) {
					request.deny();
					return;
				}
				pendingIdeMicrophoneRequest = request;
				requestingIdeMicrophone = true;
				requestPermissions(new String[] {Manifest.permission.RECORD_AUDIO}, REQUEST_IDE_MICROPHONE);
			}

			@Override
			public void onPermissionRequestCanceled(PermissionRequest request) {
				if (pendingIdeMicrophoneRequest == request) pendingIdeMicrophoneRequest = null;
			}

			@Override
			public boolean onCreateWindow(WebView view, boolean isDialog, boolean isUserGesture,
				android.os.Message resultMsg) {
				WebView.HitTestResult hitTestResult = view.getHitTestResult();
				if (hitTestResult == null) {
					return false;
				}
				String extra = hitTestResult.getExtra();
				if (extra == null) {
					return false;
				}
				return openExternalLink(Uri.parse(extra));
			}

			@Override
			public boolean onShowFileChooser(WebView webView, ValueCallback<Uri[]> filePathCallback,
				FileChooserParams fileChooserParams) {
				if (fileChooserCallback != null) {
					fileChooserCallback.onReceiveValue(null);
				}
				fileChooserCallback = filePathCallback;
				Intent intent = fileChooserParams != null
					? fileChooserParams.createIntent()
					: new Intent(Intent.ACTION_GET_CONTENT);
				intent.addCategory(Intent.CATEGORY_OPENABLE);
				intent.setType("*/*");
				intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE,
					fileChooserParams != null && fileChooserParams.getMode() == FileChooserParams.MODE_OPEN_MULTIPLE);
				try {
					startActivityForResult(Intent.createChooser(intent, "Select file"), REQUEST_FILE_CHOOSER);
					return true;
				} catch (ActivityNotFoundException e) {
					Log.w(TAG, "No file chooser available", e);
					fileChooserCallback = null;
					return false;
				}
			}

			@Override
			public boolean onConsoleMessage(ConsoleMessage consoleMessage) {
				Log.d(TAG, "console[" + consoleMessage.messageLevel() + "] "
					+ consoleMessage.sourceId() + ":" + consoleMessage.lineNumber() + " "
					+ consoleMessage.message());
				return super.onConsoleMessage(consoleMessage);
			}
		});
		ideWebView.setWebViewClient(new WebViewClient() {
			@Override
			public boolean shouldOverrideUrlLoading(WebView view, WebResourceRequest request) {
				Uri uri = request.getUrl();
				if (isInternalIdeUrl(uri)) {
					return false;
				}
				return openExternalLink(uri);
			}

			@Override
			public boolean shouldOverrideUrlLoading(WebView view, String url) {
				Uri uri = Uri.parse(url);
				if (isInternalIdeUrl(uri)) {
					return false;
				}
				return openExternalLink(uri);
			}

			@Override
			public void onPageStarted(WebView view, String url, Bitmap favicon) {
				if (view != ideWebView || !ideEnabled) return;
				pendingIdeRun = null;
				Log.d(TAG, "page started: " + url);
				ideStatusView.setVisibility(View.VISIBLE);
				ideStatusView.setText("Loading Web IDE...");
			}

			@Override
			public void onPageFinished(WebView view, String url) {
				if (view != ideWebView || !ideEnabled) return;
				Log.d(TAG, "page finished: " + url);
				ideStatusView.setVisibility(View.GONE);
				injectBlobDownloadHook();
				((IdeWebView)ideWebView).installCompositionTracking();
			}

			@Override
			public void onReceivedError(WebView view, WebResourceRequest request, WebResourceError error) {
				if (request.isForMainFrame()) {
					Log.d(TAG, "resource error: " + error.getDescription());
					ideStatusView.setVisibility(View.VISIBLE);
					ideStatusView.setText("Unable to reach Web IDE service.");
				}
			}

			@Override
			public void onReceivedHttpError(WebView view, WebResourceRequest request, WebResourceResponse errorResponse) {
				if (request.isForMainFrame()) {
					Log.d(TAG, "http error: " + errorResponse.getStatusCode() + " url=" + request.getUrl());
				}
			}
		});
		ideWebView.setDownloadListener((url, userAgent, contentDisposition, mimeType, contentLength) -> {
			if (url == null || url.isEmpty()) {
				return;
			}
			if (url.startsWith("blob:")) {
				downloadBlobUrl(url, contentDisposition, mimeType);
				return;
			}
			DownloadManager downloadManager = (DownloadManager) getSystemService(DOWNLOAD_SERVICE);
			if (downloadManager == null) {
				Log.w(TAG, "DownloadManager unavailable for " + url);
				return;
			}
			DownloadManager.Request request = new DownloadManager.Request(Uri.parse(url));
			String cookies = CookieManager.getInstance().getCookie(url);
			if (cookies != null) {
				request.addRequestHeader("Cookie", cookies);
			}
			if (userAgent != null) {
				request.addRequestHeader("User-Agent", userAgent);
			}
			String guessedFileName = URLUtil.guessFileName(url, contentDisposition, mimeType);
			request.setTitle(guessedFileName);
			request.setDescription("Downloading file");
			request.setMimeType(mimeType);
			request.setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED);
			request.setDestinationInExternalPublicDir(android.os.Environment.DIRECTORY_DOWNLOADS, guessedFileName);
			try {
				long downloadId = downloadManager.enqueue(request);
				pendingDownloadNames.put(downloadId, guessedFileName);
			} catch (RuntimeException e) {
				Log.e(TAG, "Failed to enqueue download: " + url, e);
			}
		});
	}

	private void downloadBlobUrl(String blobUrl, String contentDisposition, String mimeType) {
		String rememberedFileName = pendingBlobFileNames.remove(blobUrl);
		String guessedFileName = rememberedFileName != null && !rememberedFileName.isEmpty()
			? rememberedFileName
			: URLUtil.guessFileName("download", contentDisposition, mimeType);
		String script = "(async function() {"
			+ "const url = " + JSONObject.quote(blobUrl) + ";"
			+ "const fallbackName = " + JSONObject.quote(guessedFileName) + ";"
			+ "const fallbackMime = " + JSONObject.quote(mimeType != null ? mimeType : "") + ";"
			+ "try {"
			+ "  const response = await fetch(url);"
			+ "  const blob = await response.blob();"
			+ "  const reader = new FileReader();"
			+ "  reader.onloadend = function() {"
			+ "    const result = typeof reader.result === 'string' ? reader.result : '';"
			+ "    const commaIndex = result.indexOf(',');"
			+ "    const base64 = commaIndex >= 0 ? result.substring(commaIndex + 1) : '';"
			+ "    window.DoraBlobDownloader.saveBase64File(base64, blob.type || fallbackMime, fallbackName);"
			+ "  };"
			+ "  reader.readAsDataURL(blob);"
			+ "} catch (error) {"
			+ "  console.error('blob download failed', error);"
			+ "  window.DoraBlobDownloader.notifyFailure(String(error), fallbackName);"
			+ "}"
			+ "})();";
		ideWebView.evaluateJavascript(script, null);
	}

	private void injectBlobDownloadHook() {
		String script = "(function() {"
			+ "if (window.__doraBlobDownloadHookInstalled) return;"
			+ "window.__doraBlobDownloadHookInstalled = true;"
			+ "const remember = function(anchor) {"
			+ "  if (!anchor || !anchor.href || !anchor.download) return;"
			+ "  if (!anchor.href.startsWith('blob:')) return;"
			+ "  window.DoraBlobDownloader.rememberBlobFileName(anchor.href, anchor.download);"
			+ "};"
			+ "document.addEventListener('click', function(event) {"
			+ "  const anchor = event.target && event.target.closest ? event.target.closest('a[download]') : null;"
			+ "  remember(anchor);"
			+ "}, true);"
			+ "const originalClick = HTMLAnchorElement.prototype.click;"
			+ "HTMLAnchorElement.prototype.click = function() {"
			+ "  remember(this);"
			+ "  return originalClick.apply(this, arguments);"
			+ "};"
			+ "})();";
		ideWebView.evaluateJavascript(script, null);
	}

	private void saveDownloadedFile(byte[] data, String fileName, String mimeType) throws IOException {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
			ContentValues values = new ContentValues();
			values.put(MediaStore.Downloads.DISPLAY_NAME, fileName);
			values.put(MediaStore.Downloads.MIME_TYPE, mimeType);
			values.put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS);
			values.put(MediaStore.Downloads.IS_PENDING, 1);
			Uri uri = getContentResolver().insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values);
			if (uri == null) {
				throw new IOException("Failed to create download entry");
			}
			try (OutputStream outputStream = getContentResolver().openOutputStream(uri)) {
				if (outputStream == null) {
					throw new IOException("Failed to open download output stream");
				}
				outputStream.write(data);
			}
			values.clear();
			values.put(MediaStore.Downloads.IS_PENDING, 0);
			getContentResolver().update(uri, values, null, null);
			return;
		}

		File downloadsDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS);
		if (!downloadsDir.exists() && !downloadsDir.mkdirs()) {
			throw new IOException("Failed to create Downloads directory");
		}
		File outputFile = new File(downloadsDir, fileName);
		try (FileOutputStream outputStream = new FileOutputStream(outputFile)) {
			outputStream.write(data);
		}
		MediaScannerConnection.scanFile(this,
			new String[] { outputFile.getAbsolutePath() },
			new String[] { mimeType },
			null);
	}

	private boolean canGrantIdeMicrophone(PermissionRequest request) {
		if (!ideEnabled || ideWebView == null || !ideVisible) return false;
		Uri origin = request.getOrigin();
		return "http".equals(origin.getScheme()) && "127.0.0.1".equals(origin.getHost())
			&& origin.getPort() == 8866
			&& (WEB_IDE_URL.equals(ideWebView.getUrl()) || (WEB_IDE_URL + "/").equals(ideWebView.getUrl()));
	}

	private void finishIdeMicrophoneRequest(boolean granted) {
		PermissionRequest request = pendingIdeMicrophoneRequest;
		pendingIdeMicrophoneRequest = null;
		if (request == null) return;
		if (granted && canGrantIdeMicrophone(request)) {
			request.grant(new String[] {PermissionRequest.RESOURCE_AUDIO_CAPTURE});
		} else {
			request.deny();
		}
	}

	@Override
	public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
		if (requestCode == REQUEST_IDE_MICROPHONE) {
			requestingIdeMicrophone = false;
			finishIdeMicrophoneRequest(grantResults.length == 1 && grantResults[0] == PackageManager.PERMISSION_GRANTED);
			return;
		}
		super.onRequestPermissionsResult(requestCode, permissions, grantResults);
	}

	private boolean isInternalIdeUrl(Uri uri) {
		if (uri == null) {
			return false;
		}
		String scheme = uri.getScheme();
		if (scheme == null) {
			return false;
		}
		String normalizedScheme = scheme.toLowerCase(Locale.ROOT);
		if ("about".equals(normalizedScheme)) {
			return true;
		}
		if (!"http".equals(normalizedScheme) && !"https".equals(normalizedScheme)) {
			return false;
		}
		String host = uri.getHost();
		if (host == null) {
			return false;
		}
		return "127.0.0.1".equals(host) || "localhost".equals(host);
	}

	private boolean openExternalLink(Uri uri) {
		try {
			Intent intent = new Intent(Intent.ACTION_VIEW, uri);
			intent.addCategory(Intent.CATEGORY_BROWSABLE);
			startActivity(intent);
			return true;
		} catch (ActivityNotFoundException e) {
			Log.w(TAG, "No handler for external link: " + uri, e);
			return true;
		}
	}

	void showToast(String message) {
		uiHandler.post(() -> Toast.makeText(MainActivity.this, message, Toast.LENGTH_SHORT).show());
	}

	private final class BlobDownloadBridge {
		@JavascriptInterface
		public void rememberBlobFileName(String blobUrl, String fileName) {
			if (blobUrl == null || blobUrl.isEmpty() || fileName == null || fileName.isEmpty()) {
				return;
			}
			pendingBlobFileNames.put(blobUrl, fileName);
		}

		@JavascriptInterface
		public void saveBase64File(String base64Data, String mimeType, String fileName) {
			if (base64Data == null || base64Data.isEmpty()) {
				Log.w(TAG, "Empty blob download payload for " + fileName);
				return;
			}
			String safeMimeType = mimeType == null || mimeType.isEmpty()
				? "application/octet-stream"
				: mimeType;
			String safeFileName = fileName == null || fileName.isEmpty()
				? URLUtil.guessFileName("download", null, safeMimeType)
				: fileName;
			try {
				byte[] data = Base64.decode(base64Data, Base64.DEFAULT);
				saveDownloadedFile(data, safeFileName, safeMimeType);
				showToast("Downloaded " + safeFileName);
			} catch (IllegalArgumentException | IOException e) {
				Log.e(TAG, "Failed to save blob download: " + safeFileName, e);
			}
		}

		@JavascriptInterface
		public void notifyFailure(String message, String fileName) {
			Log.e(TAG, "Blob download failed for " + fileName + ": " + message);
		}
	}

	// The 13 dp face leaves a 26 × 44 dp native touch and keyboard target.
	private final class IdeHandleButton extends Button {
		private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
		private float pressX, pressY, pressTop;
		private boolean dragging;

		IdeHandleButton() {
			super(MainActivity.this);
			setAllCaps(false);
			setBackground(null);
			setPadding(0, 0, 0, 0);
			setStateListAnimator(null);
			setFocusable(true);
			paint.setTypeface(Typeface.create(Typeface.MONOSPACE, Typeface.BOLD));
			paint.setTextAlign(Paint.Align.CENTER);
		}

		@Override
		protected void drawableStateChanged() {
			super.drawableStateChanged();
			invalidate();
		}

		@Override
		public boolean onTouchEvent(MotionEvent event) {
			switch (event.getActionMasked()) {
				case MotionEvent.ACTION_DOWN:
					pressX = event.getRawX();
					pressY = event.getRawY();
					pressTop = getY();
					dragging = false;
					return super.onTouchEvent(event);
				case MotionEvent.ACTION_MOVE:
				case MotionEvent.ACTION_UP:
					final float dy = event.getRawY() - pressY;
					if (!dragging && Math.hypot(event.getRawX() - pressX, dy) > dp(5)) {
						dragging = true;
						MotionEvent cancel = MotionEvent.obtain(event);
						cancel.setAction(MotionEvent.ACTION_CANCEL);
						super.onTouchEvent(cancel);
						cancel.recycle();
					}
					if (!dragging) return super.onTouchEvent(event);
					ViewGroup root = (ViewGroup) getParent();
					if (root != null) {
						final int travel = root.getHeight() - root.getPaddingTop() - root.getPaddingBottom() - getHeight();
						if (travel > 0) {
							ideHandleRatio = Math.max(0f, Math.min(1f, (pressTop + dy - root.getPaddingTop()) / travel));
							layoutIdeControls(root);
						}
					}
					setPressed(event.getActionMasked() == MotionEvent.ACTION_MOVE);
					return true;
				case MotionEvent.ACTION_CANCEL:
					dragging = false;
					setPressed(false);
					return super.onTouchEvent(event);
				default:
					return super.onTouchEvent(event);
			}
		}

		@Override
		protected void onDraw(Canvas canvas) {
			final float density = getResources().getDisplayMetrics().density;
			final float height = getHeight() / density;
			final float faceWidth = 13;
			canvas.save();
			canvas.scale(density, density);
			final boolean focused = isFocused() && hasWindowFocus();
			final boolean emphasized = isPressed() || (isHovered() && hasWindowFocus());
			paint.setStyle(Paint.Style.FILL);
			paint.setColor(emphasized ? 0xf5313131 : 0x99161616);
			canvas.drawRoundRect(-4.5f, 1.5f, faceWidth - 0.5f, height - 1.5f, 5, 5, paint);
			paint.setStyle(Paint.Style.STROKE);
			paint.setStrokeWidth(1);
			paint.setColor(focused ? 0xfffac03d : emphasized ? 0xb3fac03d : 0x61fac03d);
			canvas.drawRoundRect(-4.5f, 1.5f, faceWidth - 0.5f, height - 1.5f, 5, 5, paint);

			paint.setStyle(Paint.Style.FILL);
			paint.setColor(0xfffac03d);
			paint.setTextSize(8);
			final CharSequence label = getText();
			final float center = height / 2 - (paint.ascent() + paint.descent()) / 2;
			for (int i = 0; i < label.length(); i += 2) {
				canvas.drawText(label, i, i + 1, faceWidth / 2, center + (i - (label.length() - 1) / 2f) * 4.5f, paint);
			}
			canvas.restore();
		}
	}

	private Button makeOverlayButton(String text, boolean primary) {
		Button button = new Button(this);
		button.setAllCaps(false);
		button.setText(text);
		button.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
		button.setSingleLine(true);
		button.setEllipsize(TextUtils.TruncateAt.END);
		button.setGravity(Gravity.CENTER);
		button.setMinWidth(0);
		button.setMinimumWidth(0);
		button.setMinHeight(0);
		button.setMinimumHeight(0);
		button.setIncludeFontPadding(false);
		button.setStateListAnimator(null);
		button.setPadding(dp(4), 0, dp(4), 0);
		GradientDrawable bg = new GradientDrawable();
		bg.setColor(primary ? 0xff383023 : Color.TRANSPARENT);
		bg.setCornerRadius(dp(6));
		GradientDrawable mask = new GradientDrawable();
		mask.setColor(Color.WHITE);
		mask.setCornerRadius(dp(6));
		button.setBackground(new RippleDrawable(ColorStateList.valueOf(0x24ffffff), bg, mask));
		button.setTextColor(primary ? 0xfffac03d : Color.WHITE);
		button.setLayoutParams(new LinearLayout.LayoutParams(
			LinearLayout.LayoutParams.MATCH_PARENT, dp(32)));
		return button;
	}

	private void toggleSideMenu() {
		if (!ideVisible) { showIde(); collapseSideMenu(); return; }
		if (sideMenuExpanded) {
			collapseSideMenu();
		} else {
			expandSideMenu();
		}
	}

	private void expandSideMenu() {
		if (sideMenu == null) {
			return;
		}
		sideMenuExpanded = true;
		uiHandler.removeCallbacks(autoHideSideMenu);
		updateSideControls();
		sideHandleButton.bringToFront();
		sideMenu.bringToFront();
		sideMenu.setVisibility(View.VISIBLE);
		uiHandler.postDelayed(autoHideSideMenu, SIDE_PANEL_AUTO_HIDE_MS);
	}

	private void collapseSideMenu() {
		if (sideMenu == null) {
			return;
		}
		sideMenuExpanded = false;
		uiHandler.removeCallbacks(autoHideSideMenu);
		sideMenu.setVisibility(View.INVISIBLE);
		sideHandleButton.bringToFront();
	}

	// Keep the active connection, and track DOM composition rather than only Java
	// IME calls: renderer shortcuts can finish it without notifying the connection.
	private class IdeWebView extends WebView {
		private volatile InputConnection connection;
		IdeWebView(Context context) { super(context); }
		@Override public boolean onKeyPreIme(int keyCode, KeyEvent event) {
			return handleIdeToggleKey(event) || super.onKeyPreIme(keyCode, event);
		}
		@Override public InputConnection onCreateInputConnection(EditorInfo attrs) {
			connection = super.onCreateInputConnection(attrs);
			return connection;
		}
		void installCompositionTracking() {
			evaluateJavascript("(function(){if(window.__doraIDEIMEInstalled)return;"
				+ "window.__doraIDEIMEInstalled=true;window.__doraIDEComposing=false;"
				+ "document.addEventListener('compositionstart',function(){window.__doraIDEComposing=true;},true);"
				+ "document.addEventListener('compositionend',function(){window.__doraIDEComposing=false;},true);"
				+ "})()", null);
		}
		void cancelComposition(Runnable complete) {
			// A failed WebView renderer may never answer. Keep the side menu
			// usable and ignore late replies once the next action has started.
			class CompositionCheck implements ValueCallback<String>, Runnable {
				private boolean pending = true;
				@Override public void run() { onReceiveValue(null); }
				@Override public void onReceiveValue(String result) {
					if (!pending) return;
					pending = false;
					uiHandler.removeCallbacks(this);
					cancelOnInputThread("true".equals(result), complete);
				}
			}
			CompositionCheck check = new CompositionCheck();
			uiHandler.postDelayed(check, 1000);
			// Native WebView focus alone does not restore Monaco's blurred textarea.
			evaluateJavascript("(function(){var e=document.activeElement;"
				+ "if(e && (e.tagName==='TEXTAREA' || e.tagName==='INPUT' || e.isContentEditable))"
				+ "window.__doraIDEFocus=e;return window.__doraIDEComposing===true;})()",
				check);
		}
		private void cancelOnInputThread(boolean browserComposing, Runnable complete) {
			InputConnection current = connection;
			if (current == null) { complete.run(); return; }
			// Chromium's threaded connection asserts if edited on the UI thread.
			// Wait for its batch acknowledgement before blur/restartInput can commit.
			Runnable cancel = () -> {
				if (connection == current && browserComposing) {
					current.beginBatchEdit();
					try {
						current.setComposingText("", 1);
						current.finishComposingText();
					} finally { current.endBatchEdit(); }
				}
				uiHandler.post(complete);
			};
			Handler handler = current.getHandler();
			if (handler != null && handler.getLooper() != Looper.myLooper()) handler.post(cancel);
			else cancel.run();
		}
	}
	private boolean handleIdeToggleKey(KeyEvent event) {
		if (!ideEnabled || ideContainer == null || event.getKeyCode() != KeyEvent.KEYCODE_H) return false;
		if (ideToggleHeld) {
			if (event.getAction() == KeyEvent.ACTION_UP) ideToggleHeld = false;
			return true;
		}
		if (event.getAction() != KeyEvent.ACTION_DOWN || !event.isCtrlPressed() || !event.isShiftPressed()
			|| event.isAltPressed() || event.isMetaPressed()) return false;
		if (event.getRepeatCount() == 0) { ideToggleHeld = true; toggleIde(); }
		return true;
	}
	@Override public boolean handleAppShortcut(KeyEvent event) { return handleIdeToggleKey(event); }
	@Override public boolean dispatchKeyEvent(KeyEvent event) {
		return handleIdeToggleKey(event) || super.dispatchKeyEvent(event);
	}
	private void toggleIde() {
		if (ideRequestedVisible) showEngine(); else showIde();
		collapseSideMenu();
	}
	private void enqueueIdeInputAction(Runnable action) {
		ideInputActions.add(action);
		if (ideInputActions.size() == 1) drainIdeInputAction();
	}
	private void drainIdeInputAction() {
		Runnable complete = () -> {
			cancelKeyboard();
			ideInputActions.remove().run();
			if (!ideInputActions.isEmpty()) drainIdeInputAction();
		};
		// Before the first navigation there is no editor composition to cancel.
		if (ideLoaded && ideWebView instanceof IdeWebView) ((IdeWebView)ideWebView).cancelComposition(complete);
		else complete.run();
	}
	private void cancelKeyboard() {
		View focused = getCurrentFocus();
		cancelTextInputComposition();
		InputMethodManager input = (InputMethodManager)getSystemService(INPUT_METHOD_SERVICE);
		if (input != null) {
			if (focused != null) {
				input.restartInput(focused);
				input.hideSoftInputFromWindow(focused.getWindowToken(), 0);
			}
			if (ideWebView != null) input.hideSoftInputFromWindow(ideWebView.getWindowToken(), 0);
		}
	}
	private void showIde() {
		pendingIdeRun = null;
		ideRequestedVisible = true;
		enqueueIdeInputAction(this::showIdeAfterCancel);
	}
	private void showIdeAfterCancel() {
		if (!ideEnabled || ideContainer == null) {
			return;
		}
		// Starting a game only needs the handle. Start Chromium on first IDE use.
		if (ideWebView == null) {
			ideWebView = new IdeWebView(this);
			ideWebView.setBackgroundColor(0x0);
			configureIdeWebView();
			ideContainer.addView(ideWebView, new FrameLayout.LayoutParams(
				FrameLayout.LayoutParams.MATCH_PARENT,
				FrameLayout.LayoutParams.MATCH_PARENT));
		}
		if (!ideVisible) nativeIDEInputFocus(true);
		ideVisible = true;
		ideContainer.setVisibility(View.VISIBLE);
		ideWebView.requestFocus();
		ideWebView.evaluateJavascript("(function(){var e=window.__doraIDEFocus;"
			+ "if(e && e.isConnected)e.focus({preventScroll:true});})()", null);
		nativeIDEState("visible", "");
		if (!ideLoaded) {
			ideLoaded = true;
			ideStatusView.setVisibility(View.VISIBLE);
			ideStatusView.setText("Connecting to Web IDE...");
			Log.d(TAG, "load " + WEB_IDE_URL);
			ideWebView.loadUrl(WEB_IDE_URL);
		}
		updateSideControls();
	}

	private void showEngine() {
		pendingIdeRun = null;
		ideRequestedVisible = false;
		enqueueIdeInputAction(this::showEngineAfterCancel);
	}
	private void showEngineAfterCancel() {
		finishIdeMicrophoneRequest(false);
		if (ideVisible) nativeIDEInputFocus(false);
		ideVisible = false;
		if (ideContainer != null) {
			ideContainer.setVisibility(View.GONE);
		}
		if (mSurface != null) mSurface.requestFocus();
		nativeIDEState("hidden", "");
		updateSideControls();
	}

	private void reloadIde() {
		pendingIdeRun = null;
		ideRequestedVisible = true;
		enqueueIdeInputAction(this::reloadIdeAfterCancel);
	}
	private void reloadIdeAfterCancel() {
		boolean wasLoaded = ideLoaded;
		showIdeAfterCancel();
		// A stopped/new view needs loadUrl, not reload of its old about:blank.
		if (wasLoaded && ideWebView != null) {
			ideStatusView.setVisibility(View.VISIBLE);
			ideStatusView.setText("Reloading Web IDE...");
			ideWebView.reload();
		}
	}
	private void stopIdeSession() {
		pendingIdeRun = null;
		ideRequestedVisible = false;
		enqueueIdeInputAction(this::stopIdeAfterCancel);
	}
	private void stopIdeAfterCancel() {
		showEngineAfterCancel();
		if (ideWebView != null) {
			ideWebView.stopLoading();
			ideWebView.loadUrl("about:blank");
		}
		ideLoaded = false;
		ideVisible = false;
		nativeIDEState("stopped", "");
		if (ideContainer != null) {
			ideContainer.setVisibility(View.GONE);
		}
		if (ideStatusView != null) {
			ideStatusView.setVisibility(View.GONE);
		}
		updateSideControls();
	}

	private void updateSideControls() {
		if (sideHandleButton == null || sideMenu == null) {
			return;
		}
		sideHandleButton.setText(ideVisible ? "M\nE\nN\nU" : "I\nD\nE");
		sideHandleButton.setContentDescription(ideVisible
			? gameText("IDE 菜单", "IDE Menu") : gameText("打开 Web IDE", "Open Web IDE"));
	}

	private int dp(int value) {
		return Math.round(value * getResources().getDisplayMetrics().density);
	}

	static final int COMMAND_INSTALL = COMMAND_USER;

	@Override
	protected void onActivityResult(int requestCode, int resultCode, Intent data) {
		if (requestCode == REQUEST_GAME_FILE) {
			if (resultCode == RESULT_OK && data != null && data.getData() != null) copyGameFile(data.getData(), true);
			else nativeReceiveFile("", true);
			return;
		}
		if (requestCode == GameExportDialog.REQUEST_SIGNING_KEY) {
			if (gameApkExport != null) gameApkExport.onSigningKeyPicked(
					resultCode == RESULT_OK && data != null ? data.getData() : null);
			return;
		}
		if (requestCode == REQUEST_SAVE_GAME) {
			String source = pendingGameExport;
			pendingGameExport = null;
			if (resultCode == RESULT_OK && source != null && data != null && data.getData() != null) {
				Uri destination = data.getData();
				gameFileWorker.execute(() -> {
					try (InputStream input = new FileInputStream(source);
						 OutputStream output = getContentResolver().openOutputStream(destination, "wt")) {
						if (output == null) throw new IOException("empty output");
						byte[] buffer = new byte[65536];
						int count;
						while ((count = input.read(buffer)) != -1) output.write(buffer, 0, count);
						showToast(gameText("文件已保存", "File saved"));
					} catch (Exception error) {
						showToast(gameText("保存文件失败", "Could not save file"));
					}
				});
			}
			return;
		}
		if (requestCode == REQUEST_FILE_CHOOSER) {
			if (fileChooserCallback != null) {
				fileChooserCallback.onReceiveValue(
					WebChromeClient.FileChooserParams.parseResult(resultCode, data));
				fileChooserCallback = null;
			}
			return;
		}
		super.onActivityResult(requestCode, resultCode, data);
	}

	@Override
	protected boolean onUnhandledMessage(int command, Object param) {
		if (command == COMMAND_INSTALL) {
			String apkFile = MainActivity.nativeGetInstallFile();
			if (apkFile.isEmpty()) {
				return true;
			}
			File file = new File(apkFile);
			if (!file.exists()) {
				return true;
			}
			// Check for installation from unknown sources
			if (!getPackageManager().canRequestPackageInstalls()) {
				// If not, request permission from the user
				Intent intent = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
						Uri.parse("package:" + getPackageName()));
				startActivityForResult(intent, 1234);
				return true;
			}
			Uri apkUri = FileProvider.getUriForFile(this, getPackageName() + ".FileProvider", file);
			Intent intent = new Intent(Intent.ACTION_VIEW);
			intent.setDataAndType(apkUri, "application/vnd.android.package-archive");
			intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
			intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
			startActivity(intent);
			return true;
		}
		return false;
	}
}
