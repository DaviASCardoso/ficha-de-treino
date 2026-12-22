package com.davicardoso.fichatreino;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

public class TimerReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent i) {
        String a = i == null ? null : i.getAction();
        try {
            if (Rest.ACT_SKIP.equals(a)) Rest.clear(c);
            else if (Rest.ACT_ADD.equals(a)) Rest.add(c, 30);
            else Rest.finished(c);
        } catch (Throwable ignored) {
        }
    }
}
