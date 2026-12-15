.class public final synthetic Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;"
    method = "lambda$onReceivedError$0"
    proto = "(Landroid/webkit/WebResourceRequest;)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;

.field public final synthetic f$1:Landroid/webkit/WebResourceRequest;


# direct methods
.method public synthetic constructor <init>(Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;Landroid/webkit/WebResourceRequest;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda0;->f$0:Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;

    iput-object p2, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda0;->f$1:Landroid/webkit/WebResourceRequest;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 2

    .line 0
    iget-object v0, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda0;->f$0:Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;

    iget-object v1, p0, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient$$ExternalSyntheticLambda0;->f$1:Landroid/webkit/WebResourceRequest;

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolWebView$AxmolWebViewClient;->lambda$onReceivedError$0$dev-axmol-lib-AxmolWebView$AxmolWebViewClient(Landroid/webkit/WebResourceRequest;)V

    return-void
.end method
