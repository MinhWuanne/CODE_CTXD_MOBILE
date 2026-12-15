.class final Landroidx/media3/common/audio/Sonic;
.super Ljava/lang/Object;
.source "Sonic.java"


# static fields
.field private static final AMDF_FREQUENCY:I = 0xfa0

.field private static final BYTES_PER_SAMPLE:I = 0x2

.field private static final MAXIMUM_PITCH:I = 0x190

.field private static final MINIMUM_PITCH:I = 0x41

.field private static final MINIMUM_SLOWDOWN_RATE:F = 0.99999f

.field private static final MINIMUM_SPEEDUP_RATE:F = 1.00001f


# instance fields
.field private accumulatedSpeedAdjustmentError:D

.field private final channelCount:I

.field private final downSampleBuffer:[S

.field private inputBuffer:[S

.field private inputFrameCount:I

.field private final inputSampleRateHz:I

.field private maxDiff:I

.field private final maxPeriod:I

.field private final maxRequiredFrameCount:I

.field private minDiff:I

.field private final minPeriod:I

.field private newRatePosition:I

.field private oldRatePosition:I

.field private outputBuffer:[S

.field private outputFrameCount:I

.field private final pitch:F

.field private pitchBuffer:[S

.field private pitchFrameCount:I

.field private prevMinDiff:I

.field private prevPeriod:I

.field private final rate:F

.field private remainingInputToCopyFrameCount:I

.field private final speed:F


# direct methods
.method public constructor <init>(IIFFI)V
    .locals 2
    .param p1, "inputSampleRateHz"    # I
    .param p2, "channelCount"    # I
    .param p3, "speed"    # F
    .param p4, "pitch"    # F
    .param p5, "outputSampleRateHz"    # I

    .line 216
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 217
    iput p1, p0, Landroidx/media3/common/audio/Sonic;->inputSampleRateHz:I

    .line 218
    iput p2, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    .line 219
    iput p3, p0, Landroidx/media3/common/audio/Sonic;->speed:F

    .line 220
    iput p4, p0, Landroidx/media3/common/audio/Sonic;->pitch:F

    .line 221
    int-to-float v0, p1

    int-to-float v1, p5

    div-float/2addr v0, v1

    iput v0, p0, Landroidx/media3/common/audio/Sonic;->rate:F

    .line 222
    div-int/lit16 v0, p1, 0x190

    iput v0, p0, Landroidx/media3/common/audio/Sonic;->minPeriod:I

    .line 223
    div-int/lit8 v0, p1, 0x41

    iput v0, p0, Landroidx/media3/common/audio/Sonic;->maxPeriod:I

    .line 224
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->maxPeriod:I

    mul-int/lit8 v0, v0, 0x2

    iput v0, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    .line 225
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    new-array v0, v0, [S

    iput-object v0, p0, Landroidx/media3/common/audio/Sonic;->downSampleBuffer:[S

    .line 226
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    mul-int v0, v0, p2

    new-array v0, v0, [S

    iput-object v0, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    .line 227
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    mul-int v0, v0, p2

    new-array v0, v0, [S

    iput-object v0, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    .line 228
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    mul-int v0, v0, p2

    new-array v0, v0, [S

    iput-object v0, p0, Landroidx/media3/common/audio/Sonic;->pitchBuffer:[S

    .line 229
    return-void
.end method

.method private adjustRate(FI)V
    .locals 12
    .param p1, "rate"    # F
    .param p2, "originalOutputFrameCount"    # I

    .line 535
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    if-ne v0, p2, :cond_0

    .line 536
    return-void

    .line 541
    :cond_0
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputSampleRateHz:I

    int-to-float v0, v0

    div-float/2addr v0, p1

    float-to-long v0, v0

    .line 542
    .local v0, "newSampleRate":J
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->inputSampleRateHz:I

    int-to-long v2, v2

    move-wide v9, v0

    move-wide v7, v2

    .line 544
    .end local v0    # "newSampleRate":J
    .local v7, "oldSampleRate":J
    .local v9, "newSampleRate":J
    :goto_0
    const-wide/16 v0, 0x0

    cmp-long v2, v9, v0

    if-eqz v2, :cond_1

    cmp-long v2, v7, v0

    if-eqz v2, :cond_1

    const-wide/16 v2, 0x2

    rem-long v4, v9, v2

    cmp-long v6, v4, v0

    if-nez v6, :cond_1

    rem-long v4, v7, v2

    cmp-long v6, v4, v0

    if-nez v6, :cond_1

    .line 548
    div-long/2addr v9, v2

    .line 549
    div-long/2addr v7, v2

    goto :goto_0

    .line 551
    :cond_1
    invoke-direct {p0, p2}, Landroidx/media3/common/audio/Sonic;->moveNewSamplesToPitchBuffer(I)V

    .line 553
    const/4 v0, 0x0

    .local v0, "position":I
    :goto_1
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    const/4 v2, 0x1

    sub-int/2addr v1, v2

    if-ge v0, v1, :cond_6

    .line 555
    :goto_2
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    add-int/2addr v1, v2

    int-to-long v3, v1

    mul-long v3, v3, v9

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->newRatePosition:I

    int-to-long v5, v1

    mul-long v5, v5, v7

    cmp-long v1, v3, v5

    if-lez v1, :cond_3

    .line 556
    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 557
    invoke-direct {p0, v1, v3, v2}, Landroidx/media3/common/audio/Sonic;->ensureSpaceForAdditionalFrames([SII)[S

    move-result-object v1

    iput-object v1, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    .line 559
    const/4 v1, 0x0

    .local v1, "i":I
    :goto_3
    iget v3, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    if-ge v1, v3, :cond_2

    .line 560
    iget-object v3, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    iget v5, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v4, v4, v5

    add-int v11, v4, v1

    iget-object v5, p0, Landroidx/media3/common/audio/Sonic;->pitchBuffer:[S

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v4, v4, v0

    add-int v6, v4, v1

    .line 561
    move-object v4, p0

    invoke-direct/range {v4 .. v10}, Landroidx/media3/common/audio/Sonic;->interpolate([SIJJ)S

    move-result v5

    aput-short v5, v3, v11

    .line 559
    add-int/lit8 v1, v1, 0x1

    goto :goto_3

    .line 563
    .end local v1    # "i":I
    :cond_2
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->newRatePosition:I

    add-int/2addr v1, v2

    iput v1, p0, Landroidx/media3/common/audio/Sonic;->newRatePosition:I

    .line 564
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    add-int/2addr v1, v2

    iput v1, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    goto :goto_2

    .line 566
    :cond_3
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    add-int/2addr v1, v2

    iput v1, p0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    .line 567
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    int-to-long v3, v1

    cmp-long v1, v3, v7

    if-nez v1, :cond_5

    .line 568
    const/4 v1, 0x0

    iput v1, p0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    .line 569
    iget v3, p0, Landroidx/media3/common/audio/Sonic;->newRatePosition:I

    int-to-long v3, v3

    cmp-long v5, v3, v9

    if-nez v5, :cond_4

    goto :goto_4

    :cond_4
    const/4 v2, 0x0

    :goto_4
    invoke-static {v2}, Landroidx/media3/common/util/Assertions;->checkState(Z)V

    .line 570
    iput v1, p0, Landroidx/media3/common/audio/Sonic;->newRatePosition:I

    .line 553
    :cond_5
    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    .line 573
    .end local v0    # "position":I
    :cond_6
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    sub-int/2addr v0, v2

    invoke-direct {p0, v0}, Landroidx/media3/common/audio/Sonic;->removePitchFrames(I)V

    .line 574
    return-void
.end method

.method static calculateAccumulatedTruncationErrorForResampling(Ljava/math/BigDecimal;Ljava/math/BigDecimal;Ljava/math/BigDecimal;)J
    .locals 5
    .param p0, "length"    # Ljava/math/BigDecimal;
    .param p1, "sampleRate"    # Ljava/math/BigDecimal;
    .param p2, "resamplingRate"    # Ljava/math/BigDecimal;

    .line 134
    sget-object v0, Ljava/math/RoundingMode;->HALF_EVEN:Ljava/math/RoundingMode;

    const/16 v1, 0x14

    invoke-virtual {p0, p1, v1, v0}, Ljava/math/BigDecimal;->divide(Ljava/math/BigDecimal;ILjava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v0

    .line 139
    .local v0, "errorCount":Ljava/math/BigDecimal;
    sget-object v2, Ljava/math/RoundingMode;->HALF_EVEN:Ljava/math/RoundingMode;

    .line 140
    invoke-virtual {p1, p2, v1, v2}, Ljava/math/BigDecimal;->divide(Ljava/math/BigDecimal;ILjava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v1

    .line 141
    .local v1, "individualError":Ljava/math/BigDecimal;
    sget-object v2, Ljava/math/RoundingMode;->FLOOR:Ljava/math/RoundingMode;

    .line 142
    const/4 v3, 0x0

    invoke-virtual {v1, v3, v2}, Ljava/math/BigDecimal;->setScale(ILjava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/math/BigDecimal;->subtract(Ljava/math/BigDecimal;)Ljava/math/BigDecimal;

    move-result-object v1

    .line 144
    nop

    .line 145
    invoke-virtual {v0, v1}, Ljava/math/BigDecimal;->multiply(Ljava/math/BigDecimal;)Ljava/math/BigDecimal;

    move-result-object v2

    sget-object v4, Ljava/math/RoundingMode;->FLOOR:Ljava/math/RoundingMode;

    invoke-virtual {v2, v3, v4}, Ljava/math/BigDecimal;->setScale(ILjava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v2

    .line 147
    .local v2, "accumulatedError":Ljava/math/BigDecimal;
    invoke-virtual {v2}, Ljava/math/BigDecimal;->longValueExact()J

    move-result-wide v3

    return-wide v3
.end method

.method private changeSpeed(D)V
    .locals 8
    .param p1, "speed"    # D

    .line 640
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    if-ge v0, v1, :cond_0

    .line 641
    return-void

    .line 643
    :cond_0
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    .line 644
    .local v0, "frameCount":I
    const/4 v1, 0x0

    move v4, v1

    .line 646
    .local v4, "positionFrames":I
    :goto_0
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    if-lez v1, :cond_1

    .line 647
    invoke-direct {p0, v4}, Landroidx/media3/common/audio/Sonic;->copyInputToOutput(I)I

    move-result v1

    add-int/2addr v4, v1

    move-wide v5, p1

    goto :goto_1

    .line 649
    :cond_1
    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    invoke-direct {p0, v1, v4}, Landroidx/media3/common/audio/Sonic;->findPitchPeriod([SI)I

    move-result v7

    .line 650
    .local v7, "period":I
    const-wide/high16 v1, 0x3ff0000000000000L    # 1.0

    cmpl-double v3, p1, v1

    .line 653
    move v1, v3

    iget-object v3, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    .line 650
    if-lez v1, :cond_2

    .line 651
    move-object v2, p0

    move-wide v5, p1

    .end local p1    # "speed":D
    .local v5, "speed":D
    invoke-direct/range {v2 .. v7}, Landroidx/media3/common/audio/Sonic;->skipPitchPeriod([SIDI)I

    move-result p1

    add-int/2addr p1, v7

    add-int/2addr v4, p1

    goto :goto_1

    .line 653
    .end local v5    # "speed":D
    .restart local p1    # "speed":D
    :cond_2
    move-wide v5, p1

    .end local p1    # "speed":D
    .restart local v5    # "speed":D
    move-object v2, p0

    invoke-direct/range {v2 .. v7}, Landroidx/media3/common/audio/Sonic;->insertPitchPeriod([SIDI)I

    move-result p1

    add-int/2addr v4, p1

    .line 656
    .end local v7    # "period":I
    :goto_1
    iget p1, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    add-int/2addr p1, v4

    if-le p1, v0, :cond_3

    .line 657
    invoke-direct {p0, v4}, Landroidx/media3/common/audio/Sonic;->removeProcessedInputFrames(I)V

    .line 658
    return-void

    .line 656
    :cond_3
    move-wide p1, v5

    goto :goto_0
.end method

.method private copyInputToOutput(I)I
    .locals 2
    .param p1, "positionFrames"    # I

    .line 383
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    invoke-static {v0, v1}, Ljava/lang/Math;->min(II)I

    move-result v0

    .line 384
    .local v0, "frameCount":I
    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    invoke-direct {p0, v1, p1, v0}, Landroidx/media3/common/audio/Sonic;->copyToOutput([SII)V

    .line 385
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    sub-int/2addr v1, v0

    iput v1, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    .line 386
    return v0
.end method

.method private copyToOutput([SII)V
    .locals 4
    .param p1, "samples"    # [S
    .param p2, "positionFrames"    # I
    .param p3, "frameCount"    # I

    .line 372
    iget-object v0, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    invoke-direct {p0, v0, v1, p3}, Landroidx/media3/common/audio/Sonic;->ensureSpaceForAdditionalFrames([SII)[S

    move-result-object v0

    iput-object v0, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    .line 373
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v0, v0, p2

    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v2, v2, v3

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v3, v3, p3

    invoke-static {p1, v0, v1, v2, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 379
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    add-int/2addr v0, p3

    iput v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 380
    return-void
.end method

.method private downSampleInput([SII)V
    .locals 6
    .param p1, "samples"    # [S
    .param p2, "position"    # I
    .param p3, "skip"    # I

    .line 392
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    div-int/2addr v0, p3

    .line 393
    .local v0, "frameCount":I
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v1, v1, p3

    .line 394
    .local v1, "samplesPerValue":I
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int p2, p2, v2

    .line 395
    const/4 v2, 0x0

    .local v2, "i":I
    :goto_0
    if-ge v2, v0, :cond_1

    .line 396
    const/4 v3, 0x0

    .line 397
    .local v3, "value":I
    const/4 v4, 0x0

    .local v4, "j":I
    :goto_1
    if-ge v4, v1, :cond_0

    .line 398
    mul-int v5, v2, v1

    add-int/2addr v5, p2

    add-int/2addr v5, v4

    aget-short v5, p1, v5

    add-int/2addr v3, v5

    .line 397
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 400
    .end local v4    # "j":I
    :cond_0
    div-int/2addr v3, v1

    .line 401
    iget-object v4, p0, Landroidx/media3/common/audio/Sonic;->downSampleBuffer:[S

    int-to-short v5, v3

    aput-short v5, v4, v2

    .line 395
    .end local v3    # "value":I
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 403
    .end local v2    # "i":I
    :cond_1
    return-void
.end method

.method private ensureSpaceForAdditionalFrames([SII)[S
    .locals 3
    .param p1, "buffer"    # [S
    .param p2, "frameCount"    # I
    .param p3, "additionalFrameCount"    # I

    .line 355
    array-length v0, p1

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    div-int/2addr v0, v1

    .line 356
    .local v0, "currentCapacityFrames":I
    add-int v1, p2, p3

    if-gt v1, v0, :cond_0

    .line 357
    return-object p1

    .line 359
    :cond_0
    mul-int/lit8 v1, v0, 0x3

    div-int/lit8 v1, v1, 0x2

    add-int/2addr v1, p3

    .line 360
    .local v1, "newCapacityFrames":I
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v2, v2, v1

    invoke-static {p1, v2}, Ljava/util/Arrays;->copyOf([SI)[S

    move-result-object v2

    return-object v2
.end method

.method private findPitchPeriod([SI)I
    .locals 7
    .param p1, "samples"    # [S
    .param p2, "position"    # I

    .line 463
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputSampleRateHz:I

    const/4 v1, 0x1

    const/16 v2, 0xfa0

    if-le v0, v2, :cond_0

    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputSampleRateHz:I

    div-int/2addr v0, v2

    goto :goto_0

    :cond_0
    const/4 v0, 0x1

    .line 464
    .local v0, "skip":I
    :goto_0
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    if-ne v2, v1, :cond_1

    if-ne v0, v1, :cond_1

    .line 465
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->minPeriod:I

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->maxPeriod:I

    invoke-direct {p0, p1, p2, v1, v2}, Landroidx/media3/common/audio/Sonic;->findPitchPeriodInRange([SIII)I

    move-result v1

    .local v1, "period":I
    goto :goto_1

    .line 467
    .end local v1    # "period":I
    :cond_1
    invoke-direct {p0, p1, p2, v0}, Landroidx/media3/common/audio/Sonic;->downSampleInput([SII)V

    .line 468
    iget-object v2, p0, Landroidx/media3/common/audio/Sonic;->downSampleBuffer:[S

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->minPeriod:I

    div-int/2addr v3, v0

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->maxPeriod:I

    div-int/2addr v4, v0

    const/4 v5, 0x0

    invoke-direct {p0, v2, v5, v3, v4}, Landroidx/media3/common/audio/Sonic;->findPitchPeriodInRange([SIII)I

    move-result v2

    .line 469
    .local v2, "period":I
    if-eq v0, v1, :cond_5

    .line 470
    mul-int v2, v2, v0

    .line 471
    mul-int/lit8 v3, v0, 0x4

    sub-int v3, v2, v3

    .line 472
    .local v3, "minP":I
    mul-int/lit8 v4, v0, 0x4

    add-int/2addr v4, v2

    .line 473
    .local v4, "maxP":I
    iget v6, p0, Landroidx/media3/common/audio/Sonic;->minPeriod:I

    if-ge v3, v6, :cond_2

    .line 474
    iget v3, p0, Landroidx/media3/common/audio/Sonic;->minPeriod:I

    .line 476
    :cond_2
    iget v6, p0, Landroidx/media3/common/audio/Sonic;->maxPeriod:I

    if-le v4, v6, :cond_3

    .line 477
    iget v4, p0, Landroidx/media3/common/audio/Sonic;->maxPeriod:I

    .line 479
    :cond_3
    iget v6, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    if-ne v6, v1, :cond_4

    .line 480
    invoke-direct {p0, p1, p2, v3, v4}, Landroidx/media3/common/audio/Sonic;->findPitchPeriodInRange([SIII)I

    move-result v1

    .end local v2    # "period":I
    .restart local v1    # "period":I
    goto :goto_1

    .line 482
    .end local v1    # "period":I
    .restart local v2    # "period":I
    :cond_4
    invoke-direct {p0, p1, p2, v1}, Landroidx/media3/common/audio/Sonic;->downSampleInput([SII)V

    .line 483
    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->downSampleBuffer:[S

    invoke-direct {p0, v1, v5, v3, v4}, Landroidx/media3/common/audio/Sonic;->findPitchPeriodInRange([SIII)I

    move-result v1

    .end local v2    # "period":I
    .restart local v1    # "period":I
    goto :goto_1

    .line 469
    .end local v1    # "period":I
    .end local v3    # "minP":I
    .end local v4    # "maxP":I
    .restart local v2    # "period":I
    :cond_5
    move v1, v2

    .line 487
    .end local v2    # "period":I
    .restart local v1    # "period":I
    :goto_1
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->minDiff:I

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->maxDiff:I

    invoke-direct {p0, v2, v3}, Landroidx/media3/common/audio/Sonic;->previousPeriodBetter(II)Z

    move-result v2

    if-eqz v2, :cond_6

    .line 488
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->prevPeriod:I

    .local v2, "retPeriod":I
    goto :goto_2

    .line 490
    .end local v2    # "retPeriod":I
    :cond_6
    move v2, v1

    .line 492
    .restart local v2    # "retPeriod":I
    :goto_2
    iget v3, p0, Landroidx/media3/common/audio/Sonic;->minDiff:I

    iput v3, p0, Landroidx/media3/common/audio/Sonic;->prevMinDiff:I

    .line 493
    iput v1, p0, Landroidx/media3/common/audio/Sonic;->prevPeriod:I

    .line 494
    return v2
.end method

.method private findPitchPeriodInRange([SIII)I
    .locals 10
    .param p1, "samples"    # [S
    .param p2, "position"    # I
    .param p3, "minPeriod"    # I
    .param p4, "maxPeriod"    # I

    .line 408
    const/4 v0, 0x0

    .line 409
    .local v0, "bestPeriod":I
    const/16 v1, 0xff

    .line 410
    .local v1, "worstPeriod":I
    const/4 v2, 0x1

    .line 411
    .local v2, "minDiff":I
    const/4 v3, 0x0

    .line 412
    .local v3, "maxDiff":I
    iget v4, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int p2, p2, v4

    .line 413
    move v4, p3

    .local v4, "period":I
    :goto_0
    if-gt v4, p4, :cond_3

    .line 414
    const/4 v5, 0x0

    .line 415
    .local v5, "diff":I
    const/4 v6, 0x0

    .local v6, "i":I
    :goto_1
    if-ge v6, v4, :cond_0

    .line 416
    add-int v7, p2, v6

    aget-short v7, p1, v7

    .line 417
    .local v7, "sVal":S
    add-int v8, p2, v4

    add-int/2addr v8, v6

    aget-short v8, p1, v8

    .line 418
    .local v8, "pVal":S
    sub-int v9, v7, v8

    invoke-static {v9}, Ljava/lang/Math;->abs(I)I

    move-result v9

    add-int/2addr v5, v9

    .line 415
    .end local v7    # "sVal":S
    .end local v8    # "pVal":S
    add-int/lit8 v6, v6, 0x1

    goto :goto_1

    .line 423
    .end local v6    # "i":I
    :cond_0
    mul-int v6, v5, v0

    mul-int v7, v2, v4

    if-ge v6, v7, :cond_1

    .line 424
    move v2, v5

    .line 425
    move v0, v4

    .line 427
    :cond_1
    mul-int v6, v5, v1

    mul-int v7, v3, v4

    if-le v6, v7, :cond_2

    .line 428
    move v3, v5

    .line 429
    move v1, v4

    .line 413
    .end local v5    # "diff":I
    :cond_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 432
    .end local v4    # "period":I
    :cond_3
    div-int v4, v2, v0

    iput v4, p0, Landroidx/media3/common/audio/Sonic;->minDiff:I

    .line 433
    div-int v4, v3, v1

    iput v4, p0, Landroidx/media3/common/audio/Sonic;->maxDiff:I

    .line 434
    return v0
.end method

.method public static getExpectedFrameCountAfterProcessorApplied(IIFFJ)J
    .locals 11
    .param p0, "inputSampleRateHz"    # I
    .param p1, "outputSampleRateHz"    # I
    .param p2, "speed"    # F
    .param p3, "pitch"    # F
    .param p4, "inputFrameCount"    # J

    .line 91
    int-to-float v0, p0

    int-to-float v1, p1

    div-float/2addr v0, v1

    .line 92
    .local v0, "resamplingRate":F
    mul-float v0, v0, p3

    .line 93
    div-float v1, p2, p3

    float-to-double v1, v1

    .line 94
    .local v1, "speedRate":D
    new-instance v3, Ljava/math/BigDecimal;

    invoke-static {v0}, Ljava/lang/String;->valueOf(F)Ljava/lang/String;

    move-result-object v4

    invoke-direct {v3, v4}, Ljava/math/BigDecimal;-><init>(Ljava/lang/String;)V

    .line 96
    .local v3, "bigResamplingRate":Ljava/math/BigDecimal;
    invoke-static/range {p4 .. p5}, Ljava/math/BigDecimal;->valueOf(J)Ljava/math/BigDecimal;

    move-result-object v4

    .line 98
    .local v4, "length":Ljava/math/BigDecimal;
    const-wide v5, 0x3ff0000a80000000L    # 1.0000100135803223

    cmpl-double v7, v1, v5

    if-gtz v7, :cond_1

    const-wide v5, 0x3fefffeb00000000L    # 0.9999899864196777

    cmpg-double v7, v1, v5

    if-gez v7, :cond_0

    goto :goto_0

    .line 103
    :cond_0
    move-object v5, v4

    .local v5, "framesAfterTimeStretching":Ljava/math/BigDecimal;
    goto :goto_1

    .line 99
    .end local v5    # "framesAfterTimeStretching":Ljava/math/BigDecimal;
    :cond_1
    :goto_0
    nop

    .line 100
    invoke-static {v1, v2}, Ljava/math/BigDecimal;->valueOf(D)Ljava/math/BigDecimal;

    move-result-object v5

    sget-object v6, Ljava/math/RoundingMode;->HALF_EVEN:Ljava/math/RoundingMode;

    invoke-virtual {v4, v5, v6}, Ljava/math/BigDecimal;->divide(Ljava/math/BigDecimal;Ljava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v5

    .line 106
    .restart local v5    # "framesAfterTimeStretching":Ljava/math/BigDecimal;
    :goto_1
    const/high16 v6, 0x3f800000    # 1.0f

    cmpl-float v6, v0, v6

    if-nez v6, :cond_2

    .line 107
    invoke-virtual {v5}, Ljava/math/BigDecimal;->longValueExact()J

    move-result-wide v6

    return-wide v6

    .line 110
    :cond_2
    sget-object v6, Ljava/math/RoundingMode;->HALF_EVEN:Ljava/math/RoundingMode;

    .line 111
    invoke-virtual {v5, v3, v6}, Ljava/math/BigDecimal;->divide(Ljava/math/BigDecimal;Ljava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v6

    .line 113
    .local v6, "framesAfterResampling":Ljava/math/BigDecimal;
    invoke-virtual {v6}, Ljava/math/BigDecimal;->longValueExact()J

    move-result-wide v7

    int-to-long v9, p0

    .line 115
    invoke-static {v9, v10}, Ljava/math/BigDecimal;->valueOf(J)Ljava/math/BigDecimal;

    move-result-object v9

    .line 114
    invoke-static {v5, v9, v3}, Landroidx/media3/common/audio/Sonic;->calculateAccumulatedTruncationErrorForResampling(Ljava/math/BigDecimal;Ljava/math/BigDecimal;Ljava/math/BigDecimal;)J

    move-result-wide v9

    sub-long/2addr v7, v9

    .line 113
    return-wide v7
.end method

.method static getExpectedInputFrameCountForOutputFrameCount(IIFFJ)J
    .locals 9
    .param p0, "inputSampleRateHz"    # I
    .param p1, "outputSampleRateHz"    # I
    .param p2, "speed"    # F
    .param p3, "pitch"    # F
    .param p4, "outputFrameCount"    # J

    .line 168
    int-to-float v0, p0

    int-to-float v1, p1

    div-float/2addr v0, v1

    .line 169
    .local v0, "resamplingRate":F
    mul-float v0, v0, p3

    .line 170
    new-instance v1, Ljava/math/BigDecimal;

    invoke-static {v0}, Ljava/lang/String;->valueOf(F)Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Ljava/math/BigDecimal;-><init>(Ljava/lang/String;)V

    .line 171
    .local v1, "bigResamplingRate":Ljava/math/BigDecimal;
    int-to-long v2, p0

    .line 173
    invoke-static {v2, v3}, Ljava/math/BigDecimal;->valueOf(J)Ljava/math/BigDecimal;

    move-result-object v2

    .line 175
    invoke-static {p4, p5}, Ljava/math/BigDecimal;->valueOf(J)Ljava/math/BigDecimal;

    move-result-object v3

    .line 172
    invoke-static {v2, v1, v3}, Landroidx/media3/common/audio/Sonic;->getFrameCountBeforeResamplingForOutputCount(Ljava/math/BigDecimal;Ljava/math/BigDecimal;Ljava/math/BigDecimal;)J

    move-result-wide v2

    .line 176
    .local v2, "framesBeforeResampling":J
    div-float v4, p2, p3

    float-to-double v4, v4

    .line 178
    .local v4, "speedRate":D
    const-wide v6, 0x3ff0000a80000000L    # 1.0000100135803223

    cmpl-double v8, v4, v6

    if-gtz v8, :cond_1

    const-wide v6, 0x3fefffeb00000000L    # 0.9999899864196777

    cmpg-double v8, v4, v6

    if-gez v8, :cond_0

    goto :goto_0

    .line 185
    :cond_0
    return-wide v2

    .line 179
    :cond_1
    :goto_0
    invoke-static {v2, v3}, Ljava/math/BigDecimal;->valueOf(J)Ljava/math/BigDecimal;

    move-result-object v6

    .line 180
    invoke-static {v4, v5}, Ljava/math/BigDecimal;->valueOf(D)Ljava/math/BigDecimal;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/math/BigDecimal;->multiply(Ljava/math/BigDecimal;)Ljava/math/BigDecimal;

    move-result-object v6

    sget-object v7, Ljava/math/RoundingMode;->FLOOR:Ljava/math/RoundingMode;

    .line 181
    const/4 v8, 0x0

    invoke-virtual {v6, v8, v7}, Ljava/math/BigDecimal;->setScale(ILjava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v6

    .line 182
    invoke-virtual {v6}, Ljava/math/BigDecimal;->longValueExact()J

    move-result-wide v6

    .line 179
    return-wide v6
.end method

.method private static getFrameCountBeforeResamplingForOutputCount(Ljava/math/BigDecimal;Ljava/math/BigDecimal;Ljava/math/BigDecimal;)J
    .locals 5
    .param p0, "sampleRate"    # Ljava/math/BigDecimal;
    .param p1, "resamplingRate"    # Ljava/math/BigDecimal;
    .param p2, "outputLength"    # Ljava/math/BigDecimal;

    .line 201
    sget-object v0, Ljava/math/RoundingMode;->FLOOR:Ljava/math/RoundingMode;

    const/4 v1, 0x0

    invoke-virtual {p0, p1, v1, v0}, Ljava/math/BigDecimal;->divide(Ljava/math/BigDecimal;ILjava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v0

    .line 202
    .local v0, "denominator":Ljava/math/BigDecimal;
    invoke-virtual {p0, p2}, Ljava/math/BigDecimal;->multiply(Ljava/math/BigDecimal;)Ljava/math/BigDecimal;

    move-result-object v2

    .line 203
    .local v2, "numerator":Ljava/math/BigDecimal;
    sget-object v3, Ljava/math/RoundingMode;->FLOOR:Ljava/math/RoundingMode;

    invoke-virtual {v2, v0, v1, v3}, Ljava/math/BigDecimal;->divide(Ljava/math/BigDecimal;ILjava/math/RoundingMode;)Ljava/math/BigDecimal;

    move-result-object v1

    invoke-virtual {v1}, Ljava/math/BigDecimal;->longValueExact()J

    move-result-wide v3

    return-wide v3
.end method

.method private insertPitchPeriod([SIDI)I
    .locals 17
    .param p1, "samples"    # [S
    .param p2, "position"    # I
    .param p3, "speed"    # D
    .param p5, "period"    # I

    .line 607
    move-object/from16 v0, p0

    move/from16 v1, p5

    const-wide/high16 v2, 0x3fe0000000000000L    # 0.5

    const-wide/high16 v4, 0x3ff0000000000000L    # 1.0

    cmpg-double v6, p3, v2

    .line 613
    iget-wide v2, v0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    .line 607
    if-gez v6, :cond_0

    .line 608
    int-to-double v6, v1

    mul-double v6, v6, p3

    sub-double v4, v4, p3

    div-double/2addr v6, v4

    add-double/2addr v6, v2

    .line 609
    .local v6, "expectedFrameCount":D
    invoke-static {v6, v7}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int v3, v2

    .line 610
    .local v3, "newFrameCount":I
    int-to-double v4, v3

    sub-double v4, v6, v4

    iput-wide v4, v0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    .line 611
    .end local v6    # "expectedFrameCount":D
    move v9, v3

    goto :goto_0

    .line 612
    .end local v3    # "newFrameCount":I
    :cond_0
    move/from16 v6, p5

    .line 613
    .local v6, "newFrameCount":I
    int-to-double v7, v1

    const-wide/high16 v9, 0x4000000000000000L    # 2.0

    mul-double v9, v9, p3

    sub-double/2addr v9, v4

    mul-double v7, v7, v9

    sub-double v4, v4, p3

    div-double/2addr v7, v4

    add-double/2addr v7, v2

    .line 615
    .local v7, "expectedInputToCopy":D
    invoke-static {v7, v8}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int v3, v2

    iput v3, v0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    .line 616
    iget v2, v0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    int-to-double v2, v2

    sub-double v2, v7, v2

    iput-wide v2, v0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    move v9, v6

    .line 618
    .end local v6    # "newFrameCount":I
    .end local v7    # "expectedInputToCopy":D
    .local v9, "newFrameCount":I
    :goto_0
    iget-object v2, v0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v3, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    add-int v4, v1, v9

    .line 619
    invoke-direct {v0, v2, v3, v4}, Landroidx/media3/common/audio/Sonic;->ensureSpaceForAdditionalFrames([SII)[S

    move-result-object v2

    iput-object v2, v0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    .line 620
    iget v2, v0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v2, v2, p2

    iget-object v3, v0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v4, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    iget v5, v0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v4, v4, v5

    iget v5, v0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v5, v5, v1

    move-object/from16 v13, p1

    invoke-static {v13, v2, v3, v4, v5}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 626
    iget v10, v0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    iget-object v11, v0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v2, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    add-int v12, v2, v1

    add-int v14, p2, v1

    move-object/from16 v15, p1

    move/from16 v16, p2

    invoke-static/range {v9 .. v16}, Landroidx/media3/common/audio/Sonic;->overlapAdd(II[SI[SI[SI)V

    .line 635
    iget v2, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    add-int v3, v1, v9

    add-int/2addr v2, v3

    iput v2, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 636
    return v9
.end method

.method private interpolate([SIJJ)S
    .locals 18
    .param p1, "in"    # [S
    .param p2, "inPos"    # I
    .param p3, "oldSampleRate"    # J
    .param p5, "newSampleRate"    # J

    .line 524
    move-object/from16 v0, p0

    aget-short v1, p1, p2

    .line 525
    .local v1, "left":S
    iget v2, v0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    add-int v2, p2, v2

    aget-short v2, p1, v2

    .line 526
    .local v2, "right":S
    iget v3, v0, Landroidx/media3/common/audio/Sonic;->newRatePosition:I

    int-to-long v3, v3

    mul-long v3, v3, p3

    .line 527
    .local v3, "position":J
    iget v5, v0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    int-to-long v5, v5

    mul-long v5, v5, p5

    .line 528
    .local v5, "leftPosition":J
    iget v7, v0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    add-int/lit8 v7, v7, 0x1

    int-to-long v7, v7

    mul-long v7, v7, p5

    .line 529
    .local v7, "rightPosition":J
    sub-long v9, v7, v3

    .line 530
    .local v9, "ratio":J
    sub-long v11, v7, v5

    .line 531
    .local v11, "width":J
    int-to-long v13, v1

    mul-long v13, v13, v9

    sub-long v15, v11, v9

    move/from16 v17, v1

    .end local v1    # "left":S
    .local v17, "left":S
    int-to-long v0, v2

    mul-long v15, v15, v0

    add-long/2addr v13, v15

    div-long/2addr v13, v11

    long-to-int v0, v13

    int-to-short v0, v0

    return v0
.end method

.method private moveNewSamplesToPitchBuffer(I)V
    .locals 6
    .param p1, "originalOutputFrameCount"    # I

    .line 498
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    sub-int/2addr v0, p1

    .line 499
    .local v0, "frameCount":I
    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->pitchBuffer:[S

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    invoke-direct {p0, v1, v2, v0}, Landroidx/media3/common/audio/Sonic;->ensureSpaceForAdditionalFrames([SII)[S

    move-result-object v1

    iput-object v1, p0, Landroidx/media3/common/audio/Sonic;->pitchBuffer:[S

    .line 500
    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v2, v2, p1

    iget-object v3, p0, Landroidx/media3/common/audio/Sonic;->pitchBuffer:[S

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    iget v5, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v4, v4, v5

    iget v5, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v5, v5, v0

    invoke-static {v1, v2, v3, v4, v5}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 506
    iput p1, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 507
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    add-int/2addr v1, v0

    iput v1, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    .line 508
    return-void
.end method

.method private static overlapAdd(II[SI[SI[SI)V
    .locals 7
    .param p0, "frameCount"    # I
    .param p1, "channelCount"    # I
    .param p2, "out"    # [S
    .param p3, "outPosition"    # I
    .param p4, "rampDown"    # [S
    .param p5, "rampDownPosition"    # I
    .param p6, "rampUp"    # [S
    .param p7, "rampUpPosition"    # I

    .line 685
    const/4 v0, 0x0

    .local v0, "i":I
    :goto_0
    if-ge v0, p1, :cond_1

    .line 686
    mul-int v1, p3, p1

    add-int/2addr v1, v0

    .line 687
    .local v1, "o":I
    mul-int v2, p7, p1

    add-int/2addr v2, v0

    .line 688
    .local v2, "u":I
    mul-int v3, p5, p1

    add-int/2addr v3, v0

    .line 689
    .local v3, "d":I
    const/4 v4, 0x0

    .local v4, "t":I
    :goto_1
    if-ge v4, p0, :cond_0

    .line 690
    aget-short v5, p4, v3

    sub-int v6, p0, v4

    mul-int v5, v5, v6

    aget-short v6, p6, v2

    mul-int v6, v6, v4

    add-int/2addr v5, v6

    div-int/2addr v5, p0

    int-to-short v5, v5

    aput-short v5, p2, v1

    .line 691
    add-int/2addr v1, p1

    .line 692
    add-int/2addr v3, p1

    .line 693
    add-int/2addr v2, p1

    .line 689
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 685
    .end local v1    # "o":I
    .end local v2    # "u":I
    .end local v3    # "d":I
    .end local v4    # "t":I
    :cond_0
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 696
    .end local v0    # "i":I
    :cond_1
    return-void
.end method

.method private previousPeriodBetter(II)Z
    .locals 3
    .param p1, "minDiff"    # I
    .param p2, "maxDiff"    # I

    .line 442
    const/4 v0, 0x0

    if-eqz p1, :cond_3

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->prevPeriod:I

    if-nez v1, :cond_0

    goto :goto_0

    .line 445
    :cond_0
    mul-int/lit8 v1, p1, 0x3

    if-le p2, v1, :cond_1

    .line 447
    return v0

    .line 449
    :cond_1
    mul-int/lit8 v1, p1, 0x2

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->prevMinDiff:I

    mul-int/lit8 v2, v2, 0x3

    if-gt v1, v2, :cond_2

    .line 451
    return v0

    .line 453
    :cond_2
    const/4 v0, 0x1

    return v0

    .line 443
    :cond_3
    :goto_0
    return v0
.end method

.method private processStreamInput()V
    .locals 7

    .line 662
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 663
    .local v0, "originalOutputFrameCount":I
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->speed:F

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->pitch:F

    div-float/2addr v1, v2

    float-to-double v1, v1

    .line 664
    .local v1, "s":D
    iget v3, p0, Landroidx/media3/common/audio/Sonic;->rate:F

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->pitch:F

    mul-float v3, v3, v4

    .line 665
    .local v3, "r":F
    const-wide v4, 0x3ff0000a80000000L    # 1.0000100135803223

    cmpl-double v6, v1, v4

    if-gtz v6, :cond_1

    const-wide v4, 0x3fefffeb00000000L    # 0.9999899864196777

    cmpg-double v6, v1, v4

    if-gez v6, :cond_0

    goto :goto_0

    .line 668
    :cond_0
    iget-object v4, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    iget v5, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    const/4 v6, 0x0

    invoke-direct {p0, v4, v6, v5}, Landroidx/media3/common/audio/Sonic;->copyToOutput([SII)V

    .line 669
    iput v6, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    goto :goto_1

    .line 666
    :cond_1
    :goto_0
    invoke-direct {p0, v1, v2}, Landroidx/media3/common/audio/Sonic;->changeSpeed(D)V

    .line 671
    :goto_1
    const/high16 v4, 0x3f800000    # 1.0f

    cmpl-float v4, v3, v4

    if-eqz v4, :cond_2

    .line 672
    invoke-direct {p0, v3, v0}, Landroidx/media3/common/audio/Sonic;->adjustRate(FI)V

    .line 674
    :cond_2
    return-void
.end method

.method private removePitchFrames(I)V
    .locals 5
    .param p1, "frameCount"    # I

    .line 511
    if-nez p1, :cond_0

    .line 512
    return-void

    .line 514
    :cond_0
    iget-object v0, p0, Landroidx/media3/common/audio/Sonic;->pitchBuffer:[S

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v1, v1, p1

    iget-object v2, p0, Landroidx/media3/common/audio/Sonic;->pitchBuffer:[S

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    sub-int/2addr v3, p1

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v3, v3, v4

    const/4 v4, 0x0

    invoke-static {v0, v1, v2, v4, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 520
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    sub-int/2addr v0, p1

    iput v0, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    .line 521
    return-void
.end method

.method private removeProcessedInputFrames(I)V
    .locals 6
    .param p1, "positionFrames"    # I

    .line 365
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    sub-int/2addr v0, p1

    .line 366
    .local v0, "remainingFrames":I
    iget-object v1, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v2, v2, p1

    iget-object v3, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v4, v4, v0

    const/4 v5, 0x0

    invoke-static {v1, v2, v3, v5, v4}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 368
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    .line 369
    return-void
.end method

.method private skipPitchPeriod([SIDI)I
    .locals 19
    .param p1, "samples"    # [S
    .param p2, "position"    # I
    .param p3, "speed"    # D
    .param p5, "period"    # I

    .line 579
    move-object/from16 v0, p0

    move/from16 v1, p5

    const-wide/high16 v2, 0x3ff0000000000000L    # 1.0

    const-wide/high16 v4, 0x4000000000000000L    # 2.0

    cmpl-double v6, p3, v4

    .line 585
    iget-wide v7, v0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    .line 579
    if-ltz v6, :cond_0

    .line 580
    int-to-double v4, v1

    sub-double v2, p3, v2

    div-double/2addr v4, v2

    add-double/2addr v4, v7

    .line 581
    .local v4, "expectedFrameCount":D
    invoke-static {v4, v5}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int v3, v2

    .line 582
    .local v3, "newFrameCount":I
    int-to-double v6, v3

    sub-double v6, v4, v6

    iput-wide v6, v0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    .line 583
    .end local v4    # "expectedFrameCount":D
    move v11, v3

    goto :goto_0

    .line 584
    .end local v3    # "newFrameCount":I
    :cond_0
    move/from16 v6, p5

    .line 585
    .local v6, "newFrameCount":I
    int-to-double v9, v1

    sub-double v4, v4, p3

    mul-double v9, v9, v4

    sub-double v2, p3, v2

    div-double/2addr v9, v2

    add-double/2addr v9, v7

    .line 587
    .local v9, "expectedInputToCopy":D
    invoke-static {v9, v10}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int v3, v2

    iput v3, v0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    .line 588
    iget v2, v0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    int-to-double v2, v2

    sub-double v2, v9, v2

    iput-wide v2, v0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    move v11, v6

    .line 590
    .end local v6    # "newFrameCount":I
    .end local v9    # "expectedInputToCopy":D
    .local v11, "newFrameCount":I
    :goto_0
    iget-object v2, v0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v3, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    invoke-direct {v0, v2, v3, v11}, Landroidx/media3/common/audio/Sonic;->ensureSpaceForAdditionalFrames([SII)[S

    move-result-object v2

    iput-object v2, v0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    .line 591
    iget v12, v0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    iget-object v13, v0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v14, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    add-int v18, p2, v1

    move-object/from16 v17, p1

    move-object/from16 v15, p1

    move/from16 v16, p2

    invoke-static/range {v11 .. v18}, Landroidx/media3/common/audio/Sonic;->overlapAdd(II[SI[SI[SI)V

    .line 600
    iget v2, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    add-int/2addr v2, v11

    iput v2, v0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 601
    return v11
.end method


# virtual methods
.method public flush()V
    .locals 2

    .line 322
    const/4 v0, 0x0

    iput v0, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    .line 323
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 324
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    .line 325
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->oldRatePosition:I

    .line 326
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->newRatePosition:I

    .line 327
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    .line 328
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->prevPeriod:I

    .line 329
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->prevMinDiff:I

    .line 330
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->minDiff:I

    .line 331
    iput v0, p0, Landroidx/media3/common/audio/Sonic;->maxDiff:I

    .line 332
    const-wide/16 v0, 0x0

    iput-wide v0, p0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    .line 333
    return-void
.end method

.method public getOutput(Ljava/nio/ShortBuffer;)V
    .locals 7
    .param p1, "buffer"    # Ljava/nio/ShortBuffer;

    .line 261
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    const/4 v1, 0x0

    if-ltz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    invoke-static {v0}, Landroidx/media3/common/util/Assertions;->checkState(Z)V

    .line 262
    invoke-virtual {p1}, Ljava/nio/ShortBuffer;->remaining()I

    move-result v0

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    div-int/2addr v0, v2

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    invoke-static {v0, v2}, Ljava/lang/Math;->min(II)I

    move-result v0

    .line 263
    .local v0, "framesToRead":I
    iget-object v2, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v3, v3, v0

    invoke-virtual {p1, v2, v1, v3}, Ljava/nio/ShortBuffer;->put([SII)Ljava/nio/ShortBuffer;

    .line 264
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    sub-int/2addr v2, v0

    iput v2, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 265
    iget-object v2, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v3, v3, v0

    iget-object v4, p0, Landroidx/media3/common/audio/Sonic;->outputBuffer:[S

    iget v5, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    iget v6, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v5, v5, v6

    invoke-static {v2, v3, v4, v1, v5}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 271
    return-void
.end method

.method public getOutputSize()I
    .locals 2

    .line 337
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    if-ltz v0, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    invoke-static {v0}, Landroidx/media3/common/util/Assertions;->checkState(Z)V

    .line 338
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v0, v0, v1

    mul-int/lit8 v0, v0, 0x2

    return v0
.end method

.method public getPendingInputBytes()I
    .locals 2

    .line 236
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v0, v0, v1

    mul-int/lit8 v0, v0, 0x2

    return v0
.end method

.method public queueEndOfStream()V
    .locals 11

    .line 278
    iget v0, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    .line 279
    .local v0, "remainingFrameCount":I
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->speed:F

    iget v2, p0, Landroidx/media3/common/audio/Sonic;->pitch:F

    div-float/2addr v1, v2

    float-to-double v1, v1

    .line 280
    .local v1, "s":D
    iget v3, p0, Landroidx/media3/common/audio/Sonic;->rate:F

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->pitch:F

    mul-float v3, v3, v4

    float-to-double v3, v3

    .line 284
    .local v3, "r":D
    iget v5, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    sub-int v5, v0, v5

    .line 289
    .local v5, "adjustedRemainingFrames":I
    iget v6, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    int-to-double v7, v5

    div-double/2addr v7, v1

    iget v9, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    int-to-double v9, v9

    add-double/2addr v7, v9

    iget-wide v9, p0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    add-double/2addr v7, v9

    iget v9, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    int-to-double v9, v9

    add-double/2addr v7, v9

    div-double/2addr v7, v3

    const-wide/high16 v9, 0x3fe0000000000000L    # 0.5

    add-double/2addr v7, v9

    double-to-int v7, v7

    add-int/2addr v6, v7

    .line 298
    .local v6, "expectedOutputFrames":I
    const-wide/16 v7, 0x0

    iput-wide v7, p0, Landroidx/media3/common/audio/Sonic;->accumulatedSpeedAdjustmentError:D

    .line 301
    iget-object v7, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    iget v8, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    iget v9, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    mul-int/lit8 v9, v9, 0x2

    add-int/2addr v9, v0

    .line 302
    invoke-direct {p0, v7, v8, v9}, Landroidx/media3/common/audio/Sonic;->ensureSpaceForAdditionalFrames([SII)[S

    move-result-object v7

    iput-object v7, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    .line 304
    const/4 v7, 0x0

    .local v7, "xSample":I
    :goto_0
    iget v8, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    mul-int/lit8 v8, v8, 0x2

    iget v9, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v8, v8, v9

    const/4 v9, 0x0

    if-ge v7, v8, :cond_0

    .line 305
    iget-object v8, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    iget v10, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v10, v10, v0

    add-int/2addr v10, v7

    aput-short v9, v8, v10

    .line 304
    add-int/lit8 v7, v7, 0x1

    goto :goto_0

    .line 307
    .end local v7    # "xSample":I
    :cond_0
    iget v7, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    iget v8, p0, Landroidx/media3/common/audio/Sonic;->maxRequiredFrameCount:I

    mul-int/lit8 v8, v8, 0x2

    add-int/2addr v7, v8

    iput v7, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    .line 308
    invoke-direct {p0}, Landroidx/media3/common/audio/Sonic;->processStreamInput()V

    .line 310
    iget v7, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    if-le v7, v6, :cond_1

    .line 312
    invoke-static {v6, v9}, Ljava/lang/Math;->max(II)I

    move-result v7

    iput v7, p0, Landroidx/media3/common/audio/Sonic;->outputFrameCount:I

    .line 315
    :cond_1
    iput v9, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    .line 316
    iput v9, p0, Landroidx/media3/common/audio/Sonic;->remainingInputToCopyFrameCount:I

    .line 317
    iput v9, p0, Landroidx/media3/common/audio/Sonic;->pitchFrameCount:I

    .line 318
    return-void
.end method

.method public queueInput(Ljava/nio/ShortBuffer;)V
    .locals 5
    .param p1, "buffer"    # Ljava/nio/ShortBuffer;

    .line 246
    invoke-virtual {p1}, Ljava/nio/ShortBuffer;->remaining()I

    move-result v0

    iget v1, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    div-int/2addr v0, v1

    .line 247
    .local v0, "framesToWrite":I
    iget v1, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v1, v1, v0

    mul-int/lit8 v1, v1, 0x2

    .line 248
    .local v1, "bytesToWrite":I
    iget-object v2, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    invoke-direct {p0, v2, v3, v0}, Landroidx/media3/common/audio/Sonic;->ensureSpaceForAdditionalFrames([SII)[S

    move-result-object v2

    iput-object v2, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    .line 249
    iget-object v2, p0, Landroidx/media3/common/audio/Sonic;->inputBuffer:[S

    iget v3, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    iget v4, p0, Landroidx/media3/common/audio/Sonic;->channelCount:I

    mul-int v3, v3, v4

    div-int/lit8 v4, v1, 0x2

    invoke-virtual {p1, v2, v3, v4}, Ljava/nio/ShortBuffer;->get([SII)Ljava/nio/ShortBuffer;

    .line 250
    iget v2, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    add-int/2addr v2, v0

    iput v2, p0, Landroidx/media3/common/audio/Sonic;->inputFrameCount:I

    .line 251
    invoke-direct {p0}, Landroidx/media3/common/audio/Sonic;->processStreamInput()V

    .line 252
    return-void
.end method
