.class public final synthetic Landroidx/media3/exoplayer/source/MediaSource$-CC;
.super Ljava/lang/Object;
.source "MediaSource.java"


# direct methods
.method public static $default$canUpdateMediaItem(Landroidx/media3/exoplayer/source/MediaSource;Landroidx/media3/common/MediaItem;)Z
    .locals 1
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/MediaSource;
    .param p1, "mediaItem"    # Landroidx/media3/common/MediaItem;

    .line 461
    const/4 v0, 0x0

    return v0
.end method

.method public static $default$getInitialTimeline(Landroidx/media3/exoplayer/source/MediaSource;)Landroidx/media3/common/Timeline;
    .locals 1
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/MediaSource;

    .line 420
    const/4 v0, 0x0

    return-object v0
.end method

.method public static $default$isSingleWindow(Landroidx/media3/exoplayer/source/MediaSource;)Z
    .locals 1
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/MediaSource;

    .line 436
    const/4 v0, 0x1

    return v0
.end method

.method public static $default$prepareSource(Landroidx/media3/exoplayer/source/MediaSource;Landroidx/media3/exoplayer/source/MediaSource$MediaSourceCaller;Landroidx/media3/datasource/TransferListener;)V
    .locals 1
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/MediaSource;
    .param p1, "caller"    # Landroidx/media3/exoplayer/source/MediaSource$MediaSourceCaller;
    .param p2, "mediaTransferListener"    # Landroidx/media3/datasource/TransferListener;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 485
    sget-object v0, Landroidx/media3/exoplayer/analytics/PlayerId;->UNSET:Landroidx/media3/exoplayer/analytics/PlayerId;

    invoke-interface {p0, p1, p2, v0}, Landroidx/media3/exoplayer/source/MediaSource;->prepareSource(Landroidx/media3/exoplayer/source/MediaSource$MediaSourceCaller;Landroidx/media3/datasource/TransferListener;Landroidx/media3/exoplayer/analytics/PlayerId;)V

    .line 486
    return-void
.end method

.method public static $default$updateMediaItem(Landroidx/media3/exoplayer/source/MediaSource;Landroidx/media3/common/MediaItem;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/MediaSource;
    .param p1, "mediaItem"    # Landroidx/media3/common/MediaItem;

    .line 475
    return-void
.end method
