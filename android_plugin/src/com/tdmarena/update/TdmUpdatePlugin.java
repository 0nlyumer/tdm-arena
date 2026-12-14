package com.tdmarena.update;

// TDM Arena update plugin (child DU, 13 Dec 2026).
//
// Godot 4.3 has no AndroidRuntime singleton (that is 4.4+) and
// OS.set_restart_on_exit does not relaunch on Android, so the two
// things Omer asked for -- a real system notification with download
// progress and the game restarting + relaunching itself after an
// update -- need native code. This is a standard Godot Android
// plugin v2: GodotPluginRegistry discovers it from the manifest
// meta-data "org.godotengine.plugin.v2.TdmUpdate" ->
// "com.tdmarena.update.TdmUpdatePlugin" and registers it as the
// Engine singleton "TdmUpdate" for GDScript (updater.gd).
//
// Build/inject route (no Gradle in this VM): tools_src/
// build_update_plugin.py compiles this file with javac + d8 into a
// dex, then tools_src/inject_update_plugin.py adds the dex +
// manifest meta-data/permission to the exported APK and re-signs
// with the same debug keystore. See UPDATE-DU.md.

import android.Manifest;
import android.app.Activity;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;
import org.godotengine.godot.utils.ProcessPhoenix;

public class TdmUpdatePlugin extends GodotPlugin {
    private static final String CHANNEL_ID = "tdm_update";
    private static final int NOTIF_ID = 4711;
    private static final int PERM_REQUEST = 4712;

    public TdmUpdatePlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "TdmUpdate";
    }

    private NotificationManager notificationManager(Activity activity) {
        NotificationManager nm = (NotificationManager)
                activity.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null && Build.VERSION.SDK_INT >= 26
                && nm.getNotificationChannel(CHANNEL_ID) == null) {
            NotificationChannel channel = new NotificationChannel(
                    CHANNEL_ID, "Update download",
                    NotificationManager.IMPORTANCE_LOW);
            channel.setShowBadge(false);
            nm.createNotificationChannel(channel);
        }
        return nm;
    }

    /** Android 13+ runtime permission; no-op below / if granted. */
    @UsedByGodot
    public void requestNotificationPermission() {
        Activity activity = getActivity();
        if (activity == null || Build.VERSION.SDK_INT < 33) {
            return;
        }
        if (activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED) {
            activity.requestPermissions(
                    new String[]{Manifest.permission.POST_NOTIFICATIONS},
                    PERM_REQUEST);
        }
    }

    /** System notification-shade progress: % + MB done / MB total. */
    @UsedByGodot
    public void showProgress(int percent, int doneKb, int totalKb) {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }
        NotificationManager nm = notificationManager(activity);
        if (nm == null) {
            return;
        }
        int pct = Math.max(0, Math.min(100, percent));
        String text = pct + "%  •  " + (doneKb / 1024) + " / "
                + Math.max(1, totalKb / 1024) + " MB";
        Notification.Builder builder = Build.VERSION.SDK_INT >= 26
                ? new Notification.Builder(activity, CHANNEL_ID)
                : new Notification.Builder(activity);
        Intent launch = activity.getPackageManager()
                .getLaunchIntentForPackage(activity.getPackageName());
        if (launch != null) {
            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                    | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT
                    | (Build.VERSION.SDK_INT >= 23
                            ? PendingIntent.FLAG_IMMUTABLE : 0);
            builder.setContentIntent(PendingIntent.getActivity(
                    activity, 0, launch, flags));
        }
        builder.setSmallIcon(android.R.drawable.stat_sys_download)
                .setContentTitle("TDM Arena update")
                .setContentText(text)
                .setProgress(100, pct, totalKb <= 0)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .setShowWhen(false);
        try {
            nm.notify(NOTIF_ID, builder.build());
        } catch (SecurityException ignored) {
            // Permission denied: in-game pill still shows progress.
        }
    }

    @UsedByGodot
    public void clearNotification() {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }
        NotificationManager nm = (NotificationManager)
                activity.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null) {
            nm.cancel(NOTIF_ID);
        }
    }

    /**
     * Close + relaunch the game itself. ProcessPhoenix (bundled with
     * Godot's Android library, :phoenix process activity already in
     * the manifest) kills this process and relaunches the launch
     * intent, so the next boot mounts the downloaded pack. Falls
     * back to an AlarmManager-scheduled relaunch + finish.
     */
    @UsedByGodot
    public void restartApp() {
        Activity activity = getActivity();
        if (activity == null) {
            return;
        }
        clearNotification();
        Intent launch = activity.getPackageManager()
                .getLaunchIntentForPackage(activity.getPackageName());
        if (launch == null) {
            return;
        }
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK
                | Intent.FLAG_ACTIVITY_CLEAR_TASK);
        try {
            ProcessPhoenix.triggerRebirth(activity, launch);
            return;
        } catch (Exception ignored) {
            // fall through to AlarmManager route
        }
        try {
            android.app.AlarmManager alarm = (android.app.AlarmManager)
                    activity.getSystemService(Context.ALARM_SERVICE);
            int flags = PendingIntent.FLAG_UPDATE_CURRENT
                    | (Build.VERSION.SDK_INT >= 23
                            ? PendingIntent.FLAG_IMMUTABLE : 0);
            PendingIntent pi = PendingIntent.getActivity(
                    activity, 4713, launch, flags);
            long trigger = android.os.SystemClock.elapsedRealtime() + 700;
            if (alarm != null) {
                alarm.set(android.app.AlarmManager.ELAPSED_REALTIME_WAKEUP,
                        trigger, pi);
            }
        } catch (Exception ignored) {
        }
        activity.finishAffinity();
    }
}
