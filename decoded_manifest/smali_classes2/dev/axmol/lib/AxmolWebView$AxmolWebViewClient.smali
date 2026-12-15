.class Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;
.super Landroid/webkit/WebViewClient;
.source "AxmolWebView.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ldev/axmol/lib/AxmolWebView;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "AxmolWebViewClient"
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolWebView;


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolWebView;)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolWebView;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 106
    iput-object p1, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;->this$0:Ldev/axmol/lib/AxmolWebView;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method synthetic lambda$onPageFinished$0$dev-axmol-lib-AxmolWebView$AxmolWebViewClient(Ljava/lang/String;)V
    .locals 1
    .param p1, "url"    # Ljava/lang/String;

    .line 141
    iget-object v0, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;->this$0:Ldev/axmol/lib/AxmolWebView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolWebView;->-$$Nest$fgetmViewTag(Ldev/axmol/lib/AxmolWebView;)I

    move-result v0

    invoke-static {v0, p1}, Ldev/axmol/lib/WebViewHelper;->_didFinishLoading(ILjava/lang/String;)V

    return-void
.end method

.method synthetic lambda$onReceivedError$0$dev-axmol-lib-AxmolWebView$AxmolWebViewClient(Landroid/webkit/WebResourceRequest;)V
    .locals 2
    .param p1, "request"    # Landroid/webkit/WebResourceRequest;

    .line 148
    iget-object v0, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;->this$0:Ldev/axmol/lib/AxmolWebView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolWebView;->-$$Nest$fgetmViewTag(Ldev/axmol/lib/AxmolWebView;)I

    move-result v0

    invoke-interface {p1}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object v1

    invoke-virtual {v1}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Ldev/axmol/lib/WebViewHelper;->_didFailLoading(ILjava/lang/String;)V

    return-void
.end method

.method synthetic lambda$shouldOverrideUrlLoading$0$dev-axmol-lib-AxmolWebView$AxmolWebViewClient(Ljava/lang/String;)V
    .locals 1
    .param p1, "urlString"    # Ljava/lang/String;

    .line 114
    iget-object v0, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;->this$0:Ldev/axmol/lib/AxmolWebView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolWebView;->-$$Nest$fgetmViewTag(Ldev/axmol/lib/AxmolWebView;)I

    move-result v0

    invoke-static {v0, p1}, Ldev/axmol/lib/WebViewHelper;->_onJsCallback(ILjava/lang/String;)V

    return-void
.end method

.method public onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 1
    .param p1, "view"    # Landroid/webkit/WebView;
    .param p2, "url"    # Ljava/lang/String;

    .line 140
    invoke-super {p0, p1, p2}, Landroid/webkit/WebViewClient;->onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V

    .line 141
    new-instance v0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda1;

    invoke-direct {v0, p0, p2}, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda1;-><init>(Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;Ljava/lang/String;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 142
    return-void
.end method

.method public onReceivedError(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;Landroid/webkit/WebResourceError;)V
    .locals 1
    .param p1, "view"    # Landroid/webkit/WebView;
    .param p2, "request"    # Landroid/webkit/WebResourceRequest;
    .param p3, "error"    # Landroid/webkit/WebResourceError;

    .line 147
    invoke-super {p0, p1, p2, p3}, Landroid/webkit/WebViewClient;->onReceivedError(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;Landroid/webkit/WebResourceError;)V

    .line 148
    new-instance v0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda0;

    invoke-direct {v0, p0, p2}, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda0;-><init>(Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;Landroid/webkit/WebResourceRequest;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 149
    return-void
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Z
    .locals 7
    .param p1, "view"    # Landroid/webkit/WebView;
    .param p2, "request"    # Landroid/webkit/WebResourceRequest;

    .line 109
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object v0

    invoke-virtual {v0}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object v0

    .line 112
    .local v0, "urlString":Ljava/lang/String;
    const/4 v1, 0x1

    :try_start_0
    invoke-static {v0}, Ljava/net/URI;->create(Ljava/lang/String;)Ljava/net/URI;

    move-result-object v2

    .line 113
    .local v2, "uri":Ljava/net/URI;
    if-eqz v2, :cond_0

    invoke-virtual {v2}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v3

    iget-object v4, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;->this$0:Ldev/axmol/lib/AxmolWebView;

    invoke-static {v4}, Ldev/axmol/lib/AxmolWebView;->-$$Nest$fgetmJSScheme(Ldev/axmol/lib/AxmolWebView;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    .line 114
    new-instance v3, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda2;

    invoke-direct {v3, p0, v0}, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda2;-><init>(Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;Ljava/lang/String;)V

    invoke-static {v3}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 115
    return v1

    .line 119
    .end local v2    # "uri":Ljava/net/URI;
    :cond_0
    goto :goto_0

    .line 117
    :catch_0
    move-exception v2

    .line 118
    .local v2, "e":Ljava/lang/Exception;
    invoke-static {}, Ldev/axmol/lib/AxmolWebView;->-$$Nest$sfgetTAG()Ljava/lang/String;

    move-result-object v3

    const-string v4, "Failed to create URI from url"

    invoke-static {v3, v4}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 121
    .end local v2    # "e":Ljava/lang/Exception;
    :goto_0
    new-array v2, v1, [Z

    const/4 v3, 0x0

    aput-boolean v1, v2, v3

    .line 122
    .local v2, "result":[Z
    new-instance v4, Ljava/util/concurrent/CountDownLatch;

    invoke-direct {v4, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 125
    .local v4, "latch":Ljava/util/concurrent/CountDownLatch;
    new-instance v1, Ldev/axmol/lib/ShouldStartLoadingWorker;

    iget-object v5, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;->this$0:Ldev/axmol/lib/AxmolWebView;

    invoke-static {v5}, Ldev/axmol/lib/AxmolWebView;->-$$Nest$fgetmViewTag(Ldev/axmol/lib/AxmolWebView;)I

    move-result v5

    invoke-direct {v1, v4, v2, v5, v0}, Ldev/axmol/lib/ShouldStartLoadingWorker;-><init>(Ljava/util/concurrent/CountDownLatch;[ZILjava/lang/String;)V

    invoke-static {v1}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 129
    :try_start_1
    invoke-virtual {v4}, Ljava/util/concurrent/CountDownLatch;->await()V
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_1

    .line 132
    goto :goto_1

    .line 130
    :catch_1
    move-exception v1

    .line 131
    .local v1, "ex":Ljava/lang/InterruptedException;
    invoke-static {}, Ldev/axmol/lib/AxmolWebView;->-$$Nest$sfgetTAG()Ljava/lang/String;

    move-result-object v5

    const-string v6, "\'shouldOverrideUrlLoading\' failed"

    invoke-static {v5, v6}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 134
    .end local v1    # "ex":Ljava/lang/InterruptedException;
    :goto_1
    aget-boolean v1, v2, v3

    return v1
.end method
