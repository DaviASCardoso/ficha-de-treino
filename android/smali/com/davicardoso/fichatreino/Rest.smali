.class final Lcom/davicardoso/fichatreino/Rest;
.super Ljava/lang/Object;

.field static final ACT_SKIP:Ljava/lang/String; = "com.davicardoso.fichatreino.SKIP"
.field static final ACT_ADD:Ljava/lang/String; = "com.davicardoso.fichatreino.ADD"
.field private static final CH_RUN:Ljava/lang/String; = "descanso"
.field private static final CH_END:Ljava/lang/String; = "descanso_fim"
.field private static final NID:I = 0x1
.field private static final IMMUTABLE:I = 0x4000000
.field private static final UPDATE:I = 0x8000000

.method private constructor <init>()V
    .registers 2
    move-object v0, p0
    invoke-direct {v0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method private static prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .registers 4
    move-object v0, p0
    const-string v1, "rest"
    const v2, 0x0
    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    return-object v0
.end method

.method static end(Landroid/content/Context;)J
    .registers 7
    move-object v2, p0
    invoke-static {v2}, Lcom/davicardoso/fichatreino/Rest;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v2
    const-string v3, "end"
    const-wide v4, 0x0L
    invoke-interface {v2, v3, v4, v5}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J
    move-result-wide v2
    move-wide v0, v2
    move-wide v2, v0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v4
    cmp-long v2, v2, v4
    if-lez v2, :L25
    move-wide v2, v0
    goto :L26
    :L25
    const-wide v2, 0x0L
    :L26
    return-wide v2
.end method

.method private static alarmPi(Landroid/content/Context;)Landroid/app/PendingIntent;
    .registers 7
    move-object v0, p0
    const v1, 0x1
    new-instance v2, Landroid/content/Intent;
    move-object v3, v2
    move-object v4, p0
    const-class v5, Lcom/davicardoso/fichatreino/TimerReceiver;
    invoke-direct {v3, v4, v5}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const v3, 0xc000000
    invoke-static {v0, v1, v2, v3}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v0
    return-object v0
.end method

.method private static actionPi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    .registers 9
    move-object v0, p0
    move v1, p2
    new-instance v2, Landroid/content/Intent;
    move-object v3, v2
    move-object v4, p0
    const-class v5, Lcom/davicardoso/fichatreino/TimerReceiver;
    invoke-direct {v3, v4, v5}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    move-object v3, p1
    invoke-virtual {v2, v3}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;
    move-result-object v2
    const v3, 0xc000000
    invoke-static {v0, v1, v2, v3}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v0
    return-object v0
.end method

.method private static openPi(Landroid/content/Context;)Landroid/app/PendingIntent;
    .registers 6
    new-instance v1, Landroid/content/Intent;
    move-object v2, v1
    move-object v3, p0
    const-class v4, Lcom/davicardoso/fichatreino/MainActivity;
    invoke-direct {v2, v3, v4}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const v2, 0x24000000
    invoke-virtual {v1, v2}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;
    move-result-object v1
    move-object v0, v1
    move-object v1, p0
    const v2, 0x4
    move-object v3, v0
    const v4, 0xc000000
    invoke-static {v1, v2, v3, v4}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v1
    return-object v1
.end method

.method static start(Landroid/content/Context;JLjava/lang/String;Ljava/lang/String;I)V
    .registers 10
    move-object v0, p0
    invoke-static {v0}, Lcom/davicardoso/fichatreino/Rest;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "end"
    move-wide v2, p1
    invoke-interface {v0, v1, v2, v3}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "title"
    move-object v2, p3
    if-nez v2, :L28
    const-string v2, ""
    goto :L29
    :L28
    move-object v2, p3
    :L29
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "text"
    move-object v2, p4
    if-nez v2, :L46
    const-string v2, ""
    goto :L48
    :L46
    move-object v2, p4
    :L48
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "color"
    move v2, p5
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V
    move-object v0, p0
    move-wide v1, p1
    invoke-static {v0, v1, v2}, Lcom/davicardoso/fichatreino/Rest;->schedule(Landroid/content/Context;J)V
    move-object v0, p0
    invoke-static {v0}, Lcom/davicardoso/fichatreino/Rest;->showRunning(Landroid/content/Context;)V
    return-void
.end method

.method static add(Landroid/content/Context;I)V
    .registers 10
    move-object v2, p0
    invoke-static {v2}, Lcom/davicardoso/fichatreino/Rest;->end(Landroid/content/Context;)J
    move-result-wide v2
    move-wide v0, v2
    move-wide v2, v0
    const-wide v4, 0x0L
    cmp-long v2, v2, v4
    if-nez v2, :L12
    return-void
    :L12
    move-wide v2, v0
    move v4, p1
    int-to-long v4, v4
    const-wide v6, 0x3e8L
    mul-long/2addr v4, v6
    add-long/2addr v2, v4
    move-wide v0, v2
    move-object v2, p0
    invoke-static {v2}, Lcom/davicardoso/fichatreino/Rest;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v2
    invoke-interface {v2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v2
    const-string v3, "end"
    move-wide v4, v0
    invoke-interface {v2, v3, v4, v5}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;
    move-result-object v2
    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->apply()V
    move-object v2, p0
    move-wide v3, v0
    invoke-static {v2, v3, v4}, Lcom/davicardoso/fichatreino/Rest;->schedule(Landroid/content/Context;J)V
    move-object v2, p0
    invoke-static {v2}, Lcom/davicardoso/fichatreino/Rest;->showRunning(Landroid/content/Context;)V
    return-void
.end method

.method static clear(Landroid/content/Context;)V
    .registers 7
    move-object v2, p0
    const-string v3, "alarm"
    invoke-virtual {v2, v3}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/app/AlarmManager;
    move-object v0, v2
    move-object v2, v0
    if-eqz v2, :L22
    move-object v2, v0
    move-object v3, p0
    invoke-static {v3}, Lcom/davicardoso/fichatreino/Rest;->alarmPi(Landroid/content/Context;)Landroid/app/PendingIntent;
    move-result-object v3
    invoke-virtual {v2, v3}, Landroid/app/AlarmManager;->cancel(Landroid/app/PendingIntent;)V
    :L22
    move-object v2, p0
    invoke-static {v2}, Lcom/davicardoso/fichatreino/Rest;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v2
    invoke-interface {v2}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v2
    const-string v3, "end"
    const-wide v4, 0x0L
    invoke-interface {v2, v3, v4, v5}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;
    move-result-object v2
    invoke-interface {v2}, Landroid/content/SharedPreferences$Editor;->apply()V
    move-object v2, p0
    const-string v3, "notification"
    invoke-virtual {v2, v3}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v2
    check-cast v2, Landroid/app/NotificationManager;
    move-object v1, v2
    move-object v2, v1
    if-eqz v2, :L63
    move-object v2, v1
    const v3, 0x1
    invoke-virtual {v2, v3}, Landroid/app/NotificationManager;->cancel(I)V
    :L63
    return-void
.end method

.method private static schedule(Landroid/content/Context;J)V
    .registers 16
    move-object v5, p0
    const-string v6, "alarm"
    invoke-virtual {v5, v6}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v5
    check-cast v5, Landroid/app/AlarmManager;
    move-object v0, v5
    move-object v5, v0
    if-nez v5, :L15
    return-void
    :L15
    move-object v5, p0
    invoke-static {v5}, Lcom/davicardoso/fichatreino/Rest;->alarmPi(Landroid/content/Context;)Landroid/app/PendingIntent;
    move-result-object v5
    move-object v1, v5
    move-object v5, v0
    move-object v6, v1
    invoke-virtual {v5, v6}, Landroid/app/AlarmManager;->cancel(Landroid/app/PendingIntent;)V
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v5
    const-wide v7, 0x0L
    move-wide v9, p1
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v11
    sub-long/2addr v9, v11
    invoke-static {v7, v8, v9, v10}, Ljava/lang/Math;->max(JJ)J
    move-result-wide v7
    add-long/2addr v5, v7
    move-wide v2, v5
    :L42
    move-object v5, v0
    const v6, 0x2
    move-wide v7, v2
    move-object v9, v1
    invoke-virtual {v5, v6, v7, v8, v9}, Landroid/app/AlarmManager;->setExactAndAllowWhileIdle(IJLandroid/app/PendingIntent;)V
    :L51
    goto :L65
    :L54
    move-exception v5
    move-object v4, v5
    move-object v5, v0
    const v6, 0x2
    move-wide v7, v2
    move-object v9, v1
    invoke-virtual {v5, v6, v7, v8, v9}, Landroid/app/AlarmManager;->setAndAllowWhileIdle(IJLandroid/app/PendingIntent;)V
    :L65
    return-void
    .catch Ljava/lang/SecurityException; {:L42 .. :L51} :L54
.end method

.method private static res(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)I
    .registers 7
    move-object v0, p0
    invoke-virtual {v0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;
    move-result-object v0
    move-object v1, p1
    move-object v2, p2
    move-object v3, p0
    invoke-virtual {v3}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v0, v1, v2, v3}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I
    move-result v0
    return v0
.end method

.method private static builder(Landroid/content/Context;Landroid/app/NotificationManager;Ljava/lang/String;Ljava/lang/String;Z)Landroid/app/Notification$Builder;
    .registers 11
    sget v1, Landroid/os/Build$VERSION;->SDK_INT:I
    const v2, 0x1a
    if-lt v1, v2, :L70
    new-instance v1, Landroid/app/NotificationChannel;
    move-object v2, v1
    move-object v3, p2
    move-object v4, p3
    move v5, p4
    if-eqz v5, :L23
    const v5, 0x4
    goto :L24
    :L23
    const v5, 0x2
    :L24
    invoke-direct {v2, v3, v4, v5}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V
    move-object v0, v1
    move-object v1, v0
    const v2, 0x0
    const v3, 0x0
    invoke-virtual {v1, v2, v3}, Landroid/app/NotificationChannel;->setSound(Landroid/net/Uri;Landroid/media/AudioAttributes;)V
    move-object v1, v0
    const v2, 0x0
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->enableVibration(Z)V
    move-object v1, v0
    const v2, 0x0
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setShowBadge(Z)V
    move-object v1, v0
    const v2, 0x1
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setLockscreenVisibility(I)V
    move-object v1, p1
    move-object v2, v0
    invoke-virtual {v1, v2}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V
    new-instance v1, Landroid/app/Notification$Builder;
    move-object v2, v1
    move-object v3, p0
    move-object v4, p2
    invoke-direct {v2, v3, v4}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V
    return-object v1
    :L70
    new-instance v1, Landroid/app/Notification$Builder;
    move-object v2, v1
    move-object v3, p0
    invoke-direct {v2, v3}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;)V
    move-object v0, v1
    move-object v1, v0
    move v2, p4
    if-eqz v2, :L91
    const v2, 0x1
    goto :L92
    :L91
    const v2, -0x1
    :L92
    invoke-virtual {v1, v2}, Landroid/app/Notification$Builder;->setPriority(I)Landroid/app/Notification$Builder;
    move-result-object v1
    move-object v1, v0
    return-object v1
.end method

.method private static view(Landroid/content/Context;JLjava/lang/String;Ljava/lang/String;)Landroid/widget/RemoteViews;
    .registers 13
    new-instance v2, Landroid/widget/RemoteViews;
    move-object v3, v2
    move-object v4, p0
    invoke-virtual {v4}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v4
    move-object v5, p0
    const-string v6, "notif_rest"
    const-string v7, "layout"
    invoke-static {v5, v6, v7}, Lcom/davicardoso/fichatreino/Rest;->res(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)I
    move-result v5
    invoke-direct {v3, v4, v5}, Landroid/widget/RemoteViews;-><init>(Ljava/lang/String;I)V
    move-object v0, v2
    move-object v2, p0
    const-string v3, "n_time"
    const-string v4, "id"
    invoke-static {v2, v3, v4}, Lcom/davicardoso/fichatreino/Rest;->res(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)I
    move-result v2
    move v1, v2
    move-object v2, v0
    move v3, v1
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J
    move-result-wide v4
    move-wide v6, p1
    add-long/2addr v4, v6
    const v6, 0x0
    const v7, 0x1
    invoke-virtual/range {v2 .. v7}, Landroid/widget/RemoteViews;->setChronometer(IJLjava/lang/String;Z)V
    move-object v2, v0
    move v3, v1
    const v4, 0x1
    invoke-virtual {v2, v3, v4}, Landroid/widget/RemoteViews;->setChronometerCountDown(IZ)V
    move-object v2, v0
    move-object v3, p0
    const-string v4, "n_title"
    const-string v5, "id"
    invoke-static {v3, v4, v5}, Lcom/davicardoso/fichatreino/Rest;->res(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)I
    move-result v3
    move-object v4, p3
    invoke-virtual {v2, v3, v4}, Landroid/widget/RemoteViews;->setTextViewText(ILjava/lang/CharSequence;)V
    move-object v2, v0
    move-object v3, p0
    const-string v4, "n_text"
    const-string v5, "id"
    invoke-static {v3, v4, v5}, Lcom/davicardoso/fichatreino/Rest;->res(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)I
    move-result v3
    move-object v4, p4
    invoke-virtual {v2, v3, v4}, Landroid/widget/RemoteViews;->setTextViewText(ILjava/lang/CharSequence;)V
    move-object v2, v0
    return-object v2
.end method

.method private static common(Landroid/content/Context;Landroid/app/Notification$Builder;ILjava/lang/String;Ljava/lang/String;)V
    .registers 9
    move-object v0, p1
    move-object v1, p0
    const-string v2, "ic_stat"
    const-string v3, "drawable"
    invoke-static {v1, v2, v3}, Lcom/davicardoso/fichatreino/Rest;->res(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)I
    move-result v1
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    move v1, p2
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setColor(I)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    move-object v1, p3
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    move-object v1, p4
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    const v1, 0x1
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    const-string v1, "alarm"
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setCategory(Ljava/lang/String;)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    const v1, 0x1
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setVisibility(I)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    move-object v1, p0
    invoke-static {v1}, Lcom/davicardoso/fichatreino/Rest;->openPi(Landroid/content/Context;)Landroid/app/PendingIntent;
    move-result-object v1
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;
    move-result-object v0
    return-void
.end method

.method private static actions(Landroid/content/Context;Landroid/app/Notification$Builder;)V
    .registers 10
    move-object v0, p1
    new-instance v1, Landroid/app/Notification$Action$Builder;
    move-object v2, v1
    const v3, 0x0
    const-string v4, "+30 s"
    move-object v5, p0
    const-string v6, "com.davicardoso.fichatreino.ADD"
    const v7, 0x2
    invoke-static {v5, v6, v7}, Lcom/davicardoso/fichatreino/Rest;->actionPi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v5
    invoke-direct {v2, v3, v4, v5}, Landroid/app/Notification$Action$Builder;-><init>(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V
    invoke-virtual {v1}, Landroid/app/Notification$Action$Builder;->build()Landroid/app/Notification$Action;
    move-result-object v1
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->addAction(Landroid/app/Notification$Action;)Landroid/app/Notification$Builder;
    move-result-object v0
    move-object v0, p1
    new-instance v1, Landroid/app/Notification$Action$Builder;
    move-object v2, v1
    const v3, 0x0
    const-string v4, "Pular descanso"
    move-object v5, p0
    const-string v6, "com.davicardoso.fichatreino.SKIP"
    const v7, 0x3
    invoke-static {v5, v6, v7}, Lcom/davicardoso/fichatreino/Rest;->actionPi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    move-result-object v5
    invoke-direct {v2, v3, v4, v5}, Landroid/app/Notification$Action$Builder;-><init>(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V
    invoke-virtual {v1}, Landroid/app/Notification$Action$Builder;->build()Landroid/app/Notification$Action;
    move-result-object v1
    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->addAction(Landroid/app/Notification$Action;)Landroid/app/Notification$Builder;
    move-result-object v0
    return-void
.end method

.method private static showRunning(Landroid/content/Context;)V
    .registers 16
    :L0
    move-object v9, p0
    const-string v10, "notification"
    invoke-virtual {v9, v10}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v9
    check-cast v9, Landroid/app/NotificationManager;
    move-object v0, v9
    move-object v9, v0
    if-nez v9, :L15
    :L14
    return-void
    :L15
    move-object v9, p0
    invoke-static {v9}, Lcom/davicardoso/fichatreino/Rest;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v9
    move-object v1, v9
    move-object v9, v1
    const-string v10, "end"
    const-wide v11, 0x0L
    invoke-interface {v9, v10, v11, v12}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J
    move-result-wide v9
    move-wide v2, v9
    move-wide v9, v2
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v11
    sub-long/2addr v9, v11
    move-wide v4, v9
    move-wide v9, v4
    const-wide v11, 0x0L
    cmp-long v9, v9, v11
    if-gtz v9, :L45
    :L44
    return-void
    :L45
    move-object v9, v1
    const-string v10, "title"
    const-string v11, "Descanso"
    invoke-interface {v9, v10, v11}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    move-object v6, v9
    move-object v9, v1
    const-string v10, "text"
    const-string v11, ""
    invoke-interface {v9, v10, v11}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v9
    move-object v7, v9
    move-object v9, p0
    move-object v10, v0
    const-string v11, "descanso"
    const-string v12, "Descanso entre s\u00e9ries"
    const v13, 0x0
    invoke-static {v9, v10, v11, v12, v13}, Lcom/davicardoso/fichatreino/Rest;->builder(Landroid/content/Context;Landroid/app/NotificationManager;Ljava/lang/String;Ljava/lang/String;Z)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v8, v9
    move-object v9, p0
    move-object v10, v8
    move-object v11, v1
    const-string v12, "color"
    const v13, -0xdbbc28
    invoke-interface {v11, v12, v13}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I
    move-result v11
    move-object v12, v6
    move-object v13, v7
    invoke-static {v9, v10, v11, v12, v13}, Lcom/davicardoso/fichatreino/Rest;->common(Landroid/content/Context;Landroid/app/Notification$Builder;ILjava/lang/String;Ljava/lang/String;)V
    move-object v9, v8
    move-object v10, p0
    move-wide v11, v4
    move-object v13, v6
    move-object v14, v7
    invoke-static {v10, v11, v12, v13, v14}, Lcom/davicardoso/fichatreino/Rest;->view(Landroid/content/Context;JLjava/lang/String;Ljava/lang/String;)Landroid/widget/RemoteViews;
    move-result-object v10
    invoke-virtual {v9, v10}, Landroid/app/Notification$Builder;->setCustomContentView(Landroid/widget/RemoteViews;)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v9, v8
    new-instance v10, Landroid/app/Notification$DecoratedCustomViewStyle;
    move-object v11, v10
    invoke-direct {v11}, Landroid/app/Notification$DecoratedCustomViewStyle;-><init>()V
    invoke-virtual {v9, v10}, Landroid/app/Notification$Builder;->setStyle(Landroid/app/Notification$Style;)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v9, v8
    move-wide v10, v2
    invoke-virtual {v9, v10, v11}, Landroid/app/Notification$Builder;->setWhen(J)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v9, v8
    const v10, 0x1
    invoke-virtual {v9, v10}, Landroid/app/Notification$Builder;->setShowWhen(Z)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v9, v8
    const v10, 0x1
    invoke-virtual {v9, v10}, Landroid/app/Notification$Builder;->setUsesChronometer(Z)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v9, v8
    const v10, 0x1
    invoke-virtual {v9, v10}, Landroid/app/Notification$Builder;->setChronometerCountDown(Z)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v9, v8
    const v10, 0x1
    invoke-virtual {v9, v10}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;
    move-result-object v9
    move-object v9, p0
    move-object v10, v8
    invoke-static {v9, v10}, Lcom/davicardoso/fichatreino/Rest;->actions(Landroid/content/Context;Landroid/app/Notification$Builder;)V
    move-object v9, v0
    const v10, 0x1
    move-object v11, v8
    invoke-virtual {v11}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v11
    invoke-virtual {v9, v10, v11}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :L185
    goto :L189
    :L188
    move-exception v9
    move-object v0, v9
    :L189
    return-void
    .catch Ljava/lang/Throwable; {:L0 .. :L14} :L188
    .catch Ljava/lang/Throwable; {:L15 .. :L44} :L188
    .catch Ljava/lang/Throwable; {:L45 .. :L185} :L188
.end method

.method static finished(Landroid/content/Context;)V
    .registers 12
    move-object v6, p0
    invoke-static {v6}, Lcom/davicardoso/fichatreino/Rest;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v6
    move-object v0, v6
    move-object v6, v0
    const-string v7, "text"
    const-string v8, ""
    invoke-interface {v6, v7, v8}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v6
    move-object v1, v6
    move-object v6, v0
    const-string v7, "title"
    const-string v8, ""
    invoke-interface {v6, v7, v8}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v6
    move-object v2, v6
    move-object v6, v2
    invoke-virtual {v6}, Ljava/lang/String;->length()I
    move-result v6
    if-lez v6, :L69
    move-object v6, v1
    invoke-virtual {v6}, Ljava/lang/String;->length()I
    move-result v6
    if-lez v6, :L69
    new-instance v6, Ljava/lang/StringBuilder;
    move-object v7, v6
    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V
    move-object v7, v2
    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    move-result-object v6
    const-string v7, " \u00b7 "
    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    move-result-object v6
    move-object v7, v1
    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    move-result-object v6
    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v6
    move-object v1, v6
    goto :L78
    :L69
    move-object v6, v2
    invoke-virtual {v6}, Ljava/lang/String;->length()I
    move-result v6
    if-lez v6, :L78
    move-object v6, v2
    move-object v1, v6
    :L78
    move-object v6, v0
    const-string v7, "color"
    const v8, -0xdbbc28
    invoke-interface {v6, v7, v8}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I
    move-result v6
    move v3, v6
    move-object v6, v0
    invoke-interface {v6}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v6
    const-string v7, "end"
    const-wide v8, 0x0L
    invoke-interface {v6, v7, v8, v9}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;
    move-result-object v6
    invoke-interface {v6}, Landroid/content/SharedPreferences$Editor;->apply()V
    move-object v6, p0
    invoke-static {v6}, Lcom/davicardoso/fichatreino/Rest;->vibrate(Landroid/content/Context;)V
    :L114
    move-object v6, p0
    const-string v7, "notification"
    invoke-virtual {v6, v7}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v6
    check-cast v6, Landroid/app/NotificationManager;
    move-object v4, v6
    move-object v6, v4
    if-nez v6, :L131
    :L130
    return-void
    :L131
    move-object v6, v4
    const v7, 0x1
    invoke-virtual {v6, v7}, Landroid/app/NotificationManager;->cancel(I)V
    move-object v6, p0
    move-object v7, v4
    const-string v8, "descanso_fim"
    const-string v9, "Fim do descanso"
    const v10, 0x1
    invoke-static {v6, v7, v8, v9, v10}, Lcom/davicardoso/fichatreino/Rest;->builder(Landroid/content/Context;Landroid/app/NotificationManager;Ljava/lang/String;Ljava/lang/String;Z)Landroid/app/Notification$Builder;
    move-result-object v6
    move-object v5, v6
    move-object v6, p0
    move-object v7, v5
    move v8, v3
    const-string v9, "Descanso acabou"
    move-object v10, v1
    invoke-virtual {v10}, Ljava/lang/String;->length()I
    move-result v10
    if-lez v10, :L171
    move-object v10, v1
    goto :L174
    :L171
    const-string v10, "Bora pra pr\u00f3xima s\u00e9rie"
    :L174
    invoke-static {v6, v7, v8, v9, v10}, Lcom/davicardoso/fichatreino/Rest;->common(Landroid/content/Context;Landroid/app/Notification$Builder;ILjava/lang/String;Ljava/lang/String;)V
    move-object v6, v5
    const v7, 0x1
    invoke-virtual {v6, v7}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;
    move-result-object v6
    sget v6, Landroid/os/Build$VERSION;->SDK_INT:I
    const v7, 0x1a
    if-lt v6, v7, :L201
    move-object v6, v5
    const-wide v7, 0xafc8L
    invoke-virtual {v6, v7, v8}, Landroid/app/Notification$Builder;->setTimeoutAfter(J)Landroid/app/Notification$Builder;
    move-result-object v6
    :L201
    move-object v6, v4
    const v7, 0x1
    move-object v8, v5
    invoke-virtual {v8}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;
    move-result-object v8
    invoke-virtual {v6, v7, v8}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V
    :L212
    goto :L217
    :L215
    move-exception v6
    move-object v4, v6
    :L217
    return-void
    .catch Ljava/lang/Throwable; {:L114 .. :L130} :L215
    .catch Ljava/lang/Throwable; {:L131 .. :L212} :L215
.end method

.method private static vibrate(Landroid/content/Context;)V
    .registers 9
    :L0
    move-object v3, p0
    const-string v4, "vibrator"
    invoke-virtual {v3, v4}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v3
    check-cast v3, Landroid/os/Vibrator;
    move-object v0, v3
    move-object v3, v0
    if-nez v3, :L16
    :L15
    return-void
    :L16
    const v3, 0x8
    new-array v3, v3, [J
    move-object v4, v3
    const v5, 0x0
    const-wide v6, 0x0L
    aput-wide v6, v4, v5
    move-object v4, v3
    const v5, 0x1
    const-wide v6, 0x15eL
    aput-wide v6, v4, v5
    move-object v4, v3
    const v5, 0x2
    const-wide v6, 0x50L
    aput-wide v6, v4, v5
    move-object v4, v3
    const v5, 0x3
    const-wide v6, 0x15eL
    aput-wide v6, v4, v5
    move-object v4, v3
    const v5, 0x4
    const-wide v6, 0x50L
    aput-wide v6, v4, v5
    move-object v4, v3
    const v5, 0x5
    const-wide v6, 0x15eL
    aput-wide v6, v4, v5
    move-object v4, v3
    const v5, 0x6
    const-wide v6, 0x50L
    aput-wide v6, v4, v5
    move-object v4, v3
    const v5, 0x7
    const-wide v6, 0x15eL
    aput-wide v6, v4, v5
    move-object v1, v3
    const v3, 0x8
    new-array v3, v3, [I
    move-object v4, v3
    const v5, 0x0
    const v6, 0x0
    aput v6, v4, v5
    move-object v4, v3
    const v5, 0x1
    const v6, 0xff
    aput v6, v4, v5
    move-object v4, v3
    const v5, 0x2
    const v6, 0x0
    aput v6, v4, v5
    move-object v4, v3
    const v5, 0x3
    const v6, 0xff
    aput v6, v4, v5
    move-object v4, v3
    const v5, 0x4
    const v6, 0x0
    aput v6, v4, v5
    move-object v4, v3
    const v5, 0x5
    const v6, 0xff
    aput v6, v4, v5
    move-object v4, v3
    const v5, 0x6
    const v6, 0x0
    aput v6, v4, v5
    move-object v4, v3
    const v5, 0x7
    const v6, 0xff
    aput v6, v4, v5
    move-object v2, v3
    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I
    const v4, 0x1a
    if-lt v3, v4, :L151
    move-object v3, v0
    move-object v4, v1
    move-object v5, v2
    const v6, -0x1
    invoke-static {v4, v5, v6}, Landroid/os/VibrationEffect;->createWaveform([J[II)Landroid/os/VibrationEffect;
    move-result-object v4
    new-instance v5, Landroid/media/AudioAttributes$Builder;
    move-object v6, v5
    invoke-direct {v6}, Landroid/media/AudioAttributes$Builder;-><init>()V
    const v6, 0x4
    invoke-virtual {v5, v6}, Landroid/media/AudioAttributes$Builder;->setUsage(I)Landroid/media/AudioAttributes$Builder;
    move-result-object v5
    invoke-virtual {v5}, Landroid/media/AudioAttributes$Builder;->build()Landroid/media/AudioAttributes;
    move-result-object v5
    invoke-virtual {v3, v4, v5}, Landroid/os/Vibrator;->vibrate(Landroid/os/VibrationEffect;Landroid/media/AudioAttributes;)V
    goto :L157
    :L151
    move-object v3, v0
    move-object v4, v1
    const v5, -0x1
    invoke-virtual {v3, v4, v5}, Landroid/os/Vibrator;->vibrate([JI)V
    :L157
    goto :L161
    :L160
    move-exception v3
    move-object v0, v3
    :L161
    return-void
    .catch Ljava/lang/Throwable; {:L0 .. :L15} :L160
    .catch Ljava/lang/Throwable; {:L16 .. :L157} :L160
.end method
