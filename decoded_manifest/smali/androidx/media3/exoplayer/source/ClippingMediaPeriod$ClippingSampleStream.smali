.class final Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;
.super Ljava/lang/Object;
.source "ClippingMediaPeriod.java"

# interfaces
.implements Landroidx/media3/exoplayer/source/SampleStream;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Landroidx/media3/exoplayer/source/ClippingMediaPeriod;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "ClippingSampleStream"
.end annotation


# instance fields
.field public final childStream:Landroidx/media3/exoplayer/source/SampleStream;

.field private sentEos:Z

.field final synthetic this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;


# direct methods
.method public constructor <init>(Landroidx/media3/exoplayer/source/ClippingMediaPeriod;Landroidx/media3/exoplayer/source/SampleStream;)V
    .locals 0
    .param p2, "childStream"    # Landroidx/media3/exoplayer/source/SampleStream;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0
        }
        names = {
            null,
            null
        }
    .end annotation

    .line 319
    iput-object p1, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 320
    iput-object p2, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->childStream:Landroidx/media3/exoplayer/source/SampleStream;

    .line 321
    return-void
.end method


# virtual methods
.method public clearSentEos()V
    .locals 1

    .line 324
    const/4 v0, 0x0

    iput-boolean v0, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->sentEos:Z

    .line 325
    return-void
.end method

.method public isReady()Z
    .locals 1

    .line 329
    iget-object v0, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    invoke-virtual {v0}, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->isPendingInitialDiscontinuity()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->childStream:Landroidx/media3/exoplayer/source/SampleStream;

    invoke-interface {v0}, Landroidx/media3/exoplayer/source/SampleStream;->isReady()Z

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method public maybeThrowError()V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 334
    iget-object v0, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->childStream:Landroidx/media3/exoplayer/source/SampleStream;

    invoke-interface {v0}, Landroidx/media3/exoplayer/source/SampleStream;->maybeThrowError()V

    .line 335
    return-void
.end method

