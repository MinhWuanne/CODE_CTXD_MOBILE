.class public final synthetic Lcom/google/common/graph/Traverser$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Iterable;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lcom/google/common/graph/Traverser;"
    method = "lambda$depthFirstPostOrder$0"
    proto = "(Lcom/google/common/collect/ImmutableSet;)Ljava/util/Iterator;"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Lcom/google/common/graph/Traverser;

.field public final synthetic f$1:Lcom/google/common/collect/ImmutableSet;


# direct methods
.method public synthetic constructor <init>(Lcom/google/common/graph/Traverser;Lcom/google/common/collect/ImmutableSet;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/google/common/graph/Traverser$$ExternalSyntheticLambda2;->f$0:Lcom/google/common/graph/Traverser;

    iput-object p2, p0, Lcom/google/common/graph/Traverser$$ExternalSyntheticLambda2;->f$1:Lcom/google/common/collect/ImmutableSet;

    return-void
.end method


# virtual methods
.method public final iterator()Ljava/util/Iterator;
    .locals 2

    .line 0
    iget-object v0, p0, Lcom/google/common/graph/Traverser$$ExternalSyntheticLambda2;->f$0:Lcom/google/common/graph/Traverser;

    iget-object v1, p0, Lcom/google/common/graph/Traverser$$ExternalSyntheticLambda2;->f$1:Lcom/google/common/collect/ImmutableSet;

    invoke-virtual {v0, v1}, Lcom/google/common/graph/Traverser;->lambda$depthFirstPostOrder$0$com-google-common-graph-Traverser(Lcom/google/common/collect/ImmutableSet;)Ljava/util/Iterator;

    move-result-object v0

    return-object v0
.end method
