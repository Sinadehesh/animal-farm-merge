package com.sinadehesh.mergekeeper.plugin;

import android.app.Activity;
import android.os.Handler;
import android.os.Looper;

import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.UserMessagingPlatform;

import java.util.concurrent.atomic.AtomicBoolean;

/**
 * Rewarded video ads, with Google's consent form first (UMP), as in the first app: the same
 * AdMob app and the same rewarded ad unit. One ad is kept loaded; a watched ad loads the next.
 */
final class Ads {
    interface Events {
        void consent(boolean canRequestAds, int status, boolean privacyOptions);
        void ready(boolean loaded, int code);
        void startFailed(String step, String why);
        void finished(String placement, boolean rewarded);
        void failed(String placement, String message);
    }

    static final String UNIT = "ca-app-pub-1454905177805714/6296962299";
    static final String TEST_UNIT = "ca-app-pub-3940256099942544/5224354917"; // Google's test ad

    private final Activity activity;
    private final Events events;
    private final Handler main = new Handler(Looper.getMainLooper());
    private final AtomicBoolean started = new AtomicBoolean(false);
    private boolean testing = false;
    private RewardedAd ad;
    private boolean loading = false;
    private int retries = 0;

    Ads(Activity activity, Events events) {
        this.activity = activity;
        this.events = events;
    }

    /** Main thread. Asks for consent where the law needs it, then starts the ads. */
    void start(boolean testing) {
        this.testing = testing;
        ConsentInformation info = UserMessagingPlatform.getConsentInformation(activity);
        ConsentRequestParameters params = new ConsentRequestParameters.Builder().build();
        info.requestConsentInfoUpdate(activity, params,
            () -> UserMessagingPlatform.loadAndShowConsentFormIfRequired(activity, error -> {
                if (error != null) events.startFailed("form", error.getMessage());
                answered(info);
            }),
            error -> {
                events.startFailed("consent", error.getMessage());
                answered(info);
            });
        // A consent answer from an earlier start lets ads begin straight away.
        if (info.canRequestAds()) begin();
    }

    private void answered(ConsentInformation info) {
        boolean options = info.getPrivacyOptionsRequirementStatus() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED;
        events.consent(info.canRequestAds(), info.getConsentStatus(), options);
        if (info.canRequestAds()) begin();
    }

    private void begin() {
        if (!started.compareAndSet(false, true)) return;
        new Thread(() -> MobileAds.initialize(activity, status -> main.post(this::load))).start();
    }

    void privacyOptions() {
        UserMessagingPlatform.showPrivacyOptionsForm(activity, error -> answered(UserMessagingPlatform.getConsentInformation(activity)));
    }

    boolean isReady() {
        return ad != null;
    }

    private void load() {
        if (ad != null || loading) return;
        loading = true;
        RewardedAd.load(activity, testing ? TEST_UNIT : UNIT, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
            @Override
            public void onAdLoaded(RewardedAd loaded) {
                loading = false;
                retries = 0;
                ad = loaded;
                events.ready(true, 0);
            }

            @Override
            public void onAdFailedToLoad(LoadAdError error) {
                loading = false;
                ad = null;
                events.ready(false, error.getCode());
                // Try again later: 30 s, 1, 2, 4… up to 10 minutes.
                long wait = Math.min(600_000L, 30_000L << Math.min(retries++, 5));
                main.postDelayed(Ads.this::load, wait);
            }
        });
    }

    /** Main thread. */
    void show(String placement) {
        RewardedAd showing = ad;
        if (showing == null) {
            events.failed(placement, "No video is ready yet");
            load();
            return;
        }
        ad = null;
        final boolean[] earned = {false};
        showing.setFullScreenContentCallback(new FullScreenContentCallback() {
            @Override
            public void onAdDismissedFullScreenContent() {
                events.finished(placement, earned[0]);
                load();
            }

            @Override
            public void onAdFailedToShowFullScreenContent(AdError error) {
                events.failed(placement, error.getMessage());
                load();
            }
        });
        showing.show(activity, reward -> earned[0] = true);
    }
}
