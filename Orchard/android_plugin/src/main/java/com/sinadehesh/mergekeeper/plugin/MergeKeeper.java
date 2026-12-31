package com.sinadehesh.mergekeeper.plugin;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;

import androidx.annotation.NonNull;

import com.google.android.play.core.appupdate.AppUpdateManager;
import com.google.android.play.core.appupdate.AppUpdateManagerFactory;
import com.google.android.play.core.appupdate.AppUpdateOptions;
import com.google.android.play.core.install.model.AppUpdateType;
import com.google.android.play.core.install.model.UpdateAvailability;
import com.google.android.play.core.review.ReviewManager;
import com.google.android.play.core.review.ReviewManagerFactory;
import com.google.firebase.analytics.FirebaseAnalytics;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;
import org.json.JSONObject;

import java.util.HashSet;
import java.util.Iterator;
import java.util.Set;

/**
 * Everything the Godot game needs from Android that the first (web) Merge Keeper app did:
 * reading the old farm, Play purchases, rewarded ads with consent, Firebase analytics, reminders,
 * the rating card and the required update. The game reaches it as Engine.get_singleton("MergeKeeper").
 * Methods return at once; answers come back as signals.
 */
public class MergeKeeper extends GodotPlugin {
    private static final int UPDATE_REQUEST = 4711;
    private static final int NOTIFY_REQUEST = 4712;

    private Billing billing;
    private Ads ads;
    private FirebaseAnalytics analytics;

    public MergeKeeper(Godot godot) {
        super(godot);
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "MergeKeeper";
    }

    @NonNull
    @Override
    public Set<SignalInfo> getPluginSignals() {
        Set<SignalInfo> s = new HashSet<>();
        s.add(new SignalInfo("legacy_storage", String.class, String.class));
        s.add(new SignalInfo("billing_ready", Boolean.class, String.class));
        s.add(new SignalInfo("purchased", String.class, String.class, String.class));
        s.add(new SignalInfo("purchase_pending", String.class));
        s.add(new SignalInfo("purchase_failed", String.class, Integer.class, String.class));
        s.add(new SignalInfo("consumed", String.class, Boolean.class));
        s.add(new SignalInfo("ads_consent", Boolean.class, Integer.class, Boolean.class));
        s.add(new SignalInfo("ad_ready", Boolean.class, Integer.class));
        s.add(new SignalInfo("ad_start_failed", String.class, String.class));
        s.add(new SignalInfo("ad_finished", String.class, Boolean.class));
        s.add(new SignalInfo("ad_failed", String.class, String.class));
        s.add(new SignalInfo("notify_permission", Boolean.class));
        s.add(new SignalInfo("review_done", Boolean.class));
        s.add(new SignalInfo("update_state", Integer.class, Integer.class, Boolean.class));
        s.add(new SignalInfo("update_declined", Integer.class));
        return s;
    }

    // --- the first game's farm

    /** keys: comma-separated localStorage keys. Answers legacy_storage(json, error). */
    @UsedByGodot
    public void readLegacyStorage(String keys) {
        Activity a = getActivity();
        if (a == null) {
            emitSignal("legacy_storage", "", "no activity");
            return;
        }
        a.runOnUiThread(() -> {
            try {
                new LegacyReader(a, keys.split(","), (json, error) -> emitSignal("legacy_storage", json, error)).start();
            } catch (Throwable e) {
                emitSignal("legacy_storage", "", String.valueOf(e));
            }
        });
    }

    // --- purchases

