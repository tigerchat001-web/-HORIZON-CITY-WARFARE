package com.ironhorizon.empire;

import android.annotation.SuppressLint;
import android.graphics.Color;
import android.os.Bundle;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.webkit.WebSettings;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.widget.FrameLayout;

import androidx.activity.ComponentActivity;
import androidx.activity.OnBackPressedCallback;
import androidx.core.graphics.Insets;
import androidx.core.view.ViewCompat;
import androidx.core.view.WindowCompat;
import androidx.core.view.WindowInsetsCompat;
import androidx.core.view.WindowInsetsControllerCompat;
import androidx.webkit.WebViewAssetLoader;

public class MainActivity extends ComponentActivity {

    private WebView game;

    private final String gameURL =
        "https://appassets.androidplatform.net/assets/index.html";

    @SuppressLint("SetJavaScriptEnabled")
    @Override
    protected void onCreate(Bundle state) {

        super.onCreate(state);

        WindowCompat.setDecorFitsSystemWindows(
            getWindow(), false
        );

        getWindow().addFlags(
            WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        );

        FrameLayout root = new FrameLayout(this);

        root.setBackgroundColor(Color.rgb(7,23,32));

        game = new WebView(this);

        root.addView(
            game,
            new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        );

        setContentView(root);

        ViewCompat.setOnApplyWindowInsetsListener(
            root,
            (v, insets) -> {
                Insets safe = insets.getInsets(
                    WindowInsetsCompat.Type.displayCutout()
                );

                v.setPadding(
                    safe.left,
                    safe.top,
                    safe.right,
                    safe.bottom
                );

                return insets;
            }
        );

        WebSettings settings = game.getSettings();

        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);

        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);

        settings.setBuiltInZoomControls(false);
        settings.setDisplayZoomControls(false);
        settings.setSupportZoom(false);

        settings.setMixedContentMode(
            WebSettings.MIXED_CONTENT_NEVER_ALLOW
        );

        game.setBackgroundColor(Color.rgb(7,23,32));

        game.setVerticalScrollBarEnabled(false);
        game.setHorizontalScrollBarEnabled(false);

        game.setOverScrollMode(View.OVER_SCROLL_NEVER);

        WebViewAssetLoader loader =
            new WebViewAssetLoader.Builder()
                .addPathHandler(
                    "/assets/",
                    new WebViewAssetLoader
                        .AssetsPathHandler(this)
                )
                .build();

        game.setWebViewClient(new WebViewClient() {

            @Override
            public WebResourceResponse shouldInterceptRequest(
                WebView view,
                WebResourceRequest request
            ) {
                return loader.shouldInterceptRequest(
                    request.getUrl()
                );
            }

            @Override
            public boolean shouldOverrideUrlLoading(
                WebView view,
                WebResourceRequest request
            ) {
                return !gameURL.equals(
                    request.getUrl().toString()
                );
            }
        });

        getOnBackPressedDispatcher().addCallback(
            this,
            new OnBackPressedCallback(true) {

                @Override
                public void handleOnBackPressed() {

                    if (game == null) {
                        finish();
                        return;
                    }

                    game.evaluateJavascript(
                        "window.androidBack ? androidBack() : false",
                        result -> {
                            if (!"true".equals(result)) {
                                finish();
                            }
                        }
                    );
                }
            }
        );

        fullscreen();

        game.loadUrl(gameURL);
    }

    private void fullscreen() {

        WindowInsetsControllerCompat controller =
            WindowCompat.getInsetsController(
                getWindow(),
                getWindow().getDecorView()
            );

        controller.hide(
            WindowInsetsCompat.Type.systemBars()
        );

        controller.setSystemBarsBehavior(
            WindowInsetsControllerCompat
                .BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        );
    }

    @Override
    protected void onPause() {

        if (game != null) {
            game.evaluateJavascript(
                "window.suspendGame && suspendGame()",
                null
            );

            game.onPause();
        }

        super.onPause();
    }

    @Override
    protected void onResume() {

        super.onResume();

        if (game != null) {
            game.onResume();
        }

        fullscreen();
    }

    @Override
    public void onWindowFocusChanged(boolean focused) {

        super.onWindowFocusChanged(focused);

        if (focused) {
            fullscreen();
        }
    }

    @Override
    protected void onDestroy() {

        if (game != null) {

            game.stopLoading();

            if (game.getParent() instanceof ViewGroup) {
                ((ViewGroup) game.getParent())
                    .removeView(game);
            }

            game.destroy();
            game = null;
        }

        super.onDestroy();
    }
}
