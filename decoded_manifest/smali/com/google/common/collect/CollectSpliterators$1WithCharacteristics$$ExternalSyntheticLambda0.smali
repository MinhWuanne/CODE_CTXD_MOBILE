.class public final synthetic Lcom/google/common/collect/CollectSpliterators$1WithCharacteristics$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/IntConsumer;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lcom/google/common/collect/CollectSpliterators$1WithCharacteristics;"
    method = "lambda$forEachRemaining$0"
    proto = "(Ljava/util/function/Consumer;Ljava/util/function/IntFunction;I)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Ljava/util/function/Consumer;

.field public final synthetic f$1:Ljava/util/function/IntFunction;


# direct methods
.method public synthetic constructor <init>(Ljava/util/function/Consumer;Ljava/util/function/IntFunction;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/google/common/collect/CollectSpliterators$1WithCharacteristics$$ExternalSyntheticLambda0;->f$0:Ljava/util/function/Consumer;

    iput-object p2, p0, Lcom/google/common/collect/CollectSpliterators$1WithCharacteristics$$ExternalSyntheticLambda0;->f$1:Ljava/util/function/IntFunction;

    return-void
.end method


# virtual methods
.method public final accept(I)V
    .locals 2

    .line 0
    iget-object v0, p0, Lcom/google/common/collect/CollectSpliterators$1WithCharacteristics$$ExternalSyntheticLambda0;->f$0:Ljava/util/function/Consumer;

    iget-object v1, p0, Lcom/google/common/collect/CollectSpliterators$1WithCharacteristics$$ExternalSyntheticLambda0;->f$1:Ljava/util/function/IntFunction;

    invoke-static {v0, v1, p1}, Lcom/google/common/collect/CollectSpliterators$1WithCharacteristics;->lambda$forEachRemaining$0(Ljava/util/function/Consumer;Ljava/util/function/IntFunction;I)V

    return-void
.end method
