.class Ldev/axmol/lib/AxmolMediaEngine$2;
.super Ljava/lang/Object;
.source "AxmolMediaEngine.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolMediaEngine;->onIsPlayingChanged(Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolMediaEngine;


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolMediaEngine;)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolMediaEngine;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 435
    iput-object p1, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 438
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v0}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmPlayer(Ldev/axmol/lib/AxmolMediaEngine;)Landroidx/media3/exoplayer/ExoPlayer;

    move-result-object v0

    if-nez v0, :cond_0

    return-void

    .line 439
    :cond_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v0}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmPlayer(Ldev/axmol/lib/AxmolMediaEngine;)Landroidx/media3/exoplayer/ExoPlayer;

    move-result-object v0

    invoke-interface {v0}, Landroidx/media3/exoplayer/ExoPlayer;->getPlaybackState()I

    move-result v0

    .line 440
    .local v0, "playbackState":I
    const/4 v1, 0x1

    const/4 v2, 0x3

    if-eq v0, v2, :cond_2

    const/4 v3, 0x2

    if-ne v0, v3, :cond_1

    goto :goto_0

    .line 443
    :cond_1
    if-ne v0, v1, :cond_3

    iget-object v1, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v1}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmState(Ldev/axmol/lib/AxmolMediaEngine;)Ljava/util/concurrent/atomic/AtomicInteger;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/concurrent/atomic/AtomicInteger;->get()I

    move-result v1

    const/4 v2, 0x4

    if-eq v1, v2, :cond_3

    .line 444
    iget-object v1, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v1}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmState(Ldev/axmol/lib/AxmolMediaEngine;)Ljava/util/concurrent/atomic/AtomicInteger;

    move-result-object v1

    invoke-virtual {v1, v2}, Ljava/util/concurrent/atomic/AtomicInteger;->set(I)V

    .line 445
    iget-object v1, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-virtual {v1, v3}, Ldev/axmol/lib/AxmolMediaEngine;->nativeEvent(I)V

    goto :goto_1

    .line 441
    :cond_2
    :goto_0
    iget-object v3, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v3}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmState(Ldev/axmol/lib/AxmolMediaEngine;)Ljava/util/concurrent/atomic/AtomicInteger;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/util/concurrent/atomic/AtomicInteger;->set(I)V

    .line 442
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine$2;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-virtual {v2, v1}, Ldev/axmol/lib/AxmolMediaEngine;->nativeEvent(I)V

    .line 447
    :cond_3
    :goto_1
    return-void
.end method