.method public readData(Landroidx/media3/exoplayer/FormatHolder;Landroidx/media3/decoder/DecoderInputBuffer;I)I
    .locals 17
    .param p1, "formatHolder"    # Landroidx/media3/exoplayer/FormatHolder;
    .param p2, "buffer"    # Landroidx/media3/decoder/DecoderInputBuffer;
    .param p3, "readFlags"    # I

    .line 340
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    move-object/from16 v2, p2

    iget-object v3, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    invoke-virtual {v3}, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->isPendingInitialDiscontinuity()Z

    move-result v3

    const/4 v4, -0x3

    if-eqz v3, :cond_0

    .line 341
    return v4

    .line 343
    :cond_0
    iget-boolean v3, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->sentEos:Z

    const/4 v5, 0x4

    const/4 v6, -0x4

    if-eqz v3, :cond_1

    .line 344
    invoke-virtual {v2, v5}, Landroidx/media3/decoder/DecoderInputBuffer;->setFlags(I)V

    .line 345
    return v6

    .line 347
    :cond_1
    iget-object v3, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    invoke-virtual {v3}, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->getBufferedPositionUs()J

    move-result-wide v7

    .line 348
    .local v7, "bufferedPositionUs":J
    iget-object v3, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->childStream:Landroidx/media3/exoplayer/source/SampleStream;

    move/from16 v9, p3

    invoke-interface {v3, v1, v2, v9}, Landroidx/media3/exoplayer/source/SampleStream;->readData(Landroidx/media3/exoplayer/FormatHolder;Landroidx/media3/decoder/DecoderInputBuffer;I)I

    move-result v3

    .line 349
    .local v3, "result":I
    const/4 v10, -0x5

    const-wide/high16 v11, -0x8000000000000000L

    if-ne v3, v10, :cond_6

    .line 350
    iget-object v4, v1, Landroidx/media3/exoplayer/FormatHolder;->format:Landroidx/media3/common/Format;

    invoke-static {v4}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Landroidx/media3/common/Format;

    .line 351
    .local v4, "format":Landroidx/media3/common/Format;
    iget v5, v4, Landroidx/media3/common/Format;->encoderDelay:I

    if-nez v5, :cond_2

    iget v5, v4, Landroidx/media3/common/Format;->encoderPadding:I

    if-eqz v5, :cond_5

    .line 353
    :cond_2
    iget-object v5, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    iget-wide v5, v5, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->startUs:J

    const-wide/16 v13, 0x0

    const/4 v15, 0x0

    cmp-long v16, v5, v13

    if-eqz v16, :cond_3

    const/4 v5, 0x0

    goto :goto_0

    :cond_3
    iget v5, v4, Landroidx/media3/common/Format;->encoderDelay:I

    .line 354
    .local v5, "encoderDelay":I
    :goto_0
    iget-object v6, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    iget-wide v13, v6, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->endUs:J

    cmp-long v6, v13, v11

    if-eqz v6, :cond_4

    goto :goto_1

    :cond_4
    iget v15, v4, Landroidx/media3/common/Format;->encoderPadding:I

    .line 355
    .local v15, "encoderPadding":I
    :goto_1
    nop

    .line 357
    invoke-virtual {v4}, Landroidx/media3/common/Format;->buildUpon()Landroidx/media3/common/Format$Builder;

    move-result-object v6

    .line 358
    invoke-virtual {v6, v5}, Landroidx/media3/common/Format$Builder;->setEncoderDelay(I)Landroidx/media3/common/Format$Builder;

    move-result-object v6

    .line 359
    invoke-virtual {v6, v15}, Landroidx/media3/common/Format$Builder;->setEncoderPadding(I)Landroidx/media3/common/Format$Builder;

    move-result-object v6

    .line 360
    invoke-virtual {v6}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v6

    iput-object v6, v1, Landroidx/media3/exoplayer/FormatHolder;->format:Landroidx/media3/common/Format;

    .line 362
    .end local v5    # "encoderDelay":I
    .end local v15    # "encoderPadding":I
    :cond_5
    return v10

    .line 364
    .end local v4    # "format":Landroidx/media3/common/Format;
    :cond_6
    iget-object v10, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    iget-wide v13, v10, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->endUs:J

    cmp-long v10, v13, v11

    if-eqz v10, :cond_9

    if-ne v3, v6, :cond_7

    iget-wide v13, v2, Landroidx/media3/decoder/DecoderInputBuffer;->timeUs:J

    iget-object v10, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    move-wide v15, v7

    const/4 v8, -0x4

    .end local v7    # "bufferedPositionUs":J
    .local v15, "bufferedPositionUs":J
    iget-wide v6, v10, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->endUs:J

    cmp-long v10, v13, v6

    if-gez v10, :cond_8

    goto :goto_2

    .end local v15    # "bufferedPositionUs":J
    .restart local v7    # "bufferedPositionUs":J
    :cond_7
    move-wide v15, v7

    const/4 v8, -0x4

    .end local v7    # "bufferedPositionUs":J
    .restart local v15    # "bufferedPositionUs":J
    :goto_2
    if-ne v3, v4, :cond_a

    cmp-long v4, v15, v11

    if-nez v4, :cond_a

    iget-boolean v4, v2, Landroidx/media3/decoder/DecoderInputBuffer;->waitingForKeys:Z

    if-nez v4, :cond_a

    .line 369
    :cond_8
    invoke-virtual {v2}, Landroidx/media3/decoder/DecoderInputBuffer;->clear()V

    .line 370
    invoke-virtual {v2, v5}, Landroidx/media3/decoder/DecoderInputBuffer;->setFlags(I)V

    .line 371
    const/4 v4, 0x1

    iput-boolean v4, v0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->sentEos:Z

    .line 372
    return v8

    .line 364
    .end local v15    # "bufferedPositionUs":J
    .restart local v7    # "bufferedPositionUs":J
    :cond_9
    move-wide v15, v7

    .line 374
    .end local v7    # "bufferedPositionUs":J
    .restart local v15    # "bufferedPositionUs":J
    :cond_a
    return v3
.end method

.method public skipData(J)I
    .locals 1
    .param p1, "positionUs"    # J

    .line 379
    iget-object v0, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->this$0:Landroidx/media3/exoplayer/source/ClippingMediaPeriod;

    invoke-virtual {v0}, Landroidx/media3/exoplayer/source/ClippingMediaPeriod;->isPendingInitialDiscontinuity()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 380
    const/4 v0, -0x3

    return v0

    .line 382
    :cond_0
    iget-object v0, p0, Landroidx/media3/exoplayer/source/ClippingMediaPeriod$ClippingSampleStream;->childStream:Landroidx/media3/exoplayer/source/SampleStream;

    invoke-interface {v0, p1, p2}, Landroidx/media3/exoplayer/source/SampleStream;->skipData(J)I

    move-result v0

    return v0
.end method
