.class public final synthetic Landroidx/media3/exoplayer/audio/AudioRendererEventListener$-CC;
.super Ljava/lang/Object;
.source "AudioRendererEventListener.java"


# direct methods
.method public static $default$onAudioCodecError(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Ljava/lang/Exception;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "audioCodecError"    # Ljava/lang/Exception;

    .line 126
    return-void
.end method

.method public static $default$onAudioDecoderInitialized(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Ljava/lang/String;JJ)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "decoderName"    # Ljava/lang/String;
    .param p2, "initializedTimestampMs"    # J
    .param p4, "initializationDurationMs"    # J

    .line 60
    return-void
.end method

.method public static $default$onAudioDecoderReleased(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Ljava/lang/String;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "decoderName"    # Ljava/lang/String;

    .line 97
    return-void
.end method

.method public static $default$onAudioDisabled(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Landroidx/media3/exoplayer/DecoderCounters;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "counters"    # Landroidx/media3/exoplayer/DecoderCounters;

    .line 104
    return-void
.end method

.method public static $default$onAudioEnabled(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Landroidx/media3/exoplayer/DecoderCounters;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "counters"    # Landroidx/media3/exoplayer/DecoderCounters;

    .line 49
    return-void
.end method

.method public static $default$onAudioInputFormatChanged(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Landroidx/media3/common/Format;Landroidx/media3/exoplayer/DecoderReuseEvaluation;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "format"    # Landroidx/media3/common/Format;
    .param p2, "decoderReuseEvaluation"    # Landroidx/media3/exoplayer/DecoderReuseEvaluation;

    .line 71
    return-void
.end method

.method public static $default$onAudioPositionAdvancing(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;J)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "playoutStartSystemTimeMs"    # J

    .line 80
    return-void
.end method

.method public static $default$onAudioSessionIdChanged(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;I)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "audioSessionId"    # I

    .line 168
    return-void
.end method

.method public static $default$onAudioSinkError(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Ljava/lang/Exception;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "audioSinkError"    # Ljava/lang/Exception;

    .line 145
    return-void
.end method

.method public static $default$onAudioTrackInitialized(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "audioTrackConfig"    # Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;

    .line 153
    return-void
.end method

.method public static $default$onAudioTrackReleased(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "audioTrackConfig"    # Landroidx/media3/exoplayer/audio/AudioSink$AudioTrackConfig;

    .line 161
    return-void
.end method

.method public static $default$onAudioUnderrun(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;IJJ)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "bufferSize"    # I
    .param p2, "bufferSizeMs"    # J
    .param p4, "elapsedSinceLastFeedMs"    # J

    .line 90
    return-void
.end method

.method public static $default$onSkipSilenceEnabledChanged(Landroidx/media3/exoplayer/audio/AudioRendererEventListener;Z)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/exoplayer/audio/AudioRendererEventListener;
    .param p1, "skipSilenceEnabled"    # Z

    .line 111
    return-void
.end method
