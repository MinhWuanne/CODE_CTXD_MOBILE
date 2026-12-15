.class public Ldev/axmol/lib/AxmolMediaEngine;
.super Landroidx/media3/exoplayer/DefaultRenderersFactory;
.source "AxmolMediaEngine.java"

# interfaces
.implements Landroidx/media3/common/Player$Listener;
.implements Ldev/axmol/lib/MediaCodecVideoRenderer$VideoFrameProcessor;
.implements Landroidx/media3/exoplayer/video/VideoFrameMetadataListener;


# static fields
.field public static final EVENT_ERROR:I = 0x3

.field public static final EVENT_PAUSED:I = 0x1

.field public static final EVENT_PLAYING:I = 0x0

.field public static final EVENT_STOPPED:I = 0x2

.field public static final STATE_CLOSED:I = 0x0

.field public static final STATE_ERROR:I = 0x5

.field public static final STATE_PAUSED:I = 0x3

.field public static final STATE_PLAYING:I = 0x2

.field public static final STATE_PREPARING:I = 0x1

.field public static final STATE_STOPPED:I = 0x4

.field public static final TAG:Ljava/lang/String; = "AxmolMediaEngine"

.field public static final VIDEO_PF_I420:I = 0x4

.field public static final VIDEO_PF_NV12:I = 0x3

.field public static sContext:Landroid/content/Context;


# instance fields
.field private mAutoPlay:Z

.field private mLooping:Z

.field private mNativeObj:J

.field private mOutputFormat:Landroid/media/MediaFormat;

.field private mPlaybackEnded:Z

.field private mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

.field private mState:Ljava/util/concurrent/atomic/AtomicInteger;

.field private mVideoRenderer:Ldev/axmol/lib/MediaCodecVideoRenderer;


# direct methods
.method static bridge synthetic -$$Nest$fgetmNativeObj(Ldev/axmol/lib/AxmolMediaEngine;)J
    .locals 2

    iget-wide v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    return-wide v0
.end method

.method static bridge synthetic -$$Nest$fgetmPlayer(Ldev/axmol/lib/AxmolMediaEngine;)Landroidx/media3/exoplayer/ExoPlayer;
    .locals 0

    iget-object p0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    return-object p0
.end method

.method static bridge synthetic -$$Nest$fgetmState(Ldev/axmol/lib/AxmolMediaEngine;)Ljava/util/concurrent/atomic/AtomicInteger;
    .locals 0

    iget-object p0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    return-object p0
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 106
    const/4 v0, 0x0

    sput-object v0, Ldev/axmol/lib/AxmolMediaEngine;->sContext:Landroid/content/Context;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 4
    .param p1, "context"    # Landroid/content/Context;

    .line 143
    invoke-direct {p0, p1}, Landroidx/media3/exoplayer/DefaultRenderersFactory;-><init>(Landroid/content/Context;)V

    .line 110
    const/4 v0, 0x0

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mAutoPlay:Z

    .line 111
    iput-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mLooping:Z

    .line 112
    const-wide/16 v1, 0x0

    iput-wide v1, p0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    .line 114
    iput-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlaybackEnded:Z

    .line 115
    new-instance v3, Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-direct {v3, v0}, Ljava/util/concurrent/atomic/AtomicInteger;-><init>(I)V

    iput-object v3, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    .line 144
    invoke-virtual {p0, v1, v2}, Ldev/axmol/lib/AxmolMediaEngine;->setAllowedVideoJoiningTimeMs(J)Landroidx/media3/exoplayer/DefaultRenderersFactory;

    .line 145
    return-void
.end method

.method public static createMediaEngine()Ljava/lang/Object;
    .locals 2

    .line 136
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine;

    sget-object v1, Ldev/axmol/lib/AxmolMediaEngine;->sContext:Landroid/content/Context;

    invoke-direct {v0, v1}, Ldev/axmol/lib/AxmolMediaEngine;-><init>(Landroid/content/Context;)V

    return-object v0
.end method

