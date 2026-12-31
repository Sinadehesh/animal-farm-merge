package com.sinadehesh.mergekeeper.plugin;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.net.Uri;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.view.ViewGroup;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import org.json.JSONArray;
import org.json.JSONObject;
import org.json.JSONTokener;

import java.io.ByteArrayInputStream;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;

/**
 * Reads the first Merge Keeper's save. That app was a web page in a WebView served at
 * https://localhost, and kept the farm in that page's localStorage. A WebView in this app (same
 * app id, so the same WebView data) opened at the same address sees the same localStorage. The
 * page is a blank one served from here, so nothing is fetched and nothing is written: the old
 * data stays exactly as it was.
 *
 * Answers with JSON: {"origins": {"https://localhost": {key: value, ...}, ...}}. An address that
 * could not be read is left out, so a caller can tell "no farm" from "couldn't look".
 */
final class LegacyReader {
    interface Done {
        void done(String json, String error);
    }

    private static final String[] ORIGINS = {"https://localhost/", "http://localhost/"};
    private static final long WAIT_MS = 6000;
    private static final byte[] BLANK = "<!doctype html><meta charset=utf-8><title>Merge Keeper</title>".getBytes(StandardCharsets.UTF_8);

    private final Activity activity;
    private final String[] keys;
    private final Done done;
    private final Handler main = new Handler(Looper.getMainLooper());
    private final JSONObject origins = new JSONObject();

    LegacyReader(Activity activity, String[] keys, Done done) {
        this.activity = activity;
        this.keys = keys;
        this.done = done;
    }

    /** Call on the main thread. */
    void start() {
        read(0);
    }

    private void read(int i) {
        if (i >= ORIGINS.length) {
            try {
                done.done(new JSONObject().put("origins", origins).toString(), "");
            } catch (Exception e) {
                done.done("", String.valueOf(e));
            }
            return;
        }
        final String origin = ORIGINS[i];
        final boolean[] finished = {false};
        final WebView view;
        try {
            view = new WebView(activity);
        } catch (Throwable e) {
            // No WebView on this phone right now (being updated, or disabled).
            if (i == 0) done.done("", "webview: " + e);
            else read(i + 1);
            return;
        }
        final Runnable next = () -> {
            if (finished[0]) return;
            finished[0] = true;
            close(view);
            read(i + 1);
        };
        setUp(view, origin, finished, next);
        try {
            activity.addContentView(view, new ViewGroup.LayoutParams(1, 1));
        } catch (Throwable ignored) {
            // A detached WebView still runs the page.
        }
        main.postDelayed(next, WAIT_MS);
        view.loadUrl(origin);
    }

    @SuppressLint("SetJavaScriptEnabled")
    private void setUp(WebView view, String origin, boolean[] finished, Runnable next) {
        view.setAlpha(0f);
        view.setVisibility(View.VISIBLE);
        WebSettings settings = view.getSettings();
        settings.setJavaScriptEnabled(true);
        settings.setDomStorageEnabled(true);
        settings.setAllowFileAccess(false);
        settings.setAllowContentAccess(false);
        view.setWebViewClient(new WebViewClient() {
            @Override
            public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest request) {
                Uri url = request.getUrl();
                HashMap<String, String> headers = new HashMap<>();
                headers.put("Cache-Control", "no-store");
                if ("localhost".equals(url.getHost()) && ("/".equals(url.getPath()) || url.getPath() == null || url.getPath().isEmpty())) {
                    return new WebResourceResponse("text/html", "utf-8", 200, "OK", headers, new ByteArrayInputStream(BLANK));
                }
                return new WebResourceResponse("text/plain", "utf-8", 404, "Not Found", headers, new ByteArrayInputStream(new byte[0]));
            }

            @Override
            public void onPageFinished(WebView v, String url) {
                if (finished[0] || url == null || !url.startsWith(origin)) return;
                v.evaluateJavascript(script(), value -> {
                    if (finished[0]) return;
                    try {
                        Object text = new JSONTokener(value).nextValue();
                        if (text instanceof String) origins.put(origin.substring(0, origin.length() - 1), new JSONObject((String) text));
                    } catch (Exception ignored) {
                        // Left out: this address couldn't be read.
                    }
                    next.run();
                });
            }
        });
    }

    private String script() {
        JSONArray wanted = new JSONArray();
        for (String k : keys) wanted.put(k.trim());
        return "(function(){var want=" + wanted + ",out={};"
            + "for(var i=0;i<want.length;i++){var v=localStorage.getItem(want[i]);if(v!==null)out[want[i]]=v;}"
            + "return JSON.stringify(out);})()";
    }

    private void close(WebView view) {
        try {
            if (view.getParent() instanceof ViewGroup) ((ViewGroup) view.getParent()).removeView(view);
            view.stopLoading();
            view.destroy();
        } catch (Throwable ignored) {
        }
    }
}
