.class final Lcom/google/common/util/concurrent/ClosingFuture$State;
.super Ljava/lang/Object;
.source "ClosingFuture.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/google/common/util/concurrent/ClosingFuture;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "State"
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
.field final closeables:Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;

.field final future:Lcom/google/common/util/concurrent/FluentFuture;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lcom/google/common/util/concurrent/FluentFuture<",
            "TV;>;"
        }
    .end annotation
.end field

.field final status:Ljava/util/concurrent/atomic/AtomicReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/atomic/AtomicReference<",
            "Lcom/google/common/util/concurrent/ClosingFuture$Status;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method constructor <init>(Lcom/google/common/util/concurrent/FluentFuture;Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;)V
    .locals 2
    .param p2, "closeables"    # Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "future",
            "closeables"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/FluentFuture<",
            "TV;>;",
            "Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;",
            ")V"
        }
    .end annotation

    .line 2092
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    .local p1, "future":Lcom/google/common/util/concurrent/FluentFuture;, "Lcom/google/common/util/concurrent/FluentFuture<TV;>;"
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 2088
    new-instance v0, Ljava/util/concurrent/atomic/AtomicReference;

    sget-object v1, Lcom/google/common/util/concurrent/ClosingFuture$Status;->OPEN:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-direct {v0, v1}, Ljava/util/concurrent/atomic/AtomicReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->status:Ljava/util/concurrent/atomic/AtomicReference;

    .line 2093
    iput-object p1, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->future:Lcom/google/common/util/concurrent/FluentFuture;

    .line 2094
    iput-object p2, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->closeables:Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;

    .line 2095
    return-void
.end method


# virtual methods
.method becomeSubsumedInto(Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;)V
    .locals 2
    .param p1, "otherCloseables"    # Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "otherCloseables"
        }
    .end annotation

    .line 2115
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    sget-object v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;->OPEN:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    sget-object v1, Lcom/google/common/util/concurrent/ClosingFuture$Status;->SUBSUMED:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {p0, v0, v1}, Lcom/google/common/util/concurrent/ClosingFuture$State;->checkAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)V

    .line 2116
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->closeables:Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;

    invoke-static {}, Lcom/google/common/util/concurrent/MoreExecutors;->directExecutor()Ljava/util/concurrent/Executor;

    move-result-object v1

    invoke-virtual {p1, v0, v1}, Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;->add(Ljava/lang/AutoCloseable;Ljava/util/concurrent/Executor;)V

    .line 2117
    return-void
.end method

.method cancel(Z)Z
    .locals 3
    .param p1, "mayInterruptIfRunning"    # Z
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "mayInterruptIfRunning"
        }
    .end annotation

    .line 2178
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    invoke-static {}, Lcom/google/common/util/concurrent/ClosingFuture;->access$3000()Lcom/google/common/util/concurrent/LazyLogger;

    move-result-object v0

    invoke-virtual {v0}, Lcom/google/common/util/concurrent/LazyLogger;->get()Ljava/util/logging/Logger;

    move-result-object v0

    sget-object v1, Ljava/util/logging/Level;->FINER:Ljava/util/logging/Level;

    const-string v2, "cancelling {0}"

    invoke-virtual {v0, v1, v2, p0}, Ljava/util/logging/Logger;->log(Ljava/util/logging/Level;Ljava/lang/String;Ljava/lang/Object;)V

    .line 2179
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->future:Lcom/google/common/util/concurrent/FluentFuture;

    invoke-virtual {v0, p1}, Lcom/google/common/util/concurrent/FluentFuture;->cancel(Z)Z

    move-result v0

    .line 2180
    .local v0, "cancelled":Z
    if-eqz v0, :cond_0

    .line 2181
    invoke-virtual {p0}, Lcom/google/common/util/concurrent/ClosingFuture$State;->close()V

    .line 2183
    :cond_0
    return v0
.end method

