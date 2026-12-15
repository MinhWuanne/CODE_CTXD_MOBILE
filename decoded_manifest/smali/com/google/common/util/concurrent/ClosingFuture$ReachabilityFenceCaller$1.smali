.class final enum Lcom/google/common/util/concurrent/ClosingFuture$ReachabilityFenceCaller$1;
.super Lcom/google/common/util/concurrent/ClosingFuture$ReachabilityFenceCaller;
.source "ClosingFuture.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/google/common/util/concurrent/ClosingFuture$ReachabilityFenceCaller;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4010
    name = null
.end annotation


# direct methods
.method constructor <init>(Ljava/lang/String;I)V
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1000,
            0x1000
        }
        names = {
            "$enum$name",
            "$enum$ordinal"
        }
    .end annotation

    .line 2369
    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, v0}, Lcom/google/common/util/concurrent/ClosingFuture$ReachabilityFenceCaller;-><init>(Ljava/lang/String;ILcom/google/common/util/concurrent/ClosingFuture$1;)V

    return-void
.end method


# virtual methods
.method reachabilityFence(Ljava/lang/Object;)V
    .locals 1
    .param p1, "o"    # Ljava/lang/Object;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "o"
        }
    .end annotation

    .line 2380
    invoke-static {}, Lcom/google/common/util/concurrent/ClosingFuture;->access$3500()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 2381
    invoke-static {p1}, Ljava/lang/ref/Reference;->reachabilityFence(Ljava/lang/Object;)V

    .line 2383
    :cond_0
    return-void
.end method
