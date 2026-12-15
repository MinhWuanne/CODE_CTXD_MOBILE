.class Ldev/axmol/lib/WebViewHelper$1;
.super Ljava/lang/Object;
.source "WebViewHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/WebViewHelper;->createWebView()I
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$index:I


# direct methods
.method constructor <init>(I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 89
    iput p1, p0, Ldev/axmol/lib/WebViewHelper$1;->val$index:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 92
    new-instance v0, Ldev/axmol/lib/AxmolWebView;

    invoke-static {}, Ldev/axmol/lib/WebViewHelper;->-$$Nest$sfgetsAxmolActivity()Ldev/axmol/lib/AxmolActivity;

    move-result-object v1

    iget v2, p0, Ldev/axmol/lib/WebViewHelper$1;->val$index:I

    invoke-direct {v0, v1, v2}, Ldev/axmol/lib/AxmolWebView;-><init>(Landroid/content/Context;I)V

    .line 93
    .local v0, "webView":Ldev/axmol/lib/AxmolWebView;
    new-instance v1, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v2, -0x2

    invoke-direct {v1, v2, v2}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    .line 96
    .local v1, "lParams":Landroid/widget/FrameLayout$LayoutParams;
    invoke-static {}, Ldev/axmol/lib/WebViewHelper;->-$$Nest$sfgetsLayout()Landroid/widget/FrameLayout;

    move-result-object v2

    invoke-virtual {v2, v0, v1}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 98
    invoke-static {}, Ldev/axmol/lib/WebViewHelper;->-$$Nest$sfgetwebViews()Landroid/util/SparseArray;

    move-result-object v2

    iget v3, p0, Ldev/axmol/lib/WebViewHelper$1;->val$index:I

    invoke-virtual {v2, v3, v0}, Landroid/util/SparseArray;->put(ILjava/lang/Object;)V

    .line 99
    return-void
.end method
