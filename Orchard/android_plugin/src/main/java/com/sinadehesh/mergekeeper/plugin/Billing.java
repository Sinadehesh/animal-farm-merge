package com.sinadehesh.mergekeeper.plugin;

import android.app.Activity;

import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.ConsumeParams;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Google Play purchases, the same 15 one-time products the first app sold. Every product is used
 * up (consumed) once the game has given what was bought, so it can be bought again.
 */
final class Billing {
    interface Events {
        void ready(boolean ok, String products);
        void purchased(String product, String token, String order);
        void pending(String product);
        void failed(String product, int code, String message);
        void consumed(String token, boolean ok);
    }

    private final Activity activity;
    private final Events events;
    private final Map<String, ProductDetails> details = new HashMap<>();
    private BillingClient client;
    private List<String> ids = new ArrayList<>();
    private String buying = "";

    Billing(Activity activity, Events events) {
        this.activity = activity;
        this.events = events;
    }

    void start(String[] productIds) {
        ids = new ArrayList<>();
        for (String id : productIds) if (!id.trim().isEmpty()) ids.add(id.trim());
        if (client == null) {
            client = BillingClient.newBuilder(activity)
                .setListener(this::updated)
                .enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
                .enableAutoServiceReconnection()
                .build();
        }
        if (client.isReady()) {
            query();
            return;
        }
        client.startConnection(new BillingClientStateListener() {
            @Override
            public void onBillingSetupFinished(BillingResult result) {
                if (result.getResponseCode() == BillingClient.BillingResponseCode.OK) query();
                else events.ready(false, "{}");
            }

            @Override
            public void onBillingServiceDisconnected() {
                // Reconnects by itself (enableAutoServiceReconnection).
            }
        });
    }

    private void query() {
        List<QueryProductDetailsParams.Product> list = new ArrayList<>();
        for (String id : ids) {
            list.add(QueryProductDetailsParams.Product.newBuilder().setProductId(id).setProductType(BillingClient.ProductType.INAPP).build());
        }
        if (list.isEmpty()) {
            events.ready(true, "{}");
            return;
        }
        client.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(list).build(), (result, found) -> {
            JSONObject prices = new JSONObject();
            if (result.getResponseCode() == BillingClient.BillingResponseCode.OK && found != null) {
                for (ProductDetails d : found.getProductDetailsList()) {
                    details.put(d.getProductId(), d);
                    ProductDetails.OneTimePurchaseOfferDetails offer = d.getOneTimePurchaseOfferDetails();
                    if (offer == null) continue;
                    try {
                        prices.put(d.getProductId(), new JSONObject()
                            .put("price", offer.getFormattedPrice())
                            .put("micros", offer.getPriceAmountMicros())
                            .put("currency", offer.getPriceCurrencyCode()));
                    } catch (Exception ignored) {
                    }
                }
            }
            events.ready(result.getResponseCode() == BillingClient.BillingResponseCode.OK, prices.toString());
            restore();
        });
    }

    /** Purchases already paid for but not yet given (the app was closed, or it was pending). */
    void restore() {
        if (client == null || !client.isReady()) return;
        client.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(BillingClient.ProductType.INAPP).build(), (result, purchases) -> {
            if (result.getResponseCode() != BillingClient.BillingResponseCode.OK || purchases == null) return;
            for (Purchase p : purchases) report(p);
        });
    }

    void buy(String id) {
        ProductDetails d = details.get(id);
        if (client == null || !client.isReady() || d == null) {
            events.failed(id, -1, "The store isn't ready yet");
            return;
        }
        buying = id;
        List<BillingFlowParams.ProductDetailsParams> list = new ArrayList<>();
        list.add(BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(d).build());
        BillingResult result = client.launchBillingFlow(activity, BillingFlowParams.newBuilder().setProductDetailsParamsList(list).build());
        if (result.getResponseCode() != BillingClient.BillingResponseCode.OK) events.failed(id, result.getResponseCode(), result.getDebugMessage());
    }

    void consume(String token) {
        if (client == null || !client.isReady()) {
            events.consumed(token, false);
            return;
        }
        client.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(token).build(),
            (result, t) -> events.consumed(token, result.getResponseCode() == BillingClient.BillingResponseCode.OK));
    }

    private void updated(BillingResult result, List<Purchase> purchases) {
        int code = result.getResponseCode();
        if (code == BillingClient.BillingResponseCode.OK && purchases != null) {
            for (Purchase p : purchases) report(p);
        } else if (code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED) {
            restore();
        } else {
            events.failed(buying, code, result.getDebugMessage());
        }
    }

    private void report(Purchase p) {
        String product = p.getProducts().isEmpty() ? "" : p.getProducts().get(0);
        if (p.getPurchaseState() == Purchase.PurchaseState.PURCHASED) {
            String order = p.getOrderId() == null ? "" : p.getOrderId();
            events.purchased(product, p.getPurchaseToken(), order);
        } else if (p.getPurchaseState() == Purchase.PurchaseState.PENDING) {
            events.pending(product);
        }
    }
}
