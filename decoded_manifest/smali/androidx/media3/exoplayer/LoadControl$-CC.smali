.class public final synthetic Landroidx/media3/exoplayer/LoadControl$-CC;
.super Ljava/lang/Object;
.source "LoadControl.java"


# direct methods
.method public static $default$getBackBufferDurationUs(Landroidx/media3/exoplayer/LoadControl;)J
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 296
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "getBackBufferDurationUs not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$getBackBufferDurationUs(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/analytics/PlayerId;)J
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "playerId"    # Landroidx/media3/exoplayer/analytics/PlayerId;

    .line 286
    invoke-interface {p0}, Landroidx/media3/exoplayer/LoadControl;->getBackBufferDurationUs()J

    move-result-wide v0

    return-wide v0
.end method

.method public static $default$onPrepared(Landroidx/media3/exoplayer/LoadControl;)V
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 159
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "onPrepared not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$onPrepared(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/analytics/PlayerId;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "playerId"    # Landroidx/media3/exoplayer/analytics/PlayerId;

    .line 149
    invoke-interface {p0}, Landroidx/media3/exoplayer/LoadControl;->onPrepared()V

    .line 150
    return-void
.end method

.method public static $default$onReleased(Landroidx/media3/exoplayer/LoadControl;)V
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 263
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "onReleased not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$onReleased(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/analytics/PlayerId;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "playerId"    # Landroidx/media3/exoplayer/analytics/PlayerId;

    .line 253
    invoke-interface {p0}, Landroidx/media3/exoplayer/LoadControl;->onReleased()V

    .line 254
    return-void
.end method

.method public static $default$onStopped(Landroidx/media3/exoplayer/LoadControl;)V
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 243
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "onStopped not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$onStopped(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/analytics/PlayerId;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "playerId"    # Landroidx/media3/exoplayer/analytics/PlayerId;

    .line 233
    invoke-interface {p0}, Landroidx/media3/exoplayer/LoadControl;->onStopped()V

    .line 234
    return-void
.end method

