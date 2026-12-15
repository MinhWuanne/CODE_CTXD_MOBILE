.class public final synthetic Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda5;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Ldev/axmol/lib/AxmolMediaEngine;"
    method = "lambda$setCurrentTime$0"
    proto = "(D)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Ldev/axmol/lib/AxmolMediaEngine;

.field public final synthetic f$1:D


# direct methods
.method public synthetic constructor <init>(Ldev/axmol/lib/AxmolMediaEngine;D)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda5;->f$0:Ldev/axmol/lib/AxmolMediaEngine;

    iput-wide p2, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda5;->f$1:D

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 3

    .line 0
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda5;->f$0:Ldev/axmol/lib/AxmolMediaEngine;

    iget-wide v1, p0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda5;->f$1:D

    invoke-virtual {v0, v1, v2}, Ldev/axmol/lib/AxmolMediaEngine;->lambda$setCurrentTime$0$dev-axmol-lib-AxmolMediaEngine(D)V

    return-void
.end method
