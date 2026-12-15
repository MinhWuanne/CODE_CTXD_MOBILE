.class public Ldev/axmol/lib/AxmolWebView;
.super Landroid/webkit/WebView;
.source "AxmolWebView.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;
    }
.end annotation


# static fields
.field private static final TAG:Ljava/lang/String;


# instance fields
.field private mJSScheme:Ljava/lang/String;

.field private final mViewTag:I


# direct methods
.method static bridge synthetic -$$Nest$fgetmJSScheme(Ldev/axmol/lib/AxmolWebView;)Ljava/lang/String;
    .locals 0

    iget-object p0, p0, Ldev/axmol/lib/AxmolWebView;->mJSScheme:Ljava/lang/String;

    return-object p0
.end method

.method static bridge synthetic -$$Nest$fgetmViewTag(Ldev/axmol/lib/AxmolWebView;)I
    .locals 0

    iget p0, p0, Ldev/axmol/lib/AxmolWebView;->mViewTag:I

    return p0
.end method

.method static bridge synthetic -$$Nest$sfgetTAG()Ljava/lang/String;
    .locals 1

    sget-object v0, Ldev/axmol/lib/AxmolWebView;->TAG:Ljava/lang/String;

    return-object v0
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 63
    const-class v0, Ldev/axmol/lib/WebViewHelper;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/AxmolWebView;->TAG:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1
    .param p1, "context"    # Landroid/content/Context;

    .line 69
    const/4 v0, -0x1

    invoke-direct {p0, p1, v0}, Ldev/axmol/lib/AxmolWebView;-><init>(Landroid/content/Context;I)V

    .line 70
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;I)V
    .locals 6
    .param p1, "context"    # Landroid/content/Context;
    .param p2, "viewTag"    # I

    .line 74
    invoke-direct {p0, p1}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    .line 75
    iput p2, p0, Ldev/axmol/lib/AxmolWebView;->mViewTag:I

    .line 76
    const-string v0, ""

    iput-object v0, p0, Ldev/axmol/lib/AxmolWebView;->mJSScheme:Ljava/lang/String;

    .line 78
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolWebView;->setFocusable(Z)V

    .line 79
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolWebView;->setFocusableInTouchMode(Z)V

    .line 81
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolWebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setSupportZoom(Z)V

    .line 83
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolWebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    invoke-virtual {v1, v0}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 84
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolWebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    invoke-virtual {v1, v0}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 88
    :try_start_0
    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    const-string v3, "removeJavascriptInterface"

    new-array v4, v0, [Ljava/lang/Class;

    const-class v5, Ljava/lang/String;

    aput-object v5, v4, v2

    invoke-virtual {v1, v3, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    .line 89
    .local v1, "method":Ljava/lang/reflect/Method;
    new-array v0, v0, [Ljava/lang/Object;

    const-string v3, "searchBoxJavaBridge_"

    aput-object v3, v0, v2

    invoke-virtual {v1, p0, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 92
    nop

    .end local v1    # "method":Ljava/lang/reflect/Method;
    goto :goto_0

    .line 90
    :catch_0
    move-exception v0

    .line 91
    .local v0, "e":Ljava/lang/Exception;
    sget-object v1, Ldev/axmol/lib/AxmolWebView;->TAG:Ljava/lang/String;

    const-string v2, "This API level do not support `removeJavascriptInterface`"

    invoke-static {v1, v2}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 94
    .end local v0    # "e":Ljava/lang/Exception;
    :goto_0
    new-instance v0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;-><init>(Ldev/axmol/lib/AxmolWebView;)V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolWebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 95
    new-instance v0, Landroid/webkit/WebChromeClient;

    invoke-direct {v0}, Landroid/webkit/WebChromeClient;-><init>()V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolWebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V

    .line 96
    return-void
.end method


# virtual methods
.method public setJavascriptInterfaceScheme(Ljava/lang/String;)V
    .locals 1
    .param p1, "scheme"    # Ljava/lang/String;

    .line 99
    if-eqz p1, :cond_0

    move-object v0, p1

    goto :goto_0

    :cond_0
    const-string v0, ""

    :goto_0
    iput-object v0, p0, Ldev/axmol/lib/AxmolWebView;->mJSScheme:Ljava/lang/String;

    .line 100
    return-void
.end method

.method public setScalesPageToFit(Z)V
    .locals 1
    .param p1, "scalesPageToFit"    # Z

    .line 103
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolWebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v0

    invoke-virtual {v0, p1}, Landroid/webkit/WebSettings;->setSupportZoom(Z)V

    .line 104
    return-void
.end method

.method public setWebViewRect(IIII)V
    .locals 2
    .param p1, "left"    # I
    .param p2, "top"    # I
    .param p3, "maxWidth"    # I
    .param p4, "maxHeight"    # I

    .line 153
    new-instance v0, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v1, -0x2

    invoke-direct {v0, v1, v1}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    .line 155
    .local v0, "layoutParams":Landroid/widget/FrameLayout$LayoutParams;
    iput p1, v0, Landroid/widget/FrameLayout$LayoutParams;->leftMargin:I

    .line 156
    iput p2, v0, Landroid/widget/FrameLayout$LayoutParams;->topMargin:I

    .line 157
    iput p3, v0, Landroid/widget/FrameLayout$LayoutParams;->width:I

    .line 158
    iput p4, v0, Landroid/widget/FrameLayout$LayoutParams;->height:I

    .line 159
    const/16 v1, 0x33

    iput v1, v0, Landroid/widget/FrameLayout$LayoutParams;->gravity:I

    .line 160
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolWebView;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 161
    return-void
.end method
