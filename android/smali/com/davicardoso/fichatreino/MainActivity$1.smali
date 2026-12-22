.class  Lcom/davicardoso/fichatreino/MainActivity$1;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field final synthetic this$0:Lcom/davicardoso/fichatreino/MainActivity;

.method constructor <init>(Lcom/davicardoso/fichatreino/MainActivity;)V
    .registers 4
    move-object v0, p0
    move-object v1, p1
    iput-object v1, v0, Lcom/davicardoso/fichatreino/MainActivity$1;->this$0:Lcom/davicardoso/fichatreino/MainActivity;
    move-object v0, p0
    invoke-direct {v0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public run()V
    .registers 7
    :L0
    move-object v1, p0
    iget-object v1, v1, Lcom/davicardoso/fichatreino/MainActivity$1;->this$0:Lcom/davicardoso/fichatreino/MainActivity;
    const-string v2, "android.permission.POST_NOTIFICATIONS"
    invoke-virtual {v1, v2}, Lcom/davicardoso/fichatreino/MainActivity;->checkSelfPermission(Ljava/lang/String;)I
    move-result v1
    if-eqz v1, :L30
    move-object v1, p0
    iget-object v1, v1, Lcom/davicardoso/fichatreino/MainActivity$1;->this$0:Lcom/davicardoso/fichatreino/MainActivity;
    const v2, 0x1
    new-array v2, v2, [Ljava/lang/String;
    move-object v3, v2
    const v4, 0x0
    const-string v5, "android.permission.POST_NOTIFICATIONS"
    aput-object v5, v3, v4
    const v3, 0x7
    invoke-virtual {v1, v2, v3}, Lcom/davicardoso/fichatreino/MainActivity;->requestPermissions([Ljava/lang/String;I)V
    :L30
    goto :L34
    :L33
    move-exception v1
    move-object v0, v1
    :L34
    return-void
    .catch Ljava/lang/Throwable; {:L0 .. :L30} :L33
.end method
