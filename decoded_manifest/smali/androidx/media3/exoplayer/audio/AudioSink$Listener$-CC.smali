.class public final synthetic Landroidx/media3/exoplayer/audio/AudioSink$Listener$-CC;
.super Ljava/lang/Object;
.source "AudioSink.java"


# direct methods
.method public static $default$onAudioCapabilitiesChanged(Landroidx/media3/exoplayer/audio/AudioSink$Listener;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;

    .line 140
    return-void
.end method

.method public static $default$onAudioSessionIdChanged(Landroidx/media3/exoplayer/audio/AudioSink$Listener;I)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;
    .param p1, "audioSessionId"    # I

    .line 167
    return-void
.end method

.method public static $default$onAudioSinkError(Landroidx/media3/exoplayer/audio/AudioSink$Listener;Ljava/lang/Exception;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;
    .param p1, "audioSinkError"    # Ljava/lang/Exception;

    .line 137
    return-void
.end method

.method public static $default$onAudioTrackInitialized(Landroidx/media3/exoplayer/audio/AudioSink$Listener;Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;
    .param p1, "audioTrackConfig"    # Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;

    .line 147
    return-void
.end method

.method public static $default$onAudioTrackReleased(Landroidx/media3/exoplayer/audio/AudioSink$Listener;Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;
    .param p1, "audioTrackConfig"    # Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;

    .line 154
    return-void
.end method

.method public static $default$onOffloadBufferEmptying(Landroidx/media3/exoplayer/audio/AudioSink$Listener;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;

    .line 112
    return-void
.end method

.method public static $default$onOffloadBufferFull(Landroidx/media3/exoplayer/audio/AudioSink$Listener;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;

    .line 115
    return-void
.end method

.method public static $default$onPositionAdvancing(Landroidx/media3/exoplayer/audio/AudioSink$Listener;J)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;
    .param p1, "playoutStartSystemTimeMs"    # J

    .line 88
    return-void
.end method

.method public static $default$onSilenceSkipped(Landroidx/media3/exoplayer/audio/AudioSink$Listener;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioSink$Listener;

    .line 157
    return-void
.end method
