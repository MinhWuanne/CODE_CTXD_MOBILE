.class final Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;
.super Ljava/lang/Object;
.source "VobsubParser.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Landroidx/media3/extractor/text/vobsub/VobsubParser;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "CueBuilder"
.end annotation

.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;
    }
.end annotation


# static fields
.field private static final CMD_ALPHA:I = 0x4

.field private static final CMD_AREA:I = 0x5

.field private static final CMD_COLORS:I = 0x3

.field private static final CMD_END:I = 0xff

.field private static final CMD_FORCE_START:I = 0x0

.field private static final CMD_OFFSETS:I = 0x6

.field private static final CMD_START:I = 0x1

.field private static final CMD_STOP:I = 0x2


# instance fields
.field private boundingBox:Landroid/graphics/Rect;

.field private final colors:[I

.field private dataOffset0:I

.field private dataOffset1:I

.field private hasColors:Z

.field private hasPlane:Z

.field private palette:[I

.field private planeHeight:I

.field private planeWidth:I


# direct methods
.method public constructor <init>()V
    .locals 1

    .line 129
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 130
    const/4 v0, 0x4

    new-array v0, v0, [I

    iput-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    .line 131
    const/4 v0, -0x1

    iput v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset0:I

    .line 132
    iput v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset1:I

    .line 133
    return-void
.end method

.method private static getColor([II)I
    .locals 1
    .param p0, "palette"    # [I
    .param p1, "index"    # I

    .line 234
    if-ltz p1, :cond_0

    array-length v0, p0

    if-ge p1, v0, :cond_0

    aget v0, p0, p1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    aget v0, p0, v0

    :goto_0
    return v0
.end method

.method private static parseColor(Ljava/lang/String;)I
    .locals 2
    .param p0, "value"    # Ljava/lang/String;

    .line 164
    const/16 v0, 0x10

    :try_start_0
    invoke-static {p0, v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;I)I

    move-result v0
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    return v0

    .line 165
    :catch_0
    move-exception v0

    .line 166
    .local v0, "e":Ljava/lang/RuntimeException;
    const/4 v1, 0x0

    return v1
.end method

.method private parseControl([ILandroidx/media3/common/util/ParsableByteArray;I)V
    .locals 1
    .param p1, "palette"    # [I
    .param p2, "buffer"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p3, "end"    # I

    .line 182
    nop

    :cond_0
    :goto_0
    invoke-virtual {p2}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    if-ge v0, p3, :cond_1

    invoke-virtual {p2}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v0

    if-lez v0, :cond_1

    .line 183
    invoke-virtual {p2}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v0

    packed-switch v0, :pswitch_data_0

    .line 211
    return-void

    .line 200
    :pswitch_0
    invoke-direct {p0, p2}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseControlOffsets(Landroidx/media3/common/util/ParsableByteArray;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 201
    return-void

    .line 195
    :pswitch_1
    invoke-direct {p0, p2}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseControlArea(Landroidx/media3/common/util/ParsableByteArray;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 196
    return-void

    .line 190
    :pswitch_2
    invoke-direct {p0, p2}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseControlAlpha(Landroidx/media3/common/util/ParsableByteArray;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 191
    return-void

    .line 185
    :pswitch_3
    invoke-direct {p0, p1, p2}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseControlColors([ILandroidx/media3/common/util/ParsableByteArray;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 186
    return-void

    .line 208
    :pswitch_4
    goto :goto_0

    .line 214
    :cond_1
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_4
        :pswitch_4
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private parseControlAlpha(Landroidx/media3/common/util/ParsableByteArray;)Z
    .locals 8
    .param p1, "buffer"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 239
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v0

    const/4 v1, 0x0

    const/4 v2, 0x2

    if-lt v0, v2, :cond_1

    iget-boolean v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->hasColors:Z

    if-nez v0, :cond_0

    goto :goto_0

    .line 243
    :cond_0
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v0

    .line 244
    .local v0, "byte0":I
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v3

    .line 246
    .local v3, "byte1":I
    iget-object v4, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    iget-object v5, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    const/4 v6, 0x3

    aget v5, v5, v6

    shr-int/lit8 v7, v0, 0x4

    invoke-static {v5, v7}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->setAlpha(II)I

    move-result v5

    aput v5, v4, v6

    .line 247
    iget-object v4, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    iget-object v5, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    aget v5, v5, v2

    and-int/lit8 v6, v0, 0xf

    invoke-static {v5, v6}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->setAlpha(II)I

    move-result v5

    aput v5, v4, v2

    .line 248
    iget-object v2, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    iget-object v4, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    const/4 v5, 0x1

    aget v4, v4, v5

    shr-int/lit8 v6, v3, 0x4

    invoke-static {v4, v6}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->setAlpha(II)I

    move-result v4

    aput v4, v2, v5

    .line 249
    iget-object v2, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    iget-object v4, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    aget v4, v4, v1

    and-int/lit8 v6, v3, 0xf

    invoke-static {v4, v6}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->setAlpha(II)I

    move-result v4

    aput v4, v2, v1

    .line 251
    return v5

    .line 240
    .end local v0    # "byte0":I
    .end local v3    # "byte1":I
    :cond_1
    :goto_0
    return v1
.end method

.method private parseControlArea(Landroidx/media3/common/util/ParsableByteArray;)Z
    .locals 13
    .param p1, "buffer"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 259
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v0

    const/4 v1, 0x6

    if-ge v0, v1, :cond_0

    .line 260
    const/4 v0, 0x0

    return v0

    .line 263
    :cond_0
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v0

    .line 264
    .local v0, "byte0":I
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v1

    .line 265
    .local v1, "byte1":I
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v2

    .line 267
    .local v2, "byte2":I
    shl-int/lit8 v3, v0, 0x4

    shr-int/lit8 v4, v1, 0x4

    or-int/2addr v3, v4

    .line 268
    .local v3, "left":I
    and-int/lit8 v4, v1, 0xf

    shl-int/lit8 v4, v4, 0x8

    or-int/2addr v4, v2

    .line 270
    .local v4, "right":I
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v5

    .line 271
    .local v5, "byte3":I
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v6

    .line 272
    .local v6, "byte4":I
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v7

    .line 274
    .local v7, "byte5":I
    shl-int/lit8 v8, v5, 0x4

    shr-int/lit8 v9, v6, 0x4

    or-int/2addr v8, v9

    .line 275
    .local v8, "top":I
    and-int/lit8 v9, v6, 0xf

    shl-int/lit8 v9, v9, 0x8

    or-int/2addr v9, v7

    .line 277
    .local v9, "bottom":I
    new-instance v10, Landroid/graphics/Rect;

    add-int/lit8 v11, v4, 0x1

    add-int/lit8 v12, v9, 0x1

    invoke-direct {v10, v3, v8, v11, v12}, Landroid/graphics/Rect;-><init>(IIII)V

    iput-object v10, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->boundingBox:Landroid/graphics/Rect;

    .line 279
    const/4 v10, 0x1

    return v10
.end method

.method private parseControlColors([ILandroidx/media3/common/util/ParsableByteArray;)Z
    .locals 7
    .param p1, "palette"    # [I
    .param p2, "buffer"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 217
    invoke-virtual {p2}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v0

    const/4 v1, 0x0

    const/4 v2, 0x2

    if-ge v0, v2, :cond_0

    .line 218
    return v1

    .line 221
    :cond_0
    invoke-virtual {p2}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v0

    .line 222
    .local v0, "byte0":I
    invoke-virtual {p2}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v3

    .line 224
    .local v3, "byte1":I
    iget-object v4, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    shr-int/lit8 v5, v0, 0x4

    invoke-static {p1, v5}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->getColor([II)I

    move-result v5

    const/4 v6, 0x3

    aput v5, v4, v6

    .line 225
    iget-object v4, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    and-int/lit8 v5, v0, 0xf

    invoke-static {p1, v5}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->getColor([II)I

    move-result v5

    aput v5, v4, v2

    .line 226
    iget-object v2, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    shr-int/lit8 v4, v3, 0x4

    invoke-static {p1, v4}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->getColor([II)I

    move-result v4

    const/4 v5, 0x1

    aput v4, v2, v5

    .line 227
    iget-object v2, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    and-int/lit8 v4, v3, 0xf

    invoke-static {p1, v4}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->getColor([II)I

    move-result v4

    aput v4, v2, v1

    .line 228
    iput-boolean v5, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->hasColors:Z

    .line 230
    return v5
.end method

.method private parseControlOffsets(Landroidx/media3/common/util/ParsableByteArray;)Z
    .locals 2
    .param p1, "buffer"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 283
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v0

    const/4 v1, 0x4

    if-ge v0, v1, :cond_0

    .line 284
    const/4 v0, 0x0

    return v0

    .line 287
    :cond_0
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v0

    iput v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset0:I

    .line 288
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v0

    iput v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset1:I

    .line 290
    const/4 v0, 0x1

    return v0
.end method

.method private parseRleData(Landroidx/media3/common/util/ParsableBitArray;ZLandroid/graphics/Rect;[I)V
    .locals 10
    .param p1, "bitBuffer"    # Landroidx/media3/common/util/ParsableBitArray;
    .param p2, "evenInterlace"    # Z
    .param p3, "boundingBox"    # Landroid/graphics/Rect;
    .param p4, "bitmapData"    # [I

    .line 342
    invoke-virtual {p3}, Landroid/graphics/Rect;->width()I

    move-result v0

    .line 343
    .local v0, "width":I
    invoke-virtual {p3}, Landroid/graphics/Rect;->height()I

    move-result v1

    .line 344
    .local v1, "height":I
    const/4 v2, 0x0

    .line 345
    .local v2, "x":I
    xor-int/lit8 v3, p2, 0x1

    .line 346
    .local v3, "y":I
    mul-int v4, v3, v0

    .line 347
    .local v4, "outIndex":I
    new-instance v5, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;

    const/4 v6, 0x0

    invoke-direct {v5, v6}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;-><init>(Landroidx/media3/extractor/text/vobsub/VobsubParser$1;)V

    .line 350
    .local v5, "run":Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;
    :goto_0
    invoke-static {p1, v0, v5}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseRun(Landroidx/media3/common/util/ParsableBitArray;ILandroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;)V

    .line 352
    iget v6, v5, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;->length:I

    sub-int v7, v0, v2

    invoke-static {v6, v7}, Ljava/lang/Math;->min(II)I

    move-result v6

    .line 353
    .local v6, "length":I
    if-lez v6, :cond_0

    .line 354
    add-int v7, v4, v6

    iget-object v8, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->colors:[I

    iget v9, v5, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;->colorIndex:I

    aget v8, v8, v9

    invoke-static {p4, v4, v7, v8}, Ljava/util/Arrays;->fill([IIII)V

    .line 355
    add-int/2addr v4, v6

    .line 356
    add-int/2addr v2, v6

    .line 358
    :cond_0
    if-lt v2, v0, :cond_2

    .line 359
    add-int/lit8 v3, v3, 0x2

    .line 360
    if-lt v3, v1, :cond_1

    .line 361
    nop

    .line 368
    .end local v6    # "length":I
    return-void

    .line 363
    .restart local v6    # "length":I
    :cond_1
    const/4 v2, 0x0

    .line 364
    mul-int v4, v3, v0

    .line 365
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableBitArray;->byteAlign()V

    .line 367
    .end local v6    # "length":I
    :cond_2
    goto :goto_0
.end method

.method private static parseRun(Landroidx/media3/common/util/ParsableBitArray;ILandroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;)V
    .locals 4
    .param p0, "bitBuffer"    # Landroidx/media3/common/util/ParsableBitArray;
    .param p1, "width"    # I
    .param p2, "output"    # Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;

    .line 371
    const/4 v0, 0x0

    .line 372
    .local v0, "value":I
    const/4 v1, 0x1

    .line 374
    .local v1, "test":I
    :goto_0
    const/4 v2, 0x4

    if-ge v0, v1, :cond_1

    const/16 v3, 0x40

    if-gt v1, v3, :cond_1

    .line 375
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableBitArray;->bitsLeft()I

    move-result v3

    if-ge v3, v2, :cond_0

    .line 376
    const/4 v2, -0x1

    iput v2, p2, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;->colorIndex:I

    .line 377
    const/4 v2, 0x0

    iput v2, p2, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;->length:I

    .line 378
    return-void

    .line 380
    :cond_0
    shl-int/lit8 v3, v0, 0x4

    invoke-virtual {p0, v2}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v2

    or-int v0, v3, v2

    .line 381
    shl-int/lit8 v1, v1, 0x2

    goto :goto_0

    .line 383
    :cond_1
    and-int/lit8 v3, v0, 0x3

    iput v3, p2, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;->colorIndex:I

    .line 384
    if-ge v0, v2, :cond_2

    move v2, p1

    goto :goto_1

    :cond_2
    shr-int/lit8 v2, v0, 0x2

    :goto_1
    iput v2, p2, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder$Run;->length:I

    .line 385
    return-void
.end method

.method private static setAlpha(II)I
    .locals 2
    .param p0, "color"    # I
    .param p1, "alpha"    # I

    .line 255
    const v0, 0xffffff

    and-int/2addr v0, p0

    mul-int/lit8 v1, p1, 0x11

    shl-int/lit8 v1, v1, 0x18

    or-int/2addr v0, v1

    return v0
.end method


# virtual methods
.method public build(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/text/Cue;
    .locals 8
    .param p1, "buffer"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 295
    iget-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->palette:[I

    if-eqz v0, :cond_1

    iget-boolean v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->hasPlane:Z

    if-eqz v0, :cond_1

    iget-boolean v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->hasColors:Z

    if-eqz v0, :cond_1

    iget-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->boundingBox:Landroid/graphics/Rect;

    if-eqz v0, :cond_1

    iget v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset0:I

    const/4 v1, -0x1

    if-eq v0, v1, :cond_1

    iget v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset1:I

    if-eq v0, v1, :cond_1

    iget-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->boundingBox:Landroid/graphics/Rect;

    .line 301
    invoke-virtual {v0}, Landroid/graphics/Rect;->width()I

    move-result v0

    const/4 v1, 0x2

    if-lt v0, v1, :cond_1

    iget-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->boundingBox:Landroid/graphics/Rect;

    .line 302
    invoke-virtual {v0}, Landroid/graphics/Rect;->height()I

    move-result v0

    if-ge v0, v1, :cond_0

    goto/16 :goto_0

    .line 305
    :cond_0
    iget-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->boundingBox:Landroid/graphics/Rect;

    .line 306
    .local v0, "boundingBox":Landroid/graphics/Rect;
    invoke-virtual {v0}, Landroid/graphics/Rect;->width()I

    move-result v1

    invoke-virtual {v0}, Landroid/graphics/Rect;->height()I

    move-result v2

    mul-int v1, v1, v2

    new-array v1, v1, [I

    .line 307
    .local v1, "bitmapData":[I
    new-instance v2, Landroidx/media3/common/util/ParsableBitArray;

    invoke-direct {v2}, Landroidx/media3/common/util/ParsableBitArray;-><init>()V

    .line 309
    .local v2, "bitBuffer":Landroidx/media3/common/util/ParsableBitArray;
    iget v3, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset0:I

    invoke-virtual {p1, v3}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 310
    invoke-virtual {v2, p1}, Landroidx/media3/common/util/ParsableBitArray;->reset(Landroidx/media3/common/util/ParsableByteArray;)V

    .line 311
    const/4 v3, 0x1

    invoke-direct {p0, v2, v3, v0, v1}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseRleData(Landroidx/media3/common/util/ParsableBitArray;ZLandroid/graphics/Rect;[I)V

    .line 312
    iget v3, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset1:I

    invoke-virtual {p1, v3}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 313
    invoke-virtual {v2, p1}, Landroidx/media3/common/util/ParsableBitArray;->reset(Landroidx/media3/common/util/ParsableByteArray;)V

    .line 314
    const/4 v3, 0x0

    invoke-direct {p0, v2, v3, v0, v1}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseRleData(Landroidx/media3/common/util/ParsableBitArray;ZLandroid/graphics/Rect;[I)V

    .line 316
    nop

    .line 318
    invoke-virtual {v0}, Landroid/graphics/Rect;->width()I

    move-result v4

    invoke-virtual {v0}, Landroid/graphics/Rect;->height()I

    move-result v5

    sget-object v6, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    .line 317
    invoke-static {v1, v4, v5, v6}, Landroid/graphics/Bitmap;->createBitmap([IIILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object v4

    .line 320
    .local v4, "bitmap":Landroid/graphics/Bitmap;
    new-instance v5, Landroidx/media3/common/text/Cue$Builder;

    invoke-direct {v5}, Landroidx/media3/common/text/Cue$Builder;-><init>()V

    .line 321
    invoke-virtual {v5, v4}, Landroidx/media3/common/text/Cue$Builder;->setBitmap(Landroid/graphics/Bitmap;)Landroidx/media3/common/text/Cue$Builder;

    move-result-object v5

    iget v6, v0, Landroid/graphics/Rect;->left:I

    int-to-float v6, v6

    iget v7, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->planeWidth:I

    int-to-float v7, v7

    div-float/2addr v6, v7

    .line 322
    invoke-virtual {v5, v6}, Landroidx/media3/common/text/Cue$Builder;->setPosition(F)Landroidx/media3/common/text/Cue$Builder;

    move-result-object v5

    .line 323
    invoke-virtual {v5, v3}, Landroidx/media3/common/text/Cue$Builder;->setPositionAnchor(I)Landroidx/media3/common/text/Cue$Builder;

    move-result-object v5

    iget v6, v0, Landroid/graphics/Rect;->top:I

    int-to-float v6, v6

    iget v7, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->planeHeight:I

    int-to-float v7, v7

    div-float/2addr v6, v7

    .line 324
    invoke-virtual {v5, v6, v3}, Landroidx/media3/common/text/Cue$Builder;->setLine(FI)Landroidx/media3/common/text/Cue$Builder;

    move-result-object v5

    .line 325
    invoke-virtual {v5, v3}, Landroidx/media3/common/text/Cue$Builder;->setLineAnchor(I)Landroidx/media3/common/text/Cue$Builder;

    move-result-object v3

    .line 326
    invoke-virtual {v0}, Landroid/graphics/Rect;->width()I

    move-result v5

    int-to-float v5, v5

    iget v6, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->planeWidth:I

    int-to-float v6, v6

    div-float/2addr v5, v6

    invoke-virtual {v3, v5}, Landroidx/media3/common/text/Cue$Builder;->setSize(F)Landroidx/media3/common/text/Cue$Builder;

    move-result-object v3

    .line 327
    invoke-virtual {v0}, Landroid/graphics/Rect;->height()I

    move-result v5

    int-to-float v5, v5

    iget v6, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->planeHeight:I

    int-to-float v6, v6

    div-float/2addr v5, v6

    invoke-virtual {v3, v5}, Landroidx/media3/common/text/Cue$Builder;->setBitmapHeight(F)Landroidx/media3/common/text/Cue$Builder;

    move-result-object v3

    .line 328
    invoke-virtual {v3}, Landroidx/media3/common/text/Cue$Builder;->build()Landroidx/media3/common/text/Cue;

    move-result-object v3

    .line 320
    return-object v3

    .line 303
    .end local v0    # "boundingBox":Landroid/graphics/Rect;
    .end local v1    # "bitmapData":[I
    .end local v2    # "bitBuffer":Landroidx/media3/common/util/ParsableBitArray;
    .end local v4    # "bitmap":Landroid/graphics/Bitmap;
    :cond_1
    :goto_0
    const/4 v0, 0x0

    return-object v0
.end method

.method public parseIdx(Ljava/lang/String;)V
    .locals 9
    .param p1, "idx"    # Ljava/lang/String;

    .line 136
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    const-string v1, "\\r?\\n"

    invoke-static {v0, v1}, Landroidx/media3/common/util/Util;->split(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    array-length v1, v0

    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v1, :cond_4

    aget-object v4, v0, v3

    .line 137
    .local v4, "line":Ljava/lang/String;
    const-string v5, "palette: "

    invoke-virtual {v4, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_1

    .line 138
    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    const-string v6, ","

    invoke-static {v5, v6}, Landroidx/media3/common/util/Util;->split(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v5

    .line 139
    .local v5, "values":[Ljava/lang/String;
    array-length v6, v5

    new-array v6, v6, [I

    iput-object v6, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->palette:[I

    .line 141
    const/4 v6, 0x0

    .local v6, "i":I
    :goto_1
    array-length v7, v5

    if-ge v6, v7, :cond_0

    .line 142
    iget-object v7, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->palette:[I

    aget-object v8, v5, v6

    invoke-virtual {v8}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v8

    invoke-static {v8}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseColor(Ljava/lang/String;)I

    move-result v8

    aput v8, v7, v6

    .line 141
    add-int/lit8 v6, v6, 0x1

    goto :goto_1

    .end local v5    # "values":[Ljava/lang/String;
    .end local v6    # "i":I
    :cond_0
    goto :goto_2

    .line 144
    :cond_1
    const-string/jumbo v5, "size: "

    invoke-virtual {v4, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_2

    .line 147
    invoke-virtual {v5}, Ljava/lang/String;->length()I

    move-result v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    const-string/jumbo v6, "x"

    invoke-static {v5, v6}, Landroidx/media3/common/util/Util;->split(Ljava/lang/String;Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v5

    .line 149
    .local v5, "sizes":[Ljava/lang/String;
    array-length v6, v5

    const/4 v7, 0x2

    if-ne v6, v7, :cond_3

    .line 151
    :try_start_0
    aget-object v6, v5, v2

    invoke-static {v6}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v6

    iput v6, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->planeWidth:I

    .line 152
    const/4 v6, 0x1

    aget-object v7, v5, v6

    invoke-static {v7}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v7

    iput v7, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->planeHeight:I

    .line 153
    iput-boolean v6, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->hasPlane:Z
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 156
    goto :goto_3

    .line 154
    :catch_0
    move-exception v6

    .line 155
    .local v6, "e":Ljava/lang/RuntimeException;
    const-string v7, "VobsubParser"

    const-string v8, "Parsing IDX failed"

    invoke-static {v7, v8, v6}, Landroidx/media3/common/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)V

    goto :goto_3

    .line 144
    .end local v5    # "sizes":[Ljava/lang/String;
    .end local v6    # "e":Ljava/lang/RuntimeException;
    :cond_2
    :goto_2
    nop

    .line 136
    .end local v4    # "line":Ljava/lang/String;
    :cond_3
    :goto_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 160
    :cond_4
    return-void
.end method

.method public parseSpu(Landroidx/media3/common/util/ParsableByteArray;)V
    .locals 2
    .param p1, "buffer"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 171
    iget-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->palette:[I

    if-eqz v0, :cond_1

    iget-boolean v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->hasPlane:Z

    if-nez v0, :cond_0

    goto :goto_0

    .line 175
    :cond_0
    iget-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->palette:[I

    .line 176
    .local v0, "palette":[I
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v1

    add-int/lit8 v1, v1, -0x2

    invoke-virtual {p1, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 177
    invoke-virtual {p1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v1

    .line 178
    .local v1, "end":I
    invoke-direct {p0, v0, p1, v1}, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->parseControl([ILandroidx/media3/common/util/ParsableByteArray;I)V

    .line 179
    return-void

    .line 173
    .end local v0    # "palette":[I
    .end local v1    # "end":I
    :cond_1
    :goto_0
    return-void
.end method

.method public reset()V
    .locals 1

    .line 388
    const/4 v0, 0x0

    iput-boolean v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->hasColors:Z

    .line 389
    const/4 v0, 0x0

    iput-object v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->boundingBox:Landroid/graphics/Rect;

    .line 390
    const/4 v0, -0x1

    iput v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset0:I

    .line 391
    iput v0, p0, Landroidx/media3/extractor/text/vobsub/VobsubParser$CueBuilder;->dataOffset1:I

    .line 392
    return-void
.end method
