package com.sinadehesh.mergekeeper.plugin;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Sets the reminders again after the phone restarts or the app is updated. */
public class BootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        Reminders.rearm(context);
    }
}
