.class public final synthetic Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Ldev/axmol/lib/AxmolMediaEngine;"
    method = "lambda$open$0"
    proto = "(Ljava/lang/String;Ldev/axmol/lib/AxmolMediaEngine;)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Ldev/axmol/lib/AxmolMediaEngine;

.field public final synthetic f$1:Ljava/lang/String;

.field public final synthetic f$2:Ldev/axmol/lib/AxmolMediaEngine;


# direct methods
.method public synthetic constructor <init>(Ldev/axmol/lib/AxmolMediaEngine;Ljava/lang/String;Ldev/axmol/lib/AxmolMediaEngine;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;->f$0:Ldev/axmol/lib/AxmolMediaEngine;

    iput-object p2, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;->f$1:Ljava/lang/String;

    iput-object p3, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;->f$2:Ldev/axmol/lib/AxmolMediaEngine;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 3

    .line 0
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;->f$0:Ldev/axmol/lib/AxmolMediaEngine;

    iget-object v1, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;->f$1:Ljava/lang/String;

    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;->f$2:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-virtual {v0, v1, v2}, Ldev/axmol/lib/AxmolMediaEngine;->lambda$open$0$dev-axmol-lib-AxmolMediaEngine(Ljava/lang/String;Ldev/axmol/lib/AxmolMediaEngine;)V

    return-void
.end method
