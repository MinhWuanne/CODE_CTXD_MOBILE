.class public final synthetic Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Ldev/axmol/app/AppActivity;"
    method = "lambda$showFullScreenSplashOverlay$0"
    proto = "(Landroid/widget/ImageView;)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Landroid/widget/ImageView;


# direct methods
.method public synthetic constructor <init>(Landroid/widget/ImageView;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda2;->f$0:Landroid/widget/ImageView;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 1

    .line 0
    iget-object v0, p0, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda2;->f$0:Landroid/widget/ImageView;

    invoke-static {v0}, Ldev/axmol/app/AppActivity;->lambda$showFullScreenSplashOverlay$0(Landroid/widget/ImageView;)V

    return-void
.end method
