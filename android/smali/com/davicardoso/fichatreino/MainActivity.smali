.class public Lcom/davicardoso/fichatreino/MainActivity;
.super Landroid/app/Activity;

.field private web:Landroid/webkit/WebView;
.field private askedNotif:Z

.method public constructor <init>()V
    .registers 2
    move-object v0, p0
    invoke-direct {v0}, Landroid/app/Activity;-><init>()V
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .registers 8
    move-object v2, p0
    move-object v3, p1
    invoke-super {v2, v3}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V
    new-instance v2, Landroid/webkit/WebView;
    move-object v3, v2
    move-object v4, p0
    invoke-direct {v3, v4}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V
    move-object v0, v2
    move-object v2, p0
    move-object v3, v0
    iput-object v3, v2, Lcom/davicardoso/fichatreino/MainActivity;->web:Landroid/webkit/WebView;
    move-object v2, v0
    invoke-virtual {v2}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;
    move-result-object v2
    move-object v1, v2
    move-object v2, v1
    const v3, 0x1
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V
    move-object v2, v1
    const v3, 0x1
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V
    move-object v2, v1
    const v3, 0x1
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setDatabaseEnabled(Z)V
    move-object v2, v1
    const v3, 0x0
    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setSupportZoom(Z)V
    move-object v2, v0
    new-instance v3, Lcom/davicardoso/fichatreino/Bridge;
    move-object v4, v3
    move-object v5, p0
    invoke-direct {v4, v5}, Lcom/davicardoso/fichatreino/Bridge;-><init>(Landroid/content/Context;)V
    const-string v4, "Android"
    invoke-virtual {v2, v3, v4}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V
    move-object v2, v0
    new-instance v3, Landroid/webkit/WebViewClient;
    move-object v4, v3
    invoke-direct {v4}, Landroid/webkit/WebViewClient;-><init>()V
    invoke-virtual {v2, v3}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V
    move-object v2, p0
    move-object v3, v0
    invoke-virtual {v2, v3}, Lcom/davicardoso/fichatreino/MainActivity;->setContentView(Landroid/view/View;)V
    move-object v2, v0
    const-string v3, "file:///android_asset/index.html"
    invoke-virtual {v2, v3}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V
    return-void
.end method

.method  askNotifications()V
    .registers 5
    move-object v0, p0
    iget-boolean v0, v0, Lcom/davicardoso/fichatreino/MainActivity;->askedNotif:Z
    if-nez v0, :L15
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I
    const v1, 0x21
    if-ge v0, v1, :L16
    :L15
    return-void
    :L16
    move-object v0, p0
    const v1, 0x1
    iput-boolean v1, v0, Lcom/davicardoso/fichatreino/MainActivity;->askedNotif:Z
    move-object v0, p0
    new-instance v1, Lcom/davicardoso/fichatreino/MainActivity$1;
    move-object v2, v1
    move-object v3, p0
    invoke-direct {v2, v3}, Lcom/davicardoso/fichatreino/MainActivity$1;-><init>(Lcom/davicardoso/fichatreino/MainActivity;)V
    invoke-virtual {v0, v1}, Lcom/davicardoso/fichatreino/MainActivity;->runOnUiThread(Ljava/lang/Runnable;)V
    return-void
.end method

.method public onBackPressed()V
    .registers 3
    move-object v1, p0
    iget-object v1, v1, Lcom/davicardoso/fichatreino/MainActivity;->web:Landroid/webkit/WebView;
    move-object v0, v1
    move-object v1, v0
    if-eqz v1, :L21
    move-object v1, v0
    invoke-virtual {v1}, Landroid/webkit/WebView;->canGoBack()Z
    move-result v1
    if-eqz v1, :L21
    move-object v1, v0
    invoke-virtual {v1}, Landroid/webkit/WebView;->goBack()V
    return-void
    :L21
    move-object v1, p0
    invoke-super {v1}, Landroid/app/Activity;->onBackPressed()V
    return-void
.end method

.method protected onPause()V
    .registers 2
    move-object v0, p0
    invoke-super {v0}, Landroid/app/Activity;->onPause()V
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;
    move-result-object v0
    invoke-virtual {v0}, Landroid/webkit/CookieManager;->flush()V
    return-void
.end method
