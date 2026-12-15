.class public final synthetic Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener$-CC;
.super Ljava/lang/Object;
.source "PreCacheHelper.java"


# direct methods
.method public static $default$onDownloadError(Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;Landroidx/media3/common/MediaItem;Ljava/io/IOException;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;
    .param p1, "mediaItem"    # Landroidx/media3/common/MediaItem;
    .param p2, "error"    # Ljava/io/IOException;

    .line 106
    return-void
.end method

.method public static $default$onPreCacheProgress(Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;Landroidx/media3/common/MediaItem;JJF)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;
    .param p1, "mediaItem"    # Landroidx/media3/common/MediaItem;
    .param p2, "contentLength"    # J
    .param p4, "bytesDownloaded"    # J
    .param p6, "percentageDownloaded"    # F

    .line 90
    return-void
.end method

.method public static $default$onPrepareError(Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;Landroidx/media3/common/MediaItem;Ljava/io/IOException;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;
    .param p1, "mediaItem"    # Landroidx/media3/common/MediaItem;
    .param p2, "error"    # Ljava/io/IOException;

    .line 98
    return-void
.end method

.method public static $default$onPrepared(Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;Landroidx/media3/common/MediaItem;Landroidx/media3/common/MediaItem;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/source/preload/PreCacheHelper$Listener;
    .param p1, "originalMediaItem"    # Landroidx/media3/common/MediaItem;
    .param p2, "updatedMediaItem"    # Landroidx/media3/common/MediaItem;

    .line 74
    return-void
.end method
