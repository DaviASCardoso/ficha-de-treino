.class public Lcom/davicardoso/fichatreino/TimerReceiver;
.super Landroid/content/BroadcastReceiver;


.method public constructor <init>()V
    .registers 2
    move-object v0, p0
    invoke-direct {v0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 7
    move-object v2, p2
    if-nez v2, :L8
    const v2, 0x0
    goto :L12
    :L8
    move-object v2, p2
    invoke-virtual {v2}, Landroid/content/Intent;->getAction()Ljava/lang/String;
    move-result-object v2
    :L12
    move-object v0, v2
    :L13
    const-string v2, "com.davicardoso.fichatreino.SKIP"
    move-object v3, v0
    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :L29
    move-object v2, p1
    invoke-static {v2}, Lcom/davicardoso/fichatreino/Rest;->clear(Landroid/content/Context;)V
    goto :L51
    :L29
    const-string v2, "com.davicardoso.fichatreino.ADD"
    move-object v3, v0
    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v2
    if-eqz v2, :L47
    move-object v2, p1
    const v3, 0x1e
    invoke-static {v2, v3}, Lcom/davicardoso/fichatreino/Rest;->add(Landroid/content/Context;I)V
    goto :L51
    :L47
    move-object v2, p1
    invoke-static {v2}, Lcom/davicardoso/fichatreino/Rest;->finished(Landroid/content/Context;)V
    :L51
    goto :L56
    :L54
    move-exception v2
    move-object v1, v2
    :L56
    return-void
    .catch Ljava/lang/Throwable; {:L13 .. :L51} :L54
.end method
