.class public final synthetic Lcom/google/common/collect/Iterators$MergingIterator$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/Comparator;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lcom/google/common/collect/Iterators$MergingIterator;"
    method = "lambda$new$0"
    proto = "(Ljava/util/Comparator;Lcom/google/common/collect/Iterators$MergingIterator$IndexedIterator;Lcom/google/common/collect/Iterators$MergingIterator$IndexedIterator;)I"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Ljava/util/Comparator;


# direct methods
.method public synthetic constructor <init>(Ljava/util/Comparator;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/google/common/collect/Iterators$MergingIterator$$ExternalSyntheticLambda0;->f$0:Ljava/util/Comparator;

    return-void
.end method


# virtual methods
.method public final compare(Ljava/lang/Object;Ljava/lang/Object;)I
    .locals 1

    .line 0
    iget-object v0, p0, Lcom/google/common/collect/Iterators$MergingIterator$$ExternalSyntheticLambda0;->f$0:Ljava/util/Comparator;

    check-cast p1, Lcom/google/common/collect/Iterators$MergingIterator$IndexedIterator;

    check-cast p2, Lcom/google/common/collect/Iterators$MergingIterator$IndexedIterator;

    invoke-static {v0, p1, p2}, Lcom/google/common/collect/Iterators$MergingIterator;->lambda$new$0(Ljava/util/Comparator;Lcom/google/common/collect/Iterators$MergingIterator$IndexedIterator;Lcom/google/common/collect/Iterators$MergingIterator$IndexedIterator;)I

    move-result p1

    return p1
.end method
