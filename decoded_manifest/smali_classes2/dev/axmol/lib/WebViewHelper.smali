.class public Ldev/axmol/lib/WebViewHelper;
.super Ljava/lang/Object;
.source "WebViewHelper.java"


# static fields
.field private static final TAG:Ljava/lang/String;

.field private static sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

.field private static sHandler:Landroid/os/Handler;

.field private static sLayout:Landroid/widget/FrameLayout;

.field private static viewTag:I

.field private static webViews:Landroid/util/SparseArray;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/util/SparseArray<",
            "Ldev/axmol/lib/AxmolWebView;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method static bridge synthetic -$$Nest$sfgetsAxmolActivity()Ldev/axmol/lib/AxmolActivity;
    .locals 1

    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetsLayout()Landroid/widget/FrameLayout;
    .locals 1

    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sLayout:Landroid/widget/FrameLayout;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetwebViews()Landroid/util/SparseArray;
    .locals 1

    sget-object v0, Ldev/axmol/lib/WebViewHelper;->webViews:Landroid/util/SparseArray;

    return-object v0
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 47
    const-class v0, Ldev/axmol/lib/WebViewHelper;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/WebViewHelper;->TAG:Ljava/lang/String;

    .line 53
    const/4 v0, 0x0

    sput v0, Ldev/axmol/lib/WebViewHelper;->viewTag:I

    return-void
.end method

