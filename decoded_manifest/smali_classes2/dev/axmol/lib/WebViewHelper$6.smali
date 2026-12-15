.class Ldev/axmol/lib/WebViewHelper$6;
.super Ljava/lang/Object;
.source "WebViewHelper.java"

# interfaces
.implements Ljava/util/concurrent/Callable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/WebViewHelper;->getOpacityWebView(I)F
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Ljava/util/concurrent/Callable<",
        "Ljava/lang/Float;",
        ">;"
    }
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

    .line 163
    iput p1, p0, Ldev/axmol/lib/WebViewHelper$6;->val$index:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public call()Ljava/lang/Float;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 166
    const/4 v0, 0x0

    .line 167
    .local v0, "opacity":F
    invoke-static {}, Ldev/axmol/lib/WebViewHelper;->-$$Nest$sfgetwebViews()Landroid/util/SparseArray;

    move-result-object v1

    iget v2, p0, Ldev/axmol/lib/WebViewHelper$6;->val$index:I

    invoke-virtual {v1, v2}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ldev/axmol/lib/AxmolWebView;

    .line 168
    .local v1, "webView":Ldev/axmol/lib/AxmolWebView;
    const/4 v2, 0x0

    .line 169
    .local v2, "valueToReturn":Ljava/lang/Object;
    if-eqz v1, :cond_0

    .line 171
    :try_start_0
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    const-string v4, "getAlpha"

    const/4 v5, 0x0

    new-array v6, v5, [Ljava/lang/Class;

    invoke-virtual {v3, v4, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v3

    .line 172
    .local v3, "method":Ljava/lang/reflect/Method;
    new-array v4, v5, [Ljava/lang/Object;

    invoke-virtual {v3, v1, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v4
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    move-object v2, v4

    .line 175
    .end local v3    # "method":Ljava/lang/reflect/Method;
    goto :goto_0

    .line 173
    :catch_0
    move-exception v3

    .line 174
    .local v3, "e":Ljava/lang/Exception;
    invoke-virtual {v3}, Ljava/lang/Exception;->printStackTrace()V

    .line 177
    .end local v3    # "e":Ljava/lang/Exception;
    :cond_0
    :goto_0
    move-object v3, v2

    check-cast v3, Ljava/lang/Float;

    return-object v3
.end method

.method public bridge synthetic call()Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 163
    invoke-virtual {p0}, Ldev/axmol/lib/WebViewHelper$6;->call()Ljava/lang/Float;

    move-result-object v0

    return-object v0
.end method
