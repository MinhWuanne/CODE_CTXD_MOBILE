.class Ldev/axmol/lib/WebViewHelper$20;
.super Ljava/lang/Object;
.source "WebViewHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/WebViewHelper;->setScalesPageToFit(IZ)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$index:I

.field final synthetic val$scalesPageToFit:Z


# direct methods
.method constructor <init>(IZ)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 366
    iput p1, p0, Ldev/axmol/lib/WebViewHelper$20;->val$index:I

    iput-boolean p2, p0, Ldev/axmol/lib/WebViewHelper$20;->val$scalesPageToFit:Z

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 369
    invoke-static {}, Ldev/axmol/lib/WebViewHelper;->-$$Nest$sfgetwebViews()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/WebViewHelper$20;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolWebView;

    .line 370
    .local v0, "webView":Ldev/axmol/lib/AxmolWebView;
    if-eqz v0, :cond_0

    .line 371
    iget-boolean v1, p0, Ldev/axmol/lib/WebViewHelper$20;->val$scalesPageToFit:Z

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolWebView;->setScalesPageToFit(Z)V

    .line 373
    :cond_0
    return-void
.end method
