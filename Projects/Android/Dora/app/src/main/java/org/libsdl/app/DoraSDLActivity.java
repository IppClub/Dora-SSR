package org.libsdl.app;

import android.os.Build;
import android.text.Editable;
import android.view.KeyEvent;
import android.view.View;
import android.view.WindowInsets;
import android.view.inputmethod.BaseInputConnection;
import android.view.inputmethod.InputMethodManager;
import android.widget.FrameLayout;

// Keep Dora's input hooks separate from the vendored SDL Java classes.
// Package access is needed for the active SDLDummyEdit input connection.
public abstract class DoraSDLActivity extends SDLActivity {
	protected abstract boolean handleAppShortcut(KeyEvent event);

	private View pausedEditor;

	@Override
	protected void onPause() {
		// On Android 11+ SDL observes the IME hiding before surfaceDestroyed.
		// Remember an open SDL editor, never a dismissed IME or WebView input.
		pausedEditor = null;
		if (Build.VERSION.SDK_INT >= 30 && mTextEdit != null && mTextEdit.hasFocus()) {
			WindowInsets insets = mTextEdit.getRootWindowInsets();
			if (insets != null && insets.isVisible(WindowInsets.Type.ime())) pausedEditor = mTextEdit;
		}
		super.onPause();
	}

	@Override
	public void onWindowFocusChanged(boolean hasFocus) {
		super.onWindowFocusChanged(hasFocus);
		if (!hasFocus || pausedEditor == null) return;
		View editor = pausedEditor;
		pausedEditor = null;
		// SDLSurface.handleResume requests focus for the surface. Wait for
		// window focus and leave any other newly focused control alone.
		editor.post(() -> {
			if (editor != mTextEdit || !editor.hasWindowFocus() || !editor.isShown()
				|| editor.getLayoutParams().width == 0) return;
			View focused = getCurrentFocus();
			if (focused != mSurface && focused != editor) return;
			InputMethodManager ime = getSystemService(InputMethodManager.class);
			if (ime != null && editor.requestFocus()) ime.showSoftInput(editor, 0);
		});
	}

	@Override
	public void setContentView(View view) {
		if (view != mLayout) {
			super.setContentView(view);
			return;
		}
		// Intercept shortcuts before the IME can commit pending text. Keep
		// SDL's RelativeLayout intact for the surface, editor and overlays.
		FrameLayout root = new FrameLayout(this) {
			@Override
			public boolean dispatchKeyEventPreIme(KeyEvent event) {
				View focused = findFocus();
				if (focused != null && (focused == mSurface || focused == mTextEdit)
					&& handleAppShortcut(event)) return true;
				return super.dispatchKeyEventPreIme(event);
			}
		};
		root.addView(view);
		super.setContentView(root);
	}

	protected static void cancelTextInputComposition() {
		if (mTextEdit == null || !mTextEdit.isFocused() || !(mTextEdit.ic instanceof SDLInputConnection)) return;
		SDLInputConnection connection = (SDLInputConnection)mTextEdit.ic;
		Editable text = connection.getEditable();
		if (text != null && BaseInputConnection.getComposingSpanStart(text) >= 0) {
			connection.setComposingText("", 1);
			connection.finishComposingText();
		}
	}
}
