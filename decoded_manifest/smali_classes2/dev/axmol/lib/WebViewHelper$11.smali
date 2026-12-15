.class Ldev/axmol/lib/WebViewHelper$11;
.super Ljava/lang/Object;
.source "WebViewHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/WebViewHelper;->loadUrl(ILjava/lang/String;Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$cleanCachedData:Z

.field final synthetic val$index:I

.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(IZLjava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 239
    iput p1, p0, Ldev/axmol/lib/WebViewHelper$11;->val$index:I

    iput-boolean p2, p0, Ldev/axmol/lib/WebViewHelper$11;->val$cleanCachedData:Z

    iput-object p3, p0, Ldev/axmol/lib/WebViewHelper$11;->val$url:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 242
    invoke-static {}, Ldev/axmol/lib/WebViewHelper;->-$$Nest$sfgetwebViews()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/WebViewHelper$11;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolWebView;

    .line 243
    .local v0, "webView":Ldev/axmol/lib/AxmolWebView;
    if-eqz v0, :cond_1

    .line 244
    invoke-virtual {v0}, Ldev/axmol/lib/AxmolWebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    iget-boolean v2, p0, Ldev/axmol/lib/WebViewHelper$11;->val$cleanCachedData:Z

    if-eqz v2, :cond_0

    const/4 v2, 0x2

    goto :goto_0

    .line 245
    :cond_0
    const/4 v2, -0x1

    .line 244
    :goto_0
    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setCacheMode(I)V

    .line 246
    iget-object v1, p0, Ldev/axmol/lib/WebViewHelper$11;->val$url:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolWebView;->loadUrl(Ljava/lang/String;)V

    .line 248
    :cond_1
    return-void
.end method