    @UsedByGodot
    public void billingStart(String productIds) {
        Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> {
            if (billing == null) billing = new Billing(a, new Billing.Events() {
                public void ready(boolean ok, String products) { emitSignal("billing_ready", ok, products); }
                public void purchased(String product, String token, String order) { emitSignal("purchased", product, token, order); }
                public void pending(String product) { emitSignal("purchase_pending", product); }
                public void failed(String product, int code, String message) { emitSignal("purchase_failed", product, code, message == null ? "" : message); }
                public void consumed(String token, boolean ok) { emitSignal("consumed", token, ok); }
            });
            billing.start(productIds.split(","));
        });
    }

    @UsedByGodot
    public void billingBuy(String productId) {
        Activity a = getActivity();
        if (a == null || billing == null) {
            emitSignal("purchase_failed", productId, -1, "The store isn't ready yet");
            return;
        }
        a.runOnUiThread(() -> billing.buy(productId));
    }

    @UsedByGodot
    public void billingConsume(String token) {
        Activity a = getActivity();
        if (a == null || billing == null) return;
        a.runOnUiThread(() -> billing.consume(token));
    }

    @UsedByGodot
    public void billingRestore() {
        Activity a = getActivity();
        if (a == null || billing == null) return;
        a.runOnUiThread(() -> billing.restore());
    }

    // --- rewarded ads

    @UsedByGodot
    public void adsStart(boolean testing) {
        Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> {
            if (ads == null) ads = new Ads(a, new Ads.Events() {
                public void consent(boolean canRequestAds, int status, boolean privacyOptions) { emitSignal("ads_consent", canRequestAds, status, privacyOptions); }
                public void ready(boolean loaded, int code) { emitSignal("ad_ready", loaded, code); }
                public void startFailed(String step, String why) { emitSignal("ad_start_failed", step, why == null ? "" : why); }
                public void finished(String placement, boolean rewarded) { emitSignal("ad_finished", placement, rewarded); }
                public void failed(String placement, String message) { emitSignal("ad_failed", placement, message == null ? "" : message); }
            });
            try {
                ads.start(testing);
            } catch (Throwable e) {
                emitSignal("ads_consent", false, 0, false);
            }
        });
    }

    @UsedByGodot
    public boolean adReady() {
        return ads != null && ads.isReady();
    }

    @UsedByGodot
    public void adShow(String placement) {
        Activity a = getActivity();
        if (a == null || ads == null) {
            emitSignal("ad_failed", placement, "Ads aren't ready yet");
            return;
        }
        a.runOnUiThread(() -> ads.show(placement));
    }

    @UsedByGodot
    public void adsPrivacyOptions() {
        Activity a = getActivity();
        if (a == null || ads == null) return;
        a.runOnUiThread(() -> ads.privacyOptions());
    }

    /** The four consent digits Google's form saved (ad storage, ad user data, ad personalisation, analytics). */
    @UsedByGodot
    public String consentValues() {
        Context c = getContext();
        if (c == null) return "";
        return c.getSharedPreferences(c.getPackageName() + "_preferences", Context.MODE_PRIVATE).getString("UMP_consentModeValues", "");
    }

    // --- analytics (Firebase, only in builds made with the Firebase file)

    @UsedByGodot
    public boolean analyticsBuilt() {
        Context c = getContext();
        return c != null && c.getResources().getIdentifier("google_app_id", "string", c.getPackageName()) != 0;
    }

    @UsedByGodot
    public void analyticsEnabled(boolean on) {
        FirebaseAnalytics fa = analytics();
        if (fa != null) fa.setAnalyticsCollectionEnabled(on);
    }

    /** params: a JSON object of text and numbers. */
    @UsedByGodot
    public void analyticsEvent(String name, String params) {
        FirebaseAnalytics fa = analytics();
        if (fa == null) return;
        Bundle b = new Bundle();
        try {
            JSONObject o = new JSONObject(params == null || params.isEmpty() ? "{}" : params);
            Iterator<String> keys = o.keys();
            while (keys.hasNext()) {
                String k = keys.next();
                Object v = o.get(k);
                if (v instanceof Integer || v instanceof Long) b.putLong(k, ((Number) v).longValue());
                else if (v instanceof Number) b.putDouble(k, ((Number) v).doubleValue());
                else b.putString(k, String.valueOf(v));
            }
        } catch (Exception ignored) {
        }
        fa.logEvent(name, b);
    }

    private FirebaseAnalytics analytics() {
        if (analytics != null) return analytics;
        Context c = getContext();
        if (c == null || !analyticsBuilt()) return null;
        try {
            analytics = FirebaseAnalytics.getInstance(c);
        } catch (Throwable ignored) {
        }
        return analytics;
    }

    // --- reminders

    @UsedByGodot
    public boolean notifyAllowed() {
        Context c = getContext();
        if (c == null) return false;
        return Build.VERSION.SDK_INT < 33 || c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED;
    }

    /** Asks for permission to show reminders (Android 13+). Answers notify_permission(granted). */
    @UsedByGodot
    public void notifyAsk() {
        Activity a = getActivity();
        if (a == null) return;
        if (notifyAllowed()) {
            emitSignal("notify_permission", true);
            return;
        }
        a.runOnUiThread(() -> a.requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, NOTIFY_REQUEST));
    }

    @UsedByGodot
    public void notifySchedule(int id, String title, String body, int seconds) {
        Context c = getContext();
        if (c == null || id < 1 || id > 6) return;
        Reminders.channel(c);
        Reminders.schedule(c, id, title, body, System.currentTimeMillis() + Math.max(1, seconds) * 1000L);
    }

    @UsedByGodot
    public void notifyCancelAll() {
        Context c = getContext();
        if (c != null) Reminders.cancelAll(c);
    }

    // --- rating and updates

    @UsedByGodot
    public void reviewRequest() {
        Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> {
            try {
                ReviewManager manager = ReviewManagerFactory.create(a);
                manager.requestReviewFlow().addOnCompleteListener(task -> {
                    if (!task.isSuccessful()) {
                        emitSignal("review_done", false);
                        return;
                    }
                    manager.launchReviewFlow(a, task.getResult()).addOnCompleteListener(t -> emitSignal("review_done", true));
                });
            } catch (Throwable e) {
                emitSignal("review_done", false);
            }
        });
    }

    /**
     * Looks for a newer version on Google Play and, if there is one, starts Google's full-screen
     * update straight away (as the first app did). Answers update_state(availability, versionCode, started).
     */
    @UsedByGodot
    public void updateCheck() {
        Activity a = getActivity();
        if (a == null) return;
        a.runOnUiThread(() -> {
            try {
                AppUpdateManager manager = AppUpdateManagerFactory.create(a);
                manager.getAppUpdateInfo().addOnSuccessListener(info -> {
                    int availability = info.updateAvailability();
                    boolean waiting = availability == UpdateAvailability.UPDATE_AVAILABLE
                        || availability == UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS;
                    boolean started = false;
                    if (waiting && info.isUpdateTypeAllowed(AppUpdateType.IMMEDIATE)) {
                        try {
                            started = manager.startUpdateFlowForResult(info, a, AppUpdateOptions.newBuilder(AppUpdateType.IMMEDIATE).build(), UPDATE_REQUEST);
                        } catch (Throwable ignored) {
                        }
                    }
                    emitSignal("update_state", availability, info.availableVersionCode(), started);
                }).addOnFailureListener(e -> emitSignal("update_state", 0, 0, false));
            } catch (Throwable e) {
                emitSignal("update_state", 0, 0, false);
            }
        });
    }

    /** The reminder whose tap opened the game (1-6), once; 0 when the game was opened another way. */
    @UsedByGodot
    public int reminderOpened() {
        Activity a = getActivity();
        if (a == null || a.getIntent() == null) return 0;
        int id = a.getIntent().getIntExtra(ReminderReceiver.EXTRA, 0);
        if (id != 0) a.getIntent().removeExtra(ReminderReceiver.EXTRA);
        return id;
    }

    @UsedByGodot
    public void openStore() {
        Activity a = getActivity();
        if (a == null) return;
        String id = a.getPackageName();
        a.runOnUiThread(() -> {
            try {
                a.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=" + id)));
            } catch (Throwable e) {
                a.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=" + id)));
            }
        });
    }

    /** Back on the map: put the game in the background, as the first app did. */
    @UsedByGodot
    public void minimize() {
        Activity a = getActivity();
        if (a != null) a.runOnUiThread(() -> a.moveTaskToBack(true));
    }

    @UsedByGodot
    public int versionCode() {
        Context c = getContext();
        try {
            android.content.pm.PackageInfo info = c.getPackageManager().getPackageInfo(c.getPackageName(), 0);
            return Build.VERSION.SDK_INT >= 28 ? (int) info.getLongVersionCode() : info.versionCode;
        } catch (Throwable e) {
            return 0;
        }
    }

    @Override
    public void onMainActivityResult(int requestCode, int resultCode, Intent data) {
        if (requestCode == UPDATE_REQUEST && resultCode != Activity.RESULT_OK) emitSignal("update_declined", resultCode);
    }

    @Override
    public void onMainRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        if (requestCode == NOTIFY_REQUEST) {
            emitSignal("notify_permission", grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED);
        }
    }
}
