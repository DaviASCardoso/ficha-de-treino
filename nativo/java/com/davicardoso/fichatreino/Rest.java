package com.davicardoso.fichatreino;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.media.AudioAttributes;
import android.os.Build;
import android.os.SystemClock;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.widget.RemoteViews;

/** Descanso entre séries: alarme exato, vibração no fim e notificação com contagem regressiva. */
final class Rest {
    static final String ACT_SKIP = "com.davicardoso.fichatreino.SKIP";
    static final String ACT_ADD = "com.davicardoso.fichatreino.ADD";
    private static final String CH_RUN = "descanso";
    private static final String CH_END = "descanso_fim";
    private static final int NID = 1;
    private static final int IMMUTABLE = 0x04000000, UPDATE = 0x08000000;

    private Rest() {
    }

    private static SharedPreferences prefs(Context c) {
        return c.getSharedPreferences("rest", 0);
    }

    static long end(Context c) {
        long e = prefs(c).getLong("end", 0L);
        return e > System.currentTimeMillis() ? e : 0L;
    }

    private static PendingIntent alarmPi(Context c) {
        return PendingIntent.getBroadcast(c, 1, new Intent(c, TimerReceiver.class), UPDATE | IMMUTABLE);
    }

    private static PendingIntent actionPi(Context c, String action, int code) {
        return PendingIntent.getBroadcast(c, code, new Intent(c, TimerReceiver.class).setAction(action), UPDATE | IMMUTABLE);
    }

    private static PendingIntent openPi(Context c) {
        Intent i = new Intent(c, MainActivity.class).setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        return PendingIntent.getActivity(c, 4, i, UPDATE | IMMUTABLE);
    }

    static void start(Context c, long endWall, String title, String text, int color) {
        prefs(c).edit().putLong("end", endWall).putString("title", title == null ? "" : title)
                .putString("text", text == null ? "" : text).putInt("color", color).apply();
        schedule(c, endWall);
        showRunning(c);
    }

    static void add(Context c, int seconds) {
        long e = end(c);
        if (e == 0L) return;
        e += seconds * 1000L;
        prefs(c).edit().putLong("end", e).apply();
        schedule(c, e);
        showRunning(c);
    }

    static void clear(Context c) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        if (am != null) am.cancel(alarmPi(c));
        prefs(c).edit().putLong("end", 0L).apply();
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        if (nm != null) nm.cancel(NID);
    }

    private static void schedule(Context c, long endWall) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        PendingIntent pi = alarmPi(c);
        am.cancel(pi);
        long at = SystemClock.elapsedRealtime() + Math.max(0L, endWall - System.currentTimeMillis());
        try {
            am.setExactAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, at, pi);
        } catch (SecurityException e) {
            am.setAndAllowWhileIdle(AlarmManager.ELAPSED_REALTIME_WAKEUP, at, pi);
        }
    }

    private static int res(Context c, String name, String type) {
        return c.getResources().getIdentifier(name, type, c.getPackageName());
    }

    private static Notification.Builder builder(Context c, NotificationManager nm, String channel, String channelName, boolean high) {
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel ch = new NotificationChannel(channel, channelName,
                    high ? NotificationManager.IMPORTANCE_HIGH : NotificationManager.IMPORTANCE_LOW);
            ch.setSound(null, null);
            ch.enableVibration(false);
            ch.setShowBadge(false);
            ch.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC);
            nm.createNotificationChannel(ch);
            return new Notification.Builder(c, channel);
        }
        Notification.Builder b = new Notification.Builder(c);
        b.setPriority(high ? Notification.PRIORITY_HIGH : Notification.PRIORITY_LOW);
        return b;
    }

    /** O conteúdo próprio da notificação: contagem regressiva grande à esquerda, textos à direita. */
    private static RemoteViews view(Context c, long left, String title, String text) {
        RemoteViews v = new RemoteViews(c.getPackageName(), res(c, "notif_rest", "layout"));
        int idTime = res(c, "n_time", "id");
        v.setChronometer(idTime, SystemClock.elapsedRealtime() + left, null, true);
        v.setChronometerCountDown(idTime, true);
        v.setTextViewText(res(c, "n_title", "id"), title);
        v.setTextViewText(res(c, "n_text", "id"), text);
        return v;
    }

    private static void common(Context c, Notification.Builder b, int color, String title, String text) {
        b.setSmallIcon(res(c, "ic_stat", "drawable"));
        b.setColor(color);
        b.setContentTitle(title);
        b.setContentText(text);
        b.setOnlyAlertOnce(true);
        b.setCategory(Notification.CATEGORY_ALARM);
        b.setVisibility(Notification.VISIBILITY_PUBLIC);
        b.setContentIntent(openPi(c));
    }

    private static void actions(Context c, Notification.Builder b) {
        b.addAction(new Notification.Action.Builder(null, "+30 s", actionPi(c, ACT_ADD, 2)).build());
        b.addAction(new Notification.Action.Builder(null, "Pular descanso", actionPi(c, ACT_SKIP, 3)).build());
    }

    /** Notificação fixa enquanto o descanso corre: contagem grande, o que vem a seguir, +30 s e Pular. */
    private static void showRunning(Context c) {
        try {
            NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            SharedPreferences p = prefs(c);
            long endWall = p.getLong("end", 0L);
            long left = endWall - System.currentTimeMillis();
            if (left <= 0L) return;
            String title = p.getString("title", "Descanso");
            String text = p.getString("text", "");
            Notification.Builder b = builder(c, nm, CH_RUN, "Descanso entre séries", false);
            common(c, b, p.getInt("color", 0xFF2443D8), title, text);
            b.setCustomContentView(view(c, left, title, text));
            b.setStyle(new Notification.DecoratedCustomViewStyle());
            b.setWhen(endWall);
            b.setShowWhen(true);
            b.setUsesChronometer(true);
            b.setChronometerCountDown(true);
            b.setOngoing(true);
            actions(c, b);
            nm.notify(NID, b.build());
        } catch (Throwable ignored) {
        }
    }

    /** Fim do descanso: vibra forte (mesmo com a tela desligada) e troca a notificação pelo aviso da próxima série. */
    static void finished(Context c) {
        SharedPreferences p = prefs(c);
        String text = p.getString("text", "");
        String title = p.getString("title", "");
        if (title.length() > 0 && text.length() > 0) text = title + " \u00b7 " + text;
        else if (title.length() > 0) text = title;
        int color = p.getInt("color", 0xFF2443D8);
        p.edit().putLong("end", 0L).apply();
        vibrate(c);
        try {
            NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
            if (nm == null) return;
            nm.cancel(NID);
            Notification.Builder b = builder(c, nm, CH_END, "Fim do descanso", true);
            common(c, b, color, "Descanso acabou", text.length() > 0 ? text : "Bora pra próxima série");
            b.setAutoCancel(true);
            if (Build.VERSION.SDK_INT >= 26) b.setTimeoutAfter(45000L);
            nm.notify(NID, b.build());
        } catch (Throwable ignored) {
        }
    }

    private static void vibrate(Context c) {
        try {
            Vibrator vb = (Vibrator) c.getSystemService(Context.VIBRATOR_SERVICE);
            if (vb == null) return;
            long[] t = {0, 350, 80, 350, 80, 350, 80, 350};
            int[] a = {0, 255, 0, 255, 0, 255, 0, 255};
            if (Build.VERSION.SDK_INT >= 26) {
                vb.vibrate(VibrationEffect.createWaveform(t, a, -1),
                        new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build());
            } else {
                vb.vibrate(t, -1);
            }
        } catch (Throwable ignored) {
        }
    }
}
