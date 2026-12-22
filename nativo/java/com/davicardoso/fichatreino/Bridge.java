package com.davicardoso.fichatreino;

import android.content.Context;
import android.graphics.Color;
import android.webkit.JavascriptInterface;

public class Bridge {
    private final Context ctx;

    public Bridge(Context c) {
        ctx = c;
    }

    /** Compatível com as versões antigas da página: só o tempo. */
    @JavascriptInterface
    public void startTimer(int seconds) {
        startRest(seconds, "Descanso", "", "#2443D8");
    }

    /** Agenda o fim do descanso e mostra a notificação com a contagem. */
    @JavascriptInterface
    public void startRest(int seconds, String title, String text, String color) {
        try {
            if (ctx instanceof MainActivity) ((MainActivity) ctx).askNotifications();
            int c;
            try {
                c = Color.parseColor(color);
            } catch (Throwable e) {
                c = 0xFF2443D8;
            }
            Rest.start(ctx, System.currentTimeMillis() + seconds * 1000L, title, text, c);
        } catch (Throwable ignored) {
        }
    }

    @JavascriptInterface
    public void cancelTimer() {
        try {
            Rest.clear(ctx);
        } catch (Throwable ignored) {
        }
    }

    /** Fim do descanso em andamento (ms desde 1970) ou "0". A página usa pra acompanhar o +30 s e o Pular da notificação. */
    @JavascriptInterface
    public String restEnd() {
        try {
            return String.valueOf(Rest.end(ctx));
        } catch (Throwable e) {
            return "0";
        }
    }

    /**
     * Lembretes de treino (2.2). A página manda {"lastDone":ms,"items":[{at,day,prev,title,text,textMissed}]};
     * o Android guarda e arma o próximo alarme. Só pede permissão de notificação se houver algum lembrete.
     */
    @JavascriptInterface
    public void setReminders(String json) {
        try {
            Remind.set(ctx, json);
            if (json.contains("\"at\"") && ctx instanceof MainActivity) ((MainActivity) ctx).askNotifications();
        } catch (Throwable ignored) {
        }
    }
}
