.class public final synthetic Landroidx/media3/exoplayer/Renderer$-CC;
.super Ljava/lang/Object;
.source "Renderer.java"


# direct methods
.method public static $default$enableMayRenderStartOfStream(Landroidx/media3/exoplayer/Renderer;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/Renderer;

    .line 638
    return-void
.end method

.method public static $default$getDurationToProgressUs(Landroidx/media3/exoplayer/Renderer;JJ)J
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/Renderer;
    .param p1, "positionUs"    # J
    .param p3, "elapsedRealtimeUs"    # J

    .line 571
    invoke-interface {p0}, Landroidx/media3/exoplayer/Renderer;->getState()I

    move-result v0

    const/4 v1, 0x1

    if-ne v0, v1, :cond_1

    invoke-interface {p0}, Landroidx/media3/exoplayer/Renderer;->isReady()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-interface {p0}, Landroidx/media3/exoplayer/Renderer;->isEnded()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 572
    :cond_0
    const-wide/32 v0, 0xf4240

    goto :goto_0

    .line 573
    :cond_1
    const-wide/16 v0, 0x2710

    .line 571
    :goto_0
    return-wide v0
.end method

.method public static $default$release(Landroidx/media3/exoplayer/Renderer;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/Renderer;

    .line 730
    return-void
.end method

.method public static $default$setPlaybackSpeed(Landroidx/media3/exoplayer/Renderer;FF)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/Renderer;
    .param p1, "currentPlaybackSpeed"    # F
    .param p2, "targetPlaybackSpeed"    # F
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/exoplayer/ExoPlaybackException;
        }
    .end annotation

    .line 629
    return-void
.end method
