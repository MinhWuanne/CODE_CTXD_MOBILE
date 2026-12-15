.class public final synthetic Landroidx/media3/exoplayer/audio/DefaultAudioSink$AudioTrackProvider$-CC;
.super Ljava/lang/Object;
.source "DefaultAudioSink.java"


# direct methods
.method public static $default$getAudioTrackChannelConfig(Landroidx/media3/exoplayer/audio/DefaultAudioSink$AudioTrackProvider;I)I
    .locals 1
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/DefaultAudioSink$AudioTrackProvider;
    .param p1, "channelCount"    # I

    .line 122
    invoke-static {p1}, Landroidx/media3/common/util/Util;->getAudioTrackChannelConfig(I)I

    move-result v0

    return v0
.end method
