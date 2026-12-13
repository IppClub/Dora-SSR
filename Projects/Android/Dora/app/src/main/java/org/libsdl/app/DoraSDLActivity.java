package org.libsdl.app;

import android.text.Editable;
import android.view.KeyEvent;
import android.view.View;
import android.view.inputmethod.BaseInputConnection;
import android.widget.FrameLayout;

// Keep Dora's input hooks separate from the vendored SDL Java classes.
// Package access is needed for the active SDLDummyEdit input connection.
public abstract class DoraSDLActivity extends SDLActivity {
	protected abstract boolean handleAppShortcut(KeyEvent event);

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
