.class public final Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;
.super Ljava/lang/Object;
.source "ClosingFuture.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/google/common/util/concurrent/ClosingFuture;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "ValueAndCloser"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "<V:",
        "Ljava/lang/Object;",
        ">",
        "Ljava/lang/Object;"
    }
.end annotation


# instance fields
.field private final state:Lcom/google/common/util/concurrent/ClosingFuture$State;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lcom/google/common/util/concurrent/ClosingFuture$State<",
            "+TV;>;"
        }
    .end annotation
.end field


# direct methods
.method private constructor <init>(Lcom/google/common/util/concurrent/ClosingFuture$State;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "state"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/ClosingFuture$State<",
            "+TV;>;)V"
        }
    .end annotation

    .line 328
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;, "Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser<TV;>;"
    .local p1, "state":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<+TV;>;"
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 329
    iput-object p1, p0, Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;->state:Lcom/google/common/util/concurrent/ClosingFuture$State;

    .line 330
    return-void
.end method

.method synthetic constructor <init>(Lcom/google/common/util/concurrent/ClosingFuture$State;Lcom/google/common/util/concurrent/ClosingFuture$1;)V
    .locals 0
    .param p1, "x0"    # Lcom/google/common/util/concurrent/ClosingFuture$State;
    .param p2, "x1"    # Lcom/google/common/util/concurrent/ClosingFuture$1;

    .line 324
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;, "Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser<TV;>;"
    invoke-direct {p0, p1}, Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;-><init>(Lcom/google/common/util/concurrent/ClosingFuture$State;)V

    return-void
.end method


# virtual methods
.method public closeAsync()V
    .locals 1

    .line 358
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;, "Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser<TV;>;"
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;->state:Lcom/google/common/util/concurrent/ClosingFuture$State;

    invoke-virtual {v0}, Lcom/google/common/util/concurrent/ClosingFuture$State;->close()V

    .line 359
    return-void
.end method

.method public get()Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()TV;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/util/concurrent/ExecutionException;
        }
    .end annotation

    .line 344
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;, "Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser<TV;>;"
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloser;->state:Lcom/google/common/util/concurrent/ClosingFuture$State;

    iget-object v0, v0, Lcom/google/common/util/concurrent/ClosingFuture$State;->future:Lcom/google/common/util/concurrent/FluentFuture;

    invoke-static {v0}, Lcom/google/common/util/concurrent/Futures;->getDone(Ljava/util/concurrent/Future;)Ljava/lang/Object;

    move-result-object v0

    return-object v0
.end method
