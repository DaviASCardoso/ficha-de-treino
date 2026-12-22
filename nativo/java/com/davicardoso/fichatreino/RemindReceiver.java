package com.davicardoso.fichatreino;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** REMIND: mostra o lembrete. Depois dele, e em BOOT_COMPLETED / MY_PACKAGE_REPLACED, arma o próximo. */
public class RemindReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent i) {
        String a = i != null ? i.getAction() : null;
        if (Remind.ACTION.equals(a)) {
            try {
                Remind.fire(c);
            } catch (Throwable ignored) {
            }
        }
        try {
            Remind.arm(c);
        } catch (Throwable ignored) {
        }
    }
}
