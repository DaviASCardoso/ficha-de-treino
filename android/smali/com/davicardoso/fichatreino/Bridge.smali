.class public Lcom/davicardoso/fichatreino/Bridge;
.super Ljava/lang/Object;

.field private final ctx:Landroid/content/Context;

.method public constructor <init>(Landroid/content/Context;)V
    .registers 4
    move-object v0, p0
    invoke-direct {v0}, Ljava/lang/Object;-><init>()V
    move-object v0, p0
    move-object v1, p1
    iput-object v1, v0, Lcom/davicardoso/fichatreino/Bridge;->ctx:Landroid/content/Context;
    return-void
.end method

.method public startTimer(I)V
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    move-object v0, p0
    move v1, p1
    const-string v2, "Descanso"
    const-string v3, ""
    const-string v4, "#2443D8"
    invoke-virtual {v0, v1, v2, v3, v4}, Lcom/davicardoso/fichatreino/Bridge;->startRest(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    return-void
.end method

.method public startRest(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .registers 14
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :L0
    move-object v2, p0
    iget-object v2, v2, Lcom/davicardoso/fichatreino/Bridge;->ctx:Landroid/content/Context;
    instance-of v2, v2, Lcom/davicardoso/fichatreino/MainActivity;
    if-eqz v2, :L20
    move-object v2, p0
    iget-object v2, v2, Lcom/davicardoso/fichatreino/Bridge;->ctx:Landroid/content/Context;
    check-cast v2, Lcom/davicardoso/fichatreino/MainActivity;
    invoke-virtual {v2}, Lcom/davicardoso/fichatreino/MainActivity;->askNotifications()V
    :L20
    move-object v2, p4
    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I
    move-result v2
    move v0, v2
    :L27
    goto :L36
    :L30
    move-exception v2
    move-object v1, v2
    const v2, -0xdbbc28
    move v0, v2
    :L36
    move-object v2, p0
    iget-object v2, v2, Lcom/davicardoso/fichatreino/Bridge;->ctx:Landroid/content/Context;
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v3
    move v5, p1
    int-to-long v5, v5
    const-wide v7, 0x3e8L
    mul-long/2addr v5, v7
    add-long/2addr v3, v5
    move-object v5, p2
    move-object v6, p3
    move v7, v0
    invoke-static/range {v2 .. v7}, Lcom/davicardoso/fichatreino/Rest;->start(Landroid/content/Context;JLjava/lang/String;Ljava/lang/String;I)V
    :L57
    goto :L62
    :L60
    move-exception v2
    move-object v0, v2
    :L62
    return-void
    .catch Ljava/lang/Throwable; {:L20 .. :L27} :L30
    .catch Ljava/lang/Throwable; {:L0 .. :L57} :L60
.end method

.method public cancelTimer()V
    .registers 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :L0
    move-object v1, p0
    iget-object v1, v1, Lcom/davicardoso/fichatreino/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v1}, Lcom/davicardoso/fichatreino/Rest;->clear(Landroid/content/Context;)V
    :L7
    goto :L11
    :L10
    move-exception v1
    move-object v0, v1
    :L11
    return-void
    .catch Ljava/lang/Throwable; {:L0 .. :L7} :L10
.end method

.method public restEnd()Ljava/lang/String;
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :L0
    move-object v1, p0
    iget-object v1, v1, Lcom/davicardoso/fichatreino/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v1}, Lcom/davicardoso/fichatreino/Rest;->end(Landroid/content/Context;)J
    move-result-wide v1
    invoke-static {v1, v2}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;
    move-result-object v1
    :L10
    return-object v1
    :L11
    move-exception v1
    move-object v0, v1
    const-string v1, "0"
    return-object v1
    .catch Ljava/lang/Throwable; {:L0 .. :L10} :L11
.end method

.method public setReminders(Ljava/lang/String;)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    :try_start_0
    iget-object v0, p0, Lcom/davicardoso/fichatreino/Bridge;->ctx:Landroid/content/Context;

    invoke-static {v0, p1}, Lcom/davicardoso/fichatreino/Remind;->set(Landroid/content/Context;Ljava/lang/String;)V

    const-string v1, "\"at\""

    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-eqz v1, :cond_0

    instance-of v1, v0, Lcom/davicardoso/fichatreino/MainActivity;

    if-eqz v1, :cond_0

    check-cast v0, Lcom/davicardoso/fichatreino/MainActivity;

    invoke-virtual {v0}, Lcom/davicardoso/fichatreino/MainActivity;->askNotifications()V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :cond_0
    return-void

    :catch_0
    move-exception v0

    return-void
.end method
