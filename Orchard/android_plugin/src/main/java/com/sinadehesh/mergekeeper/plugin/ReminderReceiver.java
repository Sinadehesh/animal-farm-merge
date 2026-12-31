package com.sinadehesh.mergekeeper.plugin;

import android.Manifest;
import android.app.Notification;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.os.Build;

/** Shows a reminder when its time comes; a tap opens the game. */
public class ReminderReceiver extends BroadcastReceiver {
    static final String EXTRA = "mergekeeper_reminder";

    @Override
    public void onReceive(Context context, Intent intent) {
        int id = intent.getIntExtra("id", 0);
        Reminders.forget(context, id);
        if (Build.VERSION.SDK_INT >= 33
            && context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return;
        Reminders.channel(context);
        Intent open = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
        if (open != null) open.putExtra(EXTRA, id);
        PendingIntent tap = open == null ? null
            : PendingIntent.getActivity(context, id, open.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED),
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
        Notification.Builder b = Build.VERSION.SDK_INT >= 26
            ? new Notification.Builder(context, Reminders.CHANNEL)
            : new Notification.Builder(context);
        b.setSmallIcon(R.drawable.ic_stat_farm)
            .setColor(Color.parseColor("#E0962B"))
            .setContentTitle(intent.getStringExtra("title"))
            .setContentText(intent.getStringExtra("body"))
            .setStyle(new Notification.BigTextStyle().bigText(intent.getStringExtra("body")))
            .setAutoCancel(true);
        if (tap != null) b.setContentIntent(tap);
        NotificationManager nm = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null) nm.notify(id, b.build());
    }
}
