package com.davicardoso.fichatreino;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;

import org.json.JSONArray;
import org.json.JSONObject;

/**
 * Lembretes de treino agendados pela página (2.2).
 * Guarda o JSON em SharedPreferences ("remind"/"data"), arma um alarme para o lembrete futuro mais
 * próximo e, quando ele vence, mostra a notificação: pula se você já treinou naquele dia (lastDone >= day)
 * e usa textMissed se o treino marcado anterior passou em branco (lastDone < prev).
 *
 * Observação: o smali da 2.2 (android/smali/.../Remind.smali) foi escrito à mão a partir desta lógica,
 * não compilado deste arquivo. Se recompilar pelo class2smali.py, confira o comportamento.
 */
public class Remind {
    static final String ACTION = "com.davicardoso.fichatreino.REMIND";

    static SharedPreferences prefs(Context c) {
        return c.getSharedPreferences("remind", 0);
    }

    static void set(Context c, String json) {
        prefs(c).edit().putString("data", json).commit();
        arm(c);
    }

    static JSONObject data(Context c) {
        try {
            return new JSONObject(prefs(c).getString("data", "{}"));
        } catch (Throwable e) {
            return new JSONObject();
        }
    }

    static PendingIntent pi(Context c) {
        Intent i = new Intent(c, RemindReceiver.class);
        i.setAction(ACTION);
        return PendingIntent.getBroadcast(c, 7, i, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
    }

    /** Arma o alarme para o próximo lembrete futuro. */
    static void arm(Context c) {
        AlarmManager am = (AlarmManager) c.getSystemService("alarm");
        if (am == null) return;
        PendingIntent p = pi(c);
        am.cancel(p);
        JSONArray items = data(c).optJSONArray("items");
        if (items == null) return;
        long now = System.currentTimeMillis(), best = Long.MAX_VALUE;
        for (int i = 0; i < items.length(); i++) {
            JSONObject it = items.optJSONObject(i);
            if (it == null) continue;
            long at = it.optLong("at");
            if (at > now && at < best) best = at;
        }
        if (best == Long.MAX_VALUE) return;
        try {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, best, p);
        } catch (SecurityException e) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, best, p);
        }
    }

    /** Mostra o lembrete que acabou de vencer (até 1 min adiantado, no máximo 6 h atrasado, nunca repetido). */
    static void fire(Context c) {
        JSONObject d = data(c);
        long lastDone = d.optLong("lastDone");
        JSONArray items = d.optJSONArray("items");
        if (items == null) return;
        long hi = System.currentTimeMillis() + 60000L;
        SharedPreferences sp = prefs(c);
        long thr = Math.max(hi - 21660000L, sp.getLong("shown", 0L));
        JSONObject pick = null;
        for (int i = 0; i < items.length(); i++) {
            JSONObject it = items.optJSONObject(i);
            if (it == null) continue;
            long at = it.optLong("at");
            if (at <= hi && at > thr) {
                pick = it;
                thr = at;
            }
        }
        if (pick == null) return;
        sp.edit().putLong("shown", thr).commit();
        if (lastDone >= pick.optLong("day")) return; // já treinou nesse dia
        String text = pick.optString("text");
        long prev = pick.optLong("prev");
        if (prev > 0 && lastDone < prev) {
            String m = pick.optString("textMissed");
            if (!m.isEmpty()) text = m; // "nunca falhe duas vezes"
        }
        notify(c, pick.optString("title"), text);
    }

    static void notify(Context c, String title, String text) {
        NotificationManager nm = (NotificationManager) c.getSystemService("notification");
        if (nm == null) return;
        Notification.Builder b;
        if (Build.VERSION.SDK_INT >= 26) {
            nm.createNotificationChannel(new NotificationChannel("lembrete", "Lembretes de treino", NotificationManager.IMPORTANCE_HIGH));
            b = new Notification.Builder(c, "lembrete");
        } else {
            b = new Notification.Builder(c);
            b.setPriority(Notification.PRIORITY_HIGH);
            b.setDefaults(Notification.DEFAULT_ALL);
        }
        int icon = c.getResources().getIdentifier("ic_stat", "drawable", c.getPackageName());
        if (icon == 0) icon = c.getApplicationInfo().icon;
        b.setSmallIcon(icon);
        b.setContentTitle(title);
        b.setContentText(text);
        b.setStyle(new Notification.BigTextStyle().bigText(text));
        b.setAutoCancel(true);
        b.setColor(0xFF2443D8);
        b.setCategory("reminder");
        Intent open = new Intent(c, MainActivity.class);
        open.setFlags(0x24000000);
        b.setContentIntent(PendingIntent.getActivity(c, 8, open, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
        nm.notify(2, b.build());
    }
}
