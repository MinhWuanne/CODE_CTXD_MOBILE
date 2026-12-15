.class public final synthetic Lcom/google/common/graph/Graphs$TransposedGraph$1$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Lcom/google/common/base/Function;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lcom/google/common/graph/Graphs$TransposedGraph$1;"
    method = "lambda$iterator$0"
    proto = "(Lcom/google/common/graph/EndpointPair;)Lcom/google/common/graph/EndpointPair;"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Lcom/google/common/graph/Graphs$TransposedGraph$1;


# direct methods
.method public synthetic constructor <init>(Lcom/google/common/graph/Graphs$TransposedGraph$1;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/google/common/graph/Graphs$TransposedGraph$1$$ExternalSyntheticLambda0;->f$0:Lcom/google/common/graph/Graphs$TransposedGraph$1;

    return-void
.end method


# virtual methods
.method public final apply(Ljava/lang/Object;)Ljava/lang/Object;
    .locals 1

    .line 0
    iget-object v0, p0, Lcom/google/common/graph/Graphs$TransposedGraph$1$$ExternalSyntheticLambda0;->f$0:Lcom/google/common/graph/Graphs$TransposedGraph$1;

    check-cast p1, Lcom/google/common/graph/EndpointPair;

    invoke-virtual {v0, p1}, Lcom/google/common/graph/Graphs$TransposedGraph$1;->lambda$iterator$0$com-google-common-graph-Graphs$TransposedGraph$1(Lcom/google/common/graph/EndpointPair;)Lcom/google/common/graph/EndpointPair;

    move-result-object p1

    return-object p1
.end method