.method checkAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)V
    .locals 2
    .param p1, "oldStatus"    # Lcom/google/common/util/concurrent/ClosingFuture$Status;
    .param p2, "newStatus"    # Lcom/google/common/util/concurrent/ClosingFuture$Status;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "oldStatus",
            "newStatus"
        }
    .end annotation

    .line 2098
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    nop

    .line 2099
    invoke-virtual {p0, p1, p2}, Lcom/google/common/util/concurrent/ClosingFuture$State;->compareAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)Z

    move-result v0

    .line 2098
    const-string v1, "Expected status to be %s, but it was %s"

    invoke-static {v0, v1, p1, p2}, Lcom/google/common/base/Preconditions;->checkState(ZLjava/lang/String;Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2103
    return-void
.end method

.method close()V
    .locals 3

    .line 2110
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    invoke-static {}, Lcom/google/common/util/concurrent/ClosingFuture;->access$3000()Lcom/google/common/util/concurrent/LazyLogger;

    move-result-object v0

    invoke-virtual {v0}, Lcom/google/common/util/concurrent/LazyLogger;->get()Ljava/util/logging/Logger;

    move-result-object v0

    sget-object v1, Ljava/util/logging/Level;->FINER:Ljava/util/logging/Level;

    const-string v2, "closing {0}"

    invoke-virtual {v0, v1, v2, p0}, Ljava/util/logging/Logger;->log(Ljava/util/logging/Level;Ljava/lang/String;Ljava/lang/Object;)V

    .line 2111
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->closeables:Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;

    invoke-virtual {v0}, Lcom/google/common/util/concurrent/ClosingFuture$CloseableList;->close()V

    .line 2112
    return-void
.end method

.method closeIfLeaked()V
    .locals 3

    .line 2187
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->status:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;

    sget-object v1, Lcom/google/common/util/concurrent/ClosingFuture$Status;->OPEN:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {v0, v1}, Lcom/google/common/util/concurrent/ClosingFuture$Status;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 2188
    invoke-static {}, Lcom/google/common/util/concurrent/ClosingFuture;->access$3000()Lcom/google/common/util/concurrent/LazyLogger;

    move-result-object v0

    .line 2189
    invoke-virtual {v0}, Lcom/google/common/util/concurrent/LazyLogger;->get()Ljava/util/logging/Logger;

    move-result-object v0

    sget-object v1, Ljava/util/logging/Level;->SEVERE:Ljava/util/logging/Level;

    .line 2190
    const-string v2, "Uh oh! An open ClosingFuture has leaked and will close: {0}"

    invoke-virtual {v0, v1, v2, p0}, Ljava/util/logging/Logger;->log(Ljava/util/logging/Level;Ljava/lang/String;Ljava/lang/Object;)V

    .line 2191
    invoke-virtual {p0}, Lcom/google/common/util/concurrent/ClosingFuture$State;->finishToFuture()Lcom/google/common/util/concurrent/FluentFuture;

    .line 2193
    :cond_0
    return-void
.end method

.method compareAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)Z
    .locals 1
    .param p1, "oldStatus"    # Lcom/google/common/util/concurrent/ClosingFuture$Status;
    .param p2, "newStatus"    # Lcom/google/common/util/concurrent/ClosingFuture$Status;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "oldStatus",
            "newStatus"
        }
    .end annotation

    .line 2106
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->status:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-static {v0, p1, p2}, Landroidx/lifecycle/LifecycleKt$$ExternalSyntheticBackportWithForwarding0;->m(Ljava/util/concurrent/atomic/AtomicReference;Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    return v0
.end method

.method finishToFuture()Lcom/google/common/util/concurrent/FluentFuture;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Lcom/google/common/util/concurrent/FluentFuture<",
            "TV;>;"
        }
    .end annotation

    .line 2120
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    sget-object v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;->OPEN:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    sget-object v1, Lcom/google/common/util/concurrent/ClosingFuture$Status;->WILL_CLOSE:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {p0, v0, v1}, Lcom/google/common/util/concurrent/ClosingFuture$State;->compareAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 2121
    invoke-static {}, Lcom/google/common/util/concurrent/ClosingFuture;->access$3000()Lcom/google/common/util/concurrent/LazyLogger;

    move-result-object v0

    invoke-virtual {v0}, Lcom/google/common/util/concurrent/LazyLogger;->get()Ljava/util/logging/Logger;

    move-result-object v0

    sget-object v1, Ljava/util/logging/Level;->FINER:Ljava/util/logging/Level;

    const-string/jumbo v2, "will close {0}"

    invoke-virtual {v0, v1, v2, p0}, Ljava/util/logging/Logger;->log(Ljava/util/logging/Level;Ljava/lang/String;Ljava/lang/Object;)V

    .line 2122
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->future:Lcom/google/common/util/concurrent/FluentFuture;

    new-instance v1, Lcom/google/common/util/concurrent/ClosingFuture$State$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0}, Lcom/google/common/util/concurrent/ClosingFuture$State$$ExternalSyntheticLambda2;-><init>(Lcom/google/common/util/concurrent/ClosingFuture$State;)V

    .line 2128
    invoke-static {}, Lcom/google/common/util/concurrent/MoreExecutors;->directExecutor()Ljava/util/concurrent/Executor;

    move-result-object v2

    .line 2122
    invoke-virtual {v0, v1, v2}, Lcom/google/common/util/concurrent/FluentFuture;->addListener(Ljava/lang/Runnable;Ljava/util/concurrent/Executor;)V

    goto :goto_0

    .line 2130
    :cond_0
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->status:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {v0}, Lcom/google/common/util/concurrent/ClosingFuture$Status;->ordinal()I

    move-result v0

    packed-switch v0, :pswitch_data_0

    goto :goto_0

    .line 2136
    :pswitch_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Cannot call finishToFuture() after calling finishToValueAndCloser()"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 2142
    :pswitch_1
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Cannot call finishToFuture() twice"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 2132
    :pswitch_2
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Cannot call finishToFuture() after deriving another step"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 2145
    :pswitch_3
    new-instance v0, Ljava/lang/AssertionError;

    invoke-direct {v0}, Ljava/lang/AssertionError;-><init>()V

    throw v0

    .line 2148
    :goto_0
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->future:Lcom/google/common/util/concurrent/FluentFuture;

    return-object v0

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_1
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method finishToValueAndCloser(Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer;Ljava/util/concurrent/Executor;)V
    .locals 2
    .param p2, "executor"    # Ljava/util/concurrent/Executor;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "consumer",
            "executor"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer<",
            "-TV;>;",
            "Ljava/util/concurrent/Executor;",
            ")V"
        }
    .end annotation

    .line 2152
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    .local p1, "consumer":Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer;, "Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer<-TV;>;"
    invoke-static {p1}, Lcom/google/common/base/Preconditions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    .line 2153
    sget-object v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;->OPEN:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    sget-object v1, Lcom/google/common/util/concurrent/ClosingFuture$Status;->WILL_CREATE_VALUE_AND_CLOSER:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {p0, v0, v1}, Lcom/google/common/util/concurrent/ClosingFuture$State;->compareAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 2154
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->status:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {v0}, Lcom/google/common/util/concurrent/ClosingFuture$Status;->ordinal()I

    move-result v0

    packed-switch v0, :pswitch_data_0

    .line 2171
    new-instance v0, Ljava/lang/AssertionError;

    iget-object v1, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->status:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-direct {v0, v1}, Ljava/lang/AssertionError;-><init>(Ljava/lang/Object;)V

    throw v0

    .line 2166
    :pswitch_0
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Cannot call finishToValueAndCloser() twice"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 2162
    :pswitch_1
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Cannot call finishToValueAndCloser() after calling finishToFuture()"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 2156
    :pswitch_2
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Cannot call finishToValueAndCloser() after deriving another step"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 2173
    :cond_0
    iget-object v0, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->future:Lcom/google/common/util/concurrent/FluentFuture;

    new-instance v1, Lcom/google/common/util/concurrent/ClosingFuture$State$$ExternalSyntheticLambda1;

    invoke-direct {v1, p0, p1}, Lcom/google/common/util/concurrent/ClosingFuture$State$$ExternalSyntheticLambda1;-><init>(Lcom/google/common/util/concurrent/ClosingFuture$State;Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer;)V

    invoke-virtual {v0, v1, p2}, Lcom/google/common/util/concurrent/FluentFuture;->addListener(Ljava/lang/Runnable;Ljava/util/concurrent/Executor;)V

    .line 2174
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_2
        :pswitch_1
        :pswitch_1
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method synthetic lambda$finishToFuture$0$com-google-common-util-concurrent-ClosingFuture$State()V
    .locals 2

    .line 2124
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    sget-object v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;->WILL_CLOSE:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    sget-object v1, Lcom/google/common/util/concurrent/ClosingFuture$Status;->CLOSING:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {p0, v0, v1}, Lcom/google/common/util/concurrent/ClosingFuture$State;->checkAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)V

    .line 2125
    invoke-virtual {p0}, Lcom/google/common/util/concurrent/ClosingFuture$State;->close()V

    .line 2126
    sget-object v0, Lcom/google/common/util/concurrent/ClosingFuture$Status;->CLOSING:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    sget-object v1, Lcom/google/common/util/concurrent/ClosingFuture$Status;->CLOSED:Lcom/google/common/util/concurrent/ClosingFuture$Status;

    invoke-virtual {p0, v0, v1}, Lcom/google/common/util/concurrent/ClosingFuture$State;->checkAndUpdateStatus(Lcom/google/common/util/concurrent/ClosingFuture$Status;Lcom/google/common/util/concurrent/ClosingFuture$Status;)V

    .line 2127
    return-void