.method private handleVideoMetaChanged()V
    .locals 26

    .line 341
    move-object/from16 v0, p0

    iget-object v1, v0, Ldev/axmol/lib/AxmolMediaEngine;->mOutputFormat:Landroid/media/MediaFormat;

    .line 342
    .local v1, "format":Landroid/media/MediaFormat;
    if-eqz v1, :cond_6

    .line 347
    const-string v2, "color-format"

    invoke-virtual {v1, v2}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v2

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    .line 348
    .local v2, "colorFormat":Ljava/lang/Integer;
    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v3

    const-string v4, "AxmolMediaEngine"

    const/4 v5, 0x0

    const/4 v6, 0x1

    packed-switch v3, :pswitch_data_0

    .line 356
    :pswitch_0
    const/4 v3, 0x3

    .line 357
    .local v3, "videoPF":I
    new-array v7, v6, [Ljava/lang/Object;

    aput-object v2, v7, v5

    const-string v8, "Unsupported color format: %d, video render may incorrect!"

    invoke-static {v8, v7}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v7

    invoke-static {v4, v7}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    move/from16 v16, v3

    goto :goto_0

    .line 350
    .end local v3    # "videoPF":I
    :pswitch_1
    const/4 v3, 0x3

    .line 351
    .restart local v3    # "videoPF":I
    move/from16 v16, v3

    goto :goto_0

    .line 353
    .end local v3    # "videoPF":I
    :pswitch_2
    const/4 v3, 0x4

    .line 354
    .restart local v3    # "videoPF":I
    move/from16 v16, v3

    .line 360
    .end local v3    # "videoPF":I
    .local v16, "videoPF":I
    :goto_0
    const-string v3, "codecs-string"

    invoke-virtual {v1, v3}, Landroid/media/MediaFormat;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 363
    .local v3, "codec":Ljava/lang/String;
    const-string v7, "width"

    invoke-virtual {v1, v7}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v7

    .line 364
    .local v7, "outputX":I
    const-string v8, "height"

    invoke-virtual {v1, v8}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v8

    .line 366
    .local v8, "outputY":I
    const/4 v9, 0x0

    .line 367
    .local v9, "stride":I
    const/4 v10, 0x0

    .line 368
    .local v10, "sliceHeight":I
    const-string v11, "stride"

    invoke-virtual {v1, v11}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v12

    if-eqz v12, :cond_0

    .line 369
    invoke-virtual {v1, v11}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v9

    .line 371
    :cond_0
    const-string v11, "slice-height"

    invoke-virtual {v1, v11}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v12

    if-eqz v12, :cond_1

    .line 372
    invoke-virtual {v1, v11}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v10

    .line 374
    :cond_1
    invoke-static {v9}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v11

    invoke-static {v10}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v12

    const/4 v13, 0x2

    new-array v14, v13, [Ljava/lang/Object;

    aput-object v11, v14, v5

    aput-object v12, v14, v6

    const-string v11, "Frame stride and slice height: %dx%d"

    invoke-static {v11, v14}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v11

    invoke-static {v4, v11}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 375
    invoke-static {v7, v9}, Ljava/lang/Math;->max(II)I

    move-result v9

    .line 376
    invoke-static {v8, v10}, Ljava/lang/Math;->max(II)I

    move-result v17

    .line 378
    .end local v10    # "sliceHeight":I
    .local v17, "sliceHeight":I
    mul-int v14, v9, v17

    .line 379
    .local v14, "cbcrOffset":I
    const/4 v10, 0x0

    .line 380
    .local v10, "frameSizeBytes":I
    if-le v9, v7, :cond_2

    .line 381
    move v7, v9

    .line 382
    move/from16 v8, v17

    .line 383
    mul-int/lit8 v11, v14, 0x3

    div-int/2addr v11, v13

    move v10, v7

    move v7, v11

    move v11, v8

    .end local v10    # "frameSizeBytes":I
    .local v11, "frameSizeBytes":I
    goto :goto_1

    .line 384
    .end local v11    # "frameSizeBytes":I
    .restart local v10    # "frameSizeBytes":I
    :cond_2
    div-int/lit8 v11, v7, 0x2

    mul-int v11, v11, v8

    add-int/2addr v11, v14

    move v10, v7

    move v7, v11

    move v11, v8

    .line 388
    .end local v8    # "outputY":I
    .local v7, "frameSizeBytes":I
    .local v10, "outputX":I
    .local v11, "outputY":I
    :goto_1
    nop

    .line 387
    const-string v8, "crop-left"

    invoke-virtual {v1, v8}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v12

    if-eqz v12, :cond_3

    .line 388
    const-string v12, "crop-right"

    invoke-virtual {v1, v12}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v15

    if-eqz v15, :cond_3

    .line 389
    nop

    .line 388
    invoke-virtual {v1, v12}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v12

    add-int/2addr v12, v6

    .line 389
    invoke-virtual {v1, v8}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v8

    sub-int/2addr v12, v8

    goto :goto_2

    :cond_3
    move v12, v10

    .line 391
    .local v12, "videoX":I
    :goto_2
    nop

    .line 390
    const-string v8, "crop-top"

    invoke-virtual {v1, v8}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v15

    if-eqz v15, :cond_4

    .line 391
    const-string v15, "crop-bottom"

    invoke-virtual {v1, v15}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v18

    if-eqz v18, :cond_4

    .line 392
    nop

    .line 391
    invoke-virtual {v1, v15}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v15

    add-int/2addr v15, v6

    .line 392
    invoke-virtual {v1, v8}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v8

    sub-int/2addr v15, v8

    goto :goto_3

    :cond_4
    move v15, v11

    .line 395
    .local v15, "videoY":I
    :goto_3
    const-string v8, "rotation-degrees"

    invoke-virtual {v1, v8}, Landroid/media/MediaFormat;->containsKey(Ljava/lang/String;)Z

    move-result v18

    if-eqz v18, :cond_5

    invoke-virtual {v1, v8}, Landroid/media/MediaFormat;->getInteger(Ljava/lang/String;)I

    move-result v8

    goto :goto_4

    :cond_5
    const/4 v8, 0x0

    .line 397
    .local v8, "rotation":I
    :goto_4
    move/from16 v18, v9

    move v13, v15

    const/16 v19, 0x2

    move v15, v8

    .end local v8    # "rotation":I
    .end local v9    # "stride":I
    .local v13, "videoY":I
    .local v15, "rotation":I
    .local v18, "stride":I
    iget-wide v8, v0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    invoke-static/range {v8 .. v16}, Ldev/axmol/lib/AxmolMediaEngine;->nativeStoreVideoMeta(JIIIIIII)V

    .line 399
    iget-object v8, v0, Ldev/axmol/lib/AxmolMediaEngine;->mVideoRenderer:Ldev/axmol/lib/MediaCodecVideoRenderer;

    .line 400
    invoke-virtual {v8}, Ldev/axmol/lib/MediaCodecVideoRenderer;->getCodecName()Ljava/lang/String;

    move-result-object v8

    .line 401
    invoke-static {v10}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v9

    invoke-static {v11}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v20

    .line 402
    invoke-static {v12}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v21

    invoke-static {v13}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v22

    .line 403
    invoke-static {v14}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v23

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v24

    const/16 v25, 0x0

    const/4 v5, 0x7

    new-array v5, v5, [Ljava/lang/Object;

    aput-object v8, v5, v25

    aput-object v9, v5, v6

    aput-object v20, v5, v19

    const/4 v6, 0x3

    aput-object v21, v5, v6

    const/4 v6, 0x4

    aput-object v22, v5, v6

    const/4 v6, 0x5

    aput-object v23, v5, v6

    const/4 v6, 0x6

    aput-object v24, v5, v6

    .line 399
    const-string v6, "Input format:%s, outputDim:%dx%d, videoDim:%dx%d, cbcrOffset:%d, frameSizeBytes:%d"

    invoke-static {v6, v5}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 405
    .end local v2    # "colorFormat":Ljava/lang/Integer;
    .end local v3    # "codec":Ljava/lang/String;
    .end local v7    # "frameSizeBytes":I
    .end local v10    # "outputX":I
    .end local v11    # "outputY":I
    .end local v12    # "videoX":I
    .end local v13    # "videoY":I
    .end local v14    # "cbcrOffset":I
    .end local v15    # "rotation":I
    .end local v16    # "videoPF":I
    .end local v17    # "sliceHeight":I
    .end local v18    # "stride":I
    :cond_6
    return-void

    :pswitch_data_0
    .packed-switch 0x13
        :pswitch_2
        :pswitch_0
        :pswitch_1
    .end packed-switch
.end method

.method public static native nativeFireEvent(JI)V
.end method

.method public static native nativeStoreCurrentTime(JD)V
.end method

.method public static native nativeStoreDuration(JD)V
.end method

.method public static native nativeStoreLastVideoSample(JLjava/nio/ByteBuffer;I)V
.end method

.method public static native nativeStoreVideoMeta(JIIIIIII)V
.end method

.method public static setContext(Landroid/app/Activity;)V
    .locals 1
    .param p0, "activity"    # Landroid/app/Activity;

    .line 131
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/AxmolMediaEngine;->sContext:Landroid/content/Context;

    .line 132
    return-void
.end method


# virtual methods
.method public bindNativeObject(J)V
    .locals 3
    .param p1, "nativeObj"    # J

    .line 149
    iput-wide p1, p0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    .line 150
    const-wide/16 v0, 0x0

    cmp-long v2, p1, v0

    if-nez v2, :cond_0

    .line 151
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolMediaEngine;->close()Z

    .line 153
    :cond_0
    return-void
.end method

.method protected buildVideoRenderers(Landroid/content/Context;ILandroidx/media3/exoplayer/mediacodec/MediaCodecSelector;ZLandroid/os/Handler;Landroidx/media3/exoplayer/video/VideoRendererEventListener;JLjava/util/ArrayList;)V
    .locals 10
    .param p1, "context"    # Landroid/content/Context;
    .param p2, "extensionRendererMode"    # I
    .param p3, "mediaCodecSelector"    # Landroidx/media3/exoplayer/mediacodec/MediaCodecSelector;
    .param p4, "enableDecoderFallback"    # Z
    .param p5, "eventHandler"    # Landroid/os/Handler;
    .param p6, "eventListener"    # Landroidx/media3/exoplayer/video/VideoRendererEventListener;
    .param p7, "allowedVideoJoiningTimeMs"    # J
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/content/Context;",
            "I",
            "Landroidx/media3/exoplayer/mediacodec/MediaCodecSelector;",
            "Z",
            "Landroid/os/Handler;",
            "Landroidx/media3/exoplayer/video/VideoRendererEventListener;",
            "J",
            "Ljava/util/ArrayList<",
            "Landroidx/media3/exoplayer/Renderer;",
            ">;)V"
        }
    .end annotation

    .line 165
    .local p9, "out":Ljava/util/ArrayList;, "Ljava/util/ArrayList<Landroidx/media3/exoplayer/Renderer;>;"
    new-instance v0, Ldev/axmol/lib/MediaCodecVideoRenderer;

    .line 168
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolMediaEngine;->getCodecAdapterFactory()Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter$Factory;

    move-result-object v2

    const/16 v9, 0x32

    move-object v1, p1

    move-object v3, p3

    move v6, p4

    move-object v7, p5

    move-object/from16 v8, p6

    move-wide/from16 v4, p7

    invoke-direct/range {v0 .. v9}, Ldev/axmol/lib/MediaCodecVideoRenderer;-><init>(Landroid/content/Context;Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter$Factory;Landroidx/media3/exoplayer/mediacodec/MediaCodecSelector;JZLandroid/os/Handler;Landroidx/media3/exoplayer/video/VideoRendererEventListener;I)V

    .line 165
    move-object/from16 v1, p9

    invoke-virtual {v1, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 175
    return-void
.end method

.method public close()Z
    .locals 3

    .line 218
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_0

    .line 219
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 220
    .local v0, "player":Landroidx/media3/exoplayer/ExoPlayer;
    const/4 v1, 0x0

    iput-object v1, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 221
    move-object v1, p0

    .line 222
    .local v1, "mediaEngine":Ldev/axmol/lib/AxmolMediaEngine;
    new-instance v2, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda3;

    invoke-direct {v2, p0, v0, v1}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda3;-><init>(Ldev/axmol/lib/AxmolMediaEngine;Landroidx/media3/exoplayer/ExoPlayer;Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v2}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 230
    .end local v0    # "player":Landroidx/media3/exoplayer/ExoPlayer;
    .end local v1    # "mediaEngine":Ldev/axmol/lib/AxmolMediaEngine;
    :cond_0
    const/4 v0, 0x1

    return v0
.end method

.method public getState()I
    .locals 1

    .line 310
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicInteger;->get()I

    move-result v0

    return v0
.end method

.method public isPlaybackEnded()Z
    .locals 1

    .line 492
    iget-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlaybackEnded:Z

    return v0
.end method

.method synthetic lambda$close$0$dev-axmol-lib-AxmolMediaEngine(Landroidx/media3/exoplayer/ExoPlayer;Ldev/axmol/lib/AxmolMediaEngine;)V
    .locals 2
    .param p1, "player"    # Landroidx/media3/exoplayer/ExoPlayer;
    .param p2, "mediaEngine"    # Ldev/axmol/lib/AxmolMediaEngine;

    .line 223
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mVideoRenderer:Ldev/axmol/lib/MediaCodecVideoRenderer;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ldev/axmol/lib/MediaCodecVideoRenderer;->setOutput(Ljava/lang/Object;)V

    .line 224
    invoke-interface {p1, p2}, Landroidx/media3/exoplayer/ExoPlayer;->removeListener(Landroidx/media3/common/Player$Listener;)V

    .line 225
    invoke-interface {p1}, Landroidx/media3/exoplayer/ExoPlayer;->stop()V

    .line 226
    invoke-interface {p1}, Landroidx/media3/exoplayer/ExoPlayer;->release()V

    .line 227
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicInteger;->set(I)V

    .line 228
    return-void
.end method

.method synthetic lambda$open$0$dev-axmol-lib-AxmolMediaEngine(Ljava/lang/String;Ldev/axmol/lib/AxmolMediaEngine;)V
    .locals 5
    .param p1, "sourceUri"    # Ljava/lang/String;
    .param p2, "mediaEngine"    # Ldev/axmol/lib/AxmolMediaEngine;

    .line 195
    :try_start_0
    new-instance v0, Landroidx/media3/datasource/DefaultDataSource$Factory;

    sget-object v1, Ldev/axmol/lib/AxmolMediaEngine;->sContext:Landroid/content/Context;

    invoke-direct {v0, v1}, Landroidx/media3/datasource/DefaultDataSource$Factory;-><init>(Landroid/content/Context;)V

    .line 196
    .local v0, "dataSourceFactory":Landroidx/media3/datasource/DataSource$Factory;
    new-instance v1, Landroidx/media3/exoplayer/source/ProgressiveMediaSource$Factory;

    invoke-direct {v1, v0}, Landroidx/media3/exoplayer/source/ProgressiveMediaSource$Factory;-><init>(Landroidx/media3/datasource/DataSource$Factory;)V

    .line 198
    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v2

    invoke-static {v2}, Landroidx/media3/common/MediaItem;->fromUri(Landroid/net/Uri;)Landroidx/media3/common/MediaItem;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroidx/media3/exoplayer/source/ProgressiveMediaSource$Factory;->createMediaSource(Landroidx/media3/common/MediaItem;)Landroidx/media3/exoplayer/source/ProgressiveMediaSource;

    move-result-object v1

    .line 200
    .local v1, "mediaSource":Landroidx/media3/exoplayer/source/MediaSource;
    new-instance v2, Landroidx/media3/exoplayer/ExoPlayer$Builder;

    sget-object v3, Ldev/axmol/lib/AxmolMediaEngine;->sContext:Landroid/content/Context;

    invoke-direct {v2, v3, p2}, Landroidx/media3/exoplayer/ExoPlayer$Builder;-><init>(Landroid/content/Context;Landroidx/media3/exoplayer/RenderersFactory;)V

    invoke-virtual {v2}, Landroidx/media3/exoplayer/ExoPlayer$Builder;->build()Landroidx/media3/exoplayer/ExoPlayer;

    move-result-object v2

    iput-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    .line 201
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    const/4 v3, 0x0

    invoke-interface {v2, v3}, Landroidx/media3/exoplayer/ExoPlayer;->getRenderer(I)Landroidx/media3/exoplayer/Renderer;

    move-result-object v2

    check-cast v2, Ldev/axmol/lib/MediaCodecVideoRenderer;

    iput-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mVideoRenderer:Ldev/axmol/lib/MediaCodecVideoRenderer;

    .line 202
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mVideoRenderer:Ldev/axmol/lib/MediaCodecVideoRenderer;

    invoke-virtual {v2, p2}, Ldev/axmol/lib/MediaCodecVideoRenderer;->setOutput(Ljava/lang/Object;)V

    .line 203
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v2, p2}, Landroidx/media3/exoplayer/ExoPlayer;->setVideoFrameMetadataListener(Landroidx/media3/exoplayer/video/VideoFrameMetadataListener;)V

    .line 204
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v2, p2}, Landroidx/media3/exoplayer/ExoPlayer;->addListener(Landroidx/media3/common/Player$Listener;)V

    .line 205
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v2, v1}, Landroidx/media3/exoplayer/ExoPlayer;->setMediaSource(Landroidx/media3/exoplayer/source/MediaSource;)V

    .line 206
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v2}, Landroidx/media3/exoplayer/ExoPlayer;->prepare()V

    .line 207
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    iget-boolean v4, p0, Ldev/axmol/lib/AxmolMediaEngine;->mLooping:Z

    if-eqz v4, :cond_0

    const/4 v3, 0x2

    :cond_0
    invoke-interface {v2, v3}, Landroidx/media3/exoplayer/ExoPlayer;->setRepeatMode(I)V

    .line 208
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    iget-boolean v3, p0, Ldev/axmol/lib/AxmolMediaEngine;->mAutoPlay:Z

    invoke-interface {v2, v3}, Landroidx/media3/exoplayer/ExoPlayer;->setPlayWhenReady(Z)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 211
    .end local v0    # "dataSourceFactory":Landroidx/media3/datasource/DataSource$Factory;
    .end local v1    # "mediaSource":Landroidx/media3/exoplayer/source/MediaSource;
    goto :goto_0

    .line 209
    :catch_0
    move-exception v0

    .line 210
    .local v0, "ex":Ljava/lang/Exception;
    invoke-virtual {v0}, Ljava/lang/Exception;->printStackTrace()V

    .line 212
    .end local v0    # "ex":Ljava/lang/Exception;
    :goto_0
    return-void
