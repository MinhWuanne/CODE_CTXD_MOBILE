.class Ldev/axmol/lib/WebViewHelper$10;
.super Ljava/lang/Object;
.source "WebViewHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/WebViewHelper;->loadHTMLString(ILjava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$baseUrl:Ljava/lang/String;

.field final synthetic val$data:Ljava/lang/String;

.field final synthetic val$index:I


# direct methods
.method constructor <init>(ILjava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 227
    iput p1, p0, Ldev/axmol/lib/WebViewHelper$10;->val$index:I

    iput-object p2, p0, Ldev/axmol/lib/WebViewHelper$10;->val$baseUrl:Ljava/lang/String;

    iput-object p3, p0, Ldev/axmol/lib/WebViewHelper$10;->val$data:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 7

    .line 230
    invoke-static {}, Ldev/axmol/lib/WebViewHelper;->-$$Nest$sfgetwebViews()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/WebViewHelper$10;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    move-object v1, v0

    check-cast v1, Ldev/axmol/lib/AxmolWebView;

    .line 231
    .local v1, "webView":Ldev/axmol/lib/AxmolWebView;
    if-eqz v1, :cond_0

    .line 232
    iget-object v2, p0, Ldev/axmol/lib/WebViewHelper$10;->val$baseUrl:Ljava/lang/String;

    iget-object v3, p0, Ldev/axmol/lib/WebViewHelper$10;->val$data:Ljava/lang/String;

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v4, 0x0

    invoke-virtual/range {v1 .. v6}, Ldev/axmol/lib/AxmolWebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 234
    :cond_0
    return-void
.end method