.end method

.method synthetic lambda$finishToValueAndCloser$0$com-google-common-util-concurrent-ClosingFuture$State(Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer;)V
    .locals 0
    .param p1, "consumer"    # Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer;

    .line 2173
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    invoke-static {p1, p0}, Lcom/google/common/util/concurrent/ClosingFuture;->access$3100(Lcom/google/common/util/concurrent/ClosingFuture$ValueAndCloserConsumer;Lcom/google/common/util/concurrent/ClosingFuture$State;)V

    return-void
.end method

.method public toString()Ljava/lang/String;
    .locals 3

    .line 2198
    .local p0, "this":Lcom/google/common/util/concurrent/ClosingFuture$State;, "Lcom/google/common/util/concurrent/ClosingFuture$State<TV;>;"
    const-string v0, "ClosingFuture"

    invoke-static {v0}, Lcom/google/common/base/MoreObjects;->toStringHelper(Ljava/lang/String;)Lcom/google/common/base/MoreObjects$ToStringHelper;

    move-result-object v0

    iget-object v1, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->status:Ljava/util/concurrent/atomic/AtomicReference;

    .line 2199
    invoke-virtual {v1}, Ljava/util/concurrent/atomic/AtomicReference;->get()Ljava/lang/Object;

    move-result-object v1

    const-string/jumbo v2, "status"

    invoke-virtual {v0, v2, v1}, Lcom/google/common/base/MoreObjects$ToStringHelper;->add(Ljava/lang/String;Ljava/lang/Object;)Lcom/google/common/base/MoreObjects$ToStringHelper;

    move-result-object v0

    iget-object v1, p0, Lcom/google/common/util/concurrent/ClosingFuture$State;->future:Lcom/google/common/util/concurrent/FluentFuture;

    .line 2200
    invoke-virtual {v0, v1}, Lcom/google/common/base/MoreObjects$ToStringHelper;->addValue(Ljava/lang/Object;)Lcom/google/common/base/MoreObjects$ToStringHelper;

    move-result-object v0

    .line 2201
    invoke-virtual {v0}, Lcom/google/common/base/MoreObjects$ToStringHelper;->toString()Ljava/lang/String;

    move-result-object v0

    .line 2198
    return-object v0
.end method