.end method

.method synthetic lambda$pause$0$dev-axmol-lib-AxmolMediaEngine()V
    .locals 1

    .line 289
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_0

    .line 290
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v0}, Landroidx/media3/exoplayer/ExoPlayer;->pause()V

    .line 291
    :cond_0
    return-void
.end method

.method synthetic lambda$play$0$dev-axmol-lib-AxmolMediaEngine()V
    .locals 3

    .line 268
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_1

    .line 269
    iget-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlaybackEnded:Z

    if-nez v0, :cond_0

    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    const/4 v1, 0x4

    const/4 v2, 0x1

    invoke-virtual {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicInteger;->compareAndSet(II)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 277
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v0}, Landroidx/media3/exoplayer/ExoPlayer;->prepare()V

    .line 278
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    const-wide/16 v1, 0x0

    invoke-interface {v0, v1, v2}, Landroidx/media3/exoplayer/ExoPlayer;->seekTo(J)V

    .line 280
    :cond_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v0}, Landroidx/media3/exoplayer/ExoPlayer;->play()V

    .line 282
    :cond_1
    return-void
.end method

.method synthetic lambda$setCurrentTime$0$dev-axmol-lib-AxmolMediaEngine(D)V
    .locals 3
    .param p1, "fSeekTimeInSec"    # D

    .line 259
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_0

    .line 260
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    const-wide v1, 0x408f400000000000L    # 1000.0

    mul-double v1, v1, p1

    double-to-long v1, v1

    invoke-interface {v0, v1, v2}, Landroidx/media3/exoplayer/ExoPlayer;->seekTo(J)V

    .line 261
    :cond_0
    return-void
