package com.sinadehesh.mergekeeper.plugin;

import android.app.AlarmManager;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.os.Build;

import org.json.JSONObject;

import java.util.Iterator;

/**
 * Local reminders, as the first app sent them: channel "reminders", ids 1-6 (energy, chest,
 * gift, fair, story, miss), the farm icon in orange. Kept in preferences so a restart of the
 * phone sets them again.
 */
final class Reminders {
    static final String CHANNEL = "reminders";
    private static final String PREFS = "mergekeeper_reminders";

    private Reminders() {
    }

    static void channel(Context context) {
        if (Build.VERSION.SDK_INT < 26) return;
        NotificationManager nm = context.getSystemService(NotificationManager.class);
        if (nm == null || nm.getNotificationChannel(CHANNEL) != null) return;
        NotificationChannel c = new NotificationChannel(CHANNEL, "Reminders", NotificationManager.IMPORTANCE_DEFAULT);
        c.setDescription("Energy, chests, gifts and the Fair");
        c.setLightColor(Color.parseColor("#E0962B"));
        nm.createNotificationChannel(c);
    }

    static void schedule(Context context, int id, String title, String body, long atMillis) {
        try {
            prefs(context).edit().putString(String.valueOf(id), new JSONObject()
                .put("title", title).put("body", body).put("at", atMillis).toString()).apply();
        } catch (Exception ignored) {
        }
        arm(context, id, title, body, atMillis);
    }

    static void cancelAll(Context context) {
        SharedPreferences p = prefs(context);
        AlarmManager alarms = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        for (int id = 1; id <= 6; id++) {
            if (alarms != null) alarms.cancel(intent(context, id, "", ""));
        }
        p.edit().clear().apply();
        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null) for (int id = 1; id <= 6; id++) nm.cancel(id);
    }

    /** After the phone restarts or the app is updated: set the reminders still to come. */
    static void rearm(Context context) {
        SharedPreferences p = prefs(context);
        long now = System.currentTimeMillis();
        Iterator<String> keys = p.getAll().keySet().iterator();
        while (keys.hasNext()) {
            String key = keys.next();
            try {
                JSONObject r = new JSONObject(p.getString(key, "{}"));
                long at = r.getLong("at");
                if (at > now) arm(context, Integer.parseInt(key), r.getString("title"), r.getString("body"), at);
            } catch (Exception ignored) {
            }
        }
    }

    static void forget(Context context, int id) {
        prefs(context).edit().remove(String.valueOf(id)).apply();
    }

    private static void arm(Context context, int id, String title, String body, long atMillis) {
        AlarmManager alarms = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        if (alarms == null) return;
        // Not exact, but it may fire while the phone sleeps (like the first app's reminders).
        alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent(context, id, title, body));
    }

    private static PendingIntent intent(Context context, int id, String title, String body) {
        Intent i = new Intent(context, ReminderReceiver.class)
            .setAction("com.sinadehesh.mergekeeper.REMINDER." + id)
            .putExtra("id", id).putExtra("title", title).putExtra("body", body);
        return PendingIntent.getBroadcast(context, id, i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    private static SharedPreferences prefs(Context context) {
        return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }
}
