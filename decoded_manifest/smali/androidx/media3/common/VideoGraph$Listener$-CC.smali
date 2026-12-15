.class public final synthetic Landroidx/media3/common/VideoGraph$Listener$-CC;
.super Ljava/lang/Object;
.source "VideoGraph.java"


# direct methods
.method public static $default$onEnded(Landroidx/media3/common/VideoGraph$Listener;J)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoGraph$Listener;
    .param p1, "finalFramePresentationTimeUs"    # J

    .line 103
    return-void
.end method

.method public static $default$onError(Landroidx/media3/common/VideoGraph$Listener;Landroidx/media3/common/VideoFrameProcessingException;)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoGraph$Listener;
    .param p1, "exception"    # Landroidx/media3/common/VideoFrameProcessingException;

    .line 111
    return-void
.end method

.method public static $default$onOutputFrameAvailableForRendering(Landroidx/media3/common/VideoGraph$Listener;JZ)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoGraph$Listener;
    .param p1, "framePresentationTimeUs"    # J
    .param p3, "isRedrawnFrame"    # Z

    .line 96
    return-void
.end method

.method public static $default$onOutputFrameRateChanged(Landroidx/media3/common/VideoGraph$Listener;F)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoGraph$Listener;
    .param p1, "frameRate"    # F

    .line 84
    return-void
.end method

.method public static $default$onOutputSizeChanged(Landroidx/media3/common/VideoGraph$Listener;II)V
    .locals 0
    .param p0, "_this"    # Landroidx/media3/common/VideoGraph$Listener;
    .param p1, "width"    # I
    .param p2, "height"    # I

    .line 76
    return-void
.end method