.end method

.method synthetic lambda$setLoop$0$dev-axmol-lib-AxmolMediaEngine()V
    .locals 2

    .line 238
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_1

    .line 239
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    iget-boolean v1, p0, Ldev/axmol/lib/AxmolMediaEngine;->mLooping:Z

    if-eqz v1, :cond_0

    const/4 v1, 0x2

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    :goto_0
    invoke-interface {v0, v1}, Landroidx/media3/exoplayer/ExoPlayer;->setRepeatMode(I)V

    .line 240
    :cond_1
    return-void
.end method

.method synthetic lambda$setRate$0$dev-axmol-lib-AxmolMediaEngine(D)V
    .locals 2
    .param p1, "fRate"    # D

    .line 249
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_0

    .line 250
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    double-to-float v1, p1

    invoke-interface {v0, v1}, Landroidx/media3/exoplayer/ExoPlayer;->setPlaybackSpeed(F)V

    .line 251
    :cond_0
    return-void
.end method

.method synthetic lambda$stop$0$dev-axmol-lib-AxmolMediaEngine()V
    .locals 4

    .line 298
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_0

    .line 299
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    invoke-interface {v0}, Landroidx/media3/exoplayer/ExoPlayer;->stop()V

    .line 300
    iget-wide v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    const-wide/16 v2, 0x0

    invoke-static {v0, v1, v2, v3}, Ldev/axmol/lib/AxmolMediaEngine;->nativeStoreDuration(JD)V

    .line 302
    :cond_0
    return-void
