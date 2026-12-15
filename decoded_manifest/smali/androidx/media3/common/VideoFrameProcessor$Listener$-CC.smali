.class public final synthetic Landroidx/media3/common/VideoFrameProcessor$Listener$-CC;
.super Ljava/lang/Object;
.source "VideoFrameProcessor.java"


# direct methods
.method public static $default$onEnded(Landroidx/media3/common/VideoFrameProcessor$Listener;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoFrameProcessor$Listener;

    .line 191
    return-void
.end method

.method public static $default$onError(Landroidx/media3/common/VideoFrameProcessor$Listener;Landroidx/media3/common/VideoFrameProcessingException;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoFrameProcessor$Listener;
    .param p1, "exception"    # Landroidx/media3/common/VideoFrameProcessingException;

    .line 188
    return-void
.end method

.method public static $default$onInputStreamRegistered(Landroidx/media3/common/VideoFrameProcessor$Listener;ILandroidx/media3/common/Format;Ljava/util/List;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoFrameProcessor$Listener;
    .param p1, "inputType"    # I
    .param p2, "format"    # Landroidx/media3/common/Format;

    .line 149
    .local p3, "effects":Ljava/util/List;, "Ljava/util/List<Landroidx/media3/common/Effect;>;"
    return-void
.end method

.method public static $default$onOutputFrameAvailableForRendering(Landroidx/media3/common/VideoFrameProcessor$Listener;JZ)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoFrameProcessor$Listener;
    .param p1, "presentationTimeUs"    # J
    .param p3, "isRedrawnFrame"    # Z

    .line 180
    return-void
.end method

.method public static $default$onOutputFrameRateChanged(Landroidx/media3/common/VideoFrameProcessor$Listener;F)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoFrameProcessor$Listener;
    .param p1, "frameRate"    # F

    .line 168
    return-void
.end method

.method public static $default$onOutputSizeChanged(Landroidx/media3/common/VideoFrameProcessor$Listener;II)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoFrameProcessor$Listener;
    .param p1, "width"    # I
    .param p2, "height"    # I

    .line 160
    return-void
.end method