.method public static $default$onTracksSelected(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/common/Timeline;Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;[Landroidx/media3/exoplayer/Renderer;Landroidx/media3/exoplayer/source/TrackGroupArray;[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "timeline"    # Landroidx/media3/common/Timeline;
    .param p2, "mediaPeriodId"    # Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;
    .param p3, "renderers"    # [Landroidx/media3/exoplayer/Renderer;
    .param p4, "trackGroups"    # Landroidx/media3/exoplayer/source/TrackGroupArray;
    .param p5, "trackSelections"    # [Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 208
    invoke-interface {p0, p3, p4, p5}, Landroidx/media3/exoplayer/LoadControl;->onTracksSelected([Landroidx/media3/exoplayer/Renderer;Landroidx/media3/exoplayer/source/TrackGroupArray;[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;)V

    .line 209
    return-void
.end method

.method public static $default$onTracksSelected(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/LoadControl$Parameters;Landroidx/media3/exoplayer/source/TrackGroupArray;[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;)V
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "parameters"    # Landroidx/media3/exoplayer/LoadControl$Parameters;
    .param p2, "trackGroups"    # Landroidx/media3/exoplayer/source/TrackGroupArray;
    .param p3, "trackSelections"    # [Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;

    .line 177
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "onTracksSelected not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$onTracksSelected(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/analytics/PlayerId;Landroidx/media3/common/Timeline;Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;[Landroidx/media3/exoplayer/Renderer;Landroidx/media3/exoplayer/source/TrackGroupArray;[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;)V
    .locals 6
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "playerId"    # Landroidx/media3/exoplayer/analytics/PlayerId;
    .param p2, "timeline"    # Landroidx/media3/common/Timeline;
    .param p3, "mediaPeriodId"    # Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;
    .param p4, "renderers"    # [Landroidx/media3/exoplayer/Renderer;
    .param p5, "trackGroups"    # Landroidx/media3/exoplayer/source/TrackGroupArray;
    .param p6, "trackSelections"    # [Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 193
    move-object v0, p0

    move-object v1, p2

    move-object v2, p3

    move-object v3, p4

    move-object v4, p5

    move-object v5, p6

    .end local p2    # "timeline":Landroidx/media3/common/Timeline;
    .end local p3    # "mediaPeriodId":Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;
    .end local p4    # "renderers":[Landroidx/media3/exoplayer/Renderer;
    .end local p5    # "trackGroups":Landroidx/media3/exoplayer/source/TrackGroupArray;
    .end local p6    # "trackSelections":[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;
    .local v1, "timeline":Landroidx/media3/common/Timeline;
    .local v2, "mediaPeriodId":Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;
    .local v3, "renderers":[Landroidx/media3/exoplayer/Renderer;
    .local v4, "trackGroups":Landroidx/media3/exoplayer/source/TrackGroupArray;
    .local v5, "trackSelections":[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;
    invoke-interface/range {v0 .. v5}, Landroidx/media3/exoplayer/LoadControl;->onTracksSelected(Landroidx/media3/common/Timeline;Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;[Landroidx/media3/exoplayer/Renderer;Landroidx/media3/exoplayer/source/TrackGroupArray;[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;)V

    .line 194
    return-void
.end method

.method public static $default$onTracksSelected(Landroidx/media3/exoplayer/LoadControl;[Landroidx/media3/exoplayer/Renderer;Landroidx/media3/exoplayer/source/TrackGroupArray;[Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;)V
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "renderers"    # [Landroidx/media3/exoplayer/Renderer;
    .param p2, "trackGroups"    # Landroidx/media3/exoplayer/source/TrackGroupArray;
    .param p3, "trackSelections"    # [Landroidx/media3/exoplayer/trackselection/ExoTrackSelection;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 223
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "onTracksSelected not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$retainBackBufferFromKeyframe(Landroidx/media3/exoplayer/LoadControl;)Z
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 330
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "retainBackBufferFromKeyframe not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$retainBackBufferFromKeyframe(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/analytics/PlayerId;)Z
    .locals 1
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "playerId"    # Landroidx/media3/exoplayer/analytics/PlayerId;

    .line 320
    invoke-interface {p0}, Landroidx/media3/exoplayer/LoadControl;->retainBackBufferFromKeyframe()Z

    move-result v0

    return v0
.end method

.method public static $default$shouldContinueLoading(Landroidx/media3/exoplayer/LoadControl;JJF)Z
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "playbackPositionUs"    # J
    .param p3, "bufferedDurationUs"    # J
    .param p5, "playbackSpeed"    # F
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 356
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string/jumbo v1, "shouldContinueLoading not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$shouldContinueLoading(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/LoadControl$Parameters;)Z
    .locals 6
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "parameters"    # Landroidx/media3/exoplayer/LoadControl$Parameters;

    .line 344
    iget-wide v1, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->playbackPositionUs:J

    iget-wide v3, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->bufferedDurationUs:J

    iget v5, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->playbackSpeed:F

    move-object v0, p0

    invoke-interface/range {v0 .. v5}, Landroidx/media3/exoplayer/LoadControl;->shouldContinueLoading(JJF)Z

    move-result v1

    return v1
.end method

.method public static $default$shouldContinuePreloading(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/common/Timeline;Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;J)Z
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "timeline"    # Landroidx/media3/common/Timeline;
    .param p2, "mediaPeriodId"    # Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;
    .param p3, "bufferedDurationUs"    # J

    .line 371
    const-string v0, "LoadControl"

    const-string/jumbo v1, "shouldContinuePreloading needs to be implemented when playlist preloading is enabled"

    invoke-static {v0, v1}, Landroidx/media3/common/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)V

    .line 374
    const/4 v0, 0x0

    return v0
.end method

.method public static $default$shouldStartPlayback(Landroidx/media3/exoplayer/LoadControl;JFZJ)Z
    .locals 2
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "bufferedDurationUs"    # J
    .param p3, "playbackSpeed"    # F
    .param p4, "rebuffering"    # Z
    .param p5, "targetLiveOffsetUs"    # J
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 423
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string/jumbo v1, "shouldStartPlayback not implemented"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public static $default$shouldStartPlayback(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/common/Timeline;Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;JFZJ)Z
    .locals 7
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "timeline"    # Landroidx/media3/common/Timeline;
    .param p2, "mediaPeriodId"    # Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;
    .param p3, "bufferedDurationUs"    # J
    .param p5, "playbackSpeed"    # F
    .param p6, "rebuffering"    # Z
    .param p7, "targetLiveOffsetUs"    # J
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 412
    move-object v0, p0

    move-wide v1, p3

    move v3, p5

    move v4, p6

    move-wide v5, p7

    .end local p3    # "bufferedDurationUs":J
    .end local p5    # "playbackSpeed":F
    .end local p6    # "rebuffering":Z
    .end local p7    # "targetLiveOffsetUs":J
    .local v1, "bufferedDurationUs":J
    .local v3, "playbackSpeed":F
    .local v4, "rebuffering":Z
    .local v5, "targetLiveOffsetUs":J
    invoke-interface/range {v0 .. v6}, Landroidx/media3/exoplayer/LoadControl;->shouldStartPlayback(JFZJ)Z

    move-result p3

    return p3
.end method

.method public static $default$shouldStartPlayback(Landroidx/media3/exoplayer/LoadControl;Landroidx/media3/exoplayer/LoadControl$Parameters;)Z
    .locals 9
    .param p0, "_this"    # Landroidx/media3/exoplayer/LoadControl;
    .param p1, "parameters"    # Landroidx/media3/exoplayer/LoadControl$Parameters;

    .line 389
    iget-object v1, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->timeline:Landroidx/media3/common/Timeline;

    iget-object v2, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->mediaPeriodId:Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;

    iget-wide v3, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->bufferedDurationUs:J

    iget v5, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->playbackSpeed:F

    iget-boolean v6, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->rebuffering:Z

    iget-wide v7, p1, Landroidx/media3/exoplayer/LoadControl$Parameters;->targetLiveOffsetUs:J

    move-object v0, p0

    invoke-interface/range {v0 .. v8}, Landroidx/media3/exoplayer/LoadControl;->shouldStartPlayback(Landroidx/media3/common/Timeline;Landroidx/media3/exoplayer/source/MediaSource$MediaPeriodId;JFZJ)Z

    move-result v1

    return v1
.end method