.end method

.method public nativeEvent(I)V
    .locals 5
    .param p1, "event"    # I

    .line 509
    iget-wide v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    const-wide/16 v2, 0x0

    cmp-long v4, v0, v2

    if-eqz v4, :cond_0

    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_0

    .line 510
    iget-wide v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    invoke-static {v0, v1, p1}, Ldev/axmol/lib/AxmolMediaEngine;->nativeFireEvent(JI)V

    .line 512
    :cond_0
    return-void
.end method

.method public synthetic onAudioAttributesChanged(Landroidx/media3/common/AudioAttributes;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onAudioAttributesChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/AudioAttributes;)V

    return-void
.end method

.method public synthetic onAudioSessionIdChanged(I)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onAudioSessionIdChanged(Landroidx/media3/common/Player$Listener;I)V

    return-void
.end method

.method public synthetic onAvailableCommandsChanged(Landroidx/media3/common/Player$Commands;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onAvailableCommandsChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/Player$Commands;)V

    return-void
.end method

.method public synthetic onCues(Landroidx/media3/common/text/CueGroup;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onCues(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/text/CueGroup;)V

    return-void
.end method

.method public synthetic onCues(Ljava/util/List;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onCues(Landroidx/media3/common/Player$Listener;Ljava/util/List;)V

    return-void
.end method

.method public synthetic onDeviceInfoChanged(Landroidx/media3/common/DeviceInfo;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onDeviceInfoChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/DeviceInfo;)V

    return-void
.end method

.method public synthetic onDeviceVolumeChanged(IZ)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onDeviceVolumeChanged(Landroidx/media3/common/Player$Listener;IZ)V

    return-void
.end method

.method public synthetic onEvents(Landroidx/media3/common/Player;Landroidx/media3/common/Player$Events;)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onEvents(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/Player;Landroidx/media3/common/Player$Events;)V

    return-void
.end method

.method public onIsLoadingChanged(Z)V
    .locals 2
    .param p1, "isLoading"    # Z

    .line 505
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "[Individual]onIsLoadingChanged: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "AxmolMediaEngine"

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 506
    return-void
.end method

.method public onIsPlayingChanged(Z)V
    .locals 2
    .param p1, "isPlaying"    # Z

    .line 432
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "[Individual]onIsPlayingChanged: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "AxmolMediaEngine"

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 433
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    return-void

    .line 434
    :cond_0
    if-nez p1, :cond_1

    .line 435
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$2;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolMediaEngine$2;-><init>(Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 450
    :cond_1
    return-void
.end method

.method public synthetic onLoadingChanged(Z)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onLoadingChanged(Landroidx/media3/common/Player$Listener;Z)V

    return-void
.end method

.method public synthetic onMaxSeekToPreviousPositionChanged(J)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onMaxSeekToPreviousPositionChanged(Landroidx/media3/common/Player$Listener;J)V

    return-void
.end method

.method public synthetic onMediaItemTransition(Landroidx/media3/common/MediaItem;I)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onMediaItemTransition(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/MediaItem;I)V

    return-void
.end method

.method public synthetic onMediaMetadataChanged(Landroidx/media3/common/MediaMetadata;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onMediaMetadataChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/MediaMetadata;)V

    return-void
.end method

.method public synthetic onMetadata(Landroidx/media3/common/Metadata;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onMetadata(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/Metadata;)V

    return-void
.end method

.method public synthetic onPlayWhenReadyChanged(ZI)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPlayWhenReadyChanged(Landroidx/media3/common/Player$Listener;ZI)V

    return-void
.end method

.method public synthetic onPlaybackParametersChanged(Landroidx/media3/common/PlaybackParameters;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPlaybackParametersChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/PlaybackParameters;)V

    return-void
.end method

.method public onPlaybackStateChanged(I)V
    .locals 2
    .param p1, "playbackState"    # I

    .line 460
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "[Individual]onPlaybackStateChanged: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "AxmolMediaEngine"

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 461
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    return-void

    .line 462
    :cond_0
    packed-switch p1, :pswitch_data_0

    :pswitch_0
    goto :goto_1

    .line 473
    :pswitch_1
    const/4 v0, 0x1

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlaybackEnded:Z

    goto :goto_0

    .line 464
    :pswitch_2
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$3;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolMediaEngine$3;-><init>(Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 471
    goto :goto_1

    .line 475
    :goto_0
    :pswitch_3
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    const/4 v1, 0x4

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicInteger;->set(I)V

    .line 476
    const/4 v0, 0x2

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolMediaEngine;->nativeEvent(I)V

    .line 477
    nop

    .line 481
    :goto_1
    return-void

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_3
        :pswitch_0
        :pswitch_2
        :pswitch_1
    .end packed-switch
.end method

.method public synthetic onPlaybackSuppressionReasonChanged(I)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPlaybackSuppressionReasonChanged(Landroidx/media3/common/Player$Listener;I)V

    return-void
.end method

.method public onPlayerError(Landroidx/media3/common/PlaybackException;)V
    .locals 2
    .param p1, "error"    # Landroidx/media3/common/PlaybackException;

    .line 485
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "onPlayerError: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Landroidx/media3/common/PlaybackException;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "AxmolMediaEngine"

    invoke-static {v1, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 486
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    return-void

    .line 487
    :cond_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    const/4 v1, 0x5

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicInteger;->set(I)V

    .line 488
    const/4 v0, 0x3

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolMediaEngine;->nativeEvent(I)V

    .line 489
    return-void
.end method

.method public synthetic onPlayerErrorChanged(Landroidx/media3/common/PlaybackException;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPlayerErrorChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/PlaybackException;)V

    return-void
.end method

.method public synthetic onPlayerStateChanged(ZI)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPlayerStateChanged(Landroidx/media3/common/Player$Listener;ZI)V

    return-void
.end method

.method public synthetic onPlaylistMetadataChanged(Landroidx/media3/common/MediaMetadata;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPlaylistMetadataChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/MediaMetadata;)V

    return-void
.end method

.method public synthetic onPositionDiscontinuity(I)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPositionDiscontinuity(Landroidx/media3/common/Player$Listener;I)V

    return-void
.end method

.method public synthetic onPositionDiscontinuity(Landroidx/media3/common/Player$PositionInfo;Landroidx/media3/common/Player$PositionInfo;I)V
    .locals 0

    invoke-static {p0, p1, p2, p3}, Landroidx/media3/common/Player$Listener$-CC;->$default$onPositionDiscontinuity(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/Player$PositionInfo;Landroidx/media3/common/Player$PositionInfo;I)V

    return-void
.end method

.method public synthetic onRenderedFirstFrame()V
    .locals 0

    invoke-static {p0}, Landroidx/media3/common/Player$Listener$-CC;->$default$onRenderedFirstFrame(Landroidx/media3/common/Player$Listener;)V

    return-void
.end method

.method public synthetic onRepeatModeChanged(I)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onRepeatModeChanged(Landroidx/media3/common/Player$Listener;I)V

    return-void
.end method

.method public synthetic onSeekBackIncrementChanged(J)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onSeekBackIncrementChanged(Landroidx/media3/common/Player$Listener;J)V

    return-void
.end method

.method public synthetic onSeekForwardIncrementChanged(J)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onSeekForwardIncrementChanged(Landroidx/media3/common/Player$Listener;J)V

    return-void
.end method

.method public synthetic onShuffleModeEnabledChanged(Z)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onShuffleModeEnabledChanged(Landroidx/media3/common/Player$Listener;Z)V

    return-void
.end method

.method public synthetic onSkipSilenceEnabledChanged(Z)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onSkipSilenceEnabledChanged(Landroidx/media3/common/Player$Listener;Z)V

    return-void
.end method

.method public synthetic onSurfaceSizeChanged(II)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onSurfaceSizeChanged(Landroidx/media3/common/Player$Listener;II)V

    return-void
.end method

.method public synthetic onTimelineChanged(Landroidx/media3/common/Timeline;I)V
    .locals 0

    invoke-static {p0, p1, p2}, Landroidx/media3/common/Player$Listener$-CC;->$default$onTimelineChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/Timeline;I)V

    return-void
.end method

.method public synthetic onTrackSelectionParametersChanged(Landroidx/media3/common/TrackSelectionParameters;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onTrackSelectionParametersChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/TrackSelectionParameters;)V

    return-void
.end method

.method public synthetic onTracksChanged(Landroidx/media3/common/Tracks;)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onTracksChanged(Landroidx/media3/common/Player$Listener;Landroidx/media3/common/Tracks;)V

    return-void
.end method

.method public onVideoFrameAboutToBeRendered(JJLandroidx/media3/common/Format;Landroid/media/MediaFormat;)V
    .locals 1
    .param p1, "presentationTimeUs"    # J
    .param p3, "releaseTimeNs"    # J
    .param p5, "format"    # Landroidx/media3/common/Format;
    .param p6, "mediaFormat"    # Landroid/media/MediaFormat;

    .line 319
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mOutputFormat:Landroid/media/MediaFormat;

    if-eq v0, p6, :cond_0

    .line 321
    iput-object p6, p0, Ldev/axmol/lib/AxmolMediaEngine;->mOutputFormat:Landroid/media/MediaFormat;

    .line 322
    invoke-direct {p0}, Ldev/axmol/lib/AxmolMediaEngine;->handleVideoMetaChanged()V

    .line 324
    :cond_0
    return-void
.end method

.method public onVideoSizeChanged(Landroidx/media3/common/VideoSize;)V
    .locals 4
    .param p1, "videoSize"    # Landroidx/media3/common/VideoSize;

    .line 497
    iget v0, p1, Landroidx/media3/common/VideoSize;->width:I

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v0

    iget v1, p1, Landroidx/media3/common/VideoSize;->height:I

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const/4 v2, 0x2

    new-array v2, v2, [Ljava/lang/Object;

    const/4 v3, 0x0

    aput-object v0, v2, v3

    const/4 v0, 0x1

    aput-object v1, v2, v0

    const-string v0, "[Individual]onVideoSizeChanged: (%d,%d)"

    invoke-static {v0, v2}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "AxmolMediaEngine"

    invoke-static {v1, v0}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 499
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-eqz v0, :cond_0

    .line 500
    invoke-direct {p0}, Ldev/axmol/lib/AxmolMediaEngine;->handleVideoMetaChanged()V

    .line 501
    :cond_0
    return-void
.end method

.method public synthetic onVolumeChanged(F)V
    .locals 0

    invoke-static {p0, p1}, Landroidx/media3/common/Player$Listener$-CC;->$default$onVolumeChanged(Landroidx/media3/common/Player$Listener;F)V

    return-void
.end method

.method public open(Ljava/lang/String;)Z
    .locals 3
    .param p1, "sourceUri"    # Ljava/lang/String;

    .line 188
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicInteger;->get()I

    move-result v0

    const/4 v1, 0x1

    if-ne v0, v1, :cond_0

    .line 189
    const/4 v0, 0x0

    return v0

    .line 190
    :cond_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicInteger;->set(I)V

    .line 192
    move-object v0, p0

    .line 193
    .local v0, "mediaEngine":Ldev/axmol/lib/AxmolMediaEngine;
    new-instance v2, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;

    invoke-direct {v2, p0, p1, v0}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda6;-><init>(Ldev/axmol/lib/AxmolMediaEngine;Ljava/lang/String;Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v2}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 214
    return v1
.end method

.method public pause()Z
    .locals 1

    .line 287
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    .line 288
    :cond_0
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda0;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda0;-><init>(Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 292
    const/4 v0, 0x1

    return v0
.end method

.method public play()Z
    .locals 1

    .line 266
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    .line 267
    :cond_0
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda1;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda1;-><init>(Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 283
    const/4 v0, 0x1

    return v0
.end method

.method public processVideoFrame(Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;IJ)V
    .locals 4
    .param p1, "codec"    # Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;
    .param p2, "index"    # I
    .param p3, "presentationTimeUs"    # J

    .line 412
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v0}, Ljava/util/concurrent/atomic/AtomicInteger;->get()I

    move-result v0

    const/4 v1, 0x2

    if-eq v0, v1, :cond_0

    .line 413
    const/4 v0, 0x0

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlaybackEnded:Z

    .line 414
    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine;->mState:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v2, v1}, Ljava/util/concurrent/atomic/AtomicInteger;->set(I)V

    .line 415
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolMediaEngine;->nativeEvent(I)V

    .line 418
    :cond_0
    invoke-interface {p1, p2}, Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;->getOutputBuffer(I)Ljava/nio/ByteBuffer;

    move-result-object v0

    .line 419
    .local v0, "tmpBuffer":Ljava/nio/ByteBuffer;
    iget-wide v1, p0, Ldev/axmol/lib/AxmolMediaEngine;->mNativeObj:J

    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v3

    invoke-static {v1, v2, v0, v3}, Ldev/axmol/lib/AxmolMediaEngine;->nativeStoreLastVideoSample(JLjava/nio/ByteBuffer;I)V

    .line 421
    new-instance v1, Ldev/axmol/lib/AxmolMediaEngine$1;

    invoke-direct {v1, p0}, Ldev/axmol/lib/AxmolMediaEngine$1;-><init>(Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v1}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 428
    return-void
.end method

.method public setAutoPlay(Z)V
    .locals 0
    .param p1, "bAutoPlay"    # Z

    .line 178
    iput-boolean p1, p0, Ldev/axmol/lib/AxmolMediaEngine;->mAutoPlay:Z

    .line 179
    return-void
.end method

.method public setCurrentTime(D)Z
    .locals 1
    .param p1, "fSeekTimeInSec"    # D

    .line 256
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    .line 258
    :cond_0
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda5;

    invoke-direct {v0, p0, p1, p2}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda5;-><init>(Ldev/axmol/lib/AxmolMediaEngine;D)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 262
    const/4 v0, 0x1

    return v0
.end method

.method public setLoop(Z)Z
    .locals 1
    .param p1, "bLooping"    # Z

    .line 234
    iget-boolean v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mLooping:Z

    if-eq v0, p1, :cond_1

    .line 235
    iput-boolean p1, p0, Ldev/axmol/lib/AxmolMediaEngine;->mLooping:Z

    .line 236
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    .line 237
    :cond_0
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda4;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda4;-><init>(Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 242
    :cond_1
    const/4 v0, 0x1

    return v0
.end method

.method public setRate(D)Z
    .locals 1
    .param p1, "fRate"    # D

    .line 247
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    .line 248
    :cond_0
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda7;

    invoke-direct {v0, p0, p1, p2}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda7;-><init>(Ldev/axmol/lib/AxmolMediaEngine;D)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 252
    const/4 v0, 0x1

    return v0
.end method

.method public stop()Z
    .locals 1

    .line 296
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine;->mPlayer:Landroidx/media3/exoplayer/ExoPlayer;

    if-nez v0, :cond_0

    const/4 v0, 0x0

    return v0

    .line 297
    :cond_0
    new-instance v0, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda2;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolMediaEngine$$ExternalSyntheticLambda2;-><init>(Ldev/axmol/lib/AxmolMediaEngine;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 303
    const/4 v0, 0x1

    return v0
.end method