.method public constructor <init>(Landroid/widget/FrameLayout;)V
    .locals 2
    .param p1, "layout"    # Landroid/widget/FrameLayout;

    .line 55
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 56
    sput-object p1, Ldev/axmol/lib/WebViewHelper;->sLayout:Landroid/widget/FrameLayout;

    .line 57
    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v1

    invoke-direct {v0, v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v0, Ldev/axmol/lib/WebViewHelper;->sHandler:Landroid/os/Handler;

    .line 59
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    sput-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    .line 60
    new-instance v0, Landroid/util/SparseArray;

    invoke-direct {v0}, Landroid/util/SparseArray;-><init>()V

    sput-object v0, Ldev/axmol/lib/WebViewHelper;->webViews:Landroid/util/SparseArray;

    .line 61
    return-void
.end method

.method public static _didFailLoading(ILjava/lang/String;)V
    .locals 0
    .param p0, "index"    # I
    .param p1, "message"    # Ljava/lang/String;

    .line 78
    invoke-static {p0, p1}, Ldev/axmol/lib/WebViewHelper;->didFailLoading(ILjava/lang/String;)V

    .line 79
    return-void
.end method

.method public static _didFinishLoading(ILjava/lang/String;)V
    .locals 0
    .param p0, "index"    # I
    .param p1, "message"    # Ljava/lang/String;

    .line 72
    invoke-static {p0, p1}, Ldev/axmol/lib/WebViewHelper;->didFinishLoading(ILjava/lang/String;)V

    .line 73
    return-void
.end method

.method public static _onJsCallback(ILjava/lang/String;)V
    .locals 0
    .param p0, "index"    # I
    .param p1, "message"    # Ljava/lang/String;

    .line 84
    invoke-static {p0, p1}, Ldev/axmol/lib/WebViewHelper;->onJsCallback(ILjava/lang/String;)V

    .line 85
    return-void
.end method

.method public static _shouldStartLoading(ILjava/lang/String;)Z
    .locals 1
    .param p0, "index"    # I
    .param p1, "message"    # Ljava/lang/String;

    .line 66
    invoke-static {p0, p1}, Ldev/axmol/lib/WebViewHelper;->shouldStartLoading(ILjava/lang/String;)Z

    move-result v0

    xor-int/lit8 v0, v0, 0x1

    return v0
.end method

.method public static callInMainThread(Ljava/util/concurrent/Callable;)Ljava/lang/Object;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "<T:",
            "Ljava/lang/Object;",
            ">(",
            "Ljava/util/concurrent/Callable<",
            "TT;>;)TT;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/util/concurrent/ExecutionException;,
            Ljava/lang/InterruptedException;
        }
    .end annotation

    .line 290
    .local p0, "call":Ljava/util/concurrent/Callable;, "Ljava/util/concurrent/Callable<TT;>;"
    new-instance v0, Ljava/util/concurrent/FutureTask;

    invoke-direct {v0, p0}, Ljava/util/concurrent/FutureTask;-><init>(Ljava/util/concurrent/Callable;)V

    .line 291
    .local v0, "task":Ljava/util/concurrent/FutureTask;, "Ljava/util/concurrent/FutureTask<TT;>;"
    sget-object v1, Ldev/axmol/lib/WebViewHelper;->sHandler:Landroid/os/Handler;

    invoke-virtual {v1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 292
    invoke-virtual {v0}, Ljava/util/concurrent/FutureTask;->get()Ljava/lang/Object;

    move-result-object v1

    return-object v1
.end method

.method public static canGoBack(I)Z
    .locals 3
    .param p0, "index"    # I

    .line 296
    new-instance v0, Ldev/axmol/lib/WebViewHelper$15;

    invoke-direct {v0, p0}, Ldev/axmol/lib/WebViewHelper$15;-><init>(I)V

    .line 304
    .local v0, "callable":Ljava/util/concurrent/Callable;, "Ljava/util/concurrent/Callable<Ljava/lang/Boolean;>;"
    const/4 v1, 0x0

    :try_start_0
    invoke-static {v0}, Ldev/axmol/lib/WebViewHelper;->callInMainThread(Ljava/util/concurrent/Callable;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Boolean;

    invoke-virtual {v2}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v1
    :try_end_0
    .catch Ljava/util/concurrent/ExecutionException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    return v1

    .line 307
    :catch_0
    move-exception v2

    .line 308
    .local v2, "e":Ljava/lang/InterruptedException;
    return v1

    .line 305
    .end local v2    # "e":Ljava/lang/InterruptedException;
    :catch_1
    move-exception v2

    .line 306
    .local v2, "e":Ljava/util/concurrent/ExecutionException;
    return v1
.end method

.method public static canGoForward(I)Z
    .locals 3
    .param p0, "index"    # I

    .line 313
    new-instance v0, Ldev/axmol/lib/WebViewHelper$16;

    invoke-direct {v0, p0}, Ldev/axmol/lib/WebViewHelper$16;-><init>(I)V

    .line 321
    .local v0, "callable":Ljava/util/concurrent/Callable;, "Ljava/util/concurrent/Callable<Ljava/lang/Boolean;>;"
    const/4 v1, 0x0

    :try_start_0
    invoke-static {v0}, Ldev/axmol/lib/WebViewHelper;->callInMainThread(Ljava/util/concurrent/Callable;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Boolean;

    invoke-virtual {v2}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v1
    :try_end_0
    .catch Ljava/util/concurrent/ExecutionException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    return v1

    .line 324
    :catch_0
    move-exception v2

    .line 325
    .local v2, "e":Ljava/lang/InterruptedException;
    return v1

    .line 322
    .end local v2    # "e":Ljava/lang/InterruptedException;
    :catch_1
    move-exception v2

    .line 323
    .local v2, "e":Ljava/util/concurrent/ExecutionException;
    return v1
.end method

.method public static createWebView()I
    .locals 3

    .line 88
    sget v0, Ldev/axmol/lib/WebViewHelper;->viewTag:I

    .line 89
    .local v0, "index":I
    sget-object v1, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v2, Ldev/axmol/lib/WebViewHelper$1;

    invoke-direct {v2, v0}, Ldev/axmol/lib/WebViewHelper$1;-><init>(I)V

    invoke-virtual {v1, v2}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 101
    sget v1, Ldev/axmol/lib/WebViewHelper;->viewTag:I

    add-int/lit8 v2, v1, 0x1

    sput v2, Ldev/axmol/lib/WebViewHelper;->viewTag:I

    return v1
.end method

.method private static native didFailLoading(ILjava/lang/String;)V
.end method

.method private static native didFinishLoading(ILjava/lang/String;)V
.end method

.method public static evaluateJS(ILjava/lang/String;)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "js"    # Ljava/lang/String;

    .line 354
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$19;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/WebViewHelper$19;-><init>(ILjava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 363
    return-void
.end method

.method public static getOpacityWebView(I)F
    .locals 2
    .param p0, "index"    # I

    .line 162
    nop

    .line 163
    new-instance v0, Ljava/util/concurrent/FutureTask;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$6;

    invoke-direct {v1, p0}, Ldev/axmol/lib/WebViewHelper$6;-><init>(I)V

    invoke-direct {v0, v1}, Ljava/util/concurrent/FutureTask;-><init>(Ljava/util/concurrent/Callable;)V

    .line 180
    .local v0, "futureResult":Ljava/util/concurrent/FutureTask;, "Ljava/util/concurrent/FutureTask<Ljava/lang/Float;>;"
    sget-object v1, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v1, v0}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 182
    :try_start_0
    invoke-virtual {v0}, Ljava/util/concurrent/FutureTask;->get()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Float;

    invoke-virtual {v1}, Ljava/lang/Float;->floatValue()F

    move-result v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return v1

    .line 183
    :catch_0
    move-exception v1

    .line 184
    .local v1, "e":Ljava/lang/Exception;
    invoke-virtual {v1}, Ljava/lang/Exception;->printStackTrace()V

    .line 187
    .end local v0    # "futureResult":Ljava/util/concurrent/FutureTask;, "Ljava/util/concurrent/FutureTask<Ljava/lang/Float;>;"
    .end local v1    # "e":Ljava/lang/Exception;
    const/high16 v0, 0x3f800000    # 1.0f

    return v0
.end method

.method public static goBack(I)V
    .locals 2
    .param p0, "index"    # I

    .line 330
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$17;

    invoke-direct {v1, p0}, Ldev/axmol/lib/WebViewHelper$17;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 339
    return-void
.end method

.method public static goForward(I)V
    .locals 2
    .param p0, "index"    # I

    .line 342
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$18;

    invoke-direct {v1, p0}, Ldev/axmol/lib/WebViewHelper$18;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 351
    return-void
.end method

.method public static loadData(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 7
    .param p0, "index"    # I
    .param p1, "data"    # Ljava/lang/String;
    .param p2, "mimeType"    # Ljava/lang/String;
    .param p3, "encoding"    # Ljava/lang/String;
    .param p4, "baseURL"    # Ljava/lang/String;

    .line 215
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$9;

    move v2, p0

    move-object v4, p1

    move-object v5, p2

    move-object v6, p3

    move-object v3, p4

    .end local p0    # "index":I
    .end local p1    # "data":Ljava/lang/String;
    .end local p2    # "mimeType":Ljava/lang/String;
    .end local p3    # "encoding":Ljava/lang/String;
    .end local p4    # "baseURL":Ljava/lang/String;
    .local v2, "index":I
    .local v3, "baseURL":Ljava/lang/String;
    .local v4, "data":Ljava/lang/String;
    .local v5, "mimeType":Ljava/lang/String;
    .local v6, "encoding":Ljava/lang/String;
    invoke-direct/range {v1 .. v6}, Ldev/axmol/lib/WebViewHelper$9;-><init>(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 224
    return-void
.end method

.method public static loadFile(ILjava/lang/String;)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "filePath"    # Ljava/lang/String;

    .line 253
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$12;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/WebViewHelper$12;-><init>(ILjava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 262
    return-void
.end method

.method public static loadHTMLString(ILjava/lang/String;Ljava/lang/String;)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "data"    # Ljava/lang/String;
    .param p2, "baseUrl"    # Ljava/lang/String;

    .line 227
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$10;

    invoke-direct {v1, p0, p2, p1}, Ldev/axmol/lib/WebViewHelper$10;-><init>(ILjava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 236
    return-void
.end method

.method public static loadUrl(ILjava/lang/String;Z)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "url"    # Ljava/lang/String;
    .param p2, "cleanCachedData"    # Z

    .line 239
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$11;

    invoke-direct {v1, p0, p2, p1}, Ldev/axmol/lib/WebViewHelper$11;-><init>(IZLjava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 250
    return-void
.end method

.method private static native onJsCallback(ILjava/lang/String;)V
.end method

.method public static reload(I)V
    .locals 2
    .param p0, "index"    # I

    .line 278
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$14;

    invoke-direct {v1, p0}, Ldev/axmol/lib/WebViewHelper$14;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 287
    return-void
.end method

.method public static removeWebView(I)V
    .locals 2
    .param p0, "index"    # I

    .line 105
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$2;

    invoke-direct {v1, p0}, Ldev/axmol/lib/WebViewHelper$2;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 115
    return-void
.end method

.method public static setBackgroundTransparent(I)V
    .locals 2
    .param p0, "index"    # I

    .line 130
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$4;

    invoke-direct {v1, p0}, Ldev/axmol/lib/WebViewHelper$4;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 139
    return-void
.end method

.method public static setJavascriptInterfaceScheme(ILjava/lang/String;)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "scheme"    # Ljava/lang/String;

    .line 203
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$8;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/WebViewHelper$8;-><init>(ILjava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 212
    return-void
.end method

.method public static setOpacityWebView(IF)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "opacity"    # F

    .line 142
    nop

    .line 143
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$5;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/WebViewHelper$5;-><init>(IF)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 158
    return-void
.end method

.method public static setScalesPageToFit(IZ)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "scalesPageToFit"    # Z

    .line 366
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$20;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/WebViewHelper$20;-><init>(IZ)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 375
    return-void
.end method

.method public static setVisible(IZ)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "visible"    # Z

    .line 118
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$3;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/WebViewHelper$3;-><init>(IZ)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 127
    return-void
.end method

.method public static setWebViewRect(IIIII)V
    .locals 7
    .param p0, "index"    # I
    .param p1, "left"    # I
    .param p2, "top"    # I
    .param p3, "maxWidth"    # I
    .param p4, "maxHeight"    # I

    .line 191
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$7;

    move v2, p0

    move v3, p1

    move v4, p2

    move v5, p3

    move v6, p4

    .end local p0    # "index":I
    .end local p1    # "left":I
    .end local p2    # "top":I
    .end local p3    # "maxWidth":I
    .end local p4    # "maxHeight":I
    .local v2, "index":I
    .local v3, "left":I
    .local v4, "top":I
    .local v5, "maxWidth":I
    .local v6, "maxHeight":I
    invoke-direct/range {v1 .. v6}, Ldev/axmol/lib/WebViewHelper$7;-><init>(IIIII)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 200
    return-void
.end method

.method private static native shouldStartLoading(ILjava/lang/String;)Z
.end method

.method public static stopLoading(I)V
    .locals 2
    .param p0, "index"    # I

    .line 265
    sget-object v0, Ldev/axmol/lib/WebViewHelper;->sAxmolActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/WebViewHelper$13;

    invoke-direct {v1, p0}, Ldev/axmol/lib/WebViewHelper$13;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 275
    return-void
.end method
