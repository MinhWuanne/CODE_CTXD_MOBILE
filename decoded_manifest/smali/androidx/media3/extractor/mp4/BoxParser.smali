.class public final Landroidx/media3/extractor/mp4/BoxParser;
.super Ljava/lang/Object;
.source "BoxParser.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Landroidx/media3/extractor/mp4/BoxParser$TkhdData;,
        Landroidx/media3/extractor/mp4/BoxParser$MdhdData;,
        Landroidx/media3/extractor/mp4/BoxParser$StsdData;,
        Landroidx/media3/extractor/mp4/BoxParser$StszSampleSizeBox;,
        Landroidx/media3/extractor/mp4/BoxParser$Stz2SampleSizeBox;,
        Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;,
        Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;,
        Landroidx/media3/extractor/mp4/BoxParser$EsdsData;,
        Landroidx/media3/extractor/mp4/BoxParser$VexuData;,
        Landroidx/media3/extractor/mp4/BoxParser$EyesData;,
        Landroidx/media3/extractor/mp4/BoxParser$StriData;,
        Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    }
.end annotation


# static fields
.field private static final MAX_GAPLESS_TRIM_SIZE_SAMPLES:I = 0x4

.field private static final SAMPLE_RATE_AMR_NB:I = 0x1f40

.field private static final SAMPLE_RATE_AMR_WB:I = 0x3e80

.field private static final TAG:Ljava/lang/String; = "BoxParsers"

.field private static final TYPE_clcp:I = 0x636c6370

.field private static final TYPE_mdta:I = 0x6d647461

.field private static final TYPE_meta:I = 0x6d657461

.field private static final TYPE_nclc:I = 0x6e636c63

.field private static final TYPE_nclx:I = 0x6e636c78

.field private static final TYPE_sbtl:I = 0x7362746c

.field private static final TYPE_soun:I = 0x736f756e

.field private static final TYPE_subp:I = 0x73756270

.field private static final TYPE_subt:I = 0x73756274

.field private static final TYPE_text:I = 0x74657874

.field private static final TYPE_vide:I = 0x76696465

.field private static final opusMagic:[B


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 121
    const-string v0, "OpusHead"

    invoke-static {v0}, Landroidx/media3/common/util/Util;->getUtf8Bytes(Ljava/lang/String;)[B

    move-result-object v0

    sput-object v0, Landroidx/media3/extractor/mp4/BoxParser;->opusMagic:[B

    return-void
.end method

.method private constructor <init>()V
    .locals 0

    .line 2615
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 2617
    return-void
.end method

.method private static allocateHdrStaticInfo()Ljava/nio/ByteBuffer;
    .locals 2

    .line 1902
    const/16 v0, 0x19

    invoke-static {v0}, Ljava/nio/ByteBuffer;->allocate(I)Ljava/nio/ByteBuffer;

    move-result-object v0

    sget-object v1, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v0, v1}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v0

    return-object v0
.end method

.method private static canApplyEditWithGaplessInfo([JJJJ)Z
    .locals 8
    .param p0, "timestamps"    # [J
    .param p1, "duration"    # J
    .param p3, "editStartTime"    # J
    .param p5, "editEndTime"    # J

    .line 2605
    array-length v0, p0

    const/4 v1, 0x1

    sub-int/2addr v0, v1

    .line 2606
    .local v0, "lastIndex":I
    const/4 v2, 0x4

    const/4 v3, 0x0

    invoke-static {v2, v3, v0}, Landroidx/media3/common/util/Util;->constrainValue(III)I

    move-result v4

    .line 2607
    .local v4, "latestDelayIndex":I
    array-length v5, p0

    sub-int/2addr v5, v2

    .line 2608
    invoke-static {v5, v3, v0}, Landroidx/media3/common/util/Util;->constrainValue(III)I

    move-result v2

    .line 2609
    .local v2, "earliestPaddingIndex":I
    aget-wide v5, p0, v3

    cmp-long v7, v5, p3

    if-gtz v7, :cond_0

    aget-wide v5, p0, v4

    cmp-long v7, p3, v5

    if-gez v7, :cond_0

    aget-wide v5, p0, v2

    cmp-long v7, v5, p5

    if-gez v7, :cond_0

    cmp-long v5, p5, p1

    if-gtz v5, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    :goto_0
    return v1
.end method

.method private static findBoxPosition(Landroidx/media3/common/util/ParsableByteArray;III)I
    .locals 6
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "boxType"    # I
    .param p2, "parentBoxPosition"    # I
    .param p3, "parentBoxSize"    # I
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 2330
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    .line 2331
    .local v0, "childAtomPosition":I
    const/4 v1, 0x1

    const/4 v2, 0x0

    if-lt v0, p2, :cond_0

    const/4 v3, 0x1

    goto :goto_0

    :cond_0
    const/4 v3, 0x0

    :goto_0
    const/4 v4, 0x0

    invoke-static {v3, v4}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2332
    :goto_1
    sub-int v3, v0, p2

    if-ge v3, p3, :cond_3

    .line 2333
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2334
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v3

    .line 2335
    .local v3, "childAtomSize":I
    if-lez v3, :cond_1

    const/4 v4, 0x1

    goto :goto_2

    :cond_1
    const/4 v4, 0x0

    :goto_2
    const-string v5, "childAtomSize must be positive"

    invoke-static {v4, v5}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2336
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v4

    .line 2337
    .local v4, "childType":I
    if-ne v4, p1, :cond_2

    .line 2338
    return v0

    .line 2340
    :cond_2
    add-int/2addr v0, v3

    .line 2341
    .end local v3    # "childAtomSize":I
    .end local v4    # "childType":I
    goto :goto_1

    .line 2342
    :cond_3
    const/4 v1, -0x1

    return v1
.end method

.method private static formatVobsubIdx([BII)Ljava/lang/String;
    .locals 8
    .param p0, "src"    # [B
    .param p1, "width"    # I
    .param p2, "height"    # I

    .line 1256
    array-length v0, p0

    const/16 v1, 0x40

    const/4 v2, 0x0

    const/4 v3, 0x1

    if-ne v0, v1, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    invoke-static {v0}, Landroidx/media3/common/util/Assertions;->checkState(Z)V

    .line 1257
    new-instance v0, Ljava/util/ArrayList;

    const/16 v1, 0x10

    invoke-direct {v0, v1}, Ljava/util/ArrayList;-><init>(I)V

    .line 1258
    .local v0, "palette":Ljava/util/List;, "Ljava/util/List<Ljava/lang/String;>;"
    const/4 v1, 0x0

    .local v1, "i":I
    :goto_1
    array-length v4, p0

    add-int/lit8 v4, v4, -0x3

    if-ge v1, v4, :cond_1

    .line 1259
    aget-byte v4, p0, v1

    add-int/lit8 v5, v1, 0x1

    aget-byte v5, p0, v5

    add-int/lit8 v6, v1, 0x2

    aget-byte v6, p0, v6

    add-int/lit8 v7, v1, 0x3

    aget-byte v7, p0, v7

    invoke-static {v4, v5, v6, v7}, Lcom/google/common/primitives/Ints;->fromBytes(BBBB)I

    move-result v4

    .line 1260
    .local v4, "yuv":I
    invoke-static {v4}, Landroidx/media3/extractor/mp4/BoxParser;->vobsubYuvToRgb(I)I

    move-result v5

    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    new-array v6, v3, [Ljava/lang/Object;

    aput-object v5, v6, v2

    const-string v5, "%06x"

    invoke-static {v5, v6}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v5

    invoke-interface {v0, v5}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 1258
    .end local v4    # "yuv":I
    add-int/lit8 v1, v1, 0x4

    goto :goto_1

    .line 1262
    .end local v1    # "i":I
    :cond_1
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string/jumbo v2, "size: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string/jumbo v2, "x"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "\npalette: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ", "

    invoke-static {v2}, Lcom/google/common/base/Joiner;->on(Ljava/lang/String;)Lcom/google/common/base/Joiner;

    move-result-object v2

    invoke-virtual {v2, v0}, Lcom/google/common/base/Joiner;->join(Ljava/lang/Iterable;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "\n"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    return-object v1
.end method

.method private static getLanguageFromCode(I)Ljava/lang/String;
    .locals 5
    .param p0, "languageCode"    # I

    .line 1060
    shr-int/lit8 v0, p0, 0xa

    and-int/lit8 v0, v0, 0x1f

    add-int/lit8 v0, v0, 0x60

    int-to-char v0, v0

    shr-int/lit8 v1, p0, 0x5

    and-int/lit8 v1, v1, 0x1f

    add-int/lit8 v1, v1, 0x60

    int-to-char v1, v1

    and-int/lit8 v2, p0, 0x1f

    add-int/lit8 v2, v2, 0x60

    int-to-char v2, v2

    const/4 v3, 0x3

    new-array v3, v3, [C

    const/4 v4, 0x0

    aput-char v0, v3, v4

    const/4 v0, 0x1

    aput-char v1, v3, v0

    const/4 v0, 0x2

    aput-char v2, v3, v0

    .line 1066
    .local v3, "chars":[C
    array-length v0, v3

    :goto_0
    if-ge v4, v0, :cond_2

    aget-char v1, v3, v4

    .line 1067
    .local v1, "c":C
    const/16 v2, 0x61

    if-lt v1, v2, :cond_1

    const/16 v2, 0x7a

    if-le v1, v2, :cond_0

    goto :goto_1

    .line 1066
    .end local v1    # "c":C
    :cond_0
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 1068
    .restart local v1    # "c":C
    :cond_1
    :goto_1
    const/4 v0, 0x0

    return-object v0

    .line 1071
    .end local v1    # "c":C
    :cond_2
    new-instance v0, Ljava/lang/String;

    invoke-direct {v0, v3}, Ljava/lang/String;-><init>([C)V

    return-object v0
.end method

.method private static getTrackTypeForHdlr(I)I
    .locals 1
    .param p0, "hdlr"    # I

    .line 1001
    const v0, 0x736f756e

    if-ne p0, v0, :cond_0

    .line 1002
    const/4 v0, 0x1

    return v0

    .line 1003
    :cond_0
    const v0, 0x76696465

    if-ne p0, v0, :cond_1

    .line 1004
    const/4 v0, 0x2

    return v0

    .line 1005
    :cond_1
    const v0, 0x74657874

    if-eq p0, v0, :cond_4

    const v0, 0x7362746c

    if-eq p0, v0, :cond_4

    const v0, 0x73756274

    if-eq p0, v0, :cond_4

    const v0, 0x636c6370

    if-eq p0, v0, :cond_4

    const v0, 0x73756270

    if-ne p0, v0, :cond_2

    goto :goto_0

    .line 1011
    :cond_2
    const v0, 0x6d657461

    if-ne p0, v0, :cond_3

    .line 1012
    const/4 v0, 0x5

    return v0

    .line 1014
    :cond_3
    const/4 v0, -0x1

    return v0

    .line 1010
    :cond_4
    :goto_0
    const/4 v0, 0x3

    return v0
.end method

.method public static maybeSkipRemainingMetaBoxHeaderBytes(Landroidx/media3/common/util/ParsableByteArray;)V
    .locals 3
    .param p0, "meta"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 309
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    .line 314
    .local v0, "endPosition":I
    const/4 v1, 0x4

    invoke-virtual {p0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 315
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    const v2, 0x68646c72    # 4.3148E24f

    if-eq v1, v2, :cond_0

    .line 316
    add-int/lit8 v0, v0, 0x4

    .line 318
    :cond_0
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 319
    return-void
.end method

.method private static parseApvc(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/ColorInfo;
    .locals 15
    .param p0, "data"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 1860
    new-instance v0, Landroidx/media3/common/ColorInfo$Builder;

    invoke-direct {v0}, Landroidx/media3/common/ColorInfo$Builder;-><init>()V

    .line 1861
    .local v0, "colorInfo":Landroidx/media3/common/ColorInfo$Builder;
    new-instance v1, Landroidx/media3/common/util/ParsableBitArray;

    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v2

    invoke-direct {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;-><init>([B)V

    .line 1862
    .local v1, "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v2

    const/16 v3, 0x8

    mul-int/lit8 v2, v2, 0x8

    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->setPosition(I)V

    .line 1864
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->skipBytes(I)V

    .line 1865
    invoke-virtual {v1, v3}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v4

    .line 1866
    .local v4, "numConfigurationEntries":I
    const/4 v5, 0x0

    .local v5, "i":I
    :goto_0
    if-ge v5, v4, :cond_3

    .line 1867
    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->skipBytes(I)V

    .line 1868
    invoke-virtual {v1, v3}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v6

    .line 1869
    .local v6, "numberOfFrameInfo":I
    const/4 v7, 0x0

    .local v7, "j":I
    :goto_1
    if-ge v7, v6, :cond_2

    .line 1870
    const/4 v8, 0x6

    invoke-virtual {v1, v8}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1871
    nop

    .line 1872
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v8

    .line 1873
    .local v8, "isColorDescriptionPresent":Z
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->skipBit()V

    .line 1876
    const/16 v9, 0xb

    invoke-virtual {v1, v9}, Landroidx/media3/common/util/ParsableBitArray;->skipBytes(I)V

    .line 1877
    const/4 v9, 0x4

    invoke-virtual {v1, v9}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1878
    invoke-virtual {v1, v9}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v9

    add-int/2addr v9, v3

    .line 1879
    .local v9, "bitDepth":I
    invoke-virtual {v0, v9}, Landroidx/media3/common/ColorInfo$Builder;->setLumaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    .line 1880
    invoke-virtual {v0, v9}, Landroidx/media3/common/ColorInfo$Builder;->setChromaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    .line 1881
    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->skipBytes(I)V

    .line 1882
    if-eqz v8, :cond_1

    .line 1883
    invoke-virtual {v1, v3}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v10

    .line 1884
    .local v10, "colorPrimaries":I
    invoke-virtual {v1, v3}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v11

    .line 1885
    .local v11, "transferCharacteristics":I
    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->skipBytes(I)V

    .line 1886
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v12

    .line 1887
    .local v12, "fullRangeFlag":Z
    nop

    .line 1888
    invoke-static {v10}, Landroidx/media3/common/ColorInfo;->isoColorPrimariesToColorSpace(I)I

    move-result v13

    invoke-virtual {v0, v13}, Landroidx/media3/common/ColorInfo$Builder;->setColorSpace(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v13

    .line 1889
    if-eqz v12, :cond_0

    const/4 v14, 0x1

    goto :goto_2

    :cond_0
    const/4 v14, 0x2

    :goto_2
    invoke-virtual {v13, v14}, Landroidx/media3/common/ColorInfo$Builder;->setColorRange(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v13

    .line 1891
    invoke-static {v11}, Landroidx/media3/common/ColorInfo;->isoTransferCharacteristicsToColorTransfer(I)I

    move-result v14

    .line 1890
    invoke-virtual {v13, v14}, Landroidx/media3/common/ColorInfo$Builder;->setColorTransfer(I)Landroidx/media3/common/ColorInfo$Builder;

    .line 1869
    .end local v8    # "isColorDescriptionPresent":Z
    .end local v9    # "bitDepth":I
    .end local v10    # "colorPrimaries":I
    .end local v11    # "transferCharacteristics":I
    .end local v12    # "fullRangeFlag":Z
    :cond_1
    add-int/lit8 v7, v7, 0x1

    goto :goto_1

    .line 1866
    .end local v6    # "numberOfFrameInfo":I
    .end local v7    # "j":I
    :cond_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 1895
    .end local v5    # "i":I
    :cond_3
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v2

    return-object v2
.end method

.method private static parseAudioSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIIILjava/lang/String;ZLandroidx/media3/common/DrmInitData;Landroidx/media3/extractor/mp4/BoxParser$StsdData;I)V
    .locals 30
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "atomType"    # I
    .param p2, "position"    # I
    .param p3, "size"    # I
    .param p4, "trackId"    # I
    .param p5, "language"    # Ljava/lang/String;
    .param p6, "isQuickTime"    # Z
    .param p7, "drmInitData"    # Landroidx/media3/common/DrmInitData;
    .param p8, "out"    # Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    .param p9, "entryIndex"    # I
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 1970
    move-object/from16 v0, p0

    move/from16 v1, p1

    move/from16 v2, p2

    move/from16 v3, p3

    move/from16 v4, p4

    move-object/from16 v5, p5

    move-object/from16 v6, p7

    move-object/from16 v7, p8

    add-int/lit8 v8, v2, 0x8

    const/16 v9, 0x8

    add-int/2addr v8, v9

    invoke-virtual {v0, v8}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1972
    const/4 v8, 0x0

    .line 1973
    .local v8, "quickTimeSoundDescriptionVersion":I
    const/4 v10, 0x6

    if-eqz p6, :cond_0

    .line 1974
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v8

    .line 1975
    invoke-virtual {v0, v10}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    goto :goto_0

    .line 1977
    :cond_0
    invoke-virtual {v0, v9}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1982
    :goto_0
    const/4 v11, 0x0

    .line 1983
    .local v11, "sampleRateMlp":I
    const/4 v12, -0x1

    .line 1984
    .local v12, "pcmEncoding":I
    const/4 v13, 0x0

    .line 1985
    .local v13, "codecs":Ljava/lang/String;
    const/4 v14, 0x0

    .line 1986
    .local v14, "esdsData":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    const/4 v15, 0x0

    .line 1988
    .local v15, "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    const/4 v9, 0x2

    const/16 v21, 0x0

    const/4 v10, 0x1

    if-eqz v8, :cond_d

    if-ne v8, v10, :cond_1

    move/from16 v23, v11

    const/16 v22, 0x2

    goto/16 :goto_7

    .line 2000
    :cond_1
    if-ne v8, v9, :cond_c

    .line 2001
    const/16 v9, 0x10

    const/16 v22, 0x2

    invoke-virtual {v0, v9}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2003
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readDouble()D

    move-result-wide v23

    move v9, v11

    .end local v11    # "sampleRateMlp":I
    .local v9, "sampleRateMlp":I
    invoke-static/range {v23 .. v24}, Ljava/lang/Math;->round(D)J

    move-result-wide v10

    long-to-int v11, v10

    .line 2004
    .local v11, "sampleRate":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v10

    .line 2006
    .local v10, "channelCount":I
    move/from16 v23, v9

    const/4 v9, 0x4

    .end local v9    # "sampleRateMlp":I
    .local v23, "sampleRateMlp":I
    invoke-virtual {v0, v9}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2007
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v9

    .line 2008
    .local v9, "bitsPerSample":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v16

    .line 2009
    .local v16, "formatSpecificFlags":I
    and-int/lit8 v24, v16, 0x1

    if-eqz v24, :cond_2

    const/16 v24, 0x1

    goto :goto_1

    :cond_2
    const/16 v24, 0x0

    .line 2010
    .local v24, "isFloat":Z
    :goto_1
    and-int/lit8 v26, v16, 0x2

    if-eqz v26, :cond_3

    const/16 v26, 0x1

    goto :goto_2

    :cond_3
    const/16 v26, 0x0

    .line 2011
    .local v26, "isBigEndian":Z
    :goto_2
    if-nez v24, :cond_a

    .line 2012
    move/from16 v27, v10

    const/16 v10, 0x8

    .end local v10    # "channelCount":I
    .local v27, "channelCount":I
    if-ne v9, v10, :cond_4

    .line 2013
    const/4 v12, 0x3

    goto :goto_6

    .line 2014
    :cond_4
    const/16 v10, 0x10

    if-ne v9, v10, :cond_6

    .line 2015
    if-eqz v26, :cond_5

    const/high16 v10, 0x10000000

    goto :goto_3

    :cond_5
    const/4 v10, 0x2

    :goto_3
    move v12, v10

    goto :goto_6

    .line 2016
    :cond_6
    const/16 v10, 0x18

    if-ne v9, v10, :cond_8

    .line 2017
    if-eqz v26, :cond_7

    const/high16 v10, 0x50000000

    goto :goto_4

    :cond_7
    const/16 v10, 0x15

    :goto_4
    move v12, v10

    goto :goto_6

    .line 2018
    :cond_8
    const/16 v10, 0x20

    if-ne v9, v10, :cond_b

    .line 2019
    if-eqz v26, :cond_9

    const/high16 v10, 0x60000000

    goto :goto_5

    :cond_9
    const/16 v10, 0x16

    :goto_5
    move v12, v10

    goto :goto_6

    .line 2021
    .end local v27    # "channelCount":I
    .restart local v10    # "channelCount":I
    :cond_a
    move/from16 v27, v10

    .end local v10    # "channelCount":I
    .restart local v27    # "channelCount":I
    const/16 v10, 0x20

    if-ne v9, v10, :cond_b

    .line 2022
    const/4 v12, 0x4

    .line 2024
    :cond_b
    :goto_6
    const/16 v10, 0x8

    invoke-virtual {v0, v10}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2025
    .end local v9    # "bitsPerSample":I
    .end local v16    # "formatSpecificFlags":I
    .end local v24    # "isFloat":Z
    .end local v26    # "isBigEndian":Z
    move/from16 v9, v23

    move/from16 v10, v27

    goto :goto_8

    .line 2027
    .end local v23    # "sampleRateMlp":I
    .end local v27    # "channelCount":I
    .local v11, "sampleRateMlp":I
    :cond_c
    return-void

    .line 1988
    :cond_d
    move/from16 v23, v11

    const/16 v22, 0x2

    .line 1989
    .end local v11    # "sampleRateMlp":I
    .restart local v23    # "sampleRateMlp":I
    :goto_7
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v10

    .line 1990
    .restart local v10    # "channelCount":I
    const/4 v9, 0x6

    invoke-virtual {v0, v9}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1992
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedFixedPoint1616()I

    move-result v11

    .line 1994
    .local v11, "sampleRate":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v9

    const/16 v20, 0x4

    add-int/lit8 v9, v9, -0x4

    invoke-virtual {v0, v9}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1995
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v9

    .line 1997
    .end local v23    # "sampleRateMlp":I
    .local v9, "sampleRateMlp":I
    move/from16 v16, v9

    const/4 v9, 0x1

    .end local v9    # "sampleRateMlp":I
    .local v16, "sampleRateMlp":I
    if-ne v8, v9, :cond_e

    .line 1998
    const/16 v9, 0x10

    invoke-virtual {v0, v9}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2030
    :cond_e
    move/from16 v9, v16

    .end local v16    # "sampleRateMlp":I
    .restart local v9    # "sampleRateMlp":I
    :goto_8
    move/from16 v16, v8

    .end local v8    # "quickTimeSoundDescriptionVersion":I
    .local v16, "quickTimeSoundDescriptionVersion":I
    const v8, 0x69616d66

    if-ne v1, v8, :cond_f

    .line 2034
    const/4 v10, -0x1

    .line 2035
    const/4 v11, -0x1

    goto :goto_9

    .line 2036
    :cond_f
    const v8, 0x73616d72

    if-ne v1, v8, :cond_10

    .line 2038
    const/4 v10, 0x1

    .line 2039
    const/16 v11, 0x1f40

    goto :goto_9

    .line 2040
    :cond_10
    const v8, 0x73617762

    if-ne v1, v8, :cond_11

    .line 2042
    const/4 v10, 0x1

    .line 2043
    const/16 v11, 0x3e80

    .line 2046
    :cond_11
    :goto_9
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v8

    .line 2047
    .local v8, "childPosition":I
    move/from16 v24, v10

    .end local v10    # "channelCount":I
    .local v24, "channelCount":I
    const v10, 0x656e6361

    move/from16 v26, v11

    .end local v11    # "sampleRate":I
    .local v26, "sampleRate":I
    if-ne v1, v10, :cond_14

    .line 2049
    nop

    .line 2050
    invoke-static {v0, v2, v3}, Landroidx/media3/extractor/mp4/BoxParser;->parseSampleEntryEncryptionData(Landroidx/media3/common/util/ParsableByteArray;II)Landroid/util/Pair;

    move-result-object v10

    .line 2051
    .local v10, "sampleEntryEncryptionData":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Landroidx/media3/extractor/mp4/TrackEncryptionBox;>;"
    if-eqz v10, :cond_13

    .line 2052
    iget-object v11, v10, Landroid/util/Pair;->first:Ljava/lang/Object;

    check-cast v11, Ljava/lang/Integer;

    invoke-virtual {v11}, Ljava/lang/Integer;->intValue()I

    move-result v1

    .line 2054
    .end local p1    # "atomType":I
    .local v1, "atomType":I
    if-nez v6, :cond_12

    .line 2055
    const/4 v11, 0x0

    goto :goto_a

    .line 2056
    :cond_12
    iget-object v11, v10, Landroid/util/Pair;->second:Ljava/lang/Object;

    check-cast v11, Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    iget-object v11, v11, Landroidx/media3/extractor/mp4/TrackEncryptionBox;->schemeType:Ljava/lang/String;

    invoke-virtual {v6, v11}, Landroidx/media3/common/DrmInitData;->copyWithSchemeType(Ljava/lang/String;)Landroidx/media3/common/DrmInitData;

    move-result-object v11

    :goto_a
    nop

    .line 2057
    .end local p7    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .local v11, "drmInitData":Landroidx/media3/common/DrmInitData;
    iget-object v6, v7, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->trackEncryptionBoxes:[Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    move/from16 p1, v1

    .end local v1    # "atomType":I
    .restart local p1    # "atomType":I
    iget-object v1, v10, Landroid/util/Pair;->second:Ljava/lang/Object;

    check-cast v1, Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    aput-object v1, v6, p9

    move/from16 v1, p1

    move-object v6, v11

    .line 2059
    .end local v11    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .end local p1    # "atomType":I
    .restart local v1    # "atomType":I
    .local v6, "drmInitData":Landroidx/media3/common/DrmInitData;
    :cond_13
    invoke-virtual {v0, v8}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2067
    .end local v10    # "sampleEntryEncryptionData":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Landroidx/media3/extractor/mp4/TrackEncryptionBox;>;"
    :cond_14
    const/4 v10, 0x0

    .line 2068
    .local v10, "mimeType":Ljava/lang/String;
    const v11, 0x61632d33

    const/4 v2, -0x1

    if-ne v1, v11, :cond_15

    .line 2069
    const-string v10, "audio/ac3"

    goto/16 :goto_d

    .line 2070
    :cond_15
    const v11, 0x65632d33

    if-ne v1, v11, :cond_16

    .line 2071
    const-string v10, "audio/eac3"

    goto/16 :goto_d

    .line 2072
    :cond_16
    const v11, 0x61632d34

    if-ne v1, v11, :cond_17

    .line 2073
    const-string v10, "audio/ac4"

    goto/16 :goto_d

    .line 2074
    :cond_17
    const v11, 0x64747363

    if-ne v1, v11, :cond_18

    .line 2075
    const-string v10, "audio/vnd.dts"

    goto/16 :goto_d

    .line 2076
    :cond_18
    const v11, 0x64747368

    if-eq v1, v11, :cond_2b

    const v11, 0x6474736c

    if-ne v1, v11, :cond_19

    goto/16 :goto_c

    .line 2078
    :cond_19
    const v11, 0x64747365

    if-ne v1, v11, :cond_1a

    .line 2079
    const-string v10, "audio/vnd.dts.hd;profile=lbr"

    goto/16 :goto_d

    .line 2080
    :cond_1a
    const v11, 0x64747378

    if-ne v1, v11, :cond_1b

    .line 2081
    const-string v10, "audio/vnd.dts.uhd;profile=p2"

    goto/16 :goto_d

    .line 2082
    :cond_1b
    const v11, 0x73616d72

    if-ne v1, v11, :cond_1c

    .line 2083
    const-string v10, "audio/3gpp"

    goto/16 :goto_d

    .line 2084
    :cond_1c
    const v11, 0x73617762

    if-ne v1, v11, :cond_1d

    .line 2085
    const-string v10, "audio/amr-wb"

    goto/16 :goto_d

    .line 2086
    :cond_1d
    const v11, 0x736f7774

    if-ne v1, v11, :cond_1e

    .line 2087
    const-string v10, "audio/raw"

    .line 2088
    const/4 v12, 0x2

    goto/16 :goto_d

    .line 2089
    :cond_1e
    const v11, 0x74776f73

    if-ne v1, v11, :cond_1f

    .line 2090
    const-string v10, "audio/raw"

    .line 2091
    const/high16 v12, 0x10000000

    goto/16 :goto_d

    .line 2092
    :cond_1f
    const v11, 0x6c70636d

    if-ne v1, v11, :cond_20

    .line 2093
    const-string v10, "audio/raw"

    .line 2094
    if-ne v12, v2, :cond_2c

    .line 2095
    const/4 v12, 0x2

    goto :goto_d

    .line 2097
    :cond_20
    const v11, 0x2e6d7032

    if-eq v1, v11, :cond_2a

    const v11, 0x2e6d7033

    if-ne v1, v11, :cond_21

    goto :goto_b

    .line 2099
    :cond_21
    const v11, 0x6d686131

    if-ne v1, v11, :cond_22

    .line 2100
    const-string v10, "audio/mha1"

    goto :goto_d

    .line 2101
    :cond_22
    const v11, 0x6d686d31

    if-ne v1, v11, :cond_23

    .line 2102
    const-string v10, "audio/mhm1"

    goto :goto_d

    .line 2103
    :cond_23
    const v11, 0x616c6163

    if-ne v1, v11, :cond_24

    .line 2104
    const-string v10, "audio/alac"

    goto :goto_d

    .line 2105
    :cond_24
    const v11, 0x616c6177

    if-ne v1, v11, :cond_25

    .line 2106
    const-string v10, "audio/g711-alaw"

    goto :goto_d

    .line 2107
    :cond_25
    const v11, 0x756c6177

    if-ne v1, v11, :cond_26

    .line 2108
    const-string v10, "audio/g711-mlaw"

    goto :goto_d

    .line 2109
    :cond_26
    const v11, 0x4f707573

    if-ne v1, v11, :cond_27

    .line 2110
    const-string v10, "audio/opus"

    goto :goto_d

    .line 2111
    :cond_27
    const v11, 0x664c6143

    if-ne v1, v11, :cond_28

    .line 2112
    const-string v10, "audio/flac"

    goto :goto_d

    .line 2113
    :cond_28
    const v11, 0x6d6c7061

    if-ne v1, v11, :cond_29

    .line 2114
    const-string v10, "audio/true-hd"

    goto :goto_d

    .line 2115
    :cond_29
    const v11, 0x69616d66

    if-ne v1, v11, :cond_2c

    .line 2116
    const-string v10, "audio/iamf"

    goto :goto_d

    .line 2098
    :cond_2a
    :goto_b
    const-string v10, "audio/mpeg"

    goto :goto_d

    .line 2077
    :cond_2b
    :goto_c
    const-string v10, "audio/vnd.dts.hd"

    .line 2119
    :cond_2c
    :goto_d
    const/4 v11, 0x0

    move-object/from16 v18, v14

    move-object/from16 v19, v15

    move v14, v12

    move-object v15, v13

    move/from16 v12, v26

    move-object v13, v11

    move/from16 v11, v24

    .line 2120
    .end local v24    # "channelCount":I
    .end local v26    # "sampleRate":I
    .local v11, "channelCount":I
    .local v12, "sampleRate":I
    .local v13, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v14, "pcmEncoding":I
    .local v15, "codecs":Ljava/lang/String;
    .local v18, "esdsData":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    .local v19, "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    :goto_e
    sub-int v2, v8, p2

    if-ge v2, v3, :cond_4c

    .line 2121
    invoke-virtual {v0, v8}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2122
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 2123
    .local v2, "childAtomSize":I
    if-lez v2, :cond_2d

    const/4 v3, 0x1

    goto :goto_f

    :cond_2d
    const/4 v3, 0x0

    :goto_f
    move/from16 v23, v14

    .end local v14    # "pcmEncoding":I
    .local v23, "pcmEncoding":I
    const-string v14, "childAtomSize must be positive"

    invoke-static {v3, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2124
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v3

    .line 2125
    .local v3, "childAtomType":I
    const v14, 0x6d686143

    if-ne v3, v14, :cond_30

    .line 2129
    add-int/lit8 v14, v8, 0x8

    invoke-virtual {v0, v14}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2130
    const/4 v14, 0x1

    invoke-virtual {v0, v14}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2131
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v24

    .line 2132
    .local v24, "mpeghProfileLevelIndication":I
    invoke-virtual {v0, v14}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2134
    const-string v14, "audio/mhm1"

    invoke-static {v10, v14}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_2e

    .line 2135
    invoke-static/range {v24 .. v24}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v14

    move-object/from16 v26, v14

    move-object/from16 v28, v15

    const/4 v14, 0x1

    .end local v15    # "codecs":Ljava/lang/String;
    .local v28, "codecs":Ljava/lang/String;
    new-array v15, v14, [Ljava/lang/Object;

    aput-object v26, v15, v21

    const-string v14, "mhm1.%02X"

    invoke-static {v14, v15}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v14

    goto :goto_10

    .line 2136
    .end local v28    # "codecs":Ljava/lang/String;
    .restart local v15    # "codecs":Ljava/lang/String;
    :cond_2e
    move-object/from16 v28, v15

    .end local v15    # "codecs":Ljava/lang/String;
    .restart local v28    # "codecs":Ljava/lang/String;
    invoke-static/range {v24 .. v24}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v14

    move-object/from16 v26, v14

    const/4 v15, 0x1

    new-array v14, v15, [Ljava/lang/Object;

    aput-object v26, v14, v21

    const-string v15, "mha1.%02X"

    invoke-static {v15, v14}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v14

    :goto_10
    nop

    .line 2137
    .end local v28    # "codecs":Ljava/lang/String;
    .local v14, "codecs":Ljava/lang/String;
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v15

    .line 2138
    .local v15, "mpegh3daConfigLength":I
    move-object/from16 v26, v14

    .end local v14    # "codecs":Ljava/lang/String;
    .local v26, "codecs":Ljava/lang/String;
    new-array v14, v15, [B

    .line 2139
    .local v14, "initializationDataBytes":[B
    move/from16 v29, v2

    const/4 v2, 0x0

    .end local v2    # "childAtomSize":I
    .local v29, "childAtomSize":I
    invoke-virtual {v0, v14, v2, v15}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2141
    if-nez v13, :cond_2f

    .line 2142
    invoke-static {v14}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v13

    goto :goto_11

    .line 2146
    :cond_2f
    invoke-interface {v13, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v28

    move-object/from16 v2, v28

    check-cast v2, [B

    invoke-static {v14, v2}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v13

    .line 2148
    .end local v14    # "initializationDataBytes":[B
    .end local v15    # "mpegh3daConfigLength":I
    .end local v24    # "mpeghProfileLevelIndication":I
    :goto_11
    move/from16 v14, v23

    move-object/from16 v15, v26

    const/16 v17, 0x20

    const/16 v25, 0x1

    move/from16 v26, v1

    move/from16 v1, v29

    goto/16 :goto_1a

    .end local v26    # "codecs":Ljava/lang/String;
    .end local v29    # "childAtomSize":I
    .restart local v2    # "childAtomSize":I
    .local v15, "codecs":Ljava/lang/String;
    :cond_30
    move/from16 v29, v2

    move-object/from16 v28, v15

    .end local v2    # "childAtomSize":I
    .end local v15    # "codecs":Ljava/lang/String;
    .restart local v28    # "codecs":Ljava/lang/String;
    .restart local v29    # "childAtomSize":I
    const v2, 0x6d686150

    if-ne v3, v2, :cond_33

    .line 2151
    add-int/lit8 v2, v8, 0x8

    invoke-virtual {v0, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2152
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v2

    .line 2153
    .local v2, "numCompatibleSets":I
    if-lez v2, :cond_32

    .line 2154
    new-array v14, v2, [B

    .line 2155
    .local v14, "mpeghCompatibleProfileLevelSet":[B
    const/4 v15, 0x0

    invoke-virtual {v0, v14, v15, v2}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2156
    if-nez v13, :cond_31

    .line 2157
    invoke-static {v14}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v13

    goto :goto_12

    .line 2161
    :cond_31
    nop

    .line 2162
    invoke-interface {v13, v15}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v24

    move-object/from16 v15, v24

    check-cast v15, [B

    invoke-static {v15, v14}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v13

    .line 2165
    .end local v2    # "numCompatibleSets":I
    .end local v14    # "mpeghCompatibleProfileLevelSet":[B
    :cond_32
    :goto_12
    move/from16 v26, v1

    move/from16 v14, v23

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    const/16 v25, 0x1

    goto/16 :goto_1a

    :cond_33
    const v2, 0x65736473

    if-eq v3, v2, :cond_46

    if-eqz p6, :cond_34

    const v14, 0x77617665

    if-ne v3, v14, :cond_34

    move/from16 v26, v1

    const/16 v17, 0x20

    const/16 v25, 0x1

    goto/16 :goto_17

    .line 2193
    :cond_34
    const v2, 0x62747274

    if-ne v3, v2, :cond_35

    .line 2194
    invoke-static {v0, v8}, Landroidx/media3/extractor/mp4/BoxParser;->parseBtrtFromParent(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/extractor/mp4/BoxParser$BtrtData;

    move-result-object v2

    move/from16 v26, v1

    move-object/from16 v19, v2

    move/from16 v14, v23

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    const/16 v25, 0x1

    .end local v19    # "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    .local v2, "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    goto/16 :goto_1a

    .line 2195
    .end local v2    # "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    .restart local v19    # "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    :cond_35
    const v2, 0x64616333

    if-ne v3, v2, :cond_36

    .line 2196
    add-int/lit8 v2, v8, 0x8

    invoke-virtual {v0, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2197
    nop

    .line 2198
    invoke-static {v4}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2, v5, v6}, Landroidx/media3/extractor/Ac3Util;->parseAc3AnnexFFormat(Landroidx/media3/common/util/ParsableByteArray;Ljava/lang/String;Ljava/lang/String;Landroidx/media3/common/DrmInitData;)Landroidx/media3/common/Format;

    move-result-object v2

    iput-object v2, v7, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    move/from16 v26, v1

    const/16 v25, 0x1

    goto/16 :goto_16

    .line 2199
    :cond_36
    const v2, 0x64656333

    if-ne v3, v2, :cond_37

    .line 2200
    add-int/lit8 v2, v8, 0x8

    invoke-virtual {v0, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2201
    nop

    .line 2202
    invoke-static {v4}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2, v5, v6}, Landroidx/media3/extractor/Ac3Util;->parseEAc3AnnexFFormat(Landroidx/media3/common/util/ParsableByteArray;Ljava/lang/String;Ljava/lang/String;Landroidx/media3/common/DrmInitData;)Landroidx/media3/common/Format;

    move-result-object v2

    iput-object v2, v7, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    move/from16 v26, v1

    const/16 v25, 0x1

    goto/16 :goto_16

    .line 2203
    :cond_37
    const v2, 0x64616334

    if-ne v3, v2, :cond_38

    .line 2204
    add-int/lit8 v2, v8, 0x8

    invoke-virtual {v0, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2205
    nop

    .line 2206
    invoke-static {v4}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2, v5, v6}, Landroidx/media3/extractor/Ac4Util;->parseAc4AnnexEFormat(Landroidx/media3/common/util/ParsableByteArray;Ljava/lang/String;Ljava/lang/String;Landroidx/media3/common/DrmInitData;)Landroidx/media3/common/Format;

    move-result-object v2

    iput-object v2, v7, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    move/from16 v26, v1

    const/16 v25, 0x1

    goto/16 :goto_16

    .line 2207
    :cond_38
    const v2, 0x646d6c70

    if-ne v3, v2, :cond_3a

    .line 2208
    if-lez v9, :cond_39

    .line 2213
    move v2, v9

    .line 2217
    .end local v12    # "sampleRate":I
    .local v2, "sampleRate":I
    const/4 v11, 0x2

    move/from16 v26, v1

    move v12, v2

    move/from16 v14, v23

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    const/16 v25, 0x1

    goto/16 :goto_1a

    .line 2209
    .end local v2    # "sampleRate":I
    .restart local v12    # "sampleRate":I
    :cond_39
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v14, "Invalid sample rate for Dolby TrueHD MLP stream: "

    invoke-virtual {v2, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const/4 v14, 0x0

    invoke-static {v2, v14}, Landroidx/media3/common/ParserException;->createForMalformedContainer(Ljava/lang/String;Ljava/lang/Throwable;)Landroidx/media3/common/ParserException;

    move-result-object v2

    throw v2

    .line 2218
    :cond_3a
    const/4 v14, 0x0

    const v2, 0x64647473

    if-eq v3, v2, :cond_45

    const v2, 0x75647473

    if-ne v3, v2, :cond_3b

    move/from16 v26, v1

    const/16 v25, 0x1

    goto/16 :goto_15

    .line 2228
    :cond_3b
    const v2, 0x644f7073

    if-ne v3, v2, :cond_3c

    .line 2231
    add-int/lit8 v2, v29, -0x8

    .line 2232
    .local v2, "childAtomBodySize":I
    sget-object v15, Landroidx/media3/extractor/mp4/BoxParser;->opusMagic:[B

    sget-object v14, Landroidx/media3/extractor/mp4/BoxParser;->opusMagic:[B

    array-length v14, v14

    add-int/2addr v14, v2

    invoke-static {v15, v14}, Ljava/util/Arrays;->copyOf([BI)[B

    move-result-object v14

    .line 2233
    .local v14, "headerBytes":[B
    add-int/lit8 v15, v8, 0x8

    invoke-virtual {v0, v15}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2234
    sget-object v15, Landroidx/media3/extractor/mp4/BoxParser;->opusMagic:[B

    array-length v15, v15

    invoke-virtual {v0, v14, v15, v2}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2235
    invoke-static {v14}, Landroidx/media3/extractor/OpusUtil;->buildInitializationData([B)Ljava/util/List;

    move-result-object v2

    .line 2236
    .end local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v14    # "headerBytes":[B
    .local v2, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    move/from16 v26, v1

    move-object v13, v2

    move/from16 v14, v23

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    const/16 v25, 0x1

    goto/16 :goto_1a

    .end local v2    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :cond_3c
    const v2, 0x64664c61

    if-ne v3, v2, :cond_3d

    .line 2237
    add-int/lit8 v2, v29, -0xc

    .line 2238
    .local v2, "childAtomBodySize":I
    add-int/lit8 v14, v2, 0x4

    new-array v14, v14, [B

    .line 2239
    .local v14, "initializationDataBytes":[B
    const/16 v15, 0x66

    const/16 v21, 0x0

    aput-byte v15, v14, v21

    .line 2240
    const/16 v15, 0x4c

    const/16 v25, 0x1

    aput-byte v15, v14, v25

    .line 2241
    const/16 v15, 0x61

    aput-byte v15, v14, v22

    .line 2242
    const/4 v15, 0x3

    const/16 v24, 0x43

    aput-byte v24, v14, v15

    .line 2243
    add-int/lit8 v15, v8, 0xc

    invoke-virtual {v0, v15}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2244
    const/4 v15, 0x4

    invoke-virtual {v0, v14, v15, v2}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2245
    invoke-static {v14}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v2

    .line 2246
    .end local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v14    # "initializationDataBytes":[B
    .local v2, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    move/from16 v26, v1

    move-object v13, v2

    move/from16 v14, v23

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    const/16 v25, 0x1

    goto/16 :goto_1a

    .end local v2    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :cond_3d
    const/4 v15, 0x4

    const v14, 0x616c6163

    if-ne v3, v14, :cond_3e

    .line 2247
    add-int/lit8 v2, v29, -0xc

    .line 2248
    .local v2, "childAtomBodySize":I
    new-array v14, v2, [B

    .line 2249
    .restart local v14    # "initializationDataBytes":[B
    add-int/lit8 v15, v8, 0xc

    invoke-virtual {v0, v15}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2250
    const/4 v15, 0x0

    invoke-virtual {v0, v14, v15, v2}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2253
    nop

    .line 2254
    invoke-static {v14}, Landroidx/media3/common/util/CodecSpecificDataUtil;->parseAlacAudioSpecificConfig([B)Landroid/util/Pair;

    move-result-object v15

    .line 2255
    .local v15, "audioSpecificConfig":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Ljava/lang/Integer;>;"
    move/from16 v24, v2

    .end local v2    # "childAtomBodySize":I
    .local v24, "childAtomBodySize":I
    iget-object v2, v15, Landroid/util/Pair;->first:Ljava/lang/Object;

    check-cast v2, Ljava/lang/Integer;

    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v2

    .line 2256
    .end local v12    # "sampleRate":I
    .local v2, "sampleRate":I
    iget-object v12, v15, Landroid/util/Pair;->second:Ljava/lang/Object;

    check-cast v12, Ljava/lang/Integer;

    invoke-virtual {v12}, Ljava/lang/Integer;->intValue()I

    move-result v11

    .line 2257
    invoke-static {v14}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v12

    .line 2258
    .end local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v14    # "initializationDataBytes":[B
    .end local v15    # "audioSpecificConfig":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Ljava/lang/Integer;>;"
    .end local v24    # "childAtomBodySize":I
    .local v12, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    move/from16 v26, v1

    move-object v13, v12

    move/from16 v14, v23

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    const/16 v25, 0x1

    move v12, v2

    goto/16 :goto_1a

    .end local v2    # "sampleRate":I
    .local v12, "sampleRate":I
    .restart local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :cond_3e
    const v2, 0x69616362

    if-ne v3, v2, :cond_3f

    .line 2259
    add-int/lit8 v2, v8, 0x8

    const/16 v25, 0x1

    add-int/lit8 v2, v2, 0x1

    invoke-virtual {v0, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2261
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedLeb128ToInt()I

    move-result v2

    .line 2262
    .local v2, "configObusSize":I
    new-array v14, v2, [B

    .line 2263
    .restart local v14    # "initializationDataBytes":[B
    const/4 v15, 0x0

    invoke-virtual {v0, v14, v15, v2}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2264
    invoke-static {v14}, Landroidx/media3/common/util/CodecSpecificDataUtil;->buildIamfCodecString([B)Ljava/lang/String;

    move-result-object v21

    .line 2265
    .end local v28    # "codecs":Ljava/lang/String;
    .local v21, "codecs":Ljava/lang/String;
    invoke-static {v14}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v2

    .line 2266
    .end local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v14    # "initializationDataBytes":[B
    .local v2, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    move/from16 v26, v1

    move-object v13, v2

    move-object/from16 v15, v21

    move/from16 v14, v23

    move/from16 v1, v29

    const/16 v17, 0x20

    goto/16 :goto_1a

    .end local v2    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v21    # "codecs":Ljava/lang/String;
    .restart local v13    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v28    # "codecs":Ljava/lang/String;
    :cond_3f
    const/4 v15, 0x0

    const/16 v25, 0x1

    const v2, 0x70636d43

    if-ne v3, v2, :cond_44

    .line 2268
    add-int/lit8 v2, v8, 0xc

    invoke-virtual {v0, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2269
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v2

    .line 2270
    .local v2, "formatFlags":I
    and-int/lit8 v14, v2, 0x1

    if-eqz v14, :cond_40

    sget-object v14, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    goto :goto_13

    :cond_40
    sget-object v14, Ljava/nio/ByteOrder;->BIG_ENDIAN:Ljava/nio/ByteOrder;

    .line 2271
    .local v14, "byteOrder":Ljava/nio/ByteOrder;
    :goto_13
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v15

    .line 2272
    .local v15, "sampleSize":I
    move/from16 v24, v2

    .end local v2    # "formatFlags":I
    .local v24, "formatFlags":I
    const v2, 0x6970636d

    if-ne v1, v2, :cond_41

    .line 2273
    invoke-static {v15, v14}, Landroidx/media3/common/util/Util;->getPcmEncoding(ILjava/nio/ByteOrder;)I

    move-result v2

    .end local v23    # "pcmEncoding":I
    .local v2, "pcmEncoding":I
    goto :goto_14

    .line 2274
    .end local v2    # "pcmEncoding":I
    .restart local v23    # "pcmEncoding":I
    :cond_41
    const v2, 0x6670636d

    if-ne v1, v2, :cond_42

    const/16 v2, 0x20

    if-ne v15, v2, :cond_42

    sget-object v2, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    .line 2276
    invoke-virtual {v14, v2}, Ljava/lang/Object;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_42

    .line 2278
    const/4 v2, 0x4

    .end local v23    # "pcmEncoding":I
    .restart local v2    # "pcmEncoding":I
    goto :goto_14

    .line 2280
    .end local v2    # "pcmEncoding":I
    .restart local v23    # "pcmEncoding":I
    :cond_42
    move/from16 v2, v23

    .end local v23    # "pcmEncoding":I
    .restart local v2    # "pcmEncoding":I
    :goto_14
    move/from16 v26, v1

    const/4 v1, -0x1

    .end local v1    # "atomType":I
    .local v26, "atomType":I
    if-eq v2, v1, :cond_43

    .line 2281
    const-string v1, "audio/raw"

    move-object v10, v1

    move v14, v2

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    .end local v10    # "mimeType":Ljava/lang/String;
    .local v1, "mimeType":Ljava/lang/String;
    goto/16 :goto_1a

    .line 2280
    .end local v1    # "mimeType":Ljava/lang/String;
    .restart local v10    # "mimeType":Ljava/lang/String;
    :cond_43
    move v14, v2

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    goto/16 :goto_1a

    .line 2266
    .end local v2    # "pcmEncoding":I
    .end local v14    # "byteOrder":Ljava/nio/ByteOrder;
    .end local v15    # "sampleSize":I
    .end local v24    # "formatFlags":I
    .end local v26    # "atomType":I
    .local v1, "atomType":I
    .restart local v23    # "pcmEncoding":I
    :cond_44
    move/from16 v26, v1

    .end local v1    # "atomType":I
    .restart local v26    # "atomType":I
    goto :goto_16

    .line 2218
    .end local v26    # "atomType":I
    .restart local v1    # "atomType":I
    :cond_45
    move/from16 v26, v1

    const/16 v25, 0x1

    .line 2219
    .end local v1    # "atomType":I
    .restart local v26    # "atomType":I
    :goto_15
    new-instance v1, Landroidx/media3/common/Format$Builder;

    invoke-direct {v1}, Landroidx/media3/common/Format$Builder;-><init>()V

    .line 2221
    invoke-virtual {v1, v4}, Landroidx/media3/common/Format$Builder;->setId(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2222
    invoke-virtual {v1, v10}, Landroidx/media3/common/Format$Builder;->setSampleMimeType(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2223
    invoke-virtual {v1, v11}, Landroidx/media3/common/Format$Builder;->setChannelCount(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2224
    invoke-virtual {v1, v12}, Landroidx/media3/common/Format$Builder;->setSampleRate(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2225
    invoke-virtual {v1, v6}, Landroidx/media3/common/Format$Builder;->setDrmInitData(Landroidx/media3/common/DrmInitData;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2226
    invoke-virtual {v1, v5}, Landroidx/media3/common/Format$Builder;->setLanguage(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2227
    invoke-virtual {v1}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v1

    iput-object v1, v7, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    .line 2284
    .end local v26    # "atomType":I
    .restart local v1    # "atomType":I
    :goto_16
    move/from16 v14, v23

    move-object/from16 v15, v28

    move/from16 v1, v29

    const/16 v17, 0x20

    .end local v1    # "atomType":I
    .restart local v26    # "atomType":I
    goto :goto_1a

    .line 2165
    .end local v26    # "atomType":I
    .restart local v1    # "atomType":I
    :cond_46
    move/from16 v26, v1

    const/16 v17, 0x20

    const/16 v25, 0x1

    .line 2168
    .end local v1    # "atomType":I
    .restart local v26    # "atomType":I
    :goto_17
    if-ne v3, v2, :cond_47

    .line 2169
    move v2, v8

    move/from16 v1, v29

    goto :goto_18

    .line 2170
    :cond_47
    move/from16 v1, v29

    .end local v29    # "childAtomSize":I
    .local v1, "childAtomSize":I
    invoke-static {v0, v2, v8, v1}, Landroidx/media3/extractor/mp4/BoxParser;->findBoxPosition(Landroidx/media3/common/util/ParsableByteArray;III)I

    move-result v2

    :goto_18
    nop

    .line 2171
    .local v2, "esdsAtomPosition":I
    const/4 v14, -0x1

    if-eq v2, v14, :cond_4b

    .line 2172
    invoke-static {v0, v2}, Landroidx/media3/extractor/mp4/BoxParser;->parseEsdsFromParent(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/extractor/mp4/BoxParser$EsdsData;

    move-result-object v18

    .line 2173
    invoke-static/range {v18 .. v18}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$1300(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)Ljava/lang/String;

    move-result-object v10

    .line 2174
    invoke-static/range {v18 .. v18}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$700(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)[B

    move-result-object v15

    .line 2175
    .local v15, "initializationDataBytes":[B
    if-eqz v15, :cond_4a

    .line 2176
    const-string v14, "audio/vorbis"

    invoke-virtual {v14, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_48

    .line 2177
    nop

    .line 2178
    invoke-static {v15}, Landroidx/media3/extractor/VorbisUtil;->parseVorbisCsdFromEsdsInitializationData([B)Lcom/google/common/collect/ImmutableList;

    move-result-object v13

    move-object/from16 v15, v28

    goto :goto_19

    .line 2180
    :cond_48
    const-string v14, "audio/mp4a-latm"

    invoke-virtual {v14, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_49

    .line 2183
    nop

    .line 2184
    invoke-static {v15}, Landroidx/media3/extractor/AacUtil;->parseAudioSpecificConfig([B)Landroidx/media3/extractor/AacUtil$Config;

    move-result-object v14

    .line 2185
    .local v14, "aacConfig":Landroidx/media3/extractor/AacUtil$Config;
    iget v12, v14, Landroidx/media3/extractor/AacUtil$Config;->sampleRateHz:I

    .line 2186
    iget v11, v14, Landroidx/media3/extractor/AacUtil$Config;->channelCount:I

    .line 2187
    iget-object v0, v14, Landroidx/media3/extractor/AacUtil$Config;->codecs:Ljava/lang/String;

    move-object/from16 v28, v0

    .line 2189
    .end local v14    # "aacConfig":Landroidx/media3/extractor/AacUtil$Config;
    :cond_49
    invoke-static {v15}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v13

    move-object/from16 v15, v28

    goto :goto_19

    .line 2175
    :cond_4a
    move-object/from16 v15, v28

    goto :goto_19

    .line 2171
    .end local v15    # "initializationDataBytes":[B
    :cond_4b
    move-object/from16 v15, v28

    .line 2193
    .end local v2    # "esdsAtomPosition":I
    .end local v28    # "codecs":Ljava/lang/String;
    .local v15, "codecs":Ljava/lang/String;
    :goto_19
    move/from16 v14, v23

    .line 2284
    .end local v23    # "pcmEncoding":I
    .local v14, "pcmEncoding":I
    :goto_1a
    add-int/2addr v8, v1

    .line 2285
    .end local v1    # "childAtomSize":I
    .end local v3    # "childAtomType":I
    move-object/from16 v0, p0

    move/from16 v3, p3

    move/from16 v1, v26

    const/4 v2, -0x1

    const/16 v21, 0x0

    goto/16 :goto_e

    .line 2287
    .end local v26    # "atomType":I
    .local v1, "atomType":I
    :cond_4c
    move/from16 v26, v1

    move/from16 v23, v14

    move-object/from16 v28, v15

    .end local v1    # "atomType":I
    .end local v14    # "pcmEncoding":I
    .end local v15    # "codecs":Ljava/lang/String;
    .restart local v23    # "pcmEncoding":I
    .restart local v26    # "atomType":I
    .restart local v28    # "codecs":Ljava/lang/String;
    iget-object v0, v7, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    if-nez v0, :cond_4f

    if-eqz v10, :cond_4f

    .line 2288
    new-instance v0, Landroidx/media3/common/Format$Builder;

    invoke-direct {v0}, Landroidx/media3/common/Format$Builder;-><init>()V

    .line 2290
    invoke-virtual {v0, v4}, Landroidx/media3/common/Format$Builder;->setId(I)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2291
    invoke-virtual {v0, v10}, Landroidx/media3/common/Format$Builder;->setSampleMimeType(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2292
    move-object/from16 v15, v28

    .end local v28    # "codecs":Ljava/lang/String;
    .restart local v15    # "codecs":Ljava/lang/String;
    invoke-virtual {v0, v15}, Landroidx/media3/common/Format$Builder;->setCodecs(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2293
    invoke-virtual {v0, v11}, Landroidx/media3/common/Format$Builder;->setChannelCount(I)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2294
    invoke-virtual {v0, v12}, Landroidx/media3/common/Format$Builder;->setSampleRate(I)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2295
    move/from16 v14, v23

    .end local v23    # "pcmEncoding":I
    .restart local v14    # "pcmEncoding":I
    invoke-virtual {v0, v14}, Landroidx/media3/common/Format$Builder;->setPcmEncoding(I)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2296
    invoke-virtual {v0, v13}, Landroidx/media3/common/Format$Builder;->setInitializationData(Ljava/util/List;)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2297
    invoke-virtual {v0, v6}, Landroidx/media3/common/Format$Builder;->setDrmInitData(Landroidx/media3/common/DrmInitData;)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2298
    invoke-virtual {v0, v5}, Landroidx/media3/common/Format$Builder;->setLanguage(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 2301
    .local v0, "formatBuilder":Landroidx/media3/common/Format$Builder;
    if-eqz v18, :cond_4d

    .line 2302
    nop

    .line 2303
    invoke-static/range {v18 .. v18}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$1700(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)J

    move-result-wide v1

    invoke-static {v1, v2}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v1

    invoke-virtual {v0, v1}, Landroidx/media3/common/Format$Builder;->setAverageBitrate(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2304
    invoke-static/range {v18 .. v18}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$1600(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)J

    move-result-wide v2

    invoke-static {v2, v3}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v2

    invoke-virtual {v1, v2}, Landroidx/media3/common/Format$Builder;->setPeakBitrate(I)Landroidx/media3/common/Format$Builder;

    goto :goto_1b

    .line 2305
    :cond_4d
    if-eqz v19, :cond_4e

    .line 2306
    nop

    .line 2307
    invoke-static/range {v19 .. v19}, Landroidx/media3/extractor/mp4/BoxParser$BtrtData;->access$1500(Landroidx/media3/extractor/mp4/BoxParser$BtrtData;)J

    move-result-wide v1

    invoke-static {v1, v2}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v1

    invoke-virtual {v0, v1}, Landroidx/media3/common/Format$Builder;->setAverageBitrate(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 2308
    invoke-static/range {v19 .. v19}, Landroidx/media3/extractor/mp4/BoxParser$BtrtData;->access$1400(Landroidx/media3/extractor/mp4/BoxParser$BtrtData;)J

    move-result-wide v2

    invoke-static {v2, v3}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v2

    invoke-virtual {v1, v2}, Landroidx/media3/common/Format$Builder;->setPeakBitrate(I)Landroidx/media3/common/Format$Builder;

    .line 2311
    :cond_4e
    :goto_1b
    invoke-virtual {v0}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v1

    iput-object v1, v7, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    goto :goto_1c

    .line 2287
    .end local v0    # "formatBuilder":Landroidx/media3/common/Format$Builder;
    .end local v14    # "pcmEncoding":I
    .end local v15    # "codecs":Ljava/lang/String;
    .restart local v23    # "pcmEncoding":I
    .restart local v28    # "codecs":Ljava/lang/String;
    :cond_4f
    move/from16 v14, v23

    move-object/from16 v15, v28

    .line 2313
    .end local v23    # "pcmEncoding":I
    .end local v28    # "codecs":Ljava/lang/String;
    .restart local v14    # "pcmEncoding":I
    .restart local v15    # "codecs":Ljava/lang/String;
    :goto_1c
    return-void
.end method

.method private static parseAv1c(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/ColorInfo;
    .locals 23
    .param p0, "data"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 1732
    new-instance v0, Landroidx/media3/common/ColorInfo$Builder;

    invoke-direct {v0}, Landroidx/media3/common/ColorInfo$Builder;-><init>()V

    .line 1733
    .local v0, "colorInfo":Landroidx/media3/common/ColorInfo$Builder;
    new-instance v1, Landroidx/media3/common/util/ParsableBitArray;

    invoke-virtual/range {p0 .. p0}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v2

    invoke-direct {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;-><init>([B)V

    .line 1734
    .local v1, "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    invoke-virtual/range {p0 .. p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v2

    const/16 v3, 0x8

    mul-int/lit8 v2, v2, 0x8

    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->setPosition(I)V

    .line 1738
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->skipBytes(I)V

    .line 1739
    const/4 v4, 0x3

    invoke-virtual {v1, v4}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v5

    .line 1740
    .local v5, "seqProfile":I
    const/4 v6, 0x6

    invoke-virtual {v1, v6}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1741
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v6

    .line 1742
    .local v6, "highBitdepth":Z
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v7

    .line 1743
    .local v7, "twelveBit":Z
    const/16 v8, 0xc

    const/16 v9, 0xa

    const/4 v10, 0x2

    if-ne v5, v10, :cond_2

    if-eqz v6, :cond_2

    .line 1744
    if-eqz v7, :cond_0

    const/16 v11, 0xc

    goto :goto_0

    :cond_0
    const/16 v11, 0xa

    :goto_0
    invoke-virtual {v0, v11}, Landroidx/media3/common/ColorInfo$Builder;->setLumaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    .line 1745
    if-eqz v7, :cond_1

    const/16 v9, 0xc

    :cond_1
    invoke-virtual {v0, v9}, Landroidx/media3/common/ColorInfo$Builder;->setChromaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    goto :goto_3

    .line 1746
    :cond_2
    if-gt v5, v10, :cond_5

    .line 1747
    if-eqz v6, :cond_3

    const/16 v11, 0xa

    goto :goto_1

    :cond_3
    const/16 v11, 0x8

    :goto_1
    invoke-virtual {v0, v11}, Landroidx/media3/common/ColorInfo$Builder;->setLumaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    .line 1748
    if-eqz v6, :cond_4

    goto :goto_2

    :cond_4
    const/16 v9, 0x8

    :goto_2
    invoke-virtual {v0, v9}, Landroidx/media3/common/ColorInfo$Builder;->setChromaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    .line 1752
    :cond_5
    :goto_3
    const/16 v9, 0xd

    invoke-virtual {v1, v9}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1755
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->skipBit()V

    .line 1756
    const/4 v11, 0x4

    invoke-virtual {v1, v11}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v12

    .line 1757
    .local v12, "obuType":I
    const-string v13, "BoxParsers"

    if-eq v12, v2, :cond_6

    .line 1758
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Unsupported obu_type: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v13, v2}, Landroidx/media3/common/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)V

    .line 1759
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v2

    return-object v2

    .line 1761
    :cond_6
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v14

    if-eqz v14, :cond_7

    .line 1762
    const-string v2, "Unsupported obu_extension_flag"

    invoke-static {v13, v2}, Landroidx/media3/common/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)V

    .line 1763
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v2

    return-object v2

    .line 1765
    :cond_7
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v14

    .line 1766
    .local v14, "obuHasSizeField":Z
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->skipBit()V

    .line 1768
    if-eqz v14, :cond_8

    invoke-virtual {v1, v3}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v15

    const/16 v9, 0x7f

    if-le v15, v9, :cond_8

    .line 1769
    const-string v2, "Excessive obu_size"

    invoke-static {v13, v2}, Landroidx/media3/common/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)V

    .line 1770
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v2

    return-object v2

    .line 1773
    :cond_8
    invoke-virtual {v1, v4}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v9

    .line 1774
    .local v9, "obuSeqHeaderSeqProfile":I
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->skipBit()V

    .line 1775
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v15

    if-eqz v15, :cond_9

    .line 1776
    const-string v2, "Unsupported reduced_still_picture_header"

    invoke-static {v13, v2}, Landroidx/media3/common/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)V

    .line 1777
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v2

    return-object v2

    .line 1779
    :cond_9
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v15

    if-eqz v15, :cond_a

    .line 1780
    const-string v2, "Unsupported timing_info_present_flag"

    invoke-static {v13, v2}, Landroidx/media3/common/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)V

    .line 1781
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v2

    return-object v2

    .line 1783
    :cond_a
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v15

    if-eqz v15, :cond_b

    .line 1784
    const-string v2, "Unsupported initial_display_delay_present_flag"

    invoke-static {v13, v2}, Landroidx/media3/common/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)V

    .line 1785
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v2

    return-object v2

    .line 1787
    :cond_b
    const/4 v13, 0x5

    invoke-virtual {v1, v13}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v15

    .line 1788
    .local v15, "operatingPointsCountMinus1":I
    const/16 v17, 0x0

    move/from16 v3, v17

    .local v3, "i":I
    :goto_4
    const/4 v4, 0x7

    if-gt v3, v15, :cond_d

    .line 1789
    invoke-virtual {v1, v8}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1790
    invoke-virtual {v1, v13}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v8

    .line 1791
    .local v8, "seqLevelIdx":I
    if-le v8, v4, :cond_c

    .line 1792
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->skipBit()V

    .line 1788
    .end local v8    # "seqLevelIdx":I
    :cond_c
    add-int/lit8 v3, v3, 0x1

    const/4 v4, 0x3

    const/16 v8, 0xc

    goto :goto_4

    .line 1795
    .end local v3    # "i":I
    :cond_d
    invoke-virtual {v1, v11}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v3

    .line 1796
    .local v3, "frameWidthBitsMinus1":I
    invoke-virtual {v1, v11}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v8

    .line 1797
    .local v8, "frameHeightBitsMinus1":I
    add-int/lit8 v11, v3, 0x1

    invoke-virtual {v1, v11}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1798
    add-int/lit8 v11, v8, 0x1

    invoke-virtual {v1, v11}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1799
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v11

    if-eqz v11, :cond_e

    .line 1800
    invoke-virtual {v1, v4}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1802
    :cond_e
    invoke-virtual {v1, v4}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1803
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v4

    .line 1804
    .local v4, "enableOrderHint":Z
    if-eqz v4, :cond_f

    .line 1805
    invoke-virtual {v1, v10}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1808
    :cond_f
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v11

    if-eqz v11, :cond_10

    .line 1809
    const/4 v11, 0x2

    goto :goto_5

    .line 1810
    :cond_10
    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v11

    :goto_5
    nop

    .line 1811
    .local v11, "seqForceScreenContentTools":I
    if-lez v11, :cond_11

    .line 1812
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v13

    if-nez v13, :cond_11

    .line 1813
    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1816
    :cond_11
    if-eqz v4, :cond_12

    .line 1817
    const/4 v13, 0x3

    invoke-virtual {v1, v13}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    goto :goto_6

    .line 1816
    :cond_12
    const/4 v13, 0x3

    .line 1819
    :goto_6
    invoke-virtual {v1, v13}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 1821
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v13

    .line 1822
    .local v13, "colorConfigHighBitdepth":Z
    if-ne v9, v10, :cond_13

    if-eqz v13, :cond_13

    .line 1823
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->skipBit()V

    .line 1826
    :cond_13
    if-eq v9, v2, :cond_14

    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v17

    if-eqz v17, :cond_14

    const/16 v17, 0x1

    goto :goto_7

    :cond_14
    const/16 v17, 0x0

    .line 1828
    .local v17, "monochrome":Z
    :goto_7
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v19

    if-eqz v19, :cond_18

    .line 1829
    const/16 v10, 0x8

    invoke-virtual {v1, v10}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v2

    .line 1830
    .local v2, "colorPrimaries":I
    move/from16 v20, v3

    .end local v3    # "frameWidthBitsMinus1":I
    .local v20, "frameWidthBitsMinus1":I
    invoke-virtual {v1, v10}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v3

    .line 1831
    .local v3, "transferCharacteristics":I
    invoke-virtual {v1, v10}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v10

    .line 1833
    .local v10, "matrixCoefficients":I
    if-nez v17, :cond_15

    move/from16 v21, v4

    const/4 v4, 0x1

    .end local v4    # "enableOrderHint":Z
    .local v21, "enableOrderHint":Z
    if-ne v2, v4, :cond_16

    const/16 v4, 0xd

    if-ne v3, v4, :cond_16

    if-nez v10, :cond_16

    .line 1837
    const/4 v4, 0x1

    const/16 v16, 0x1

    goto :goto_8

    .line 1833
    .end local v21    # "enableOrderHint":Z
    .restart local v4    # "enableOrderHint":Z
    :cond_15
    move/from16 v21, v4

    .line 1838
    .end local v4    # "enableOrderHint":Z
    .restart local v21    # "enableOrderHint":Z
    :cond_16
    const/4 v4, 0x1

    invoke-virtual {v1, v4}, Landroidx/media3/common/util/ParsableBitArray;->readBits(I)I

    move-result v16

    :goto_8
    move/from16 v18, v16

    .line 1839
    .local v18, "colorRange":I
    nop

    .line 1840
    invoke-static {v2}, Landroidx/media3/common/ColorInfo;->isoColorPrimariesToColorSpace(I)I

    move-result v4

    invoke-virtual {v0, v4}, Landroidx/media3/common/ColorInfo$Builder;->setColorSpace(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v4

    .line 1841
    move-object/from16 v22, v0

    move-object/from16 v16, v1

    move/from16 v0, v18

    const/4 v1, 0x1

    .end local v1    # "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    .end local v18    # "colorRange":I
    .local v0, "colorRange":I
    .local v16, "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    .local v22, "colorInfo":Landroidx/media3/common/ColorInfo$Builder;
    if-ne v0, v1, :cond_17

    goto :goto_9

    :cond_17
    const/4 v1, 0x2

    :goto_9
    invoke-virtual {v4, v1}, Landroidx/media3/common/ColorInfo$Builder;->setColorRange(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v1

    .line 1843
    invoke-static {v3}, Landroidx/media3/common/ColorInfo;->isoTransferCharacteristicsToColorTransfer(I)I

    move-result v4

    .line 1842
    invoke-virtual {v1, v4}, Landroidx/media3/common/ColorInfo$Builder;->setColorTransfer(I)Landroidx/media3/common/ColorInfo$Builder;

    goto :goto_a

    .line 1828
    .end local v2    # "colorPrimaries":I
    .end local v10    # "matrixCoefficients":I
    .end local v16    # "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    .end local v20    # "frameWidthBitsMinus1":I
    .end local v21    # "enableOrderHint":Z
    .end local v22    # "colorInfo":Landroidx/media3/common/ColorInfo$Builder;
    .local v0, "colorInfo":Landroidx/media3/common/ColorInfo$Builder;
    .restart local v1    # "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    .local v3, "frameWidthBitsMinus1":I
    .restart local v4    # "enableOrderHint":Z
    :cond_18
    move-object/from16 v22, v0

    move-object/from16 v16, v1

    move/from16 v20, v3

    move/from16 v21, v4

    .line 1845
    .end local v0    # "colorInfo":Landroidx/media3/common/ColorInfo$Builder;
    .end local v1    # "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    .end local v3    # "frameWidthBitsMinus1":I
    .end local v4    # "enableOrderHint":Z
    .restart local v16    # "bitArray":Landroidx/media3/common/util/ParsableBitArray;
    .restart local v20    # "frameWidthBitsMinus1":I
    .restart local v21    # "enableOrderHint":Z
    .restart local v22    # "colorInfo":Landroidx/media3/common/ColorInfo$Builder;
    :goto_a
    invoke-virtual/range {v22 .. v22}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v0

    return-object v0
.end method

.method private static parseBtrtFromParent(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    .locals 5
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I

    .line 2404
    add-int/lit8 v0, p1, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2406
    const/4 v0, 0x4

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2407
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v0

    .line 2408
    .local v0, "maxBitrate":J
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v2

    .line 2410
    .local v2, "avgBitrate":J
    new-instance v4, Landroidx/media3/extractor/mp4/BoxParser$BtrtData;

    invoke-direct {v4, v2, v3, v0, v1}, Landroidx/media3/extractor/mp4/BoxParser$BtrtData;-><init>(JJ)V

    return-object v4
.end method

.method static parseCommonEncryptionSinfFromParent(Landroidx/media3/common/util/ParsableByteArray;II)Landroid/util/Pair;
    .locals 9
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I
    .param p2, "size"    # I
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroidx/media3/common/util/ParsableByteArray;",
            "II)",
            "Landroid/util/Pair<",
            "Ljava/lang/Integer;",
            "Landroidx/media3/extractor/mp4/TrackEncryptionBox;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 2490
    add-int/lit8 v0, p1, 0x8

    .line 2491
    .local v0, "childPosition":I
    const/4 v1, -0x1

    .line 2492
    .local v1, "schemeInformationBoxPosition":I
    const/4 v2, 0x0

    .line 2493
    .local v2, "schemeInformationBoxSize":I
    const/4 v3, 0x0

    .line 2494
    .local v3, "schemeType":Ljava/lang/String;
    const/4 v4, 0x0

    .line 2495
    .local v4, "dataFormat":Ljava/lang/Integer;
    :goto_0
    sub-int v5, v0, p1

    if-ge v5, p2, :cond_3

    .line 2496
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2497
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v5

    .line 2498
    .local v5, "childAtomSize":I
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v6

    .line 2499
    .local v6, "childAtomType":I
    const v7, 0x66726d61

    if-ne v6, v7, :cond_0

    .line 2500
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v7

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    goto :goto_1

    .line 2501
    :cond_0
    const v7, 0x7363686d

    if-ne v6, v7, :cond_1

    .line 2502
    const/4 v7, 0x4

    invoke-virtual {p0, v7}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2504
    invoke-virtual {p0, v7}, Landroidx/media3/common/util/ParsableByteArray;->readString(I)Ljava/lang/String;

    move-result-object v3

    goto :goto_1

    .line 2505
    :cond_1
    const v7, 0x73636869

    if-ne v6, v7, :cond_2

    .line 2506
    move v1, v0

    .line 2507
    move v2, v5

    .line 2509
    :cond_2
    :goto_1
    add-int/2addr v0, v5

    .line 2510
    .end local v5    # "childAtomSize":I
    .end local v6    # "childAtomType":I
    goto :goto_0

    .line 2512
    :cond_3
    const-string v5, "cenc"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_5

    .line 2513
    const-string v5, "cbc1"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_5

    .line 2514
    const-string v5, "cens"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_5

    .line 2515
    const-string v5, "cbcs"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_4

    goto :goto_2

    .line 2526
    :cond_4
    const/4 v5, 0x0

    return-object v5

    .line 2516
    :cond_5
    :goto_2
    const/4 v5, 0x1

    const/4 v6, 0x0

    if-eqz v4, :cond_6

    const/4 v7, 0x1

    goto :goto_3

    :cond_6
    const/4 v7, 0x0

    :goto_3
    const-string v8, "frma atom is mandatory"

    invoke-static {v7, v8}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2517
    const/4 v7, -0x1

    if-eq v1, v7, :cond_7

    const/4 v7, 0x1

    goto :goto_4

    :cond_7
    const/4 v7, 0x0

    :goto_4
    const-string v8, "schi atom is mandatory"

    invoke-static {v7, v8}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2520
    nop

    .line 2521
    invoke-static {p0, v1, v2, v3}, Landroidx/media3/extractor/mp4/BoxParser;->parseSchiFromParent(Landroidx/media3/common/util/ParsableByteArray;IILjava/lang/String;)Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    move-result-object v7

    .line 2523
    .local v7, "encryptionBox":Landroidx/media3/extractor/mp4/TrackEncryptionBox;
    if-eqz v7, :cond_8

    goto :goto_5

    :cond_8
    const/4 v5, 0x0

    :goto_5
    const-string/jumbo v6, "tenc atom is mandatory"

    invoke-static {v5, v6}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2524
    invoke-static {v7}, Landroidx/media3/common/util/Util;->castNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    invoke-static {v4, v5}, Landroid/util/Pair;->create(Ljava/lang/Object;Ljava/lang/Object;)Landroid/util/Pair;

    move-result-object v5

    return-object v5
.end method

.method private static parseEdts(Landroidx/media3/container/Mp4Box$ContainerBox;)Landroid/util/Pair;
    .locals 11
    .param p0, "edtsAtom"    # Landroidx/media3/container/Mp4Box$ContainerBox;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroidx/media3/container/Mp4Box$ContainerBox;",
            ")",
            "Landroid/util/Pair<",
            "[J[J>;"
        }
    .end annotation

    .line 1926
    const v0, 0x656c7374

    invoke-virtual {p0, v0}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v0

    .line 1927
    .local v0, "elstAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    if-nez v0, :cond_0

    .line 1928
    const/4 v1, 0x0

    return-object v1

    .line 1930
    :cond_0
    iget-object v1, v0, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 1931
    .local v1, "elstData":Landroidx/media3/common/util/ParsableByteArray;
    const/16 v2, 0x8

    invoke-virtual {v1, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1932
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 1933
    .local v2, "fullAtom":I
    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser;->parseFullBoxVersion(I)I

    move-result v3

    .line 1934
    .local v3, "version":I
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v4

    .line 1935
    .local v4, "entryCount":I
    new-array v5, v4, [J

    .line 1936
    .local v5, "editListDurations":[J
    new-array v6, v4, [J

    .line 1937
    .local v6, "editListMediaTimes":[J
    const/4 v7, 0x0

    .local v7, "i":I
    :goto_0
    if-ge v7, v4, :cond_4

    .line 1938
    nop

    .line 1939
    const/4 v8, 0x1

    if-ne v3, v8, :cond_1

    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedLongToLong()J

    move-result-wide v9

    goto :goto_1

    :cond_1
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v9

    :goto_1
    aput-wide v9, v5, v7

    .line 1940
    if-ne v3, v8, :cond_2

    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableByteArray;->readLong()J

    move-result-wide v9

    goto :goto_2

    :cond_2
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v9

    int-to-long v9, v9

    :goto_2
    aput-wide v9, v6, v7

    .line 1941
    invoke-virtual {v1}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v9

    .line 1942
    .local v9, "mediaRateInteger":I
    if-ne v9, v8, :cond_3

    .line 1946
    const/4 v8, 0x2

    invoke-virtual {v1, v8}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1937
    .end local v9    # "mediaRateInteger":I
    add-int/lit8 v7, v7, 0x1

    goto :goto_0

    .line 1944
    .restart local v9    # "mediaRateInteger":I
    :cond_3
    new-instance v8, Ljava/lang/IllegalArgumentException;

    const-string v10, "Unsupported media rate."

    invoke-direct {v8, v10}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw v8

    .line 1948
    .end local v7    # "i":I
    .end local v9    # "mediaRateInteger":I
    :cond_4
    invoke-static {v5, v6}, Landroid/util/Pair;->create(Ljava/lang/Object;Ljava/lang/Object;)Landroid/util/Pair;

    move-result-object v7

    return-object v7
.end method

.method private static parseEsdsFromParent(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    .locals 18
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I

    .line 2347
    move-object/from16 v0, p0

    add-int/lit8 v1, p1, 0x8

    const/4 v2, 0x4

    add-int/2addr v1, v2

    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2349
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2350
    invoke-static {v0}, Landroidx/media3/extractor/mp4/BoxParser;->parseExpandableClassSize(Landroidx/media3/common/util/ParsableByteArray;)I

    .line 2351
    const/4 v3, 0x2

    invoke-virtual {v0, v3}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2353
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v4

    .line 2354
    .local v4, "flags":I
    and-int/lit16 v5, v4, 0x80

    if-eqz v5, :cond_0

    .line 2355
    invoke-virtual {v0, v3}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2357
    :cond_0
    and-int/lit8 v5, v4, 0x40

    if-eqz v5, :cond_1

    .line 2358
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v5

    invoke-virtual {v0, v5}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2360
    :cond_1
    and-int/lit8 v5, v4, 0x20

    if-eqz v5, :cond_2

    .line 2361
    invoke-virtual {v0, v3}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2365
    :cond_2
    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2366
    invoke-static {v0}, Landroidx/media3/extractor/mp4/BoxParser;->parseExpandableClassSize(Landroidx/media3/common/util/ParsableByteArray;)I

    .line 2369
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v3

    .line 2370
    .local v3, "objectTypeIndication":I
    invoke-static {v3}, Landroidx/media3/common/MimeTypes;->getMimeTypeFromMp4ObjectType(I)Ljava/lang/String;

    move-result-object v6

    .line 2371
    .local v6, "mimeType":Ljava/lang/String;
    const-string v5, "audio/mpeg"

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_6

    .line 2372
    const-string v5, "audio/vnd.dts"

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_6

    .line 2373
    const-string v5, "audio/vnd.dts.hd"

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_3

    goto :goto_1

    .line 2381
    :cond_3
    invoke-virtual {v0, v2}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2382
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v12

    .line 2383
    .local v12, "peakBitrate":J
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v14

    .line 2386
    .local v14, "bitrate":J
    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2387
    invoke-static {v0}, Landroidx/media3/extractor/mp4/BoxParser;->parseExpandableClassSize(Landroidx/media3/common/util/ParsableByteArray;)I

    move-result v1

    .line 2388
    .local v1, "initializationDataSize":I
    new-array v7, v1, [B

    .line 2389
    .local v7, "initializationData":[B
    const/4 v2, 0x0

    invoke-virtual {v0, v7, v2, v1}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2392
    new-instance v5, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;

    .line 2395
    const-wide/16 v8, -0x1

    const-wide/16 v10, 0x0

    cmp-long v2, v14, v10

    move-wide/from16 v16, v8

    if-lez v2, :cond_4

    move-wide v8, v14

    .line 2396
    :cond_4
    cmp-long v2, v12, v10

    if-lez v2, :cond_5

    move-wide v10, v12

    goto :goto_0

    :cond_5
    move-wide/from16 v10, v16

    :goto_0
    invoke-direct/range {v5 .. v11}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;-><init>(Ljava/lang/String;[BJJ)V

    .line 2392
    return-object v5

    .line 2374
    .end local v1    # "initializationDataSize":I
    .end local v7    # "initializationData":[B
    .end local v12    # "peakBitrate":J
    .end local v14    # "bitrate":J
    :cond_6
    :goto_1
    new-instance v5, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;

    const-wide/16 v8, -0x1

    const-wide/16 v10, -0x1

    const/4 v7, 0x0

    invoke-direct/range {v5 .. v11}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;-><init>(Ljava/lang/String;[BJJ)V

    return-object v5
.end method

.method private static parseExpandableClassSize(Landroidx/media3/common/util/ParsableByteArray;)I
    .locals 4
    .param p0, "data"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 2593
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v0

    .line 2594
    .local v0, "currentByte":I
    and-int/lit8 v1, v0, 0x7f

    .line 2595
    .local v1, "size":I
    :goto_0
    and-int/lit16 v2, v0, 0x80

    const/16 v3, 0x80

    if-ne v2, v3, :cond_0

    .line 2596
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v0

    .line 2597
    shl-int/lit8 v2, v1, 0x7

    and-int/lit8 v3, v0, 0x7f

    or-int v1, v2, v3

    goto :goto_0

    .line 2599
    :cond_0
    return v1
.end method

.method public static parseFullBoxFlags(I)I
    .locals 1
    .param p0, "fullBoxInt"    # I

    .line 130
    const v0, 0xffffff

    and-int/2addr v0, p0

    return v0
.end method

.method public static parseFullBoxVersion(I)I
    .locals 1
    .param p0, "fullBoxInt"    # I

    .line 125
    shr-int/lit8 v0, p0, 0x18

    and-int/lit16 v0, v0, 0xff

    return v0
.end method

.method private static parseHdlr(Landroidx/media3/common/util/ParsableByteArray;)I
    .locals 1
    .param p0, "hdlr"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 995
    const/16 v0, 0x10

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 996
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v0

    return v0
.end method

.method private static parseIlst(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/common/Metadata;
    .locals 2
    .param p0, "ilst"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "limit"    # I

    .line 884
    const/16 v0, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 885
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 886
    .local v0, "entries":Ljava/util/ArrayList;, "Ljava/util/ArrayList<Landroidx/media3/common/Metadata$Entry;>;"
    :goto_0
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v1

    if-ge v1, p1, :cond_1

    .line 887
    invoke-static {p0}, Landroidx/media3/extractor/mp4/MetadataUtil;->parseIlstElement(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/Metadata$Entry;

    move-result-object v1

    .line 888
    .local v1, "entry":Landroidx/media3/common/Metadata$Entry;
    if-eqz v1, :cond_0

    .line 889
    invoke-virtual {v0, v1}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 891
    .end local v1    # "entry":Landroidx/media3/common/Metadata$Entry;
    :cond_0
    goto :goto_0

    .line 892
    :cond_1
    invoke-virtual {v0}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x0

    goto :goto_1

    :cond_2
    new-instance v1, Landroidx/media3/common/Metadata;

    invoke-direct {v1, v0}, Landroidx/media3/common/Metadata;-><init>(Ljava/util/List;)V

    :goto_1
    return-object v1
.end method

.method private static parseMdhd(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/extractor/mp4/BoxParser$MdhdData;
    .locals 15
    .param p0, "mdhd"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 1025
    const/16 v0, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1026
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    .line 1027
    .local v1, "fullAtom":I
    invoke-static {v1}, Landroidx/media3/extractor/mp4/BoxParser;->parseFullBoxVersion(I)I

    move-result v2

    .line 1028
    .local v2, "version":I
    if-nez v2, :cond_0

    const/16 v3, 0x8

    goto :goto_0

    :cond_0
    const/16 v3, 0x10

    :goto_0
    invoke-virtual {p0, v3}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1029
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v5

    .line 1030
    .local v5, "timescale":J
    const/4 v3, 0x1

    .line 1031
    .local v3, "mediaDurationUnknown":Z
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v10

    .line 1032
    .local v10, "mediaDurationPosition":I
    if-nez v2, :cond_1

    const/4 v0, 0x4

    .line 1033
    .local v0, "mediaDurationByteCount":I
    :cond_1
    const/4 v4, 0x0

    .local v4, "i":I
    :goto_1
    if-ge v4, v0, :cond_3

    .line 1034
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v7

    add-int v8, v10, v4

    aget-byte v7, v7, v8

    const/4 v8, -0x1

    if-eq v7, v8, :cond_2

    .line 1035
    const/4 v3, 0x0

    .line 1036
    goto :goto_2

    .line 1033
    :cond_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 1040
    .end local v4    # "i":I
    :cond_3
    :goto_2
    if-eqz v3, :cond_4

    .line 1041
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1042
    const-wide v7, -0x7fffffffffffffffL    # -4.9E-324

    move-wide v13, v7

    move-wide v8, v5

    move-wide v6, v13

    .local v7, "mediaDurationUs":J
    goto :goto_4

    .line 1044
    .end local v7    # "mediaDurationUs":J
    :cond_4
    if-nez v2, :cond_5

    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v7

    goto :goto_3

    :cond_5
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedLongToLong()J

    move-result-wide v7

    .line 1045
    .local v7, "mediaDuration":J
    :goto_3
    const-wide/16 v11, 0x0

    cmp-long v4, v7, v11

    if-nez v4, :cond_6

    .line 1048
    const-wide v11, -0x7fffffffffffffffL    # -4.9E-324

    move-wide v8, v5

    move-wide v6, v11

    .local v11, "mediaDurationUs":J
    goto :goto_4

    .line 1050
    .end local v11    # "mediaDurationUs":J
    :cond_6
    move-wide v13, v7

    move-wide v8, v5

    move-wide v4, v13

    .end local v5    # "timescale":J
    .end local v7    # "mediaDuration":J
    .local v4, "mediaDuration":J
    .local v8, "timescale":J
    const-wide/32 v6, 0xf4240

    invoke-static/range {v4 .. v9}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v6

    .line 1054
    .end local v4    # "mediaDuration":J
    .local v6, "mediaDurationUs":J
    :goto_4
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v4

    invoke-static {v4}, Landroidx/media3/extractor/mp4/BoxParser;->getLanguageFromCode(I)Ljava/lang/String;

    move-result-object v4

    .line 1055
    .local v4, "language":Ljava/lang/String;
    move-wide v13, v8

    move-wide v7, v6

    move-wide v5, v13

    move-object v9, v4

    .end local v4    # "language":Ljava/lang/String;
    .end local v6    # "mediaDurationUs":J
    .end local v8    # "timescale":J
    .restart local v5    # "timescale":J
    .local v7, "mediaDurationUs":J
    .local v9, "language":Ljava/lang/String;
    new-instance v4, Landroidx/media3/extractor/mp4/BoxParser$MdhdData;

    invoke-direct/range {v4 .. v9}, Landroidx/media3/extractor/mp4/BoxParser$MdhdData;-><init>(JJLjava/lang/String;)V

    move-object v5, v4

    move-wide v6, v7

    move-object v4, v9

    move-wide v8, v13

    .end local v5    # "timescale":J
    .end local v7    # "mediaDurationUs":J
    .end local v9    # "language":Ljava/lang/String;
    .restart local v4    # "language":Ljava/lang/String;
    .restart local v6    # "mediaDurationUs":J
    .restart local v8    # "timescale":J
    return-object v5
.end method

.method public static parseMdtaFromMeta(Landroidx/media3/container/Mp4Box$ContainerBox;)Landroidx/media3/common/Metadata;
    .locals 15
    .param p0, "meta"    # Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 250
    const v0, 0x68646c72    # 4.3148E24f

    invoke-virtual {p0, v0}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v0

    .line 251
    .local v0, "hdlrAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    const v1, 0x6b657973

    invoke-virtual {p0, v1}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v1

    .line 252
    .local v1, "keysAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    const v2, 0x696c7374

    invoke-virtual {p0, v2}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v2

    .line 253
    .local v2, "ilstAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    const/4 v3, 0x0

    if-eqz v0, :cond_6

    if-eqz v1, :cond_6

    if-eqz v2, :cond_6

    iget-object v4, v0, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 256
    invoke-static {v4}, Landroidx/media3/extractor/mp4/BoxParser;->parseHdlr(Landroidx/media3/common/util/ParsableByteArray;)I

    move-result v4

    const v5, 0x6d647461

    if-eq v4, v5, :cond_0

    goto/16 :goto_4

    .line 262
    :cond_0
    iget-object v4, v1, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 263
    .local v4, "keys":Landroidx/media3/common/util/ParsableByteArray;
    const/16 v5, 0xc

    invoke-virtual {v4, v5}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 264
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v5

    .line 265
    .local v5, "entryCount":I
    new-array v6, v5, [Ljava/lang/String;

    .line 266
    .local v6, "keyNames":[Ljava/lang/String;
    const/4 v7, 0x0

    .local v7, "i":I
    :goto_0
    if-ge v7, v5, :cond_1

    .line 267
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v8

    .line 268
    .local v8, "entrySize":I
    const/4 v9, 0x4

    invoke-virtual {v4, v9}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 269
    add-int/lit8 v9, v8, -0x8

    .line 270
    .local v9, "keySize":I
    invoke-virtual {v4, v9}, Landroidx/media3/common/util/ParsableByteArray;->readString(I)Ljava/lang/String;

    move-result-object v10

    aput-object v10, v6, v7

    .line 266
    .end local v8    # "entrySize":I
    .end local v9    # "keySize":I
    add-int/lit8 v7, v7, 0x1

    goto :goto_0

    .line 274
    .end local v7    # "i":I
    :cond_1
    iget-object v7, v2, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 275
    .local v7, "ilst":Landroidx/media3/common/util/ParsableByteArray;
    const/16 v8, 0x8

    invoke-virtual {v7, v8}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 276
    new-instance v9, Ljava/util/ArrayList;

    invoke-direct {v9}, Ljava/util/ArrayList;-><init>()V

    .line 277
    .local v9, "entries":Ljava/util/ArrayList;, "Ljava/util/ArrayList<Landroidx/media3/common/Metadata$Entry;>;"
    :goto_1
    invoke-virtual {v7}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v10

    if-le v10, v8, :cond_4

    .line 278
    invoke-virtual {v7}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v10

    .line 279
    .local v10, "atomPosition":I
    invoke-virtual {v7}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v11

    .line 280
    .local v11, "atomSize":I
    invoke-virtual {v7}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v12

    add-int/lit8 v12, v12, -0x1

    .line 281
    .local v12, "keyIndex":I
    if-ltz v12, :cond_3

    array-length v13, v6

    if-ge v12, v13, :cond_3

    .line 282
    aget-object v13, v6, v12

    .line 284
    .local v13, "key":Ljava/lang/String;
    add-int v14, v10, v11

    .line 285
    invoke-static {v7, v14, v13}, Landroidx/media3/extractor/mp4/MetadataUtil;->parseMdtaMetadataEntryFromIlst(Landroidx/media3/common/util/ParsableByteArray;ILjava/lang/String;)Landroidx/media3/container/MdtaMetadataEntry;

    move-result-object v14

    .line 286
    .local v14, "entry":Landroidx/media3/common/Metadata$Entry;
    if-eqz v14, :cond_2

    .line 287
    invoke-virtual {v9, v14}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 289
    .end local v13    # "key":Ljava/lang/String;
    .end local v14    # "entry":Landroidx/media3/common/Metadata$Entry;
    :cond_2
    goto :goto_2

    .line 290
    :cond_3
    new-instance v13, Ljava/lang/StringBuilder;

    invoke-direct {v13}, Ljava/lang/StringBuilder;-><init>()V

    const-string v14, "Skipped metadata with unknown key index: "

    invoke-virtual {v13, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    invoke-virtual {v13, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v13

    invoke-virtual {v13}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v13

    const-string v14, "BoxParsers"

    invoke-static {v14, v13}, Landroidx/media3/common/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)V

    .line 292
    :goto_2
    add-int v13, v10, v11

    invoke-virtual {v7, v13}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 293
    .end local v10    # "atomPosition":I
    .end local v11    # "atomSize":I
    .end local v12    # "keyIndex":I
    goto :goto_1

    .line 294
    :cond_4
    invoke-virtual {v9}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v8

    if-eqz v8, :cond_5

    goto :goto_3

    :cond_5
    new-instance v3, Landroidx/media3/common/Metadata;

    invoke-direct {v3, v9}, Landroidx/media3/common/Metadata;-><init>(Ljava/util/List;)V

    :goto_3
    return-object v3

    .line 258
    .end local v4    # "keys":Landroidx/media3/common/util/ParsableByteArray;
    .end local v5    # "entryCount":I
    .end local v6    # "keyNames":[Ljava/lang/String;
    .end local v7    # "ilst":Landroidx/media3/common/util/ParsableByteArray;
    .end local v9    # "entries":Ljava/util/ArrayList;, "Ljava/util/ArrayList<Landroidx/media3/common/Metadata$Entry;>;"
    :cond_6
    :goto_4
    return-object v3
.end method

.method private static parseMetaDataSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIILandroidx/media3/extractor/mp4/BoxParser$StsdData;)V
    .locals 2
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "atomType"    # I
    .param p2, "position"    # I
    .param p3, "trackId"    # I
    .param p4, "out"    # Landroidx/media3/extractor/mp4/BoxParser$StsdData;

    .line 1907
    add-int/lit8 v0, p2, 0x8

    add-int/lit8 v0, v0, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1908
    const v0, 0x6d657474

    if-ne p1, v0, :cond_0

    .line 1909
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readNullTerminatedString()Ljava/lang/String;

    .line 1910
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readNullTerminatedString()Ljava/lang/String;

    move-result-object v0

    .line 1911
    .local v0, "mimeType":Ljava/lang/String;
    if-eqz v0, :cond_0

    .line 1912
    new-instance v1, Landroidx/media3/common/Format$Builder;

    invoke-direct {v1}, Landroidx/media3/common/Format$Builder;-><init>()V

    invoke-virtual {v1, p3}, Landroidx/media3/common/Format$Builder;->setId(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    invoke-virtual {v1, v0}, Landroidx/media3/common/Format$Builder;->setSampleMimeType(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    invoke-virtual {v1}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v1

    iput-object v1, p4, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    .line 1915
    .end local v0    # "mimeType":Ljava/lang/String;
    :cond_0
    return-void
.end method

.method public static parseMvhd(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/container/Mp4TimestampData;
    .locals 13
    .param p0, "mvhd"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 225
    const/16 v0, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 226
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v0

    .line 227
    .local v0, "fullAtom":I
    invoke-static {v0}, Landroidx/media3/extractor/mp4/BoxParser;->parseFullBoxVersion(I)I

    move-result v1

    .line 230
    .local v1, "version":I
    if-nez v1, :cond_0

    .line 231
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v2

    .line 232
    .local v2, "creationTimestampSeconds":J
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v4

    move-wide v7, v2

    move-wide v9, v4

    .local v4, "modificationTimestampSeconds":J
    goto :goto_0

    .line 234
    .end local v2    # "creationTimestampSeconds":J
    .end local v4    # "modificationTimestampSeconds":J
    :cond_0
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readLong()J

    move-result-wide v2

    .line 235
    .restart local v2    # "creationTimestampSeconds":J
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readLong()J

    move-result-wide v4

    move-wide v7, v2

    move-wide v9, v4

    .line 238
    .end local v2    # "creationTimestampSeconds":J
    .local v7, "creationTimestampSeconds":J
    .local v9, "modificationTimestampSeconds":J
    :goto_0
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v11

    .line 239
    .local v11, "timescale":J
    new-instance v6, Landroidx/media3/container/Mp4TimestampData;

    invoke-direct/range {v6 .. v12}, Landroidx/media3/container/Mp4TimestampData;-><init>(JJJ)V

    return-object v6
.end method

.method private static parsePaspFromParent(Landroidx/media3/common/util/ParsableByteArray;I)F
    .locals 4
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I

    .line 1952
    add-int/lit8 v0, p1, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1953
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v0

    .line 1954
    .local v0, "hSpacing":I
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v1

    .line 1955
    .local v1, "vSpacing":I
    int-to-float v2, v0

    int-to-float v3, v1

    div-float/2addr v2, v3

    return v2
.end method

.method private static parseProjFromParent(Landroidx/media3/common/util/ParsableByteArray;II)[B
    .locals 5
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I
    .param p2, "size"    # I

    .line 2578
    add-int/lit8 v0, p1, 0x8

    .line 2579
    .local v0, "childPosition":I
    :goto_0
    sub-int v1, v0, p1

    if-ge v1, p2, :cond_1

    .line 2580
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2581
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    .line 2582
    .local v1, "childAtomSize":I
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 2583
    .local v2, "childAtomType":I
    const v3, 0x70726f6a

    if-ne v2, v3, :cond_0

    .line 2584
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v3

    add-int v4, v0, v1

    invoke-static {v3, v0, v4}, Ljava/util/Arrays;->copyOfRange([BII)[B

    move-result-object v3

    return-object v3

    .line 2586
    :cond_0
    add-int/2addr v0, v1

    .line 2587
    .end local v1    # "childAtomSize":I
    .end local v2    # "childAtomType":I
    goto :goto_0

    .line 2588
    :cond_1
    const/4 v1, 0x0

    return-object v1
.end method

.method private static parseSampleEntryEncryptionData(Landroidx/media3/common/util/ParsableByteArray;II)Landroid/util/Pair;
    .locals 4
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I
    .param p2, "size"    # I
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroidx/media3/common/util/ParsableByteArray;",
            "II)",
            "Landroid/util/Pair<",
            "Ljava/lang/Integer;",
            "Landroidx/media3/extractor/mp4/TrackEncryptionBox;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 2468
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    .line 2469
    .local v0, "childPosition":I
    :goto_0
    sub-int v1, v0, p1

    if-ge v1, p2, :cond_2

    .line 2470
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2471
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    .line 2472
    .local v1, "childAtomSize":I
    if-lez v1, :cond_0

    const/4 v2, 0x1

    goto :goto_1

    :cond_0
    const/4 v2, 0x0

    :goto_1
    const-string v3, "childAtomSize must be positive"

    invoke-static {v2, v3}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2473
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 2474
    .local v2, "childAtomType":I
    const v3, 0x73696e66

    if-ne v2, v3, :cond_1

    .line 2476
    nop

    .line 2477
    invoke-static {p0, v0, v1}, Landroidx/media3/extractor/mp4/BoxParser;->parseCommonEncryptionSinfFromParent(Landroidx/media3/common/util/ParsableByteArray;II)Landroid/util/Pair;

    move-result-object v3

    .line 2478
    .local v3, "result":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Landroidx/media3/extractor/mp4/TrackEncryptionBox;>;"
    if-eqz v3, :cond_1

    .line 2479
    return-object v3

    .line 2482
    .end local v3    # "result":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Landroidx/media3/extractor/mp4/TrackEncryptionBox;>;"
    :cond_1
    add-int/2addr v0, v1

    .line 2483
    .end local v1    # "childAtomSize":I
    .end local v2    # "childAtomType":I
    goto :goto_0

    .line 2484
    :cond_2
    const/4 v1, 0x0

    return-object v1
.end method

.method private static parseSchiFromParent(Landroidx/media3/common/util/ParsableByteArray;IILjava/lang/String;)Landroidx/media3/extractor/mp4/TrackEncryptionBox;
    .locals 19
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I
    .param p2, "size"    # I
    .param p3, "schemeType"    # Ljava/lang/String;

    .line 2533
    move-object/from16 v0, p0

    add-int/lit8 v1, p1, 0x8

    .line 2534
    .local v1, "childPosition":I
    :goto_0
    sub-int v2, v1, p1

    move/from16 v3, p2

    if-ge v2, v3, :cond_4

    .line 2535
    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2536
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 2537
    .local v2, "childAtomSize":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v4

    .line 2538
    .local v4, "childAtomType":I
    const v5, 0x74656e63

    if-ne v4, v5, :cond_3

    .line 2539
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v5

    .line 2540
    .local v5, "fullAtom":I
    invoke-static {v5}, Landroidx/media3/extractor/mp4/BoxParser;->parseFullBoxVersion(I)I

    move-result v6

    .line 2541
    .local v6, "version":I
    const/4 v7, 0x1

    invoke-virtual {v0, v7}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2542
    const/4 v8, 0x0

    .line 2543
    .local v8, "defaultCryptByteBlock":I
    const/4 v9, 0x0

    .line 2544
    .local v9, "defaultSkipByteBlock":I
    if-nez v6, :cond_0

    .line 2545
    invoke-virtual {v0, v7}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    move/from16 v16, v8

    move/from16 v17, v9

    goto :goto_1

    .line 2547
    :cond_0
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v10

    .line 2548
    .local v10, "patternByte":I
    and-int/lit16 v11, v10, 0xf0

    shr-int/lit8 v8, v11, 0x4

    .line 2549
    and-int/lit8 v9, v10, 0xf

    move/from16 v16, v8

    move/from16 v17, v9

    .line 2551
    .end local v8    # "defaultCryptByteBlock":I
    .end local v9    # "defaultSkipByteBlock":I
    .end local v10    # "patternByte":I
    .local v16, "defaultCryptByteBlock":I
    .local v17, "defaultSkipByteBlock":I
    :goto_1
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v8

    const/4 v9, 0x0

    if-ne v8, v7, :cond_1

    const/4 v12, 0x1

    goto :goto_2

    :cond_1
    const/4 v12, 0x0

    .line 2552
    .local v12, "defaultIsProtected":Z
    :goto_2
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v14

    .line 2553
    .local v14, "defaultPerSampleIvSize":I
    const/16 v7, 0x10

    new-array v15, v7, [B

    .line 2554
    .local v15, "defaultKeyId":[B
    array-length v7, v15

    invoke-virtual {v0, v15, v9, v7}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 2555
    const/4 v7, 0x0

    .line 2556
    .local v7, "constantIv":[B
    if-eqz v12, :cond_2

    if-nez v14, :cond_2

    .line 2557
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v8

    .line 2558
    .local v8, "constantIvSize":I
    new-array v7, v8, [B

    .line 2559
    invoke-virtual {v0, v7, v9, v8}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    move-object/from16 v18, v7

    goto :goto_3

    .line 2561
    .end local v8    # "constantIvSize":I
    :cond_2
    move-object/from16 v18, v7

    .end local v7    # "constantIv":[B
    .local v18, "constantIv":[B
    :goto_3
    new-instance v11, Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    move-object/from16 v13, p3

    invoke-direct/range {v11 .. v18}, Landroidx/media3/extractor/mp4/TrackEncryptionBox;-><init>(ZLjava/lang/String;I[BII[B)V

    return-object v11

    .line 2570
    .end local v5    # "fullAtom":I
    .end local v6    # "version":I
    .end local v12    # "defaultIsProtected":Z
    .end local v14    # "defaultPerSampleIvSize":I
    .end local v15    # "defaultKeyId":[B
    .end local v16    # "defaultCryptByteBlock":I
    .end local v17    # "defaultSkipByteBlock":I
    .end local v18    # "constantIv":[B
    :cond_3
    add-int/2addr v1, v2

    .line 2571
    .end local v2    # "childAtomSize":I
    .end local v4    # "childAtomType":I
    goto :goto_0

    .line 2572
    :cond_4
    const/4 v2, 0x0

    return-object v2
.end method

.method public static parseStbl(Landroidx/media3/extractor/mp4/Track;Landroidx/media3/container/Mp4Box$ContainerBox;Landroidx/media3/extractor/GaplessInfoHolder;)Landroidx/media3/extractor/mp4/TrackSampleTable;
    .locals 77
    .param p0, "track"    # Landroidx/media3/extractor/mp4/Track;
    .param p1, "stblBox"    # Landroidx/media3/container/Mp4Box$ContainerBox;
    .param p2, "gaplessInfoHolder"    # Landroidx/media3/extractor/GaplessInfoHolder;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 433
    move-object/from16 v1, p0

    move-object/from16 v9, p1

    const v0, 0x7374737a

    invoke-virtual {v9, v0}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v11

    .line 434
    .local v11, "stszAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    if-eqz v11, :cond_0

    .line 435
    new-instance v2, Landroidx/media3/extractor/mp4/BoxParser$StszSampleSizeBox;

    iget-object v3, v1, Landroidx/media3/extractor/mp4/Track;->format:Landroidx/media3/common/Format;

    invoke-direct {v2, v11, v3}, Landroidx/media3/extractor/mp4/BoxParser$StszSampleSizeBox;-><init>(Landroidx/media3/container/Mp4Box$LeafBox;Landroidx/media3/common/Format;)V

    move-object v12, v2

    .local v2, "sampleSizeBox":Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;
    goto :goto_0

    .line 437
    .end local v2    # "sampleSizeBox":Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;
    :cond_0
    const v2, 0x73747a32

    invoke-virtual {v9, v2}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v2

    .line 438
    .local v2, "stz2Atom":Landroidx/media3/container/Mp4Box$LeafBox;
    if-eqz v2, :cond_38

    .line 442
    new-instance v3, Landroidx/media3/extractor/mp4/BoxParser$Stz2SampleSizeBox;

    invoke-direct {v3, v2}, Landroidx/media3/extractor/mp4/BoxParser$Stz2SampleSizeBox;-><init>(Landroidx/media3/container/Mp4Box$LeafBox;)V

    move-object v12, v3

    .line 445
    .end local v2    # "stz2Atom":Landroidx/media3/container/Mp4Box$LeafBox;
    .local v12, "sampleSizeBox":Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;
    :goto_0
    invoke-interface {v12}, Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;->getSampleCount()I

    move-result v13

    .line 446
    .local v13, "sampleCount":I
    const/4 v2, 0x0

    if-nez v13, :cond_1

    .line 447
    new-instance v0, Landroidx/media3/extractor/mp4/TrackSampleTable;

    new-array v3, v2, [J

    move-object v4, v3

    new-array v3, v2, [I

    new-array v5, v2, [J

    new-array v6, v2, [I

    const-wide/16 v7, 0x0

    move-object v2, v4

    const/4 v4, 0x0

    invoke-direct/range {v0 .. v8}, Landroidx/media3/extractor/mp4/TrackSampleTable;-><init>(Landroidx/media3/extractor/mp4/Track;[J[II[J[IJ)V

    return-object v0

    .line 457
    :cond_1
    iget v3, v1, Landroidx/media3/extractor/mp4/Track;->type:I

    const/4 v4, 0x2

    const-wide/16 v5, 0x0

    if-ne v3, v4, :cond_2

    iget-wide v7, v1, Landroidx/media3/extractor/mp4/Track;->mediaDurationUs:J

    cmp-long v3, v7, v5

    if-lez v3, :cond_2

    .line 458
    int-to-float v3, v13

    iget-wide v7, v1, Landroidx/media3/extractor/mp4/Track;->mediaDurationUs:J

    long-to-float v7, v7

    const v8, 0x49742400    # 1000000.0f

    div-float/2addr v7, v8

    div-float/2addr v3, v7

    .line 459
    .local v3, "frameRate":F
    iget-object v7, v1, Landroidx/media3/extractor/mp4/Track;->format:Landroidx/media3/common/Format;

    invoke-virtual {v7}, Landroidx/media3/common/Format;->buildUpon()Landroidx/media3/common/Format$Builder;

    move-result-object v7

    invoke-virtual {v7, v3}, Landroidx/media3/common/Format$Builder;->setFrameRate(F)Landroidx/media3/common/Format$Builder;

    move-result-object v7

    invoke-virtual {v7}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v7

    .line 460
    .local v7, "format":Landroidx/media3/common/Format;
    invoke-virtual {v1, v7}, Landroidx/media3/extractor/mp4/Track;->copyWithFormat(Landroidx/media3/common/Format;)Landroidx/media3/extractor/mp4/Track;

    move-result-object v1

    .line 464
    .end local v3    # "frameRate":F
    .end local v7    # "format":Landroidx/media3/common/Format;
    .end local p0    # "track":Landroidx/media3/extractor/mp4/Track;
    .local v1, "track":Landroidx/media3/extractor/mp4/Track;
    :cond_2
    const/4 v3, 0x0

    .line 465
    .local v3, "chunkOffsetsAreLongs":Z
    const v7, 0x7374636f

    invoke-virtual {v9, v7}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v7

    .line 466
    .local v7, "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    if-nez v7, :cond_3

    .line 467
    const/4 v3, 0x1

    .line 468
    const v8, 0x636f3634

    invoke-virtual {v9, v8}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v8

    invoke-static {v8}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    move-object v7, v8

    check-cast v7, Landroidx/media3/container/Mp4Box$LeafBox;

    .line 470
    :cond_3
    iget-object v8, v7, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 472
    .local v8, "chunkOffsets":Landroidx/media3/common/util/ParsableByteArray;
    const v14, 0x73747363

    invoke-virtual {v9, v14}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v14

    invoke-static {v14}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v14

    check-cast v14, Landroidx/media3/container/Mp4Box$LeafBox;

    iget-object v14, v14, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 474
    .local v14, "stsc":Landroidx/media3/common/util/ParsableByteArray;
    const v15, 0x73747473

    invoke-virtual {v9, v15}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v15

    invoke-static {v15}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v15

    check-cast v15, Landroidx/media3/container/Mp4Box$LeafBox;

    iget-object v15, v15, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 476
    .local v15, "stts":Landroidx/media3/common/util/ParsableByteArray;
    move-wide/from16 v16, v5

    const v5, 0x73747373

    invoke-virtual {v9, v5}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v5

    .line 477
    .local v5, "stssAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    if-eqz v5, :cond_4

    iget-object v6, v5, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    goto :goto_1

    :cond_4
    const/4 v6, 0x0

    .line 479
    .local v6, "stss":Landroidx/media3/common/util/ParsableByteArray;
    :goto_1
    const v0, 0x63747473

    invoke-virtual {v9, v0}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v0

    .line 480
    .local v0, "cttsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    if-eqz v0, :cond_5

    const/16 v19, 0x0

    iget-object v2, v0, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    move-object/from16 v18, v2

    goto :goto_2

    :cond_5
    const/16 v19, 0x0

    const/16 v18, 0x0

    :goto_2
    move-object/from16 v2, v18

    .line 483
    .local v2, "ctts":Landroidx/media3/common/util/ParsableByteArray;
    new-instance v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;

    invoke-direct {v4, v14, v8, v3}, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;-><init>(Landroidx/media3/common/util/ParsableByteArray;Landroidx/media3/common/util/ParsableByteArray;Z)V

    .line 486
    .local v4, "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    move-object/from16 p0, v0

    .end local v0    # "cttsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .local p0, "cttsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    const/16 v0, 0xc

    invoke-virtual {v15, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 487
    invoke-virtual {v15}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v18

    const/4 v0, 0x1

    add-int/lit8 v18, v18, -0x1

    .line 488
    .local v18, "remainingTimestampDeltaChanges":I
    invoke-virtual {v15}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v22

    .line 489
    .local v22, "remainingSamplesAtTimestampDelta":I
    const/16 v23, 0x1

    invoke-virtual {v15}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v0

    .line 492
    .local v0, "timestampDeltaInTimeUnits":I
    const/16 v24, 0x0

    .line 493
    .local v24, "remainingSamplesAtTimestampOffset":I
    const/16 v25, 0x0

    .line 494
    .local v25, "remainingTimestampOffsetChanges":I
    const/16 v26, 0x0

    .line 495
    .local v26, "timestampOffset":I
    if-eqz v2, :cond_6

    .line 496
    move/from16 v27, v3

    const/16 v3, 0xc

    .end local v3    # "chunkOffsetsAreLongs":Z
    .local v27, "chunkOffsetsAreLongs":Z
    invoke-virtual {v2, v3}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 497
    invoke-virtual {v2}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v25

    goto :goto_3

    .line 495
    .end local v27    # "chunkOffsetsAreLongs":Z
    .restart local v3    # "chunkOffsetsAreLongs":Z
    :cond_6
    move/from16 v27, v3

    .line 500
    .end local v3    # "chunkOffsetsAreLongs":Z
    .restart local v27    # "chunkOffsetsAreLongs":Z
    :goto_3
    const/4 v3, -0x1

    .line 501
    .local v3, "nextSynchronizationSampleIndex":I
    const/16 v28, 0x0

    .line 502
    .local v28, "remainingSynchronizationSamples":I
    if-eqz v6, :cond_8

    .line 503
    move-object/from16 v29, v2

    const/16 v2, 0xc

    .end local v2    # "ctts":Landroidx/media3/common/util/ParsableByteArray;
    .local v29, "ctts":Landroidx/media3/common/util/ParsableByteArray;
    invoke-virtual {v6, v2}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 504
    invoke-virtual {v6}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v28

    .line 505
    if-lez v28, :cond_7

    .line 506
    invoke-virtual {v6}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v2

    add-int/lit8 v3, v2, -0x1

    goto :goto_4

    .line 509
    :cond_7
    const/4 v6, 0x0

    goto :goto_4

    .line 502
    .end local v29    # "ctts":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v2    # "ctts":Landroidx/media3/common/util/ParsableByteArray;
    :cond_8
    move-object/from16 v29, v2

    .line 514
    .end local v2    # "ctts":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v29    # "ctts":Landroidx/media3/common/util/ParsableByteArray;
    :goto_4
    invoke-interface {v12}, Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;->getFixedSampleSize()I

    move-result v2

    .line 515
    .local v2, "fixedSampleSize":I
    move/from16 v21, v3

    .end local v3    # "nextSynchronizationSampleIndex":I
    .local v21, "nextSynchronizationSampleIndex":I
    iget-object v3, v1, Landroidx/media3/extractor/mp4/Track;->format:Landroidx/media3/common/Format;

    iget-object v3, v3, Landroidx/media3/common/Format;->sampleMimeType:Ljava/lang/String;

    .line 516
    .local v3, "sampleMimeType":Ljava/lang/String;
    move-object/from16 v30, v5

    .end local v5    # "stssAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .local v30, "stssAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    const/4 v5, -0x1

    if-eq v2, v5, :cond_a

    .line 518
    const-string v5, "audio/raw"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_9

    .line 519
    const-string v5, "audio/g711-mlaw"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-nez v5, :cond_9

    .line 520
    const-string v5, "audio/g711-alaw"

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_a

    :cond_9
    if-nez v18, :cond_a

    if-nez v25, :cond_a

    if-nez v28, :cond_a

    const/4 v5, 0x1

    goto :goto_5

    :cond_a
    const/4 v5, 0x0

    .line 527
    .local v5, "rechunkFixedSizeSamples":Z
    :goto_5
    const/16 v31, 0x0

    .line 530
    .local v31, "maximumSize":I
    const-wide/16 v32, 0x0

    .line 532
    .local v32, "timestampTimeUnits":J
    const-wide/16 v34, 0x0

    .line 534
    .local v34, "totalSize":J
    if-eqz v5, :cond_c

    .line 535
    move-object/from16 v36, v3

    .end local v3    # "sampleMimeType":Ljava/lang/String;
    .local v36, "sampleMimeType":Ljava/lang/String;
    iget v3, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->length:I

    new-array v3, v3, [J

    .line 536
    .local v3, "chunkOffsetsBytes":[J
    move/from16 v37, v5

    .end local v5    # "rechunkFixedSizeSamples":Z
    .local v37, "rechunkFixedSizeSamples":Z
    iget v5, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->length:I

    new-array v5, v5, [I

    .line 537
    .local v5, "chunkSampleCounts":[I
    :goto_6
    invoke-virtual {v4}, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->moveNext()Z

    move-result v38

    if-eqz v38, :cond_b

    .line 538
    move-object/from16 v38, v6

    .end local v6    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .local v38, "stss":Landroidx/media3/common/util/ParsableByteArray;
    iget v6, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->index:I

    move/from16 v40, v6

    move-object/from16 v39, v7

    .end local v7    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .local v39, "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    iget-wide v6, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->offset:J

    aput-wide v6, v3, v40

    .line 539
    iget v6, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->index:I

    iget v7, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->numSamples:I

    aput v7, v5, v6

    move-object/from16 v6, v38

    move-object/from16 v7, v39

    goto :goto_6

    .line 541
    .end local v38    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .end local v39    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .restart local v6    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v7    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    :cond_b
    move-object/from16 v38, v6

    move-object/from16 v39, v7

    .end local v6    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .end local v7    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .restart local v38    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v39    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    int-to-long v6, v0

    .line 542
    invoke-static {v2, v3, v5, v6, v7}, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker;->rechunk(I[J[IJ)Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;

    move-result-object v6

    .line 544
    .local v6, "rechunkedResults":Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;
    iget-object v7, v6, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;->offsets:[J

    .line 545
    .local v7, "offsets":[J
    move/from16 v40, v0

    .end local v0    # "timestampDeltaInTimeUnits":I
    .local v40, "timestampDeltaInTimeUnits":I
    iget-object v0, v6, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;->sizes:[I

    .line 546
    .local v0, "sizes":[I
    move-object/from16 v41, v0

    .end local v0    # "sizes":[I
    .local v41, "sizes":[I
    iget v0, v6, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;->maximumSize:I

    .line 547
    .end local v31    # "maximumSize":I
    .local v0, "maximumSize":I
    move/from16 v31, v0

    .end local v0    # "maximumSize":I
    .restart local v31    # "maximumSize":I
    iget-object v0, v6, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;->timestamps:[J

    .line 548
    .local v0, "timestamps":[J
    move-object/from16 v42, v0

    .end local v0    # "timestamps":[J
    .local v42, "timestamps":[J
    iget-object v0, v6, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;->flags:[I

    .line 549
    .local v0, "flags":[I
    move/from16 v43, v2

    move-object/from16 v44, v3

    .end local v2    # "fixedSampleSize":I
    .end local v3    # "chunkOffsetsBytes":[J
    .local v43, "fixedSampleSize":I
    .local v44, "chunkOffsetsBytes":[J
    iget-wide v2, v6, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;->duration:J

    .line 550
    .local v2, "duration":J
    iget-wide v5, v6, Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;->totalSize:J

    .line 551
    .end local v6    # "rechunkedResults":Landroidx/media3/extractor/mp4/FixedSampleSizeRechunker$Results;
    .end local v34    # "totalSize":J
    .end local v44    # "chunkOffsetsBytes":[J
    .local v5, "totalSize":J
    move-wide/from16 v45, v2

    move-wide/from16 v34, v5

    move/from16 v3, v21

    move/from16 v21, v26

    move/from16 v9, v31

    move-object/from16 v10, v42

    move-object/from16 v26, v12

    move-object/from16 v31, v15

    move/from16 v15, v25

    move-object/from16 v25, v11

    move-object v11, v0

    move/from16 v0, v40

    move/from16 v74, v24

    move-object/from16 v24, v8

    move-object/from16 v8, v41

    move-wide/from16 v40, v32

    move/from16 v32, v28

    move-object/from16 v28, v14

    move/from16 v14, v74

    move v2, v13

    goto/16 :goto_12

    .line 552
    .end local v36    # "sampleMimeType":Ljava/lang/String;
    .end local v37    # "rechunkFixedSizeSamples":Z
    .end local v38    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .end local v39    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .end local v40    # "timestampDeltaInTimeUnits":I
    .end local v41    # "sizes":[I
    .end local v42    # "timestamps":[J
    .end local v43    # "fixedSampleSize":I
    .local v0, "timestampDeltaInTimeUnits":I
    .local v2, "fixedSampleSize":I
    .local v3, "sampleMimeType":Ljava/lang/String;
    .local v5, "rechunkFixedSizeSamples":Z
    .local v6, "stss":Landroidx/media3/common/util/ParsableByteArray;
    .local v7, "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .restart local v34    # "totalSize":J
    :cond_c
    move/from16 v40, v0

    move/from16 v43, v2

    move-object/from16 v36, v3

    move/from16 v37, v5

    move-object/from16 v38, v6

    move-object/from16 v39, v7

    .end local v0    # "timestampDeltaInTimeUnits":I
    .end local v2    # "fixedSampleSize":I
    .end local v3    # "sampleMimeType":Ljava/lang/String;
    .end local v5    # "rechunkFixedSizeSamples":Z
    .end local v6    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .end local v7    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .restart local v36    # "sampleMimeType":Ljava/lang/String;
    .restart local v37    # "rechunkFixedSizeSamples":Z
    .restart local v38    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v39    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .restart local v40    # "timestampDeltaInTimeUnits":I
    .restart local v43    # "fixedSampleSize":I
    new-array v0, v13, [J

    .line 553
    .local v0, "offsets":[J
    new-array v2, v13, [I

    .line 554
    .local v2, "sizes":[I
    new-array v3, v13, [J

    .line 555
    .local v3, "timestamps":[J
    new-array v5, v13, [I

    .line 556
    .local v5, "flags":[I
    const-wide/16 v6, 0x0

    .line 557
    .local v6, "offset":J
    const/16 v41, 0x0

    .line 559
    .local v41, "remainingSamplesInChunk":I
    const/16 v42, 0x0

    move/from16 v9, v24

    move-object/from16 v24, v8

    move/from16 v8, v18

    move/from16 v18, v25

    move-object/from16 v25, v11

    move v11, v9

    move/from16 v9, v26

    move-object/from16 v26, v12

    move v12, v9

    move/from16 v9, v28

    move-object/from16 v28, v14

    move v14, v9

    move/from16 v9, v31

    move-object/from16 v31, v15

    move v15, v9

    move/from16 v9, v22

    move/from16 v10, v42

    move-wide/from16 v74, v6

    move/from16 v7, v21

    move-wide/from16 v21, v74

    move/from16 v6, v40

    .end local v22    # "remainingSamplesAtTimestampDelta":I
    .end local v40    # "timestampDeltaInTimeUnits":I
    .local v6, "timestampDeltaInTimeUnits":I
    .local v7, "nextSynchronizationSampleIndex":I
    .local v8, "remainingTimestampDeltaChanges":I
    .local v9, "remainingSamplesAtTimestampDelta":I
    .local v10, "i":I
    .local v11, "remainingSamplesAtTimestampOffset":I
    .local v12, "timestampOffset":I
    .local v14, "remainingSynchronizationSamples":I
    .local v15, "maximumSize":I
    .local v18, "remainingTimestampOffsetChanges":I
    .local v21, "offset":J
    .local v24, "chunkOffsets":Landroidx/media3/common/util/ParsableByteArray;
    .local v25, "stszAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .local v26, "sampleSizeBox":Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;
    .local v28, "stsc":Landroidx/media3/common/util/ParsableByteArray;
    .local v31, "stts":Landroidx/media3/common/util/ParsableByteArray;
    :goto_7
    move/from16 v40, v11

    .end local v11    # "remainingSamplesAtTimestampOffset":I
    .local v40, "remainingSamplesAtTimestampOffset":I
    const-string v11, "BoxParsers"

    if-ge v10, v13, :cond_15

    .line 561
    const/16 v42, 0x1

    .line 562
    .local v42, "chunkDataComplete":Z
    :goto_8
    if-nez v41, :cond_d

    invoke-virtual {v4}, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->moveNext()Z

    move-result v44

    move/from16 v42, v44

    if-eqz v44, :cond_d

    .line 563
    move/from16 v44, v8

    move/from16 v45, v9

    .end local v8    # "remainingTimestampDeltaChanges":I
    .end local v9    # "remainingSamplesAtTimestampDelta":I
    .local v44, "remainingTimestampDeltaChanges":I
    .local v45, "remainingSamplesAtTimestampDelta":I
    iget-wide v8, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->offset:J

    .line 564
    .end local v21    # "offset":J
    .local v8, "offset":J
    move-wide/from16 v21, v8

    .end local v8    # "offset":J
    .restart local v21    # "offset":J
    iget v8, v4, Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;->numSamples:I

    move/from16 v41, v8

    move/from16 v8, v44

    move/from16 v9, v45

    .end local v41    # "remainingSamplesInChunk":I
    .local v8, "remainingSamplesInChunk":I
    goto :goto_8

    .line 562
    .end local v44    # "remainingTimestampDeltaChanges":I
    .end local v45    # "remainingSamplesAtTimestampDelta":I
    .local v8, "remainingTimestampDeltaChanges":I
    .restart local v9    # "remainingSamplesAtTimestampDelta":I
    .restart local v41    # "remainingSamplesInChunk":I
    :cond_d
    move/from16 v44, v8

    move/from16 v45, v9

    .line 566
    .end local v8    # "remainingTimestampDeltaChanges":I
    .end local v9    # "remainingSamplesAtTimestampDelta":I
    .restart local v44    # "remainingTimestampDeltaChanges":I
    .restart local v45    # "remainingSamplesAtTimestampDelta":I
    if-nez v42, :cond_e

    .line 567
    const-string v8, "Unexpected end of chunk data"

    invoke-static {v11, v8}, Landroidx/media3/common/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)V

    .line 568
    move v8, v10

    .line 569
    .end local v13    # "sampleCount":I
    .local v8, "sampleCount":I
    invoke-static {v0, v8}, Ljava/util/Arrays;->copyOf([JI)[J

    move-result-object v0

    .line 570
    invoke-static {v2, v8}, Ljava/util/Arrays;->copyOf([II)[I

    move-result-object v2

    .line 571
    invoke-static {v3, v8}, Ljava/util/Arrays;->copyOf([JI)[J

    move-result-object v3

    .line 572
    invoke-static {v5, v8}, Ljava/util/Arrays;->copyOf([II)[I

    move-result-object v5

    .line 573
    move-object/from16 v46, v0

    move-object v0, v2

    move-object/from16 v48, v3

    move v13, v8

    move/from16 v2, v41

    goto/16 :goto_c

    .line 577
    .end local v8    # "sampleCount":I
    .restart local v13    # "sampleCount":I
    :cond_e
    move/from16 v11, v40

    if-eqz v29, :cond_10

    .line 578
    .end local v40    # "remainingSamplesAtTimestampOffset":I
    .restart local v11    # "remainingSamplesAtTimestampOffset":I
    :goto_9
    if-nez v11, :cond_f

    if-lez v18, :cond_f

    .line 579
    invoke-virtual/range {v29 .. v29}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v11

    .line 585
    invoke-virtual/range {v29 .. v29}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v12

    .line 586
    add-int/lit8 v18, v18, -0x1

    goto :goto_9

    .line 588
    :cond_f
    add-int/lit8 v11, v11, -0x1

    .line 591
    :cond_10
    aput-wide v21, v0, v10

    .line 592
    invoke-interface/range {v26 .. v26}, Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;->readNextSampleSize()I

    move-result v8

    aput v8, v2, v10

    .line 593
    aget v8, v2, v10

    int-to-long v8, v8

    add-long v34, v34, v8

    .line 594
    aget v8, v2, v10

    if-le v8, v15, :cond_11

    .line 595
    aget v8, v2, v10

    move v15, v8

    .line 597
    :cond_11
    int-to-long v8, v12

    add-long v8, v32, v8

    aput-wide v8, v3, v10

    .line 600
    if-nez v38, :cond_12

    const/4 v8, 0x1

    goto :goto_a

    :cond_12
    const/4 v8, 0x0

    :goto_a
    aput v8, v5, v10

    .line 601
    if-ne v10, v7, :cond_13

    .line 602
    aput v23, v5, v10

    .line 603
    add-int/lit8 v14, v14, -0x1

    .line 604
    if-lez v14, :cond_13

    .line 605
    invoke-static/range {v38 .. v38}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v8}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v8

    add-int/lit8 v7, v8, -0x1

    .line 610
    :cond_13
    int-to-long v8, v6

    add-long v32, v32, v8

    .line 611
    add-int/lit8 v9, v45, -0x1

    .line 612
    .end local v45    # "remainingSamplesAtTimestampDelta":I
    .restart local v9    # "remainingSamplesAtTimestampDelta":I
    if-nez v9, :cond_14

    if-lez v44, :cond_14

    .line 613
    invoke-virtual/range {v31 .. v31}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v8

    .line 620
    .end local v9    # "remainingSamplesAtTimestampDelta":I
    .local v8, "remainingSamplesAtTimestampDelta":I
    invoke-virtual/range {v31 .. v31}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v6

    .line 621
    add-int/lit8 v9, v44, -0x1

    move/from16 v74, v9

    move v9, v8

    move/from16 v8, v74

    .end local v44    # "remainingTimestampDeltaChanges":I
    .local v9, "remainingTimestampDeltaChanges":I
    goto :goto_b

    .line 624
    .end local v8    # "remainingSamplesAtTimestampDelta":I
    .local v9, "remainingSamplesAtTimestampDelta":I
    .restart local v44    # "remainingTimestampDeltaChanges":I
    :cond_14
    move/from16 v8, v44

    .end local v44    # "remainingTimestampDeltaChanges":I
    .local v8, "remainingTimestampDeltaChanges":I
    :goto_b
    move-object/from16 v46, v0

    .end local v0    # "offsets":[J
    .local v46, "offsets":[J
    aget v0, v2, v10

    move-object/from16 v47, v2

    move-object/from16 v48, v3

    .end local v2    # "sizes":[I
    .end local v3    # "timestamps":[J
    .local v47, "sizes":[I
    .local v48, "timestamps":[J
    int-to-long v2, v0

    add-long v21, v21, v2

    .line 625
    nop

    .end local v42    # "chunkDataComplete":Z
    add-int/lit8 v41, v41, -0x1

    .line 559
    add-int/lit8 v10, v10, 0x1

    move-object/from16 v0, v46

    move-object/from16 v2, v47

    move-object/from16 v3, v48

    goto/16 :goto_7

    .end local v11    # "remainingSamplesAtTimestampOffset":I
    .end local v46    # "offsets":[J
    .end local v47    # "sizes":[I
    .end local v48    # "timestamps":[J
    .restart local v0    # "offsets":[J
    .restart local v2    # "sizes":[I
    .restart local v3    # "timestamps":[J
    .restart local v40    # "remainingSamplesAtTimestampOffset":I
    :cond_15
    move-object/from16 v46, v0

    move-object/from16 v47, v2

    move-object/from16 v48, v3

    move/from16 v44, v8

    move/from16 v45, v9

    .end local v0    # "offsets":[J
    .end local v2    # "sizes":[I
    .end local v3    # "timestamps":[J
    .end local v8    # "remainingTimestampDeltaChanges":I
    .end local v9    # "remainingSamplesAtTimestampDelta":I
    .restart local v44    # "remainingTimestampDeltaChanges":I
    .restart local v45    # "remainingSamplesAtTimestampDelta":I
    .restart local v46    # "offsets":[J
    .restart local v47    # "sizes":[I
    .restart local v48    # "timestamps":[J
    move-object/from16 v0, v47

    move/from16 v2, v41

    .line 627
    .end local v10    # "i":I
    .end local v41    # "remainingSamplesInChunk":I
    .end local v47    # "sizes":[I
    .local v0, "sizes":[I
    .local v2, "remainingSamplesInChunk":I
    :goto_c
    int-to-long v8, v12

    add-long v8, v32, v8

    .line 631
    .local v8, "duration":J
    const/4 v3, 0x1

    .line 632
    .local v3, "isCttsValid":Z
    if-eqz v29, :cond_17

    .line 633
    :goto_d
    if-lez v18, :cond_17

    .line 634
    invoke-virtual/range {v29 .. v29}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedIntToInt()I

    move-result v10

    if-eqz v10, :cond_16

    .line 635
    const/4 v3, 0x0

    .line 636
    goto :goto_e

    .line 638
    :cond_16
    invoke-virtual/range {v29 .. v29}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    .line 639
    add-int/lit8 v18, v18, -0x1

    goto :goto_d

    .line 642
    :cond_17
    :goto_e
    if-nez v14, :cond_19

    if-nez v45, :cond_19

    if-nez v2, :cond_19

    if-nez v44, :cond_19

    if-nez v40, :cond_19

    if-nez v3, :cond_18

    goto :goto_f

    :cond_18
    move-object/from16 v41, v0

    move/from16 v3, v44

    move/from16 v10, v45

    move/from16 v45, v40

    goto :goto_11

    .line 648
    :cond_19
    :goto_f
    new-instance v10, Ljava/lang/StringBuilder;

    invoke-direct {v10}, Ljava/lang/StringBuilder;-><init>()V

    move-object/from16 v41, v0

    .end local v0    # "sizes":[I
    .local v41, "sizes":[I
    const-string v0, "Inconsistent stbl box for track "

    invoke-virtual {v10, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v10, v1, Landroidx/media3/extractor/mp4/Track;->id:I

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v10, ": remainingSynchronizationSamples "

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v14}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v10, ", remainingSamplesAtTimestampDelta "

    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    move/from16 v10, v45

    .end local v45    # "remainingSamplesAtTimestampDelta":I
    .local v10, "remainingSamplesAtTimestampDelta":I
    invoke-virtual {v0, v10}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    move/from16 v42, v3

    .end local v3    # "isCttsValid":Z
    .local v42, "isCttsValid":Z
    const-string v3, ", remainingSamplesInChunk "

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, ", remainingTimestampDeltaChanges "

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    move/from16 v3, v44

    .end local v44    # "remainingTimestampDeltaChanges":I
    .local v3, "remainingTimestampDeltaChanges":I
    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    move/from16 v44, v2

    .end local v2    # "remainingSamplesInChunk":I
    .local v44, "remainingSamplesInChunk":I
    const-string v2, ", remainingSamplesAtTimestampOffset "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    move/from16 v2, v40

    .end local v40    # "remainingSamplesAtTimestampOffset":I
    .local v2, "remainingSamplesAtTimestampOffset":I
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    .line 662
    if-nez v42, :cond_1a

    const-string v40, ", ctts invalid"

    goto :goto_10

    :cond_1a
    const-string v40, ""

    :goto_10
    move/from16 v45, v2

    move-object/from16 v2, v40

    .end local v2    # "remainingSamplesAtTimestampOffset":I
    .local v45, "remainingSamplesAtTimestampOffset":I
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 648
    invoke-static {v11, v0}, Landroidx/media3/common/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)V

    .line 666
    .end local v21    # "offset":J
    .end local v42    # "isCttsValid":Z
    .end local v44    # "remainingSamplesInChunk":I
    :goto_11
    move-object v11, v5

    move v0, v6

    move/from16 v22, v10

    move/from16 v21, v12

    move-object/from16 v10, v48

    move/from16 v74, v18

    move/from16 v18, v3

    move v3, v7

    move-object/from16 v7, v46

    move-wide/from16 v75, v32

    move/from16 v32, v14

    move/from16 v14, v45

    move-wide/from16 v45, v8

    move v9, v15

    move/from16 v15, v74

    move-object/from16 v8, v41

    move-wide/from16 v40, v75

    move v2, v13

    .end local v5    # "flags":[I
    .end local v6    # "timestampDeltaInTimeUnits":I
    .end local v12    # "timestampOffset":I
    .end local v13    # "sampleCount":I
    .end local v41    # "sizes":[I
    .end local v46    # "offsets":[J
    .end local v48    # "timestamps":[J
    .local v0, "timestampDeltaInTimeUnits":I
    .local v2, "sampleCount":I
    .local v3, "nextSynchronizationSampleIndex":I
    .local v7, "offsets":[J
    .local v8, "sizes":[I
    .local v9, "maximumSize":I
    .local v10, "timestamps":[J
    .local v11, "flags":[I
    .local v14, "remainingSamplesAtTimestampOffset":I
    .local v15, "remainingTimestampOffsetChanges":I
    .local v18, "remainingTimestampDeltaChanges":I
    .local v21, "timestampOffset":I
    .restart local v22    # "remainingSamplesAtTimestampDelta":I
    .local v32, "remainingSynchronizationSamples":I
    .local v40, "timestampTimeUnits":J
    .local v45, "duration":J
    :goto_12
    iget-wide v5, v1, Landroidx/media3/extractor/mp4/Track;->mediaDurationUs:J

    const-wide/32 v12, 0x7fffffff

    cmp-long v33, v5, v16

    if-lez v33, :cond_1c

    .line 667
    const-wide/16 v5, 0x8

    mul-long v47, v34, v5

    iget-wide v5, v1, Landroidx/media3/extractor/mp4/Track;->mediaDurationUs:J

    sget-object v53, Ljava/math/RoundingMode;->HALF_DOWN:Ljava/math/RoundingMode;

    .line 668
    const-wide/32 v49, 0xf4240

    move-wide/from16 v51, v5

    invoke-static/range {v47 .. v53}, Landroidx/media3/common/util/Util;->scaleLargeValue(JJJLjava/math/RoundingMode;)J

    move-result-wide v5

    .line 673
    .local v5, "averageBitrate":J
    cmp-long v33, v5, v16

    if-lez v33, :cond_1b

    cmp-long v33, v5, v12

    if-gez v33, :cond_1b

    .line 674
    move-wide/from16 v51, v12

    iget-object v12, v1, Landroidx/media3/extractor/mp4/Track;->format:Landroidx/media3/common/Format;

    invoke-virtual {v12}, Landroidx/media3/common/Format;->buildUpon()Landroidx/media3/common/Format$Builder;

    move-result-object v12

    long-to-int v13, v5

    invoke-virtual {v12, v13}, Landroidx/media3/common/Format$Builder;->setAverageBitrate(I)Landroidx/media3/common/Format$Builder;

    move-result-object v12

    invoke-virtual {v12}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v12

    .line 675
    .local v12, "format":Landroidx/media3/common/Format;
    invoke-virtual {v1, v12}, Landroidx/media3/extractor/mp4/Track;->copyWithFormat(Landroidx/media3/common/Format;)Landroidx/media3/extractor/mp4/Track;

    move-result-object v1

    move-object v6, v1

    goto :goto_14

    .line 673
    .end local v12    # "format":Landroidx/media3/common/Format;
    :cond_1b
    move-wide/from16 v51, v12

    goto :goto_13

    .line 666
    .end local v5    # "averageBitrate":J
    :cond_1c
    move-wide/from16 v51, v12

    .line 679
    :goto_13
    move-object v6, v1

    .end local v1    # "track":Landroidx/media3/extractor/mp4/Track;
    .local v6, "track":Landroidx/media3/extractor/mp4/Track;
    :goto_14
    move-wide/from16 v44, v45

    .end local v45    # "duration":J
    .local v44, "duration":J
    const-wide/32 v46, 0xf4240

    iget-wide v12, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    move-wide/from16 v48, v12

    invoke-static/range {v44 .. v49}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v12

    .line 681
    .local v12, "durationUs":J
    iget-object v1, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    move/from16 v33, v0

    move-object v5, v1

    .end local v0    # "timestampDeltaInTimeUnits":I
    .local v33, "timestampDeltaInTimeUnits":I
    const-wide/32 v0, 0xf4240

    if-nez v5, :cond_1d

    .line 682
    move/from16 v53, v3

    move-object/from16 v42, v4

    .end local v3    # "nextSynchronizationSampleIndex":I
    .end local v4    # "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    .local v42, "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    .local v53, "nextSynchronizationSampleIndex":I
    iget-wide v3, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    invoke-static {v10, v0, v1, v3, v4}, Landroidx/media3/common/util/Util;->scaleLargeTimestampsInPlace([JJJ)V

    .line 683
    new-instance v5, Landroidx/media3/extractor/mp4/TrackSampleTable;

    invoke-direct/range {v5 .. v13}, Landroidx/media3/extractor/mp4/TrackSampleTable;-><init>(Landroidx/media3/extractor/mp4/Track;[J[II[J[IJ)V

    move-wide v3, v12

    .end local v12    # "durationUs":J
    .local v3, "durationUs":J
    return-object v5

    .line 694
    .end local v42    # "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    .end local v53    # "nextSynchronizationSampleIndex":I
    .local v3, "nextSynchronizationSampleIndex":I
    .restart local v4    # "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    .restart local v12    # "durationUs":J
    :cond_1d
    move/from16 v53, v3

    move-object/from16 v42, v4

    move-wide v3, v12

    .end local v4    # "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    .end local v12    # "durationUs":J
    .local v3, "durationUs":J
    .restart local v42    # "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    .restart local v53    # "nextSynchronizationSampleIndex":I
    iget-object v5, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    array-length v5, v5

    const/4 v12, 0x1

    if-ne v5, v12, :cond_21

    iget v5, v6, Landroidx/media3/extractor/mp4/Track;->type:I

    if-ne v5, v12, :cond_21

    array-length v5, v10

    const/4 v12, 0x2

    if-lt v5, v12, :cond_21

    .line 697
    iget-object v5, v6, Landroidx/media3/extractor/mp4/Track;->editListMediaTimes:[J

    invoke-static {v5}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, [J

    aget-wide v47, v5, v19

    .line 698
    .local v47, "editStartTime":J
    iget-object v5, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    aget-wide v54, v5, v19

    iget-wide v12, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    iget-wide v0, v6, Landroidx/media3/extractor/mp4/Track;->movieTimescale:J

    .line 700
    move-wide/from16 v58, v0

    move-wide/from16 v56, v12

    invoke-static/range {v54 .. v59}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v0

    add-long v49, v47, v0

    .line 702
    .local v49, "editEndTime":J
    move-wide/from16 v45, v44

    move-object/from16 v44, v10

    .end local v10    # "timestamps":[J
    .local v44, "timestamps":[J
    .restart local v45    # "duration":J
    invoke-static/range {v44 .. v50}, Landroidx/media3/extractor/mp4/BoxParser;->canApplyEditWithGaplessInfo([JJJJ)Z

    move-result v0

    move-wide/from16 v44, v45

    .end local v45    # "duration":J
    .restart local v10    # "timestamps":[J
    .local v44, "duration":J
    if-eqz v0, :cond_20

    .line 703
    sub-long v54, v44, v49

    .line 704
    .local v54, "paddingTimeUnits":J
    aget-wide v0, v10, v19

    sub-long v62, v47, v0

    iget-object v0, v6, Landroidx/media3/extractor/mp4/Track;->format:Landroidx/media3/common/Format;

    iget v0, v0, Landroidx/media3/common/Format;->sampleRate:I

    int-to-long v0, v0

    iget-wide v12, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    .line 705
    move-wide/from16 v64, v0

    move-wide/from16 v66, v12

    invoke-static/range {v62 .. v67}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v0

    .line 707
    .local v0, "encoderDelay":J
    iget-object v5, v6, Landroidx/media3/extractor/mp4/Track;->format:Landroidx/media3/common/Format;

    iget v5, v5, Landroidx/media3/common/Format;->sampleRate:I

    int-to-long v12, v5

    move-wide/from16 v62, v3

    .end local v3    # "durationUs":J
    .local v62, "durationUs":J
    iget-wide v3, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    .line 708
    move-wide/from16 v58, v3

    move-wide/from16 v56, v12

    invoke-static/range {v54 .. v59}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v3

    .line 709
    .local v3, "encoderPadding":J
    cmp-long v5, v0, v16

    if-nez v5, :cond_1e

    cmp-long v5, v3, v16

    if-eqz v5, :cond_22

    :cond_1e
    cmp-long v5, v0, v51

    if-gtz v5, :cond_1f

    cmp-long v5, v3, v51

    if-gtz v5, :cond_1f

    .line 712
    long-to-int v5, v0

    move-object/from16 v12, p2

    iput v5, v12, Landroidx/media3/extractor/GaplessInfoHolder;->encoderDelay:I

    .line 713
    long-to-int v5, v3

    iput v5, v12, Landroidx/media3/extractor/GaplessInfoHolder;->encoderPadding:I

    .line 714
    move-wide/from16 v51, v0

    .end local v0    # "encoderDelay":J
    .local v51, "encoderDelay":J
    iget-wide v0, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    move-wide/from16 v56, v3

    const-wide/32 v3, 0xf4240

    .end local v3    # "encoderPadding":J
    .local v56, "encoderPadding":J
    invoke-static {v10, v3, v4, v0, v1}, Landroidx/media3/common/util/Util;->scaleLargeTimestampsInPlace([JJJ)V

    .line 715
    iget-object v0, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    aget-wide v64, v0, v19

    iget-wide v0, v6, Landroidx/media3/extractor/mp4/Track;->movieTimescale:J

    .line 716
    const-wide/32 v66, 0xf4240

    move-wide/from16 v68, v0

    invoke-static/range {v64 .. v69}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v0

    .line 718
    .local v0, "editedDurationUs":J
    new-instance v5, Landroidx/media3/extractor/mp4/TrackSampleTable;

    move-wide v12, v0

    .end local v0    # "editedDurationUs":J
    .local v12, "editedDurationUs":J
    invoke-direct/range {v5 .. v13}, Landroidx/media3/extractor/mp4/TrackSampleTable;-><init>(Landroidx/media3/extractor/mp4/Track;[J[II[J[IJ)V

    return-object v5

    .line 709
    .end local v12    # "editedDurationUs":J
    .end local v51    # "encoderDelay":J
    .end local v56    # "encoderPadding":J
    .local v0, "encoderDelay":J
    .restart local v3    # "encoderPadding":J
    :cond_1f
    move-wide/from16 v51, v0

    move-wide/from16 v56, v3

    .end local v0    # "encoderDelay":J
    .end local v3    # "encoderPadding":J
    .restart local v51    # "encoderDelay":J
    .restart local v56    # "encoderPadding":J
    goto :goto_15

    .line 702
    .end local v51    # "encoderDelay":J
    .end local v54    # "paddingTimeUnits":J
    .end local v56    # "encoderPadding":J
    .end local v62    # "durationUs":J
    .local v3, "durationUs":J
    :cond_20
    move-wide/from16 v62, v3

    .end local v3    # "durationUs":J
    .restart local v62    # "durationUs":J
    goto :goto_15

    .line 694
    .end local v47    # "editStartTime":J
    .end local v49    # "editEndTime":J
    .end local v62    # "durationUs":J
    .restart local v3    # "durationUs":J
    :cond_21
    move-wide/from16 v62, v3

    .line 724
    .end local v3    # "durationUs":J
    .restart local v62    # "durationUs":J
    :cond_22
    :goto_15
    iget-object v0, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    array-length v0, v0

    const/4 v12, 0x1

    if-ne v0, v12, :cond_24

    iget-object v0, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    aget-wide v3, v0, v19

    cmp-long v0, v3, v16

    if-nez v0, :cond_24

    .line 728
    iget-object v0, v6, Landroidx/media3/extractor/mp4/Track;->editListMediaTimes:[J

    invoke-static {v0}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [J

    aget-wide v3, v0, v19

    .line 729
    .local v3, "editStartTime":J
    const/4 v0, 0x0

    .local v0, "i":I
    :goto_16
    array-length v1, v10

    if-ge v0, v1, :cond_23

    .line 730
    aget-wide v12, v10, v0

    sub-long v46, v12, v3

    iget-wide v12, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    .line 731
    const-wide/32 v48, 0xf4240

    move-wide/from16 v50, v12

    invoke-static/range {v46 .. v51}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v12

    aput-wide v12, v10, v0

    .line 729
    add-int/lit8 v0, v0, 0x1

    goto :goto_16

    .line 734
    .end local v0    # "i":I
    :cond_23
    sub-long v46, v44, v3

    iget-wide v0, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    .line 735
    const-wide/32 v48, 0xf4240

    move-wide/from16 v50, v0

    invoke-static/range {v46 .. v51}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v12

    .line 736
    .end local v62    # "durationUs":J
    .local v12, "durationUs":J
    new-instance v5, Landroidx/media3/extractor/mp4/TrackSampleTable;

    invoke-direct/range {v5 .. v13}, Landroidx/media3/extractor/mp4/TrackSampleTable;-><init>(Landroidx/media3/extractor/mp4/Track;[J[II[J[IJ)V

    return-object v5

    .line 744
    .end local v3    # "editStartTime":J
    .end local v12    # "durationUs":J
    .restart local v62    # "durationUs":J
    :cond_24
    iget v0, v6, Landroidx/media3/extractor/mp4/Track;->type:I

    const/4 v12, 0x1

    if-ne v0, v12, :cond_25

    const/4 v0, 0x1

    goto :goto_17

    :cond_25
    const/4 v0, 0x0

    .line 747
    .local v0, "omitZeroDurationClippedSample":Z
    :goto_17
    const/4 v1, 0x0

    .line 748
    .local v1, "editedSampleCount":I
    const/4 v3, 0x0

    .line 749
    .local v3, "nextSampleIndex":I
    const/4 v4, 0x0

    .line 750
    .local v4, "copyMetadata":Z
    iget-object v5, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    array-length v5, v5

    new-array v5, v5, [I

    .line 751
    .local v5, "startIndices":[I
    iget-object v12, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    array-length v12, v12

    new-array v12, v12, [I

    .line 752
    .local v12, "endIndices":[I
    iget-object v13, v6, Landroidx/media3/extractor/mp4/Track;->editListMediaTimes:[J

    invoke-static {v13}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v13

    check-cast v13, [J

    .line 753
    .local v13, "editListMediaTimes":[J
    const/16 v46, 0x0

    move/from16 v74, v46

    move/from16 v46, v4

    move/from16 v4, v74

    .local v4, "i":I
    .local v46, "copyMetadata":Z
    :goto_18
    move-object/from16 v47, v5

    .end local v5    # "startIndices":[I
    .local v47, "startIndices":[I
    iget-object v5, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    array-length v5, v5

    if-ge v4, v5, :cond_2b

    .line 754
    move/from16 v48, v4

    .end local v4    # "i":I
    .local v48, "i":I
    aget-wide v4, v13, v48

    .line 755
    .local v4, "editMediaTime":J
    const-wide/16 v49, -0x1

    cmp-long v51, v4, v49

    if-eqz v51, :cond_2a

    .line 756
    move/from16 v49, v9

    .end local v9    # "maximumSize":I
    .local v49, "maximumSize":I
    iget-object v9, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    aget-wide v54, v9, v48

    move-object v9, v12

    move-object/from16 v50, v13

    .end local v12    # "endIndices":[I
    .end local v13    # "editListMediaTimes":[J
    .local v9, "endIndices":[I
    .local v50, "editListMediaTimes":[J
    iget-wide v12, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    move-wide/from16 v56, v12

    iget-wide v12, v6, Landroidx/media3/extractor/mp4/Track;->movieTimescale:J

    .line 757
    move-wide/from16 v58, v12

    invoke-static/range {v54 .. v59}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v12

    .line 769
    .local v12, "editDuration":J
    nop

    .line 770
    move-object/from16 v51, v9

    const/4 v9, 0x1

    .end local v9    # "endIndices":[I
    .local v51, "endIndices":[I
    invoke-static {v10, v4, v5, v9, v9}, Landroidx/media3/common/util/Util;->binarySearchFloor([JJZZ)I

    move-result v52

    aput v52, v47, v48

    .line 777
    move-wide/from16 v54, v4

    .end local v4    # "editMediaTime":J
    .local v54, "editMediaTime":J
    add-long v4, v54, v12

    .line 778
    const/4 v9, 0x0

    invoke-static {v10, v4, v5, v0, v9}, Landroidx/media3/common/util/Util;->binarySearchCeil([JJZZ)I

    move-result v4

    aput v4, v51, v48

    .line 784
    aget v4, v47, v48

    .line 785
    .local v4, "initialStartIndex":I
    :goto_19
    aget v5, v47, v48

    if-ltz v5, :cond_26

    aget v5, v47, v48

    aget v5, v11, v5

    const/16 v23, 0x1

    and-int/lit8 v5, v5, 0x1

    if-nez v5, :cond_26

    .line 786
    aget v5, v47, v48

    add-int/lit8 v5, v5, -0x1

    aput v5, v47, v48

    goto :goto_19

    .line 789
    :cond_26
    aget v5, v47, v48

    if-gez v5, :cond_27

    .line 790
    aput v4, v47, v48

    .line 791
    :goto_1a
    aget v5, v47, v48

    aget v9, v51, v48

    if-ge v5, v9, :cond_27

    aget v5, v47, v48

    aget v5, v11, v5

    const/16 v23, 0x1

    and-int/lit8 v5, v5, 0x1

    if-nez v5, :cond_27

    .line 793
    aget v5, v47, v48

    add-int/lit8 v5, v5, 0x1

    aput v5, v47, v48

    const/4 v9, 0x0

    goto :goto_1a

    .line 797
    :cond_27
    iget v5, v6, Landroidx/media3/extractor/mp4/Track;->type:I

    const/4 v9, 0x2

    if-ne v5, v9, :cond_28

    aget v5, v47, v48

    aget v9, v51, v48

    if-eq v5, v9, :cond_28

    .line 802
    :goto_1b
    aget v5, v51, v48

    array-length v9, v10

    const/16 v23, 0x1

    add-int/lit8 v9, v9, -0x1

    if-ge v5, v9, :cond_28

    aget v5, v51, v48

    add-int/lit8 v5, v5, 0x1

    aget-wide v56, v10, v5

    add-long v58, v54, v12

    cmp-long v5, v56, v58

    if-gtz v5, :cond_28

    .line 804
    aget v5, v51, v48

    add-int/lit8 v5, v5, 0x1

    aput v5, v51, v48

    goto :goto_1b

    .line 807
    :cond_28
    aget v5, v51, v48

    aget v9, v47, v48

    sub-int/2addr v5, v9

    add-int/2addr v1, v5

    .line 808
    aget v5, v47, v48

    if-eq v3, v5, :cond_29

    const/4 v5, 0x1

    goto :goto_1c

    :cond_29
    const/4 v5, 0x0

    :goto_1c
    or-int v5, v46, v5

    .line 809
    .end local v46    # "copyMetadata":Z
    .local v5, "copyMetadata":Z
    aget v3, v51, v48

    move/from16 v46, v5

    goto :goto_1d

    .line 755
    .end local v5    # "copyMetadata":Z
    .end local v49    # "maximumSize":I
    .end local v50    # "editListMediaTimes":[J
    .end local v51    # "endIndices":[I
    .end local v54    # "editMediaTime":J
    .local v4, "editMediaTime":J
    .local v9, "maximumSize":I
    .local v12, "endIndices":[I
    .restart local v13    # "editListMediaTimes":[J
    .restart local v46    # "copyMetadata":Z
    :cond_2a
    move-wide/from16 v54, v4

    move/from16 v49, v9

    move-object/from16 v51, v12

    move-object/from16 v50, v13

    .line 753
    .end local v4    # "editMediaTime":J
    .end local v9    # "maximumSize":I
    .end local v12    # "endIndices":[I
    .end local v13    # "editListMediaTimes":[J
    .restart local v49    # "maximumSize":I
    .restart local v50    # "editListMediaTimes":[J
    .restart local v51    # "endIndices":[I
    :goto_1d
    add-int/lit8 v4, v48, 0x1

    move-object/from16 v5, v47

    move/from16 v9, v49

    move-object/from16 v13, v50

    move-object/from16 v12, v51

    const/16 v19, 0x0

    .end local v48    # "i":I
    .local v4, "i":I
    goto/16 :goto_18

    .end local v49    # "maximumSize":I
    .end local v50    # "editListMediaTimes":[J
    .end local v51    # "endIndices":[I
    .restart local v9    # "maximumSize":I
    .restart local v12    # "endIndices":[I
    .restart local v13    # "editListMediaTimes":[J
    :cond_2b
    move/from16 v48, v4

    move/from16 v49, v9

    move-object/from16 v51, v12

    move-object/from16 v50, v13

    .line 812
    .end local v4    # "i":I
    .end local v9    # "maximumSize":I
    .end local v12    # "endIndices":[I
    .end local v13    # "editListMediaTimes":[J
    .restart local v49    # "maximumSize":I
    .restart local v50    # "editListMediaTimes":[J
    .restart local v51    # "endIndices":[I
    if-eq v1, v2, :cond_2c

    const/4 v12, 0x1

    goto :goto_1e

    :cond_2c
    const/4 v12, 0x0

    :goto_1e
    or-int v4, v46, v12

    .line 815
    .end local v46    # "copyMetadata":Z
    .local v4, "copyMetadata":Z
    if-eqz v4, :cond_2d

    new-array v5, v1, [J

    goto :goto_1f

    :cond_2d
    move-object v5, v7

    .line 816
    .local v5, "editedOffsets":[J
    :goto_1f
    if-eqz v4, :cond_2e

    new-array v9, v1, [I

    move-object/from16 v67, v9

    goto :goto_20

    :cond_2e
    move-object/from16 v67, v8

    :goto_20
    move-object/from16 v9, v67

    .line 817
    .local v9, "editedSizes":[I
    if-eqz v4, :cond_2f

    const/16 v19, 0x0

    goto :goto_21

    :cond_2f
    move/from16 v19, v49

    .line 818
    .local v19, "editedMaximumSize":I
    :goto_21
    if-eqz v4, :cond_30

    new-array v12, v1, [I

    move-object/from16 v70, v12

    goto :goto_22

    :cond_30
    move-object/from16 v70, v11

    :goto_22
    move-object/from16 v12, v70

    .line 819
    .local v12, "editedFlags":[I
    new-array v13, v1, [J

    .line 820
    .local v13, "editedTimestamps":[J
    const-wide/16 v54, 0x0

    .line 821
    .local v54, "pts":J
    const/16 v20, 0x0

    .line 822
    .local v20, "sampleIndex":I
    const/16 v46, 0x0

    .line 823
    .local v46, "hasPrerollSamples":Z
    const/16 v48, 0x0

    move/from16 v68, v19

    move/from16 v19, v0

    move/from16 v0, v20

    move/from16 v20, v1

    move/from16 v1, v48

    .local v0, "sampleIndex":I
    .local v1, "i":I
    .local v19, "omitZeroDurationClippedSample":Z
    .local v20, "editedSampleCount":I
    .local v68, "editedMaximumSize":I
    :goto_23
    move/from16 v48, v2

    .end local v2    # "sampleCount":I
    .local v48, "sampleCount":I
    iget-object v2, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    array-length v2, v2

    if-ge v1, v2, :cond_36

    .line 824
    iget-object v2, v6, Landroidx/media3/extractor/mp4/Track;->editListMediaTimes:[J

    aget-wide v60, v2, v1

    .line 825
    .local v60, "editMediaTime":J
    aget v2, v47, v1

    .line 826
    .local v2, "startIndex":I
    move/from16 v52, v1

    .end local v1    # "i":I
    .local v52, "i":I
    aget v1, v51, v52

    .line 827
    .local v1, "endIndex":I
    if-eqz v4, :cond_31

    .line 828
    move/from16 v73, v3

    .end local v3    # "nextSampleIndex":I
    .local v73, "nextSampleIndex":I
    sub-int v3, v1, v2

    .line 829
    .local v3, "count":I
    invoke-static {v7, v2, v5, v0, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 830
    invoke-static {v8, v2, v9, v0, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 831
    invoke-static {v11, v2, v12, v0, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    goto :goto_24

    .line 827
    .end local v73    # "nextSampleIndex":I
    .local v3, "nextSampleIndex":I
    :cond_31
    move/from16 v73, v3

    .line 833
    .end local v3    # "nextSampleIndex":I
    .restart local v73    # "nextSampleIndex":I
    :goto_24
    move v3, v2

    move/from16 v64, v0

    move/from16 v0, v68

    .end local v68    # "editedMaximumSize":I
    .local v0, "editedMaximumSize":I
    .local v3, "j":I
    .local v64, "sampleIndex":I
    :goto_25
    if-ge v3, v1, :cond_35

    .line 834
    const-wide/32 v56, 0xf4240

    move/from16 v66, v1

    move/from16 v65, v2

    .end local v1    # "endIndex":I
    .end local v2    # "startIndex":I
    .local v65, "startIndex":I
    .local v66, "endIndex":I
    iget-wide v1, v6, Landroidx/media3/extractor/mp4/Track;->movieTimescale:J

    move-wide/from16 v58, v1

    invoke-static/range {v54 .. v59}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v1

    .line 835
    .local v1, "ptsUs":J
    aget-wide v56, v10, v3

    sub-long v67, v56, v60

    move-wide/from16 v56, v1

    .end local v1    # "ptsUs":J
    .local v56, "ptsUs":J
    iget-wide v1, v6, Landroidx/media3/extractor/mp4/Track;->timescale:J

    .line 836
    const-wide/32 v69, 0xf4240

    move-wide/from16 v71, v1

    invoke-static/range {v67 .. v72}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v1

    .line 838
    .local v1, "timeInSegmentUs":J
    cmp-long v58, v1, v16

    if-gez v58, :cond_32

    .line 839
    const/16 v46, 0x1

    .line 841
    :cond_32
    add-long v58, v56, v1

    aput-wide v58, v13, v64

    .line 842
    if-eqz v4, :cond_33

    move-wide/from16 v58, v1

    .end local v1    # "timeInSegmentUs":J
    .local v58, "timeInSegmentUs":J
    aget v1, v9, v64

    if-le v1, v0, :cond_34

    .line 843
    aget v0, v8, v3

    goto :goto_26

    .line 842
    .end local v58    # "timeInSegmentUs":J
    .restart local v1    # "timeInSegmentUs":J
    :cond_33
    move-wide/from16 v58, v1

    .line 845
    .end local v1    # "timeInSegmentUs":J
    .restart local v58    # "timeInSegmentUs":J
    :cond_34
    :goto_26
    nop

    .end local v56    # "ptsUs":J
    .end local v58    # "timeInSegmentUs":J
    add-int/lit8 v64, v64, 0x1

    .line 833
    add-int/lit8 v3, v3, 0x1

    move/from16 v2, v65

    move/from16 v1, v66

    goto :goto_25

    .end local v65    # "startIndex":I
    .end local v66    # "endIndex":I
    .local v1, "endIndex":I
    .restart local v2    # "startIndex":I
    :cond_35
    move/from16 v66, v1

    move/from16 v65, v2

    .line 847
    .end local v1    # "endIndex":I
    .end local v2    # "startIndex":I
    .end local v3    # "j":I
    .restart local v65    # "startIndex":I
    .restart local v66    # "endIndex":I
    iget-object v1, v6, Landroidx/media3/extractor/mp4/Track;->editListDurations:[J

    aget-wide v2, v1, v52

    add-long v54, v54, v2

    .line 823
    .end local v60    # "editMediaTime":J
    .end local v65    # "startIndex":I
    .end local v66    # "endIndex":I
    add-int/lit8 v1, v52, 0x1

    move/from16 v68, v0

    move/from16 v2, v48

    move/from16 v0, v64

    move/from16 v3, v73

    .end local v52    # "i":I
    .local v1, "i":I
    goto :goto_23

    .end local v64    # "sampleIndex":I
    .end local v73    # "nextSampleIndex":I
    .local v0, "sampleIndex":I
    .local v3, "nextSampleIndex":I
    .restart local v68    # "editedMaximumSize":I
    :cond_36
    move/from16 v52, v1

    move/from16 v73, v3

    .line 849
    .end local v1    # "i":I
    .end local v3    # "nextSampleIndex":I
    .restart local v73    # "nextSampleIndex":I
    iget-wide v1, v6, Landroidx/media3/extractor/mp4/Track;->movieTimescale:J

    .line 850
    const-wide/32 v56, 0xf4240

    move-wide/from16 v58, v1

    invoke-static/range {v54 .. v59}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v71

    .line 851
    .local v71, "editedDurationUs":J
    if-eqz v46, :cond_37

    .line 852
    iget-object v1, v6, Landroidx/media3/extractor/mp4/Track;->format:Landroidx/media3/common/Format;

    invoke-virtual {v1}, Landroidx/media3/common/Format;->buildUpon()Landroidx/media3/common/Format$Builder;

    move-result-object v1

    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroidx/media3/common/Format$Builder;->setHasPrerollSamples(Z)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    invoke-virtual {v1}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v1

    .line 853
    .local v1, "format":Landroidx/media3/common/Format;
    invoke-virtual {v6, v1}, Landroidx/media3/extractor/mp4/Track;->copyWithFormat(Landroidx/media3/common/Format;)Landroidx/media3/extractor/mp4/Track;

    move-result-object v6

    move-object/from16 v65, v6

    goto :goto_27

    .line 851
    .end local v1    # "format":Landroidx/media3/common/Format;
    :cond_37
    move-object/from16 v65, v6

    .line 855
    .end local v6    # "track":Landroidx/media3/extractor/mp4/Track;
    .local v65, "track":Landroidx/media3/extractor/mp4/Track;
    :goto_27
    new-instance v64, Landroidx/media3/extractor/mp4/TrackSampleTable;

    move-object/from16 v66, v5

    move-object/from16 v67, v9

    move-object/from16 v70, v12

    move-object/from16 v69, v13

    .end local v5    # "editedOffsets":[J
    .end local v9    # "editedSizes":[I
    .end local v12    # "editedFlags":[I
    .end local v13    # "editedTimestamps":[J
    .local v66, "editedOffsets":[J
    .local v67, "editedSizes":[I
    .local v69, "editedTimestamps":[J
    .local v70, "editedFlags":[I
    invoke-direct/range {v64 .. v72}, Landroidx/media3/extractor/mp4/TrackSampleTable;-><init>(Landroidx/media3/extractor/mp4/Track;[J[II[J[IJ)V

    return-object v64

    .line 439
    .end local v0    # "sampleIndex":I
    .end local v4    # "copyMetadata":Z
    .end local v7    # "offsets":[J
    .end local v8    # "sizes":[I
    .end local v10    # "timestamps":[J
    .end local v14    # "remainingSamplesAtTimestampOffset":I
    .end local v15    # "remainingTimestampOffsetChanges":I
    .end local v18    # "remainingTimestampDeltaChanges":I
    .end local v19    # "omitZeroDurationClippedSample":Z
    .end local v20    # "editedSampleCount":I
    .end local v21    # "timestampOffset":I
    .end local v22    # "remainingSamplesAtTimestampDelta":I
    .end local v24    # "chunkOffsets":Landroidx/media3/common/util/ParsableByteArray;
    .end local v25    # "stszAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .end local v26    # "sampleSizeBox":Landroidx/media3/extractor/mp4/BoxParser$SampleSizeBox;
    .end local v27    # "chunkOffsetsAreLongs":Z
    .end local v28    # "stsc":Landroidx/media3/common/util/ParsableByteArray;
    .end local v29    # "ctts":Landroidx/media3/common/util/ParsableByteArray;
    .end local v30    # "stssAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .end local v31    # "stts":Landroidx/media3/common/util/ParsableByteArray;
    .end local v32    # "remainingSynchronizationSamples":I
    .end local v33    # "timestampDeltaInTimeUnits":I
    .end local v34    # "totalSize":J
    .end local v36    # "sampleMimeType":Ljava/lang/String;
    .end local v37    # "rechunkFixedSizeSamples":Z
    .end local v38    # "stss":Landroidx/media3/common/util/ParsableByteArray;
    .end local v39    # "chunkOffsetsAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .end local v40    # "timestampTimeUnits":J
    .end local v42    # "chunkIterator":Landroidx/media3/extractor/mp4/BoxParser$ChunkIterator;
    .end local v43    # "fixedSampleSize":I
    .end local v44    # "duration":J
    .end local v46    # "hasPrerollSamples":Z
    .end local v47    # "startIndices":[I
    .end local v48    # "sampleCount":I
    .end local v49    # "maximumSize":I
    .end local v50    # "editListMediaTimes":[J
    .end local v51    # "endIndices":[I
    .end local v53    # "nextSynchronizationSampleIndex":I
    .end local v54    # "pts":J
    .end local v62    # "durationUs":J
    .end local v65    # "track":Landroidx/media3/extractor/mp4/Track;
    .end local v66    # "editedOffsets":[J
    .end local v67    # "editedSizes":[I
    .end local v68    # "editedMaximumSize":I
    .end local v69    # "editedTimestamps":[J
    .end local v70    # "editedFlags":[I
    .end local v71    # "editedDurationUs":J
    .end local v73    # "nextSampleIndex":I
    .local v2, "stz2Atom":Landroidx/media3/container/Mp4Box$LeafBox;
    .local v11, "stszAtom":Landroidx/media3/container/Mp4Box$LeafBox;
    .local p0, "track":Landroidx/media3/extractor/mp4/Track;
    :cond_38
    const-string v0, "Track has no sample table size information"

    const/4 v3, 0x0

    invoke-static {v0, v3}, Landroidx/media3/common/ParserException;->createForMalformedContainer(Ljava/lang/String;Ljava/lang/Throwable;)Landroidx/media3/common/ParserException;

    move-result-object v0

    throw v0
.end method

.method private static parseStereoViewBox(Landroidx/media3/common/util/ParsableByteArray;II)Landroidx/media3/extractor/mp4/BoxParser$EyesData;
    .locals 11
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I
    .param p2, "size"    # I
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 2439
    add-int/lit8 v0, p1, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2440
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    .line 2441
    .local v0, "childPosition":I
    :goto_0
    sub-int v1, v0, p1

    if-ge v1, p2, :cond_5

    .line 2442
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2443
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    .line 2444
    .local v1, "childAtomSize":I
    const/4 v2, 0x0

    const/4 v3, 0x1

    if-lez v1, :cond_0

    const/4 v4, 0x1

    goto :goto_1

    :cond_0
    const/4 v4, 0x0

    :goto_1
    const-string v5, "childAtomSize must be positive"

    invoke-static {v4, v5}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2445
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v4

    const v5, 0x73747269

    if-ne v4, v5, :cond_4

    .line 2447
    const/4 v4, 0x4

    invoke-virtual {p0, v4}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 2448
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v4

    and-int/lit8 v4, v4, 0xf

    .line 2449
    .local v4, "striInfo":I
    new-instance v5, Landroidx/media3/extractor/mp4/BoxParser$EyesData;

    new-instance v6, Landroidx/media3/extractor/mp4/BoxParser$StriData;

    and-int/lit8 v7, v4, 0x1

    if-ne v7, v3, :cond_1

    const/4 v7, 0x1

    goto :goto_2

    :cond_1
    const/4 v7, 0x0

    :goto_2
    and-int/lit8 v8, v4, 0x2

    const/4 v9, 0x2

    if-ne v8, v9, :cond_2

    const/4 v8, 0x1

    goto :goto_3

    :cond_2
    const/4 v8, 0x0

    :goto_3
    and-int/lit8 v9, v4, 0x8

    const/16 v10, 0x8

    if-ne v9, v10, :cond_3

    const/4 v2, 0x1

    :cond_3
    invoke-direct {v6, v7, v8, v2}, Landroidx/media3/extractor/mp4/BoxParser$StriData;-><init>(ZZZ)V

    invoke-direct {v5, v6}, Landroidx/media3/extractor/mp4/BoxParser$EyesData;-><init>(Landroidx/media3/extractor/mp4/BoxParser$StriData;)V

    return-object v5

    .line 2455
    .end local v4    # "striInfo":I
    :cond_4
    add-int/2addr v0, v1

    .line 2456
    .end local v1    # "childAtomSize":I
    goto :goto_0

    .line 2457
    :cond_5
    const/4 v1, 0x0

    return-object v1
.end method

.method private static parseStsd(Landroidx/media3/common/util/ParsableByteArray;Landroidx/media3/extractor/mp4/BoxParser$TkhdData;Ljava/lang/String;Landroidx/media3/common/DrmInitData;Z)Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    .locals 11
    .param p0, "stsd"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "tkhdData"    # Landroidx/media3/extractor/mp4/BoxParser$TkhdData;
    .param p2, "language"    # Ljava/lang/String;
    .param p3, "drmInitData"    # Landroidx/media3/common/DrmInitData;
    .param p4, "isQuickTime"    # Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 1091
    const/16 v1, 0xc

    invoke-virtual {p0, v1}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1092
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v10

    .line 1093
    .local v10, "numberOfEntries":I
    new-instance v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;

    invoke-direct {v8, v10}, Landroidx/media3/extractor/mp4/BoxParser$StsdData;-><init>(I)V

    .line 1094
    .local v8, "out":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    const/4 v1, 0x0

    move v9, v1

    .local v9, "i":I
    :goto_0
    if-ge v9, v10, :cond_9

    .line 1095
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v2

    .line 1096
    .local v2, "childStartPosition":I
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v3

    .line 1097
    .local v3, "childAtomSize":I
    if-lez v3, :cond_0

    const/4 v1, 0x1

    goto :goto_1

    :cond_0
    const/4 v1, 0x0

    :goto_1
    const-string v4, "childAtomSize must be positive"

    invoke-static {v1, v4}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1098
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    .line 1099
    .local v1, "childAtomType":I
    const v4, 0x61766331

    if-eq v1, v4, :cond_7

    const v4, 0x61766333

    if-eq v1, v4, :cond_7

    const v4, 0x656e6376

    if-eq v1, v4, :cond_7

    const v4, 0x6d317620

    if-eq v1, v4, :cond_7

    const v4, 0x6d703476

    if-eq v1, v4, :cond_7

    const v4, 0x68766331

    if-eq v1, v4, :cond_7

    const v4, 0x68657631

    if-eq v1, v4, :cond_7

    const v4, 0x73323633

    if-eq v1, v4, :cond_7

    const v4, 0x48323633

    if-eq v1, v4, :cond_7

    const v4, 0x68323633

    if-eq v1, v4, :cond_7

    const v4, 0x76703038

    if-eq v1, v4, :cond_7

    const v4, 0x76703039

    if-eq v1, v4, :cond_7

    const v4, 0x61763031

    if-eq v1, v4, :cond_7

    const v4, 0x64766176

    if-eq v1, v4, :cond_7

    const v4, 0x64766131

    if-eq v1, v4, :cond_7

    const v4, 0x64766865

    if-eq v1, v4, :cond_7

    const v4, 0x64766831

    if-eq v1, v4, :cond_7

    const v4, 0x61707631

    if-ne v1, v4, :cond_1

    goto/16 :goto_4

    .line 1128
    :cond_1
    const v4, 0x6d703461

    if-eq v1, v4, :cond_6

    const v4, 0x656e6361

    if-eq v1, v4, :cond_6

    const v4, 0x61632d33

    if-eq v1, v4, :cond_6

    const v4, 0x65632d33

    if-eq v1, v4, :cond_6

    const v4, 0x61632d34

    if-eq v1, v4, :cond_6

    const v4, 0x6d6c7061

    if-eq v1, v4, :cond_6

    const v4, 0x64747363

    if-eq v1, v4, :cond_6

    const v4, 0x64747365

    if-eq v1, v4, :cond_6

    const v4, 0x64747368

    if-eq v1, v4, :cond_6

    const v4, 0x6474736c

    if-eq v1, v4, :cond_6

    const v4, 0x64747378

    if-eq v1, v4, :cond_6

    const v4, 0x73616d72

    if-eq v1, v4, :cond_6

    const v4, 0x73617762

    if-eq v1, v4, :cond_6

    const v4, 0x6c70636d

    if-eq v1, v4, :cond_6

    const v4, 0x736f7774

    if-eq v1, v4, :cond_6

    const v4, 0x74776f73

    if-eq v1, v4, :cond_6

    const v4, 0x2e6d7032

    if-eq v1, v4, :cond_6

    const v4, 0x2e6d7033

    if-eq v1, v4, :cond_6

    const v4, 0x6d686131

    if-eq v1, v4, :cond_6

    const v4, 0x6d686d31

    if-eq v1, v4, :cond_6

    const v4, 0x616c6163

    if-eq v1, v4, :cond_6

    const v4, 0x616c6177

    if-eq v1, v4, :cond_6

    const v4, 0x756c6177

    if-eq v1, v4, :cond_6

    const v4, 0x4f707573

    if-eq v1, v4, :cond_6

    const v4, 0x664c6143

    if-eq v1, v4, :cond_6

    const v4, 0x69616d66

    if-eq v1, v4, :cond_6

    const v4, 0x6970636d

    if-eq v1, v4, :cond_6

    const v4, 0x6670636d

    if-ne v1, v4, :cond_2

    goto :goto_3

    .line 1167
    :cond_2
    const v4, 0x54544d4c

    if-eq v1, v4, :cond_5

    const v4, 0x74783367

    if-eq v1, v4, :cond_5

    const v4, 0x77767474

    if-eq v1, v4, :cond_5

    const v4, 0x73747070

    if-eq v1, v4, :cond_5

    const v4, 0x63363038

    if-eq v1, v4, :cond_5

    const v4, 0x6d703473

    if-ne v1, v4, :cond_3

    goto :goto_2

    .line 1175
    :cond_3
    const v4, 0x6d657474

    if-ne v1, v4, :cond_4

    .line 1176
    invoke-static {p1}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$300(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v4

    invoke-static {p0, v1, v2, v4, v8}, Landroidx/media3/extractor/mp4/BoxParser;->parseMetaDataSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIILandroidx/media3/extractor/mp4/BoxParser$StsdData;)V

    goto :goto_5

    .line 1177
    :cond_4
    const v4, 0x63616d6d

    if-ne v1, v4, :cond_8

    .line 1178
    new-instance v4, Landroidx/media3/common/Format$Builder;

    invoke-direct {v4}, Landroidx/media3/common/Format$Builder;-><init>()V

    .line 1180
    invoke-static {p1}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$300(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v5

    invoke-virtual {v4, v5}, Landroidx/media3/common/Format$Builder;->setId(I)Landroidx/media3/common/Format$Builder;

    move-result-object v4

    .line 1181
    const-string v5, "application/x-camera-motion"

    invoke-virtual {v4, v5}, Landroidx/media3/common/Format$Builder;->setSampleMimeType(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v4

    .line 1182
    invoke-virtual {v4}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v4

    iput-object v4, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    goto :goto_5

    .line 1173
    :cond_5
    :goto_2
    move-object v0, p0

    move-object v4, p1

    move-object v5, p2

    move-object v6, v8

    .end local v8    # "out":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    .local v6, "out":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    invoke-static/range {v0 .. v6}, Landroidx/media3/extractor/mp4/BoxParser;->parseTextSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIILandroidx/media3/extractor/mp4/BoxParser$TkhdData;Ljava/lang/String;Landroidx/media3/extractor/mp4/BoxParser$StsdData;)V

    .end local v6    # "out":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    .restart local v8    # "out":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    goto :goto_5

    .line 1156
    :cond_6
    :goto_3
    nop

    .line 1161
    invoke-static {p1}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$300(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v4

    .line 1156
    move-object v0, p0

    move-object v5, p2

    move-object v7, p3

    move v6, p4

    invoke-static/range {v0 .. v9}, Landroidx/media3/extractor/mp4/BoxParser;->parseAudioSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIIILjava/lang/String;ZLandroidx/media3/common/DrmInitData;Landroidx/media3/extractor/mp4/BoxParser$StsdData;I)V

    goto :goto_5

    .line 1117
    :cond_7
    :goto_4
    nop

    .line 1122
    invoke-static {p1}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$300(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v4

    .line 1124
    invoke-static {p1}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$600(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v6

    .line 1117
    move-object v0, p0

    move-object v5, p2

    move-object v7, p3

    invoke-static/range {v0 .. v9}, Landroidx/media3/extractor/mp4/BoxParser;->parseVideoSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIIILjava/lang/String;ILandroidx/media3/common/DrmInitData;Landroidx/media3/extractor/mp4/BoxParser$StsdData;I)V

    .line 1184
    :cond_8
    :goto_5
    add-int v4, v2, v3

    invoke-virtual {p0, v4}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1094
    .end local v1    # "childAtomType":I
    .end local v2    # "childStartPosition":I
    .end local v3    # "childAtomSize":I
    add-int/lit8 v9, v9, 0x1

    goto/16 :goto_0

    .line 1186
    .end local v9    # "i":I
    :cond_9
    return-object v8
.end method

.method private static parseTextSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIILandroidx/media3/extractor/mp4/BoxParser$TkhdData;Ljava/lang/String;Landroidx/media3/extractor/mp4/BoxParser$StsdData;)V
    .locals 11
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "atomType"    # I
    .param p2, "position"    # I
    .param p3, "atomSize"    # I
    .param p4, "tkhdData"    # Landroidx/media3/extractor/mp4/BoxParser$TkhdData;
    .param p5, "language"    # Ljava/lang/String;
    .param p6, "out"    # Landroidx/media3/extractor/mp4/BoxParser$StsdData;

    .line 1197
    move-object/from16 v0, p6

    add-int/lit8 v1, p2, 0x8

    add-int/lit8 v1, v1, 0x8

    invoke-virtual {p0, v1}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1200
    const/4 v1, 0x0

    .line 1201
    .local v1, "initializationData":Lcom/google/common/collect/ImmutableList;, "Lcom/google/common/collect/ImmutableList<[B>;"
    const-wide v2, 0x7fffffffffffffffL

    .line 1203
    .local v2, "subsampleOffsetUs":J
    const/4 v4, 0x0

    .line 1204
    .local v4, "mimeType":Ljava/lang/String;
    const v5, 0x54544d4c

    if-ne p1, v5, :cond_0

    .line 1205
    const-string v4, "application/ttml+xml"

    goto/16 :goto_2

    .line 1206
    :cond_0
    const v5, 0x74783367

    if-ne p1, v5, :cond_1

    .line 1207
    const-string v4, "application/x-quicktime-tx3g"

    .line 1208
    add-int/lit8 v5, p3, -0x8

    add-int/lit8 v5, v5, -0x8

    .line 1209
    .local v5, "sampleDescriptionLength":I
    new-array v6, v5, [B

    .line 1210
    .local v6, "sampleDescriptionData":[B
    const/4 v7, 0x0

    invoke-virtual {p0, v6, v7, v5}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 1211
    invoke-static {v6}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v1

    .line 1212
    .end local v5    # "sampleDescriptionLength":I
    .end local v6    # "sampleDescriptionData":[B
    goto :goto_2

    :cond_1
    const v5, 0x77767474

    if-ne p1, v5, :cond_2

    .line 1213
    const-string v4, "application/x-mp4-vtt"

    goto :goto_2

    .line 1214
    :cond_2
    const v5, 0x73747070

    if-ne p1, v5, :cond_3

    .line 1215
    const-string v4, "application/ttml+xml"

    .line 1216
    const-wide/16 v2, 0x0

    goto :goto_2

    .line 1217
    :cond_3
    const v5, 0x63363038

    if-ne p1, v5, :cond_4

    .line 1219
    const-string v4, "application/x-mp4-cea-608"

    .line 1220
    const/4 v5, 0x1

    iput v5, v0, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->requiredSampleTransformation:I

    goto :goto_2

    .line 1221
    :cond_4
    const v5, 0x6d703473

    if-ne p1, v5, :cond_9

    .line 1222
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v5

    .line 1223
    .local v5, "pos":I
    const/4 v6, 0x4

    invoke-virtual {p0, v6}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1224
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v6

    .line 1225
    .local v6, "childAtomType":I
    const v7, 0x65736473

    if-ne v6, v7, :cond_7

    .line 1226
    invoke-static {p0, v5}, Landroidx/media3/extractor/mp4/BoxParser;->parseEsdsFromParent(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/extractor/mp4/BoxParser$EsdsData;

    move-result-object v7

    .line 1227
    .local v7, "esds":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    invoke-static {v7}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$700(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)[B

    move-result-object v8

    if-eqz v8, :cond_6

    invoke-static {v7}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$700(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)[B

    move-result-object v8

    array-length v8, v8

    const/16 v9, 0x40

    if-eq v8, v9, :cond_5

    goto :goto_0

    .line 1230
    :cond_5
    const-string v4, "application/vobsub"

    .line 1231
    invoke-static {v7}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$700(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)[B

    move-result-object v8

    invoke-static {p4}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$800(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v9

    invoke-static {p4}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$900(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v10

    invoke-static {v8, v9, v10}, Landroidx/media3/extractor/mp4/BoxParser;->formatVobsubIdx([BII)Ljava/lang/String;

    move-result-object v8

    .line 1232
    .local v8, "idx":Ljava/lang/String;
    invoke-static {v8}, Landroidx/media3/common/util/Util;->getUtf8Bytes(Ljava/lang/String;)[B

    move-result-object v9

    invoke-static {v9}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v1

    goto :goto_1

    .line 1228
    .end local v8    # "idx":Ljava/lang/String;
    :cond_6
    :goto_0
    return-void

    .line 1234
    .end local v5    # "pos":I
    .end local v6    # "childAtomType":I
    .end local v7    # "esds":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    :cond_7
    :goto_1
    nop

    .line 1239
    :goto_2
    if-eqz v4, :cond_8

    .line 1240
    new-instance v5, Landroidx/media3/common/Format$Builder;

    invoke-direct {v5}, Landroidx/media3/common/Format$Builder;-><init>()V

    .line 1242
    invoke-static {p4}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$300(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v6

    invoke-virtual {v5, v6}, Landroidx/media3/common/Format$Builder;->setId(I)Landroidx/media3/common/Format$Builder;

    move-result-object v5

    .line 1243
    invoke-virtual {v5, v4}, Landroidx/media3/common/Format$Builder;->setSampleMimeType(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v5

    .line 1244
    move-object/from16 v6, p5

    invoke-virtual {v5, v6}, Landroidx/media3/common/Format$Builder;->setLanguage(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v5

    .line 1245
    invoke-virtual {v5, v2, v3}, Landroidx/media3/common/Format$Builder;->setSubsampleOffsetUs(J)Landroidx/media3/common/Format$Builder;

    move-result-object v5

    .line 1246
    invoke-virtual {v5, v1}, Landroidx/media3/common/Format$Builder;->setInitializationData(Ljava/util/List;)Landroidx/media3/common/Format$Builder;

    move-result-object v5

    .line 1247
    invoke-virtual {v5}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v5

    iput-object v5, v0, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    goto :goto_3

    .line 1239
    :cond_8
    move-object/from16 v6, p5

    .line 1249
    :goto_3
    return-void

    .line 1236
    :cond_9
    move-object/from16 v6, p5

    new-instance v5, Ljava/lang/IllegalStateException;

    invoke-direct {v5}, Ljava/lang/IllegalStateException;-><init>()V

    throw v5
.end method

.method private static parseTkhd(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/extractor/mp4/BoxParser$TkhdData;
    .locals 20
    .param p0, "tkhd"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 923
    move-object/from16 v0, p0

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 924
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 925
    .local v2, "fullAtom":I
    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser;->parseFullBoxVersion(I)I

    move-result v3

    .line 927
    .local v3, "version":I
    if-nez v3, :cond_0

    const/16 v5, 0x8

    goto :goto_0

    :cond_0
    const/16 v5, 0x10

    :goto_0
    invoke-virtual {v0, v5}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 928
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v7

    .line 930
    .local v7, "trackId":I
    const/4 v5, 0x4

    invoke-virtual {v0, v5}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 931
    const/4 v6, 0x1

    .line 932
    .local v6, "durationUnknown":Z
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v14

    .line 933
    .local v14, "durationPosition":I
    if-nez v3, :cond_1

    const/4 v1, 0x4

    .line 934
    .local v1, "durationByteCount":I
    :cond_1
    const/4 v8, 0x0

    .local v8, "i":I
    :goto_1
    if-ge v8, v1, :cond_3

    .line 935
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v9

    add-int v10, v14, v8

    aget-byte v9, v9, v10

    const/4 v10, -0x1

    if-eq v9, v10, :cond_2

    .line 936
    const/4 v6, 0x0

    .line 937
    move v15, v6

    goto :goto_2

    .line 934
    :cond_2
    add-int/lit8 v8, v8, 0x1

    goto :goto_1

    :cond_3
    move v15, v6

    .line 941
    .end local v6    # "durationUnknown":Z
    .end local v8    # "i":I
    .local v15, "durationUnknown":Z
    :goto_2
    if-eqz v15, :cond_4

    .line 942
    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 943
    const-wide v8, -0x7fffffffffffffffL    # -4.9E-324

    .local v8, "duration":J
    goto :goto_4

    .line 945
    .end local v8    # "duration":J
    :cond_4
    if-nez v3, :cond_5

    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v8

    goto :goto_3

    :cond_5
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedLongToLong()J

    move-result-wide v8

    .line 946
    .restart local v8    # "duration":J
    :goto_3
    const-wide/16 v10, 0x0

    cmp-long v6, v8, v10

    if-nez v6, :cond_6

    .line 949
    const-wide v8, -0x7fffffffffffffffL    # -4.9E-324

    .line 953
    :cond_6
    :goto_4
    const/16 v6, 0xa

    invoke-virtual {v0, v6}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 954
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v10

    .line 955
    .local v10, "alternateGroup":I
    invoke-virtual {v0, v5}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 956
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v6

    .line 957
    .local v6, "a00":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v11

    .line 958
    .local v11, "a01":I
    invoke-virtual {v0, v5}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 959
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v5

    .line 960
    .local v5, "a10":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v12

    .line 967
    .local v12, "a11":I
    const/high16 v13, 0x10000

    .line 968
    .local v13, "fixedOne":I
    if-nez v6, :cond_8

    if-ne v11, v13, :cond_8

    neg-int v4, v13

    if-eq v5, v4, :cond_7

    if-ne v5, v13, :cond_8

    :cond_7
    if-nez v12, :cond_8

    .line 969
    const/16 v4, 0x5a

    .local v4, "rotationDegrees":I
    goto :goto_5

    .line 970
    .end local v4    # "rotationDegrees":I
    :cond_8
    if-nez v6, :cond_a

    neg-int v4, v13

    if-ne v11, v4, :cond_a

    if-eq v5, v13, :cond_9

    neg-int v4, v13

    if-ne v5, v4, :cond_a

    :cond_9
    if-nez v12, :cond_a

    .line 971
    const/16 v4, 0x10e

    .restart local v4    # "rotationDegrees":I
    goto :goto_5

    .line 972
    .end local v4    # "rotationDegrees":I
    :cond_a
    neg-int v4, v13

    if-eq v6, v4, :cond_b

    if-ne v6, v13, :cond_c

    :cond_b
    if-nez v11, :cond_c

    if-nez v5, :cond_c

    neg-int v4, v13

    if-ne v12, v4, :cond_c

    .line 973
    const/16 v4, 0xb4

    .restart local v4    # "rotationDegrees":I
    goto :goto_5

    .line 976
    .end local v4    # "rotationDegrees":I
    :cond_c
    const/4 v4, 0x0

    .line 979
    .restart local v4    # "rotationDegrees":I
    :goto_5
    move/from16 v17, v1

    const/16 v1, 0x10

    .end local v1    # "durationByteCount":I
    .local v17, "durationByteCount":I
    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 981
    move v1, v12

    .end local v12    # "a11":I
    .local v1, "a11":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v12

    .line 982
    .local v12, "width":I
    move/from16 v16, v1

    .end local v1    # "a11":I
    .local v16, "a11":I
    const/4 v1, 0x2

    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 983
    move v1, v13

    .end local v13    # "fixedOne":I
    .local v1, "fixedOne":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v13

    .line 985
    .local v13, "height":I
    move/from16 v18, v6

    .end local v6    # "a00":I
    .local v18, "a00":I
    new-instance v6, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;

    move/from16 v19, v4

    move v4, v1

    move v1, v11

    move/from16 v11, v19

    .local v1, "a01":I
    .local v4, "fixedOne":I
    .local v11, "rotationDegrees":I
    invoke-direct/range {v6 .. v13}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;-><init>(IJIIII)V

    return-object v6
.end method

.method public static parseTrak(Landroidx/media3/container/Mp4Box$ContainerBox;Landroidx/media3/container/Mp4Box$LeafBox;JLandroidx/media3/common/DrmInitData;ZZ)Landroidx/media3/extractor/mp4/Track;
    .locals 28
    .param p0, "trak"    # Landroidx/media3/container/Mp4Box$ContainerBox;
    .param p1, "mvhd"    # Landroidx/media3/container/Mp4Box$LeafBox;
    .param p2, "duration"    # J
    .param p4, "drmInitData"    # Landroidx/media3/common/DrmInitData;
    .param p5, "ignoreEditLists"    # Z
    .param p6, "isQuickTime"    # Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 343
    move-object/from16 v0, p0

    const v1, 0x6d646961

    invoke-virtual {v0, v1}, Landroidx/media3/container/Mp4Box$ContainerBox;->getContainerBoxOfType(I)Landroidx/media3/container/Mp4Box$ContainerBox;

    move-result-object v1

    invoke-static {v1}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 345
    .local v1, "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    nop

    .line 346
    const v2, 0x68646c72    # 4.3148E24f

    invoke-virtual {v1, v2}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v2

    invoke-static {v2}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroidx/media3/container/Mp4Box$LeafBox;

    iget-object v2, v2, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser;->parseHdlr(Landroidx/media3/common/util/ParsableByteArray;)I

    move-result v2

    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser;->getTrackTypeForHdlr(I)I

    move-result v5

    .line 347
    .local v5, "trackType":I
    const/4 v2, -0x1

    const/4 v3, 0x0

    if-ne v5, v2, :cond_0

    .line 348
    return-object v3

    .line 351
    :cond_0
    const v2, 0x746b6864

    invoke-virtual {v0, v2}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v2

    invoke-static {v2}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroidx/media3/container/Mp4Box$LeafBox;

    iget-object v2, v2, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser;->parseTkhd(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/extractor/mp4/BoxParser$TkhdData;

    move-result-object v2

    .line 352
    .local v2, "tkhdData":Landroidx/media3/extractor/mp4/BoxParser$TkhdData;
    const-wide v6, -0x7fffffffffffffffL    # -4.9E-324

    cmp-long v4, p2, v6

    if-nez v4, :cond_1

    .line 353
    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$000(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)J

    move-result-wide v8

    move-wide v10, v8

    .end local p2    # "duration":J
    .local v8, "duration":J
    goto :goto_0

    .line 352
    .end local v8    # "duration":J
    .restart local p2    # "duration":J
    :cond_1
    move-wide/from16 v10, p2

    .line 355
    .end local p2    # "duration":J
    .local v10, "duration":J
    :goto_0
    move-object/from16 v4, p1

    iget-object v8, v4, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    invoke-static {v8}, Landroidx/media3/extractor/mp4/BoxParser;->parseMvhd(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/container/Mp4TimestampData;

    move-result-object v8

    iget-wide v14, v8, Landroidx/media3/container/Mp4TimestampData;->timescale:J

    .line 357
    .local v14, "movieTimescale":J
    cmp-long v8, v10, v6

    if-nez v8, :cond_2

    .line 358
    const-wide v6, -0x7fffffffffffffffL    # -4.9E-324

    move-wide/from16 v20, v10

    move-wide v10, v6

    .local v6, "durationUs":J
    goto :goto_1

    .line 360
    .end local v6    # "durationUs":J
    :cond_2
    const-wide/32 v12, 0xf4240

    invoke-static/range {v10 .. v15}, Landroidx/media3/common/util/Util;->scaleLargeTimestamp(JJJ)J

    move-result-wide v6

    move-wide/from16 v20, v10

    move-wide v10, v6

    .line 362
    .local v10, "durationUs":J
    .local v20, "duration":J
    :goto_1
    nop

    .line 364
    const v6, 0x6d696e66

    invoke-virtual {v1, v6}, Landroidx/media3/container/Mp4Box$ContainerBox;->getContainerBoxOfType(I)Landroidx/media3/container/Mp4Box$ContainerBox;

    move-result-object v6

    invoke-static {v6}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 365
    const v7, 0x7374626c

    invoke-virtual {v6, v7}, Landroidx/media3/container/Mp4Box$ContainerBox;->getContainerBoxOfType(I)Landroidx/media3/container/Mp4Box$ContainerBox;

    move-result-object v6

    .line 363
    invoke-static {v6}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 367
    .local v6, "stbl":Landroidx/media3/container/Mp4Box$ContainerBox;
    const v7, 0x6d646864

    invoke-virtual {v1, v7}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v7

    invoke-static {v7}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Landroidx/media3/container/Mp4Box$LeafBox;

    iget-object v7, v7, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    invoke-static {v7}, Landroidx/media3/extractor/mp4/BoxParser;->parseMdhd(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/extractor/mp4/BoxParser$MdhdData;

    move-result-object v22

    .line 368
    .local v22, "mdhdData":Landroidx/media3/extractor/mp4/BoxParser$MdhdData;
    const v7, 0x73747364

    invoke-virtual {v6, v7}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v7

    .line 369
    .local v7, "stsd":Landroidx/media3/container/Mp4Box$LeafBox;
    if-eqz v7, :cond_9

    .line 373
    iget-object v8, v7, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    invoke-static/range {v22 .. v22}, Landroidx/media3/extractor/mp4/BoxParser$MdhdData;->access$100(Landroidx/media3/extractor/mp4/BoxParser$MdhdData;)Ljava/lang/String;

    move-result-object v9

    move-object/from16 v12, p4

    move/from16 v13, p6

    invoke-static {v8, v2, v9, v12, v13}, Landroidx/media3/extractor/mp4/BoxParser;->parseStsd(Landroidx/media3/common/util/ParsableByteArray;Landroidx/media3/extractor/mp4/BoxParser$TkhdData;Ljava/lang/String;Landroidx/media3/common/DrmInitData;Z)Landroidx/media3/extractor/mp4/BoxParser$StsdData;

    move-result-object v8

    .line 374
    .local v8, "stsdData":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    const/4 v9, 0x0

    .line 375
    .local v9, "editListDurations":[J
    const/16 v16, 0x0

    .line 376
    .local v16, "editListMediaTimes":[J
    if-nez p5, :cond_5

    .line 377
    move-object/from16 v17, v3

    const v3, 0x65647473

    invoke-virtual {v0, v3}, Landroidx/media3/container/Mp4Box$ContainerBox;->getContainerBoxOfType(I)Landroidx/media3/container/Mp4Box$ContainerBox;

    move-result-object v3

    .line 378
    .local v3, "edtsAtom":Landroidx/media3/container/Mp4Box$ContainerBox;
    if-eqz v3, :cond_4

    .line 379
    invoke-static {v3}, Landroidx/media3/extractor/mp4/BoxParser;->parseEdts(Landroidx/media3/container/Mp4Box$ContainerBox;)Landroid/util/Pair;

    move-result-object v0

    .line 380
    .local v0, "edtsData":Landroid/util/Pair;, "Landroid/util/Pair<[J[J>;"
    if-eqz v0, :cond_3

    .line 381
    move-object/from16 v23, v1

    .end local v1    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .local v23, "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    iget-object v1, v0, Landroid/util/Pair;->first:Ljava/lang/Object;

    move-object v9, v1

    check-cast v9, [J

    .line 382
    iget-object v1, v0, Landroid/util/Pair;->second:Ljava/lang/Object;

    move-object/from16 v16, v1

    check-cast v16, [J

    move-object/from16 v18, v9

    move-object/from16 v19, v16

    goto :goto_3

    .line 380
    .end local v23    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v1    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    :cond_3
    move-object/from16 v23, v1

    .end local v1    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v23    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    goto :goto_2

    .line 378
    .end local v0    # "edtsData":Landroid/util/Pair;, "Landroid/util/Pair<[J[J>;"
    .end local v23    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v1    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    :cond_4
    move-object/from16 v23, v1

    .end local v1    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v23    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    goto :goto_2

    .line 376
    .end local v3    # "edtsAtom":Landroidx/media3/container/Mp4Box$ContainerBox;
    .end local v23    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v1    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    :cond_5
    move-object/from16 v23, v1

    move-object/from16 v17, v3

    .line 386
    .end local v1    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v23    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    :goto_2
    move-object/from16 v18, v9

    move-object/from16 v19, v16

    .end local v9    # "editListDurations":[J
    .end local v16    # "editListMediaTimes":[J
    .local v18, "editListDurations":[J
    .local v19, "editListMediaTimes":[J
    :goto_3
    iget-object v0, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    if-nez v0, :cond_6

    .line 387
    return-object v17

    .line 390
    :cond_6
    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$200(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v0

    if-eqz v0, :cond_8

    .line 391
    new-instance v0, Landroidx/media3/container/Mp4AlternateGroupData;

    .line 392
    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$200(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v1

    invoke-direct {v0, v1}, Landroidx/media3/container/Mp4AlternateGroupData;-><init>(I)V

    .line 393
    .local v0, "alternateGroupEntry":Landroidx/media3/container/Mp4AlternateGroupData;
    iget-object v1, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    .line 396
    invoke-virtual {v1}, Landroidx/media3/common/Format;->buildUpon()Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 398
    iget-object v3, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    iget-object v3, v3, Landroidx/media3/common/Format;->metadata:Landroidx/media3/common/Metadata;

    const/16 p2, 0x0

    const/4 v9, 0x1

    if-eqz v3, :cond_7

    .line 399
    iget-object v3, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    iget-object v3, v3, Landroidx/media3/common/Format;->metadata:Landroidx/media3/common/Metadata;

    new-array v9, v9, [Landroidx/media3/common/Metadata$Entry;

    aput-object v0, v9, p2

    invoke-virtual {v3, v9}, Landroidx/media3/common/Metadata;->copyWithAppendedEntries([Landroidx/media3/common/Metadata$Entry;)Landroidx/media3/common/Metadata;

    move-result-object v3

    goto :goto_4

    .line 400
    :cond_7
    new-instance v3, Landroidx/media3/common/Metadata;

    new-array v9, v9, [Landroidx/media3/common/Metadata$Entry;

    aput-object v0, v9, p2

    invoke-direct {v3, v9}, Landroidx/media3/common/Metadata;-><init>([Landroidx/media3/common/Metadata$Entry;)V

    .line 397
    :goto_4
    invoke-virtual {v1, v3}, Landroidx/media3/common/Format$Builder;->setMetadata(Landroidx/media3/common/Metadata;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 401
    invoke-virtual {v1}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v0

    .line 402
    .local v0, "format":Landroidx/media3/common/Format;
    goto :goto_5

    .line 403
    .end local v0    # "format":Landroidx/media3/common/Format;
    :cond_8
    iget-object v0, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    .line 405
    .restart local v0    # "format":Landroidx/media3/common/Format;
    :goto_5
    new-instance v3, Landroidx/media3/extractor/mp4/Track;

    .line 406
    invoke-static {v2}, Landroidx/media3/extractor/mp4/BoxParser$TkhdData;->access$300(Landroidx/media3/extractor/mp4/BoxParser$TkhdData;)I

    move-result v4

    .line 408
    move-object v1, v6

    move-object v9, v7

    .end local v6    # "stbl":Landroidx/media3/container/Mp4Box$ContainerBox;
    .end local v7    # "stsd":Landroidx/media3/container/Mp4Box$LeafBox;
    .local v1, "stbl":Landroidx/media3/container/Mp4Box$ContainerBox;
    .local v9, "stsd":Landroidx/media3/container/Mp4Box$LeafBox;
    invoke-static/range {v22 .. v22}, Landroidx/media3/extractor/mp4/BoxParser$MdhdData;->access$400(Landroidx/media3/extractor/mp4/BoxParser$MdhdData;)J

    move-result-wide v6

    .line 411
    invoke-static/range {v22 .. v22}, Landroidx/media3/extractor/mp4/BoxParser$MdhdData;->access$500(Landroidx/media3/extractor/mp4/BoxParser$MdhdData;)J

    move-result-wide v12

    move-wide/from16 v16, v14

    .end local v14    # "movieTimescale":J
    .local v16, "movieTimescale":J
    iget v15, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->requiredSampleTransformation:I

    iget-object v14, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->trackEncryptionBoxes:[Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    move-object/from16 p2, v0

    .end local v0    # "format":Landroidx/media3/common/Format;
    .local p2, "format":Landroidx/media3/common/Format;
    iget v0, v8, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->nalUnitLengthFieldLength:I

    move-object/from16 v24, v8

    move-object/from16 v25, v14

    move-object/from16 v14, p2

    move-wide/from16 v26, v16

    move/from16 v17, v0

    move-object v0, v9

    move-object/from16 v16, v25

    move-wide/from16 v8, v26

    .end local v9    # "stsd":Landroidx/media3/container/Mp4Box$LeafBox;
    .end local v16    # "movieTimescale":J
    .end local p2    # "format":Landroidx/media3/common/Format;
    .local v0, "stsd":Landroidx/media3/container/Mp4Box$LeafBox;
    .local v8, "movieTimescale":J
    .local v14, "format":Landroidx/media3/common/Format;
    .local v24, "stsdData":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    invoke-direct/range {v3 .. v19}, Landroidx/media3/extractor/mp4/Track;-><init>(IIJJJJLandroidx/media3/common/Format;I[Landroidx/media3/extractor/mp4/TrackEncryptionBox;I[J[J)V

    .line 405
    move-object v4, v14

    move-wide v14, v8

    .end local v8    # "movieTimescale":J
    .local v4, "format":Landroidx/media3/common/Format;
    .local v14, "movieTimescale":J
    return-object v3

    .line 370
    .end local v0    # "stsd":Landroidx/media3/container/Mp4Box$LeafBox;
    .end local v4    # "format":Landroidx/media3/common/Format;
    .end local v18    # "editListDurations":[J
    .end local v19    # "editListMediaTimes":[J
    .end local v23    # "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .end local v24    # "stsdData":Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    .local v1, "mdia":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v6    # "stbl":Landroidx/media3/container/Mp4Box$ContainerBox;
    .restart local v7    # "stsd":Landroidx/media3/container/Mp4Box$LeafBox;
    :cond_9
    move-object/from16 v17, v3

    const-string v3, "Malformed sample table (stbl) missing sample description (stsd)"

    move-object/from16 v4, v17

    invoke-static {v3, v4}, Landroidx/media3/common/ParserException;->createForMalformedContainer(Ljava/lang/String;Ljava/lang/Throwable;)Landroidx/media3/common/ParserException;

    move-result-object v3

    throw v3
.end method

.method public static parseTraks(Landroidx/media3/container/Mp4Box$ContainerBox;Landroidx/media3/extractor/GaplessInfoHolder;JLandroidx/media3/common/DrmInitData;ZZLcom/google/common/base/Function;)Ljava/util/List;
    .locals 10
    .param p0, "moov"    # Landroidx/media3/container/Mp4Box$ContainerBox;
    .param p1, "gaplessInfoHolder"    # Landroidx/media3/extractor/GaplessInfoHolder;
    .param p2, "duration"    # J
    .param p4, "drmInitData"    # Landroidx/media3/common/DrmInitData;
    .param p5, "ignoreEditLists"    # Z
    .param p6, "isQuickTime"    # Z
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroidx/media3/container/Mp4Box$ContainerBox;",
            "Landroidx/media3/extractor/GaplessInfoHolder;",
            "J",
            "Landroidx/media3/common/DrmInitData;",
            "ZZ",
            "Lcom/google/common/base/Function<",
            "Landroidx/media3/extractor/mp4/Track;",
            "Landroidx/media3/extractor/mp4/Track;",
            ">;)",
            "Ljava/util/List<",
            "Landroidx/media3/extractor/mp4/TrackSampleTable;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 156
    .local p7, "modifyTrackFunction":Lcom/google/common/base/Function;, "Lcom/google/common/base/Function<Landroidx/media3/extractor/mp4/Track;Landroidx/media3/extractor/mp4/Track;>;"
    new-instance v0, Ljava/util/ArrayList;

    invoke-direct {v0}, Ljava/util/ArrayList;-><init>()V

    .line 157
    .local v0, "trackSampleTables":Ljava/util/List;, "Ljava/util/List<Landroidx/media3/extractor/mp4/TrackSampleTable;>;"
    const/4 v1, 0x0

    .local v1, "i":I
    :goto_0
    iget-object v2, p0, Landroidx/media3/container/Mp4Box$ContainerBox;->containerChildren:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->size()I

    move-result v2

    if-ge v1, v2, :cond_2

    .line 158
    iget-object v2, p0, Landroidx/media3/container/Mp4Box$ContainerBox;->containerChildren:Ljava/util/List;

    invoke-interface {v2, v1}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v2

    move-object v3, v2

    check-cast v3, Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 159
    .local v3, "atom":Landroidx/media3/container/Mp4Box$ContainerBox;
    iget v2, v3, Landroidx/media3/container/Mp4Box$ContainerBox;->type:I

    const v4, 0x7472616b

    if-eq v2, v4, :cond_0

    .line 160
    move-object/from16 v4, p7

    goto :goto_1

    .line 163
    :cond_0
    nop

    .line 167
    const v2, 0x6d766864

    invoke-virtual {p0, v2}, Landroidx/media3/container/Mp4Box$ContainerBox;->getLeafBoxOfType(I)Landroidx/media3/container/Mp4Box$LeafBox;

    move-result-object v2

    invoke-static {v2}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    move-object v4, v2

    check-cast v4, Landroidx/media3/container/Mp4Box$LeafBox;

    .line 165
    move-wide v5, p2

    move-object v7, p4

    move v8, p5

    move/from16 v9, p6

    invoke-static/range {v3 .. v9}, Landroidx/media3/extractor/mp4/BoxParser;->parseTrak(Landroidx/media3/container/Mp4Box$ContainerBox;Landroidx/media3/container/Mp4Box$LeafBox;JLandroidx/media3/common/DrmInitData;ZZ)Landroidx/media3/extractor/mp4/Track;

    move-result-object v2

    .line 164
    move-object/from16 v4, p7

    invoke-interface {v4, v2}, Lcom/google/common/base/Function;->apply(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroidx/media3/extractor/mp4/Track;

    .line 172
    .local v2, "track":Landroidx/media3/extractor/mp4/Track;
    if-nez v2, :cond_1

    .line 173
    goto :goto_1

    .line 175
    :cond_1
    nop

    .line 178
    const v5, 0x6d646961

    invoke-virtual {v3, v5}, Landroidx/media3/container/Mp4Box$ContainerBox;->getContainerBoxOfType(I)Landroidx/media3/container/Mp4Box$ContainerBox;

    move-result-object v5

    invoke-static {v5}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 179
    const v6, 0x6d696e66

    invoke-virtual {v5, v6}, Landroidx/media3/container/Mp4Box$ContainerBox;->getContainerBoxOfType(I)Landroidx/media3/container/Mp4Box$ContainerBox;

    move-result-object v5

    .line 177
    invoke-static {v5}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 180
    const v6, 0x7374626c

    invoke-virtual {v5, v6}, Landroidx/media3/container/Mp4Box$ContainerBox;->getContainerBoxOfType(I)Landroidx/media3/container/Mp4Box$ContainerBox;

    move-result-object v5

    .line 176
    invoke-static {v5}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Landroidx/media3/container/Mp4Box$ContainerBox;

    .line 181
    .local v5, "stblAtom":Landroidx/media3/container/Mp4Box$ContainerBox;
    invoke-static {v2, v5, p1}, Landroidx/media3/extractor/mp4/BoxParser;->parseStbl(Landroidx/media3/extractor/mp4/Track;Landroidx/media3/container/Mp4Box$ContainerBox;Landroidx/media3/extractor/GaplessInfoHolder;)Landroidx/media3/extractor/mp4/TrackSampleTable;

    move-result-object v6

    .line 182
    .local v6, "trackSampleTable":Landroidx/media3/extractor/mp4/TrackSampleTable;
    invoke-interface {v0, v6}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 157
    .end local v2    # "track":Landroidx/media3/extractor/mp4/Track;
    .end local v3    # "atom":Landroidx/media3/container/Mp4Box$ContainerBox;
    .end local v5    # "stblAtom":Landroidx/media3/container/Mp4Box$ContainerBox;
    .end local v6    # "trackSampleTable":Landroidx/media3/extractor/mp4/TrackSampleTable;
    :goto_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    :cond_2
    move-object/from16 v4, p7

    .line 184
    .end local v1    # "i":I
    return-object v0
.end method

.method public static parseUdta(Landroidx/media3/container/Mp4Box$LeafBox;)Landroidx/media3/common/Metadata;
    .locals 7
    .param p0, "udtaBox"    # Landroidx/media3/container/Mp4Box$LeafBox;

    .line 194
    iget-object v0, p0, Landroidx/media3/container/Mp4Box$LeafBox;->data:Landroidx/media3/common/util/ParsableByteArray;

    .line 195
    .local v0, "udtaData":Landroidx/media3/common/util/ParsableByteArray;
    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 196
    new-instance v2, Landroidx/media3/common/Metadata;

    const/4 v3, 0x0

    new-array v3, v3, [Landroidx/media3/common/Metadata$Entry;

    invoke-direct {v2, v3}, Landroidx/media3/common/Metadata;-><init>([Landroidx/media3/common/Metadata$Entry;)V

    .line 197
    .local v2, "metadata":Landroidx/media3/common/Metadata;
    :goto_0
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v3

    if-lt v3, v1, :cond_3

    .line 198
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v3

    .line 199
    .local v3, "atomPosition":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v4

    .line 200
    .local v4, "atomSize":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v5

    .line 201
    .local v5, "atomType":I
    const v6, 0x6d657461

    if-ne v5, v6, :cond_0

    .line 202
    invoke-virtual {v0, v3}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 203
    add-int v6, v3, v4

    .line 204
    invoke-static {v0, v6}, Landroidx/media3/extractor/mp4/BoxParser;->parseUdtaMeta(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/common/Metadata;

    move-result-object v6

    invoke-virtual {v2, v6}, Landroidx/media3/common/Metadata;->copyWithAppendedEntriesFrom(Landroidx/media3/common/Metadata;)Landroidx/media3/common/Metadata;

    move-result-object v2

    goto :goto_1

    .line 205
    :cond_0
    const v6, 0x736d7461

    if-ne v5, v6, :cond_1

    .line 206
    invoke-virtual {v0, v3}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 207
    add-int v6, v3, v4

    .line 209
    invoke-static {v0, v6}, Landroidx/media3/extractor/mp4/SmtaAtomUtil;->parseSmta(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/common/Metadata;

    move-result-object v6

    .line 208
    invoke-virtual {v2, v6}, Landroidx/media3/common/Metadata;->copyWithAppendedEntriesFrom(Landroidx/media3/common/Metadata;)Landroidx/media3/common/Metadata;

    move-result-object v2

    goto :goto_1

    .line 210
    :cond_1
    const v6, -0x56878686

    if-ne v5, v6, :cond_2

    .line 211
    invoke-static {v0}, Landroidx/media3/extractor/mp4/BoxParser;->parseXyz(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/Metadata;

    move-result-object v6

    invoke-virtual {v2, v6}, Landroidx/media3/common/Metadata;->copyWithAppendedEntriesFrom(Landroidx/media3/common/Metadata;)Landroidx/media3/common/Metadata;

    move-result-object v2

    .line 213
    :cond_2
    :goto_1
    add-int v6, v3, v4

    invoke-virtual {v0, v6}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 214
    .end local v3    # "atomPosition":I
    .end local v4    # "atomSize":I
    .end local v5    # "atomType":I
    goto :goto_0

    .line 215
    :cond_3
    return-object v2
.end method

.method private static parseUdtaMeta(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/common/Metadata;
    .locals 4
    .param p0, "meta"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "limit"    # I

    .line 867
    const/16 v0, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 868
    invoke-static {p0}, Landroidx/media3/extractor/mp4/BoxParser;->maybeSkipRemainingMetaBoxHeaderBytes(Landroidx/media3/common/util/ParsableByteArray;)V

    .line 869
    :goto_0
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    if-ge v0, p1, :cond_1

    .line 870
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    .line 871
    .local v0, "atomPosition":I
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    .line 872
    .local v1, "atomSize":I
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 873
    .local v2, "atomType":I
    const v3, 0x696c7374

    if-ne v2, v3, :cond_0

    .line 874
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 875
    add-int v3, v0, v1

    invoke-static {p0, v3}, Landroidx/media3/extractor/mp4/BoxParser;->parseIlst(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/common/Metadata;

    move-result-object v3

    return-object v3

    .line 877
    :cond_0
    add-int v3, v0, v1

    invoke-virtual {p0, v3}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 878
    .end local v0    # "atomPosition":I
    .end local v1    # "atomSize":I
    .end local v2    # "atomType":I
    goto :goto_0

    .line 879
    :cond_1
    const/4 v0, 0x0

    return-object v0
.end method

.method static parseVideoExtendedUsageBox(Landroidx/media3/common/util/ParsableByteArray;II)Landroidx/media3/extractor/mp4/BoxParser$VexuData;
    .locals 5
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "position"    # I
    .param p2, "size"    # I
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 2420
    add-int/lit8 v0, p1, 0x8

    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2421
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v0

    .line 2422
    .local v0, "childPosition":I
    const/4 v1, 0x0

    .line 2423
    .local v1, "eyesData":Landroidx/media3/extractor/mp4/BoxParser$EyesData;
    :goto_0
    sub-int v2, v0, p1

    if-ge v2, p2, :cond_2

    .line 2424
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 2425
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 2426
    .local v2, "childAtomSize":I
    if-lez v2, :cond_0

    const/4 v3, 0x1

    goto :goto_1

    :cond_0
    const/4 v3, 0x0

    :goto_1
    const-string v4, "childAtomSize must be positive"

    invoke-static {v3, v4}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 2427
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v3

    .line 2428
    .local v3, "childAtomType":I
    const v4, 0x65796573

    if-ne v3, v4, :cond_1

    .line 2429
    invoke-static {p0, v0, v2}, Landroidx/media3/extractor/mp4/BoxParser;->parseStereoViewBox(Landroidx/media3/common/util/ParsableByteArray;II)Landroidx/media3/extractor/mp4/BoxParser$EyesData;

    move-result-object v1

    .line 2431
    :cond_1
    add-int/2addr v0, v2

    .line 2432
    .end local v2    # "childAtomSize":I
    .end local v3    # "childAtomType":I
    goto :goto_0

    .line 2433
    :cond_2
    if-nez v1, :cond_3

    const/4 v2, 0x0

    goto :goto_2

    :cond_3
    new-instance v2, Landroidx/media3/extractor/mp4/BoxParser$VexuData;

    invoke-direct {v2, v1}, Landroidx/media3/extractor/mp4/BoxParser$VexuData;-><init>(Landroidx/media3/extractor/mp4/BoxParser$EyesData;)V

    :goto_2
    return-object v2
.end method

.method private static parseVideoSampleEntry(Landroidx/media3/common/util/ParsableByteArray;IIIILjava/lang/String;ILandroidx/media3/common/DrmInitData;Landroidx/media3/extractor/mp4/BoxParser$StsdData;I)V
    .locals 46
    .param p0, "parent"    # Landroidx/media3/common/util/ParsableByteArray;
    .param p1, "atomType"    # I
    .param p2, "position"    # I
    .param p3, "size"    # I
    .param p4, "trackId"    # I
    .param p5, "language"    # Ljava/lang/String;
    .param p6, "rotationDegrees"    # I
    .param p7, "drmInitData"    # Landroidx/media3/common/DrmInitData;
    .param p8, "out"    # Landroidx/media3/extractor/mp4/BoxParser$StsdData;
    .param p9, "entryIndex"    # I
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/common/ParserException;
        }
    .end annotation

    .line 1299
    move-object/from16 v0, p0

    move/from16 v1, p2

    move/from16 v2, p3

    move-object/from16 v3, p7

    move-object/from16 v4, p8

    add-int/lit8 v5, v1, 0x8

    add-int/lit8 v5, v5, 0x8

    invoke-virtual {v0, v5}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1301
    const/16 v5, 0x10

    invoke-virtual {v0, v5}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1302
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v5

    .line 1303
    .local v5, "width":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v6

    .line 1304
    .local v6, "height":I
    const/4 v7, 0x0

    .line 1305
    .local v7, "pixelWidthHeightRatioFromPasp":Z
    const/high16 v8, 0x3f800000    # 1.0f

    .line 1307
    .local v8, "pixelWidthHeightRatio":F
    const/16 v9, 0x8

    .line 1308
    .local v9, "bitdepthLuma":I
    const/16 v10, 0x8

    .line 1309
    .local v10, "bitdepthChroma":I
    const/16 v11, 0x32

    invoke-virtual {v0, v11}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1311
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v11

    .line 1312
    .local v11, "childPosition":I
    const v12, 0x656e6376

    move/from16 v14, p1

    if-ne v14, v12, :cond_2

    .line 1314
    nop

    .line 1315
    invoke-static {v0, v1, v2}, Landroidx/media3/extractor/mp4/BoxParser;->parseSampleEntryEncryptionData(Landroidx/media3/common/util/ParsableByteArray;II)Landroid/util/Pair;

    move-result-object v12

    .line 1316
    .local v12, "sampleEntryEncryptionData":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Landroidx/media3/extractor/mp4/TrackEncryptionBox;>;"
    if-eqz v12, :cond_1

    .line 1317
    iget-object v15, v12, Landroid/util/Pair;->first:Ljava/lang/Object;

    check-cast v15, Ljava/lang/Integer;

    invoke-virtual {v15}, Ljava/lang/Integer;->intValue()I

    move-result v14

    .line 1319
    .end local p1    # "atomType":I
    .local v14, "atomType":I
    if-nez v3, :cond_0

    .line 1320
    const/4 v15, 0x0

    goto :goto_0

    .line 1321
    :cond_0
    iget-object v15, v12, Landroid/util/Pair;->second:Ljava/lang/Object;

    check-cast v15, Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    iget-object v15, v15, Landroidx/media3/extractor/mp4/TrackEncryptionBox;->schemeType:Ljava/lang/String;

    invoke-virtual {v3, v15}, Landroidx/media3/common/DrmInitData;->copyWithSchemeType(Ljava/lang/String;)Landroidx/media3/common/DrmInitData;

    move-result-object v15

    :goto_0
    nop

    .line 1322
    .end local p7    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .local v15, "drmInitData":Landroidx/media3/common/DrmInitData;
    iget-object v3, v4, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->trackEncryptionBoxes:[Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    iget-object v13, v12, Landroid/util/Pair;->second:Ljava/lang/Object;

    check-cast v13, Landroidx/media3/extractor/mp4/TrackEncryptionBox;

    aput-object v13, v3, p9

    goto :goto_1

    .line 1316
    .end local v14    # "atomType":I
    .end local v15    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .restart local p1    # "atomType":I
    .restart local p7    # "drmInitData":Landroidx/media3/common/DrmInitData;
    :cond_1
    move-object v15, v3

    .line 1324
    .end local p1    # "atomType":I
    .end local p7    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .restart local v14    # "atomType":I
    .restart local v15    # "drmInitData":Landroidx/media3/common/DrmInitData;
    :goto_1
    invoke-virtual {v0, v11}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    goto :goto_2

    .line 1312
    .end local v12    # "sampleEntryEncryptionData":Landroid/util/Pair;, "Landroid/util/Pair<Ljava/lang/Integer;Landroidx/media3/extractor/mp4/TrackEncryptionBox;>;"
    .end local v14    # "atomType":I
    .end local v15    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .restart local p1    # "atomType":I
    .restart local p7    # "drmInitData":Landroidx/media3/common/DrmInitData;
    :cond_2
    move-object v15, v3

    .line 1331
    .end local p1    # "atomType":I
    .end local p7    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .restart local v14    # "atomType":I
    .restart local v15    # "drmInitData":Landroidx/media3/common/DrmInitData;
    :goto_2
    const/4 v3, 0x0

    .line 1332
    .local v3, "mimeType":Ljava/lang/String;
    const v12, 0x6d317620

    if-ne v14, v12, :cond_3

    .line 1333
    const-string/jumbo v3, "video/mpeg"

    goto :goto_3

    .line 1334
    :cond_3
    const v12, 0x48323633

    if-ne v14, v12, :cond_4

    .line 1335
    const-string/jumbo v3, "video/3gpp"

    .line 1338
    :cond_4
    :goto_3
    const/4 v12, 0x0

    .line 1339
    .local v12, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    const/4 v13, 0x0

    .line 1340
    .local v13, "codecs":Ljava/lang/String;
    const/16 v17, 0x0

    .line 1341
    .local v17, "projectionData":[B
    const/16 v18, -0x1

    .line 1342
    .local v18, "stereoMode":I
    const/16 v19, 0x0

    .line 1343
    .local v19, "esdsData":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    const/16 v20, 0x0

    .line 1344
    .local v20, "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    const/16 v21, -0x1

    .line 1345
    .local v21, "maxNumReorderSamples":I
    const/16 v22, -0x1

    .line 1346
    .local v22, "maxSubLayers":I
    const/16 v23, 0x0

    .line 1347
    .local v23, "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    const/16 v24, -0x1

    .line 1348
    .local v24, "decodedWidth":I
    const/16 v25, -0x1

    .line 1351
    .local v25, "decodedHeight":I
    const/16 v26, -0x1

    .line 1352
    .local v26, "colorSpace":I
    const/16 v27, -0x1

    .line 1353
    .local v27, "colorRange":I
    const/16 v28, -0x1

    .line 1355
    .local v28, "colorTransfer":I
    const/16 v29, 0x0

    move/from16 p1, v7

    move/from16 v7, v18

    move/from16 v18, v21

    move/from16 v30, v22

    move/from16 v1, v27

    move/from16 v22, v8

    move-object/from16 v21, v17

    move/from16 v8, v26

    move-object/from16 v17, v15

    move-object/from16 v15, v23

    move/from16 v23, v25

    move/from16 v25, v6

    move/from16 v6, v28

    .line 1357
    .end local v26    # "colorSpace":I
    .end local v27    # "colorRange":I
    .end local v28    # "colorTransfer":I
    .local v1, "colorRange":I
    .local v6, "colorTransfer":I
    .local v7, "stereoMode":I
    .local v8, "colorSpace":I
    .local v15, "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .local v17, "drmInitData":Landroidx/media3/common/DrmInitData;
    .local v18, "maxNumReorderSamples":I
    .local v21, "projectionData":[B
    .local v22, "pixelWidthHeightRatio":F
    .local v23, "decodedHeight":I
    .local v25, "height":I
    .local v29, "hdrStaticInfo":Ljava/nio/ByteBuffer;
    .local v30, "maxSubLayers":I
    .local p1, "pixelWidthHeightRatioFromPasp":Z
    :goto_4
    move/from16 v26, v5

    .end local v5    # "width":I
    .local v26, "width":I
    sub-int v5, v11, p2

    if-ge v5, v2, :cond_3e

    .line 1358
    invoke-virtual {v0, v11}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1359
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v5

    .line 1360
    .local v5, "childStartPosition":I
    move/from16 p7, v11

    .end local v11    # "childPosition":I
    .local p7, "childPosition":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v11

    .line 1361
    .local v11, "childAtomSize":I
    if-nez v11, :cond_5

    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->getPosition()I

    move-result v27

    move-object/from16 v28, v13

    .end local v13    # "codecs":Ljava/lang/String;
    .local v28, "codecs":Ljava/lang/String;
    sub-int v13, v27, p2

    if-ne v13, v2, :cond_6

    .line 1363
    move/from16 v38, v1

    move-object/from16 v40, v3

    move/from16 v39, v7

    move/from16 v37, v9

    move/from16 v36, v10

    move/from16 v32, v14

    move-object/from16 v35, v15

    const/4 v14, 0x0

    goto/16 :goto_24

    .line 1361
    .end local v28    # "codecs":Ljava/lang/String;
    .restart local v13    # "codecs":Ljava/lang/String;
    :cond_5
    move-object/from16 v28, v13

    .line 1365
    .end local v13    # "codecs":Ljava/lang/String;
    .restart local v28    # "codecs":Ljava/lang/String;
    :cond_6
    if-lez v11, :cond_7

    const/4 v13, 0x1

    goto :goto_5

    :cond_7
    const/4 v13, 0x0

    :goto_5
    const/16 v31, 0x1

    const-string v2, "childAtomSize must be positive"

    invoke-static {v13, v2}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1366
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 1367
    .local v2, "childAtomType":I
    const v13, 0x61766343

    if-ne v2, v13, :cond_a

    .line 1368
    if-nez v3, :cond_8

    const/4 v13, 0x1

    goto :goto_6

    :cond_8
    const/4 v13, 0x0

    :goto_6
    move/from16 v32, v14

    const/4 v14, 0x0

    .end local v14    # "atomType":I
    .local v32, "atomType":I
    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1369
    const-string/jumbo v3, "video/avc"

    .line 1370
    add-int/lit8 v13, v5, 0x8

    invoke-virtual {v0, v13}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1371
    invoke-static {v0}, Landroidx/media3/extractor/AvcConfig;->parse(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/extractor/AvcConfig;

    move-result-object v13

    .line 1372
    .local v13, "avcConfig":Landroidx/media3/extractor/AvcConfig;
    iget-object v12, v13, Landroidx/media3/extractor/AvcConfig;->initializationData:Ljava/util/List;

    .line 1373
    iget v14, v13, Landroidx/media3/extractor/AvcConfig;->nalUnitLengthFieldLength:I

    iput v14, v4, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->nalUnitLengthFieldLength:I

    .line 1374
    if-nez p1, :cond_9

    .line 1375
    iget v14, v13, Landroidx/media3/extractor/AvcConfig;->pixelWidthHeightRatio:F

    move/from16 v22, v14

    .line 1377
    :cond_9
    iget-object v14, v13, Landroidx/media3/extractor/AvcConfig;->codecs:Ljava/lang/String;

    .line 1378
    .end local v28    # "codecs":Ljava/lang/String;
    .local v14, "codecs":Ljava/lang/String;
    move-object/from16 v27, v3

    .end local v3    # "mimeType":Ljava/lang/String;
    .local v27, "mimeType":Ljava/lang/String;
    iget v3, v13, Landroidx/media3/extractor/AvcConfig;->maxNumReorderFrames:I

    .line 1379
    .end local v18    # "maxNumReorderSamples":I
    .local v3, "maxNumReorderSamples":I
    iget v8, v13, Landroidx/media3/extractor/AvcConfig;->colorSpace:I

    .line 1380
    iget v1, v13, Landroidx/media3/extractor/AvcConfig;->colorRange:I

    .line 1381
    iget v6, v13, Landroidx/media3/extractor/AvcConfig;->colorTransfer:I

    .line 1382
    iget v9, v13, Landroidx/media3/extractor/AvcConfig;->bitdepthLuma:I

    .line 1383
    iget v10, v13, Landroidx/media3/extractor/AvcConfig;->bitdepthChroma:I

    .line 1384
    .end local v13    # "avcConfig":Landroidx/media3/extractor/AvcConfig;
    move/from16 v18, v3

    move-object v13, v14

    move-object/from16 v40, v27

    const/4 v14, 0x0

    move/from16 v3, p1

    goto/16 :goto_23

    .end local v27    # "mimeType":Ljava/lang/String;
    .end local v32    # "atomType":I
    .local v3, "mimeType":Ljava/lang/String;
    .local v14, "atomType":I
    .restart local v18    # "maxNumReorderSamples":I
    .restart local v28    # "codecs":Ljava/lang/String;
    :cond_a
    move/from16 v32, v14

    .end local v14    # "atomType":I
    .restart local v32    # "atomType":I
    const v13, 0x68766343

    if-ne v2, v13, :cond_e

    .line 1385
    if-nez v3, :cond_b

    const/4 v13, 0x1

    goto :goto_7

    :cond_b
    const/4 v13, 0x0

    :goto_7
    const/4 v14, 0x0

    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1386
    const-string/jumbo v3, "video/hevc"

    .line 1387
    add-int/lit8 v13, v5, 0x8

    invoke-virtual {v0, v13}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1388
    invoke-static {v0}, Landroidx/media3/extractor/HevcConfig;->parse(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/extractor/HevcConfig;

    move-result-object v13

    .line 1389
    .local v13, "hevcConfig":Landroidx/media3/extractor/HevcConfig;
    iget-object v12, v13, Landroidx/media3/extractor/HevcConfig;->initializationData:Ljava/util/List;

    .line 1390
    iget v14, v13, Landroidx/media3/extractor/HevcConfig;->nalUnitLengthFieldLength:I

    iput v14, v4, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->nalUnitLengthFieldLength:I

    .line 1391
    if-nez p1, :cond_c

    .line 1392
    iget v14, v13, Landroidx/media3/extractor/HevcConfig;->pixelWidthHeightRatio:F

    move/from16 v22, v14

    .line 1394
    :cond_c
    iget v14, v13, Landroidx/media3/extractor/HevcConfig;->maxNumReorderPics:I

    .line 1395
    .end local v18    # "maxNumReorderSamples":I
    .local v14, "maxNumReorderSamples":I
    move-object/from16 v27, v3

    .end local v3    # "mimeType":Ljava/lang/String;
    .restart local v27    # "mimeType":Ljava/lang/String;
    iget v3, v13, Landroidx/media3/extractor/HevcConfig;->maxSubLayers:I

    .line 1396
    .end local v30    # "maxSubLayers":I
    .local v3, "maxSubLayers":I
    move/from16 v18, v3

    .end local v3    # "maxSubLayers":I
    .local v18, "maxSubLayers":I
    iget-object v3, v13, Landroidx/media3/extractor/HevcConfig;->codecs:Ljava/lang/String;

    .line 1397
    .end local v28    # "codecs":Ljava/lang/String;
    .local v3, "codecs":Ljava/lang/String;
    move-object/from16 v28, v3

    .end local v3    # "codecs":Ljava/lang/String;
    .restart local v28    # "codecs":Ljava/lang/String;
    iget v3, v13, Landroidx/media3/extractor/HevcConfig;->stereoMode:I

    move-object/from16 v31, v12

    const/4 v12, -0x1

    .end local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v31, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    if-eq v3, v12, :cond_d

    .line 1399
    iget v7, v13, Landroidx/media3/extractor/HevcConfig;->stereoMode:I

    .line 1401
    :cond_d
    iget v3, v13, Landroidx/media3/extractor/HevcConfig;->decodedWidth:I

    .line 1402
    .end local v24    # "decodedWidth":I
    .local v3, "decodedWidth":I
    iget v12, v13, Landroidx/media3/extractor/HevcConfig;->decodedHeight:I

    .line 1403
    .end local v23    # "decodedHeight":I
    .local v12, "decodedHeight":I
    iget v8, v13, Landroidx/media3/extractor/HevcConfig;->colorSpace:I

    .line 1404
    iget v1, v13, Landroidx/media3/extractor/HevcConfig;->colorRange:I

    .line 1405
    iget v6, v13, Landroidx/media3/extractor/HevcConfig;->colorTransfer:I

    .line 1406
    iget v9, v13, Landroidx/media3/extractor/HevcConfig;->bitdepthLuma:I

    .line 1407
    iget v10, v13, Landroidx/media3/extractor/HevcConfig;->bitdepthChroma:I

    .line 1408
    iget-object v13, v13, Landroidx/media3/extractor/HevcConfig;->vpsData:Landroidx/media3/container/NalUnitUtil$H265VpsData;

    .line 1409
    .end local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .local v13, "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    move/from16 v24, v3

    move/from16 v23, v12

    move-object v15, v13

    move/from16 v30, v18

    move-object/from16 v40, v27

    move-object/from16 v13, v28

    move-object/from16 v12, v31

    move/from16 v3, p1

    move/from16 v18, v14

    const/4 v14, 0x0

    goto/16 :goto_23

    .end local v13    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .end local v14    # "maxNumReorderSamples":I
    .end local v27    # "mimeType":Ljava/lang/String;
    .end local v31    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v3, "mimeType":Ljava/lang/String;
    .local v12, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .local v18, "maxNumReorderSamples":I
    .restart local v23    # "decodedHeight":I
    .restart local v24    # "decodedWidth":I
    .restart local v30    # "maxSubLayers":I
    :cond_e
    const v13, 0x6c687643

    if-ne v2, v13, :cond_1a

    .line 1411
    nop

    .line 1412
    const-string/jumbo v13, "video/hevc"

    invoke-virtual {v13, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    .line 1411
    const-string v14, "lhvC must follow hvcC atom"

    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1413
    if-eqz v15, :cond_f

    iget-object v13, v15, Landroidx/media3/container/NalUnitUtil$H265VpsData;->layerInfos:Lcom/google/common/collect/ImmutableList;

    .line 1414
    invoke-virtual {v13}, Lcom/google/common/collect/ImmutableList;->size()I

    move-result v13

    const/4 v14, 0x2

    if-lt v13, v14, :cond_f

    const/4 v13, 0x1

    goto :goto_8

    :cond_f
    const/4 v13, 0x0

    .line 1413
    :goto_8
    const-string v14, "must have at least two layers"

    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1416
    add-int/lit8 v13, v5, 0x8

    invoke-virtual {v0, v13}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1417
    invoke-static {v15}, Landroidx/media3/common/util/Assertions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v13

    check-cast v13, Landroidx/media3/container/NalUnitUtil$H265VpsData;

    invoke-static {v0, v13}, Landroidx/media3/extractor/HevcConfig;->parseLayered(Landroidx/media3/common/util/ParsableByteArray;Landroidx/media3/container/NalUnitUtil$H265VpsData;)Landroidx/media3/extractor/HevcConfig;

    move-result-object v13

    .line 1418
    .local v13, "lhevcConfig":Landroidx/media3/extractor/HevcConfig;
    iget v14, v4, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->nalUnitLengthFieldLength:I

    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->nalUnitLengthFieldLength:I

    if-ne v14, v4, :cond_10

    const/4 v4, 0x1

    goto :goto_9

    :cond_10
    const/4 v4, 0x0

    :goto_9
    const-string v14, "nalUnitLengthFieldLength must be same for both hvcC and lhvC atoms"

    invoke-static {v4, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1424
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->colorSpace:I

    const/4 v14, -0x1

    if-eq v4, v14, :cond_12

    .line 1425
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->colorSpace:I

    if-ne v8, v4, :cond_11

    const/4 v4, 0x1

    goto :goto_a

    :cond_11
    const/4 v4, 0x0

    :goto_a
    const-string v14, "colorSpace must be the same for both views"

    invoke-static {v4, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1428
    :cond_12
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->colorRange:I

    const/4 v14, -0x1

    if-eq v4, v14, :cond_14

    .line 1429
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->colorRange:I

    if-ne v1, v4, :cond_13

    const/4 v4, 0x1

    goto :goto_b

    :cond_13
    const/4 v4, 0x0

    :goto_b
    const-string v14, "colorRange must be the same for both views"

    invoke-static {v4, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1432
    :cond_14
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->colorTransfer:I

    const/4 v14, -0x1

    if-eq v4, v14, :cond_16

    .line 1433
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->colorTransfer:I

    if-ne v6, v4, :cond_15

    const/4 v4, 0x1

    goto :goto_c

    :cond_15
    const/4 v4, 0x0

    :goto_c
    const-string v14, "colorTransfer must be the same for both views"

    invoke-static {v4, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1437
    :cond_16
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->bitdepthLuma:I

    if-ne v9, v4, :cond_17

    const/4 v4, 0x1

    goto :goto_d

    :cond_17
    const/4 v4, 0x0

    :goto_d
    const-string v14, "bitdepthLuma must be the same for both views"

    invoke-static {v4, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1440
    iget v4, v13, Landroidx/media3/extractor/HevcConfig;->bitdepthChroma:I

    if-ne v10, v4, :cond_18

    const/4 v4, 0x1

    goto :goto_e

    :cond_18
    const/4 v4, 0x0

    :goto_e
    const-string v14, "bitdepthChroma must be the same for both views"

    invoke-static {v4, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1444
    const-string/jumbo v3, "video/mv-hevc"

    .line 1445
    if-eqz v12, :cond_19

    .line 1447
    invoke-static {}, Lcom/google/common/collect/ImmutableList;->builder()Lcom/google/common/collect/ImmutableList$Builder;

    move-result-object v4

    .line 1448
    invoke-virtual {v4, v12}, Lcom/google/common/collect/ImmutableList$Builder;->addAll(Ljava/lang/Iterable;)Lcom/google/common/collect/ImmutableList$Builder;

    move-result-object v4

    iget-object v14, v13, Landroidx/media3/extractor/HevcConfig;->initializationData:Ljava/util/List;

    .line 1449
    invoke-virtual {v4, v14}, Lcom/google/common/collect/ImmutableList$Builder;->addAll(Ljava/lang/Iterable;)Lcom/google/common/collect/ImmutableList$Builder;

    move-result-object v4

    .line 1450
    invoke-virtual {v4}, Lcom/google/common/collect/ImmutableList$Builder;->build()Lcom/google/common/collect/ImmutableList;

    move-result-object v12

    goto :goto_f

    .line 1452
    :cond_19
    const-string v4, "initializationData must be already set from hvcC atom"

    const/4 v14, 0x0

    invoke-static {v14, v4}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1455
    :goto_f
    iget-object v4, v13, Landroidx/media3/extractor/HevcConfig;->codecs:Ljava/lang/String;

    .line 1456
    .end local v13    # "lhevcConfig":Landroidx/media3/extractor/HevcConfig;
    .end local v28    # "codecs":Ljava/lang/String;
    .local v4, "codecs":Ljava/lang/String;
    move-object/from16 v40, v3

    move-object v13, v4

    const/4 v14, 0x0

    move/from16 v3, p1

    goto/16 :goto_23

    .end local v4    # "codecs":Ljava/lang/String;
    .restart local v28    # "codecs":Ljava/lang/String;
    :cond_1a
    const v4, 0x76657875

    if-ne v2, v4, :cond_1e

    .line 1457
    invoke-static {v0, v5, v11}, Landroidx/media3/extractor/mp4/BoxParser;->parseVideoExtendedUsageBox(Landroidx/media3/common/util/ParsableByteArray;II)Landroidx/media3/extractor/mp4/BoxParser$VexuData;

    move-result-object v4

    .line 1458
    .local v4, "vexuData":Landroidx/media3/extractor/mp4/BoxParser$VexuData;
    if-eqz v4, :cond_1d

    invoke-static {v4}, Landroidx/media3/extractor/mp4/BoxParser$VexuData;->access$1000(Landroidx/media3/extractor/mp4/BoxParser$VexuData;)Landroidx/media3/extractor/mp4/BoxParser$EyesData;

    move-result-object v13

    if-eqz v13, :cond_1d

    .line 1459
    if-eqz v15, :cond_1b

    iget-object v13, v15, Landroidx/media3/container/NalUnitUtil$H265VpsData;->layerInfos:Lcom/google/common/collect/ImmutableList;

    invoke-virtual {v13}, Lcom/google/common/collect/ImmutableList;->size()I

    move-result v13

    const/4 v14, 0x2

    if-lt v13, v14, :cond_1b

    .line 1461
    nop

    .line 1462
    invoke-virtual {v4}, Landroidx/media3/extractor/mp4/BoxParser$VexuData;->hasBothEyeViews()Z

    move-result v13

    .line 1461
    const-string v14, "both eye views must be marked as available"

    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1467
    nop

    .line 1468
    invoke-static {v4}, Landroidx/media3/extractor/mp4/BoxParser$VexuData;->access$1000(Landroidx/media3/extractor/mp4/BoxParser$VexuData;)Landroidx/media3/extractor/mp4/BoxParser$EyesData;

    move-result-object v13

    invoke-static {v13}, Landroidx/media3/extractor/mp4/BoxParser$EyesData;->access$1100(Landroidx/media3/extractor/mp4/BoxParser$EyesData;)Landroidx/media3/extractor/mp4/BoxParser$StriData;

    move-result-object v13

    invoke-static {v13}, Landroidx/media3/extractor/mp4/BoxParser$StriData;->access$1200(Landroidx/media3/extractor/mp4/BoxParser$StriData;)Z

    move-result v13

    xor-int/lit8 v13, v13, 0x1

    .line 1467
    const-string v14, "for MV-HEVC, eye_views_reversed must be set to false"

    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    goto :goto_11

    .line 1470
    :cond_1b
    const/4 v14, -0x1

    if-ne v7, v14, :cond_1d

    .line 1472
    invoke-static {v4}, Landroidx/media3/extractor/mp4/BoxParser$VexuData;->access$1000(Landroidx/media3/extractor/mp4/BoxParser$VexuData;)Landroidx/media3/extractor/mp4/BoxParser$EyesData;

    move-result-object v13

    invoke-static {v13}, Landroidx/media3/extractor/mp4/BoxParser$EyesData;->access$1100(Landroidx/media3/extractor/mp4/BoxParser$EyesData;)Landroidx/media3/extractor/mp4/BoxParser$StriData;

    move-result-object v13

    invoke-static {v13}, Landroidx/media3/extractor/mp4/BoxParser$StriData;->access$1200(Landroidx/media3/extractor/mp4/BoxParser$StriData;)Z

    move-result v13

    if-eqz v13, :cond_1c

    .line 1473
    const/4 v13, 0x5

    goto :goto_10

    .line 1474
    :cond_1c
    const/4 v13, 0x4

    :goto_10
    move v7, v13

    .line 1477
    .end local v4    # "vexuData":Landroidx/media3/extractor/mp4/BoxParser$VexuData;
    :cond_1d
    :goto_11
    move-object/from16 v40, v3

    move-object/from16 v13, v28

    const/4 v14, 0x0

    move/from16 v3, p1

    goto/16 :goto_23

    :cond_1e
    const v4, 0x64766343

    if-eq v2, v4, :cond_3b

    const v4, 0x64767643

    if-eq v2, v4, :cond_3b

    const v4, 0x64767743

    if-ne v2, v4, :cond_1f

    move/from16 v38, v1

    move-object/from16 v40, v3

    move/from16 v39, v7

    move/from16 v37, v9

    move/from16 v36, v10

    move-object/from16 v43, v12

    move-object/from16 v35, v15

    const/4 v14, 0x0

    goto/16 :goto_20

    .line 1500
    :cond_1f
    const v4, 0x76706343

    if-ne v2, v4, :cond_25

    .line 1501
    if-nez v3, :cond_20

    const/4 v4, 0x1

    goto :goto_12

    :cond_20
    const/4 v4, 0x0

    :goto_12
    const/4 v14, 0x0

    invoke-static {v4, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1502
    const v4, 0x76703038

    const-string/jumbo v13, "video/x-vnd.on2.vp9"

    move/from16 v14, v32

    .end local v32    # "atomType":I
    .local v14, "atomType":I
    if-ne v14, v4, :cond_21

    const-string/jumbo v4, "video/x-vnd.on2.vp8"

    goto :goto_13

    :cond_21
    move-object v4, v13

    .line 1503
    .end local v3    # "mimeType":Ljava/lang/String;
    .local v4, "mimeType":Ljava/lang/String;
    :goto_13
    add-int/lit8 v3, v5, 0xc

    invoke-virtual {v0, v3}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1505
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v3

    int-to-byte v3, v3

    .line 1506
    .local v3, "profile":B
    move/from16 v32, v14

    .end local v14    # "atomType":I
    .restart local v32    # "atomType":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v14

    int-to-byte v14, v14

    .line 1507
    .local v14, "level":B
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v33

    .line 1508
    .local v33, "byte3":I
    shr-int/lit8 v9, v33, 0x4

    .line 1509
    move v10, v9

    .line 1510
    shr-int/lit8 v35, v33, 0x1

    move/from16 v36, v10

    .end local v10    # "bitdepthChroma":I
    .local v36, "bitdepthChroma":I
    and-int/lit8 v10, v35, 0x7

    int-to-byte v10, v10

    .line 1511
    .local v10, "chromaSubsampling":B
    invoke-virtual {v4, v13}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-eqz v13, :cond_22

    .line 1513
    int-to-byte v13, v9

    .line 1514
    invoke-static {v3, v14, v13, v10}, Landroidx/media3/common/util/CodecSpecificDataUtil;->buildVp9CodecPrivateInitializationData(BBBB)Lcom/google/common/collect/ImmutableList;

    move-result-object v12

    .line 1517
    :cond_22
    and-int/lit8 v13, v33, 0x1

    if-eqz v13, :cond_23

    const/4 v13, 0x1

    goto :goto_14

    :cond_23
    const/4 v13, 0x0

    .line 1518
    .local v13, "fullRangeFlag":Z
    :goto_14
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v27

    .line 1519
    .local v27, "colorPrimaries":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v35

    .line 1520
    .local v35, "transferCharacteristics":I
    invoke-static/range {v27 .. v27}, Landroidx/media3/common/ColorInfo;->isoColorPrimariesToColorSpace(I)I

    move-result v8

    .line 1521
    if-eqz v13, :cond_24

    goto :goto_15

    :cond_24
    const/16 v31, 0x2

    .line 1522
    .end local v1    # "colorRange":I
    .local v31, "colorRange":I
    :goto_15
    nop

    .line 1523
    invoke-static/range {v35 .. v35}, Landroidx/media3/common/ColorInfo;->isoTransferCharacteristicsToColorTransfer(I)I

    move-result v1

    .line 1524
    .end local v3    # "profile":B
    .end local v6    # "colorTransfer":I
    .end local v10    # "chromaSubsampling":B
    .end local v13    # "fullRangeFlag":Z
    .end local v14    # "level":B
    .end local v27    # "colorPrimaries":I
    .end local v33    # "byte3":I
    .end local v35    # "transferCharacteristics":I
    .local v1, "colorTransfer":I
    move/from16 v3, p1

    move v6, v1

    move-object/from16 v40, v4

    move-object/from16 v13, v28

    move/from16 v1, v31

    move/from16 v10, v36

    const/4 v14, 0x0

    goto/16 :goto_23

    .end local v4    # "mimeType":Ljava/lang/String;
    .end local v31    # "colorRange":I
    .end local v36    # "bitdepthChroma":I
    .local v1, "colorRange":I
    .local v3, "mimeType":Ljava/lang/String;
    .restart local v6    # "colorTransfer":I
    .local v10, "bitdepthChroma":I
    :cond_25
    const v4, 0x61763143

    if-ne v2, v4, :cond_26

    .line 1525
    const-string/jumbo v3, "video/av01"

    .line 1527
    add-int/lit8 v4, v11, -0x8

    .line 1528
    .local v4, "childAtomBodySize":I
    new-array v13, v4, [B

    .line 1529
    .local v13, "initializationDataChunk":[B
    const/4 v14, 0x0

    invoke-virtual {v0, v13, v14, v4}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 1530
    invoke-static {v13}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v12

    .line 1532
    add-int/lit8 v14, v5, 0x8

    invoke-virtual {v0, v14}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1533
    invoke-static {v0}, Landroidx/media3/extractor/mp4/BoxParser;->parseAv1c(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/ColorInfo;

    move-result-object v14

    .line 1535
    .local v14, "colorInfo":Landroidx/media3/common/ColorInfo;
    iget v9, v14, Landroidx/media3/common/ColorInfo;->lumaBitdepth:I

    .line 1536
    iget v10, v14, Landroidx/media3/common/ColorInfo;->chromaBitdepth:I

    .line 1537
    iget v8, v14, Landroidx/media3/common/ColorInfo;->colorSpace:I

    .line 1538
    iget v1, v14, Landroidx/media3/common/ColorInfo;->colorRange:I

    .line 1539
    iget v4, v14, Landroidx/media3/common/ColorInfo;->colorTransfer:I

    .line 1540
    .end local v6    # "colorTransfer":I
    .end local v13    # "initializationDataChunk":[B
    .end local v14    # "colorInfo":Landroidx/media3/common/ColorInfo;
    .local v4, "colorTransfer":I
    move-object/from16 v40, v3

    move v6, v4

    move-object/from16 v13, v28

    const/4 v14, 0x0

    move/from16 v3, p1

    goto/16 :goto_23

    .end local v4    # "colorTransfer":I
    .restart local v6    # "colorTransfer":I
    :cond_26
    const v4, 0x636c6c69

    if-ne v2, v4, :cond_28

    .line 1541
    if-nez v29, :cond_27

    .line 1542
    invoke-static {}, Landroidx/media3/extractor/mp4/BoxParser;->allocateHdrStaticInfo()Ljava/nio/ByteBuffer;

    move-result-object v29

    move-object/from16 v4, v29

    goto :goto_16

    .line 1541
    :cond_27
    move-object/from16 v4, v29

    .line 1546
    .end local v29    # "hdrStaticInfo":Ljava/nio/ByteBuffer;
    .local v4, "hdrStaticInfo":Ljava/nio/ByteBuffer;
    :goto_16
    const/16 v13, 0x15

    invoke-virtual {v4, v13}, Ljava/nio/ByteBuffer;->position(I)Ljava/nio/Buffer;

    .line 1547
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v13

    invoke-virtual {v4, v13}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1548
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v13

    invoke-virtual {v4, v13}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    move-object/from16 v40, v3

    move-object/from16 v29, v4

    move-object/from16 v13, v28

    const/4 v14, 0x0

    move/from16 v3, p1

    goto/16 :goto_23

    .line 1549
    .end local v4    # "hdrStaticInfo":Ljava/nio/ByteBuffer;
    .restart local v29    # "hdrStaticInfo":Ljava/nio/ByteBuffer;
    :cond_28
    const v4, 0x6d646376

    if-ne v2, v4, :cond_2a

    .line 1550
    if-nez v29, :cond_29

    .line 1551
    invoke-static {}, Landroidx/media3/extractor/mp4/BoxParser;->allocateHdrStaticInfo()Ljava/nio/ByteBuffer;

    move-result-object v29

    move-object/from16 v4, v29

    goto :goto_17

    .line 1550
    :cond_29
    move-object/from16 v4, v29

    .line 1555
    .end local v29    # "hdrStaticInfo":Ljava/nio/ByteBuffer;
    .restart local v4    # "hdrStaticInfo":Ljava/nio/ByteBuffer;
    :goto_17
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v13

    .line 1556
    .local v13, "displayPrimariesGX":S
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v14

    .line 1557
    .local v14, "displayPrimariesGY":S
    move-object/from16 v35, v15

    .end local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .local v35, "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v15

    .line 1558
    .local v15, "displayPrimariesBX":S
    move/from16 v36, v10

    .end local v10    # "bitdepthChroma":I
    .restart local v36    # "bitdepthChroma":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v10

    .line 1559
    .local v10, "displayPrimariesBY":S
    move/from16 v37, v9

    .end local v9    # "bitdepthLuma":I
    .local v37, "bitdepthLuma":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v9

    .line 1560
    .local v9, "displayPrimariesRX":S
    move/from16 v38, v1

    .end local v1    # "colorRange":I
    .local v38, "colorRange":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v1

    .line 1561
    .local v1, "displayPrimariesRY":S
    move/from16 v39, v7

    .end local v7    # "stereoMode":I
    .local v39, "stereoMode":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v7

    .line 1562
    .local v7, "whitePointX":S
    move-object/from16 v40, v3

    .end local v3    # "mimeType":Ljava/lang/String;
    .local v40, "mimeType":Ljava/lang/String;
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v3

    .line 1563
    .local v3, "whitePointY":S
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v33

    .line 1564
    .local v33, "maxDisplayMasteringLuminance":J
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v41

    .line 1566
    .local v41, "minDisplayMasteringLuminance":J
    move-object/from16 v43, v12

    const/4 v12, 0x1

    .end local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v43, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    invoke-virtual {v4, v12}, Ljava/nio/ByteBuffer;->position(I)Ljava/nio/Buffer;

    .line 1567
    invoke-virtual {v4, v9}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1568
    invoke-virtual {v4, v1}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1569
    invoke-virtual {v4, v13}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1570
    invoke-virtual {v4, v14}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1571
    invoke-virtual {v4, v15}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1572
    invoke-virtual {v4, v10}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1573
    invoke-virtual {v4, v7}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1574
    invoke-virtual {v4, v3}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1575
    const-wide/16 v44, 0x2710

    move/from16 v29, v9

    move/from16 v27, v10

    .end local v9    # "displayPrimariesRX":S
    .end local v10    # "displayPrimariesBY":S
    .local v27, "displayPrimariesBY":S
    .local v29, "displayPrimariesRX":S
    div-long v9, v33, v44

    long-to-int v10, v9

    int-to-short v9, v10

    invoke-virtual {v4, v9}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1576
    div-long v9, v41, v44

    long-to-int v10, v9

    int-to-short v9, v10

    invoke-virtual {v4, v9}, Ljava/nio/ByteBuffer;->putShort(S)Ljava/nio/ByteBuffer;

    .line 1577
    .end local v1    # "displayPrimariesRY":S
    .end local v3    # "whitePointY":S
    .end local v7    # "whitePointX":S
    .end local v13    # "displayPrimariesGX":S
    .end local v14    # "displayPrimariesGY":S
    .end local v15    # "displayPrimariesBX":S
    .end local v27    # "displayPrimariesBY":S
    .end local v29    # "displayPrimariesRX":S
    .end local v33    # "maxDisplayMasteringLuminance":J
    .end local v41    # "minDisplayMasteringLuminance":J
    move/from16 v3, p1

    move-object/from16 v29, v4

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move-object/from16 v12, v43

    const/4 v14, 0x0

    goto/16 :goto_23

    .end local v4    # "hdrStaticInfo":Ljava/nio/ByteBuffer;
    .end local v35    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .end local v36    # "bitdepthChroma":I
    .end local v37    # "bitdepthLuma":I
    .end local v38    # "colorRange":I
    .end local v39    # "stereoMode":I
    .end local v40    # "mimeType":Ljava/lang/String;
    .end local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v1, "colorRange":I
    .local v3, "mimeType":Ljava/lang/String;
    .local v7, "stereoMode":I
    .local v9, "bitdepthLuma":I
    .local v10, "bitdepthChroma":I
    .restart local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v15, "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .local v29, "hdrStaticInfo":Ljava/nio/ByteBuffer;
    :cond_2a
    move/from16 v38, v1

    move-object/from16 v40, v3

    move/from16 v39, v7

    move/from16 v37, v9

    move/from16 v36, v10

    move-object/from16 v43, v12

    move-object/from16 v35, v15

    const/4 v12, 0x1

    .end local v1    # "colorRange":I
    .end local v3    # "mimeType":Ljava/lang/String;
    .end local v7    # "stereoMode":I
    .end local v9    # "bitdepthLuma":I
    .end local v10    # "bitdepthChroma":I
    .end local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .restart local v35    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .restart local v36    # "bitdepthChroma":I
    .restart local v37    # "bitdepthLuma":I
    .restart local v38    # "colorRange":I
    .restart local v39    # "stereoMode":I
    .restart local v40    # "mimeType":Ljava/lang/String;
    .restart local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    const v1, 0x64323633

    if-ne v2, v1, :cond_2c

    .line 1578
    if-nez v40, :cond_2b

    const/4 v13, 0x1

    goto :goto_18

    :cond_2b
    const/4 v13, 0x0

    :goto_18
    const/4 v14, 0x0

    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1579
    const-string/jumbo v1, "video/3gpp"

    move/from16 v3, p1

    move-object/from16 v40, v1

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move-object/from16 v12, v43

    const/4 v14, 0x0

    .end local v40    # "mimeType":Ljava/lang/String;
    .local v1, "mimeType":Ljava/lang/String;
    goto/16 :goto_23

    .line 1580
    .end local v1    # "mimeType":Ljava/lang/String;
    .restart local v40    # "mimeType":Ljava/lang/String;
    :cond_2c
    const v1, 0x65736473

    if-ne v2, v1, :cond_2f

    .line 1581
    if-nez v40, :cond_2d

    const/4 v13, 0x1

    goto :goto_19

    :cond_2d
    const/4 v13, 0x0

    :goto_19
    const/4 v14, 0x0

    invoke-static {v13, v14}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1582
    invoke-static {v0, v5}, Landroidx/media3/extractor/mp4/BoxParser;->parseEsdsFromParent(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/extractor/mp4/BoxParser$EsdsData;

    move-result-object v1

    .line 1583
    .end local v19    # "esdsData":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    .local v1, "esdsData":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    invoke-static {v1}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$1300(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)Ljava/lang/String;

    move-result-object v3

    .line 1584
    .end local v40    # "mimeType":Ljava/lang/String;
    .restart local v3    # "mimeType":Ljava/lang/String;
    invoke-static {v1}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$700(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)[B

    move-result-object v4

    .line 1585
    .local v4, "initializationDataBytes":[B
    if-eqz v4, :cond_2e

    .line 1586
    invoke-static {v4}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v12

    .end local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    goto :goto_1a

    .line 1585
    .end local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :cond_2e
    move-object/from16 v12, v43

    .line 1588
    .end local v4    # "initializationDataBytes":[B
    .end local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :goto_1a
    move-object/from16 v19, v1

    move-object/from16 v40, v3

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move/from16 v3, p1

    goto/16 :goto_23

    .end local v1    # "esdsData":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    .end local v3    # "mimeType":Ljava/lang/String;
    .end local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v19    # "esdsData":Landroidx/media3/extractor/mp4/BoxParser$EsdsData;
    .restart local v40    # "mimeType":Ljava/lang/String;
    .restart local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :cond_2f
    const/4 v14, 0x0

    const v1, 0x62747274

    if-ne v2, v1, :cond_30

    .line 1589
    invoke-static {v0, v5}, Landroidx/media3/extractor/mp4/BoxParser;->parseBtrtFromParent(Landroidx/media3/common/util/ParsableByteArray;I)Landroidx/media3/extractor/mp4/BoxParser$BtrtData;

    move-result-object v1

    move/from16 v3, p1

    move-object/from16 v20, v1

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move-object/from16 v12, v43

    .end local v20    # "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    .local v1, "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    goto/16 :goto_23

    .line 1590
    .end local v1    # "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    .restart local v20    # "btrtData":Landroidx/media3/extractor/mp4/BoxParser$BtrtData;
    :cond_30
    const v1, 0x70617370

    if-ne v2, v1, :cond_31

    .line 1591
    invoke-static {v0, v5}, Landroidx/media3/extractor/mp4/BoxParser;->parsePaspFromParent(Landroidx/media3/common/util/ParsableByteArray;I)F

    move-result v1

    .line 1592
    .end local v22    # "pixelWidthHeightRatio":F
    .local v1, "pixelWidthHeightRatio":F
    const/4 v3, 0x1

    move/from16 v22, v1

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move-object/from16 v12, v43

    .end local p1    # "pixelWidthHeightRatioFromPasp":Z
    .local v3, "pixelWidthHeightRatioFromPasp":Z
    goto/16 :goto_23

    .line 1593
    .end local v1    # "pixelWidthHeightRatio":F
    .end local v3    # "pixelWidthHeightRatioFromPasp":Z
    .restart local v22    # "pixelWidthHeightRatio":F
    .restart local p1    # "pixelWidthHeightRatioFromPasp":Z
    :cond_31
    const v1, 0x73763364

    if-ne v2, v1, :cond_32

    .line 1594
    invoke-static {v0, v5, v11}, Landroidx/media3/extractor/mp4/BoxParser;->parseProjFromParent(Landroidx/media3/common/util/ParsableByteArray;II)[B

    move-result-object v1

    move/from16 v3, p1

    move-object/from16 v21, v1

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move-object/from16 v12, v43

    .end local v21    # "projectionData":[B
    .local v1, "projectionData":[B
    goto/16 :goto_23

    .line 1595
    .end local v1    # "projectionData":[B
    .restart local v21    # "projectionData":[B
    :cond_32
    const v1, 0x73743364

    if-ne v2, v1, :cond_34

    .line 1596
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v1

    .line 1597
    .local v1, "version":I
    const/4 v3, 0x3

    invoke-virtual {v0, v3}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1598
    if-nez v1, :cond_33

    .line 1599
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v3

    .line 1600
    .local v3, "layout":I
    packed-switch v3, :pswitch_data_0

    goto :goto_1b

    .line 1611
    :pswitch_0
    const/4 v7, 0x3

    .line 1612
    .end local v39    # "stereoMode":I
    .restart local v7    # "stereoMode":I
    goto :goto_1c

    .line 1608
    .end local v7    # "stereoMode":I
    .restart local v39    # "stereoMode":I
    :pswitch_1
    const/4 v7, 0x2

    .line 1609
    .end local v39    # "stereoMode":I
    .restart local v7    # "stereoMode":I
    goto :goto_1c

    .line 1605
    .end local v7    # "stereoMode":I
    .restart local v39    # "stereoMode":I
    :pswitch_2
    const/4 v7, 0x1

    .line 1606
    .end local v39    # "stereoMode":I
    .restart local v7    # "stereoMode":I
    goto :goto_1c

    .line 1602
    .end local v7    # "stereoMode":I
    .restart local v39    # "stereoMode":I
    :pswitch_3
    const/4 v7, 0x0

    .line 1603
    .end local v39    # "stereoMode":I
    .restart local v7    # "stereoMode":I
    goto :goto_1c

    .line 1617
    .end local v1    # "version":I
    .end local v3    # "layout":I
    .end local v7    # "stereoMode":I
    .restart local v39    # "stereoMode":I
    :cond_33
    :goto_1b
    move/from16 v7, v39

    .end local v39    # "stereoMode":I
    .restart local v7    # "stereoMode":I
    :goto_1c
    move/from16 v3, p1

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move-object/from16 v12, v43

    goto/16 :goto_23

    .end local v7    # "stereoMode":I
    .restart local v39    # "stereoMode":I
    :cond_34
    const v1, 0x61707643

    if-ne v2, v1, :cond_35

    .line 1618
    const-string/jumbo v1, "video/apv"

    .line 1620
    .end local v40    # "mimeType":Ljava/lang/String;
    .local v1, "mimeType":Ljava/lang/String;
    add-int/lit8 v3, v11, -0xc

    .line 1621
    .local v3, "childAtomBodySize":I
    new-array v4, v3, [B

    .line 1622
    .local v4, "initializationDataChunk":[B
    add-int/lit8 v7, v5, 0xc

    invoke-virtual {v0, v7}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1623
    const/4 v7, 0x0

    invoke-virtual {v0, v4, v7, v3}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 1624
    invoke-static {v4}, Lcom/google/common/collect/ImmutableList;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList;

    move-result-object v7

    .line 1626
    .end local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v7, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    new-instance v9, Landroidx/media3/common/util/ParsableByteArray;

    invoke-direct {v9, v4}, Landroidx/media3/common/util/ParsableByteArray;-><init>([B)V

    invoke-static {v9}, Landroidx/media3/extractor/mp4/BoxParser;->parseApvc(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/ColorInfo;

    move-result-object v9

    .line 1628
    .local v9, "colorInfo":Landroidx/media3/common/ColorInfo;
    iget v10, v9, Landroidx/media3/common/ColorInfo;->lumaBitdepth:I

    .line 1629
    .end local v37    # "bitdepthLuma":I
    .local v10, "bitdepthLuma":I
    iget v12, v9, Landroidx/media3/common/ColorInfo;->chromaBitdepth:I

    .line 1630
    .end local v36    # "bitdepthChroma":I
    .local v12, "bitdepthChroma":I
    iget v8, v9, Landroidx/media3/common/ColorInfo;->colorSpace:I

    .line 1631
    iget v13, v9, Landroidx/media3/common/ColorInfo;->colorRange:I

    .line 1632
    .end local v38    # "colorRange":I
    .local v13, "colorRange":I
    iget v3, v9, Landroidx/media3/common/ColorInfo;->colorTransfer:I

    .line 1633
    .end local v4    # "initializationDataChunk":[B
    .end local v6    # "colorTransfer":I
    .end local v9    # "colorInfo":Landroidx/media3/common/ColorInfo;
    .local v3, "colorTransfer":I
    move-object/from16 v40, v1

    move v6, v3

    move v9, v10

    move v10, v12

    move v1, v13

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v3, p1

    move-object v12, v7

    move/from16 v7, v39

    goto/16 :goto_23

    .end local v1    # "mimeType":Ljava/lang/String;
    .end local v3    # "colorTransfer":I
    .end local v7    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v10    # "bitdepthLuma":I
    .end local v12    # "bitdepthChroma":I
    .end local v13    # "colorRange":I
    .restart local v6    # "colorTransfer":I
    .restart local v36    # "bitdepthChroma":I
    .restart local v37    # "bitdepthLuma":I
    .restart local v38    # "colorRange":I
    .restart local v40    # "mimeType":Ljava/lang/String;
    .restart local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :cond_35
    const v1, 0x636f6c72

    if-ne v2, v1, :cond_3a

    .line 1640
    const/4 v1, -0x1

    if-ne v8, v1, :cond_3a

    if-ne v6, v1, :cond_3a

    .line 1641
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v1

    .line 1642
    .local v1, "colorType":I
    const v3, 0x6e636c78

    if-eq v1, v3, :cond_37

    const v3, 0x6e636c63

    if-ne v1, v3, :cond_36

    goto :goto_1d

    .line 1660
    :cond_36
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Unsupported color type: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-static {v1}, Landroidx/media3/container/Mp4Box;->getBoxTypeString(I)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "BoxParsers"

    invoke-static {v4, v3}, Landroidx/media3/common/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)V

    goto :goto_1f

    .line 1645
    :cond_37
    :goto_1d
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v3

    .line 1646
    .local v3, "colorPrimaries":I
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v4

    .line 1647
    .local v4, "transferCharacteristics":I
    const/4 v7, 0x2

    invoke-virtual {v0, v7}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 1653
    const/16 v9, 0x13

    if-ne v11, v9, :cond_38

    .line 1654
    invoke-virtual {v0}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v9

    and-int/lit16 v9, v9, 0x80

    if-eqz v9, :cond_38

    const/4 v13, 0x1

    goto :goto_1e

    :cond_38
    const/4 v13, 0x0

    .line 1655
    .local v13, "fullRangeFlag":Z
    :goto_1e
    invoke-static {v3}, Landroidx/media3/common/ColorInfo;->isoColorPrimariesToColorSpace(I)I

    move-result v8

    .line 1656
    if-eqz v13, :cond_39

    const/4 v7, 0x1

    .line 1657
    .end local v38    # "colorRange":I
    .local v7, "colorRange":I
    :cond_39
    nop

    .line 1658
    invoke-static {v4}, Landroidx/media3/common/ColorInfo;->isoTransferCharacteristicsToColorTransfer(I)I

    move-result v3

    .line 1659
    .end local v4    # "transferCharacteristics":I
    .end local v6    # "colorTransfer":I
    .end local v13    # "fullRangeFlag":Z
    .local v3, "colorTransfer":I
    move v6, v3

    move v1, v7

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v7, v39

    move-object/from16 v12, v43

    move/from16 v3, p1

    goto/16 :goto_23

    .line 1664
    .end local v1    # "colorType":I
    .end local v3    # "colorTransfer":I
    .end local v7    # "colorRange":I
    .restart local v6    # "colorTransfer":I
    .restart local v38    # "colorRange":I
    :cond_3a
    :goto_1f
    move/from16 v3, p1

    move-object/from16 v13, v28

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move-object/from16 v12, v43

    goto :goto_23

    .line 1477
    .end local v35    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .end local v36    # "bitdepthChroma":I
    .end local v37    # "bitdepthLuma":I
    .end local v38    # "colorRange":I
    .end local v39    # "stereoMode":I
    .end local v40    # "mimeType":Ljava/lang/String;
    .end local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .local v1, "colorRange":I
    .local v3, "mimeType":Ljava/lang/String;
    .local v7, "stereoMode":I
    .local v9, "bitdepthLuma":I
    .local v10, "bitdepthChroma":I
    .local v12, "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    :cond_3b
    move/from16 v38, v1

    move-object/from16 v40, v3

    move/from16 v39, v7

    move/from16 v37, v9

    move/from16 v36, v10

    move-object/from16 v43, v12

    move-object/from16 v35, v15

    const/4 v14, 0x0

    .line 1480
    .end local v1    # "colorRange":I
    .end local v3    # "mimeType":Ljava/lang/String;
    .end local v7    # "stereoMode":I
    .end local v9    # "bitdepthLuma":I
    .end local v10    # "bitdepthChroma":I
    .end local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .end local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .restart local v35    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .restart local v36    # "bitdepthChroma":I
    .restart local v37    # "bitdepthLuma":I
    .restart local v38    # "colorRange":I
    .restart local v39    # "stereoMode":I
    .restart local v40    # "mimeType":Ljava/lang/String;
    .restart local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :goto_20
    add-int/lit8 v1, v11, -0x8

    .line 1481
    .local v1, "childAtomBodySize":I
    new-array v3, v1, [B

    .line 1482
    .local v3, "initializationDataChunk":[B
    const/4 v7, 0x0

    invoke-virtual {v0, v3, v7, v1}, Landroidx/media3/common/util/ParsableByteArray;->readBytes([BII)V

    .line 1484
    if-eqz v43, :cond_3c

    .line 1486
    invoke-static {}, Lcom/google/common/collect/ImmutableList;->builder()Lcom/google/common/collect/ImmutableList$Builder;

    move-result-object v4

    .line 1487
    move-object/from16 v12, v43

    .end local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    invoke-virtual {v4, v12}, Lcom/google/common/collect/ImmutableList$Builder;->addAll(Ljava/lang/Iterable;)Lcom/google/common/collect/ImmutableList$Builder;

    move-result-object v4

    .line 1488
    invoke-virtual {v4, v3}, Lcom/google/common/collect/ImmutableList$Builder;->add(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableList$Builder;

    move-result-object v4

    .line 1489
    invoke-virtual {v4}, Lcom/google/common/collect/ImmutableList$Builder;->build()Lcom/google/common/collect/ImmutableList;

    move-result-object v12

    goto :goto_21

    .line 1491
    .end local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    :cond_3c
    move-object/from16 v12, v43

    .end local v43    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    .restart local v12    # "initializationData":Ljava/util/List;, "Ljava/util/List<[B>;"
    const-string v4, "initializationData must already be set from hvcC or avcC atom"

    const/4 v7, 0x0

    invoke-static {v7, v4}, Landroidx/media3/extractor/ExtractorUtil;->checkContainerInput(ZLjava/lang/String;)V

    .line 1494
    :goto_21
    add-int/lit8 v4, v5, 0x8

    invoke-virtual {v0, v4}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 1495
    invoke-static {v0}, Landroidx/media3/container/DolbyVisionConfig;->parse(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/container/DolbyVisionConfig;

    move-result-object v4

    .line 1496
    .local v4, "dolbyVisionConfig":Landroidx/media3/container/DolbyVisionConfig;
    if-eqz v4, :cond_3d

    .line 1497
    iget-object v13, v4, Landroidx/media3/container/DolbyVisionConfig;->codecs:Ljava/lang/String;

    .line 1498
    .end local v28    # "codecs":Ljava/lang/String;
    .local v13, "codecs":Ljava/lang/String;
    const-string/jumbo v7, "video/dolby-vision"

    move-object v3, v7

    .end local v40    # "mimeType":Ljava/lang/String;
    .local v7, "mimeType":Ljava/lang/String;
    goto :goto_22

    .line 1496
    .end local v7    # "mimeType":Ljava/lang/String;
    .end local v13    # "codecs":Ljava/lang/String;
    .restart local v28    # "codecs":Ljava/lang/String;
    .restart local v40    # "mimeType":Ljava/lang/String;
    :cond_3d
    move-object/from16 v13, v28

    move-object/from16 v3, v40

    .line 1500
    .end local v1    # "childAtomBodySize":I
    .end local v4    # "dolbyVisionConfig":Landroidx/media3/container/DolbyVisionConfig;
    .end local v28    # "codecs":Ljava/lang/String;
    .end local v40    # "mimeType":Ljava/lang/String;
    .local v3, "mimeType":Ljava/lang/String;
    .restart local v13    # "codecs":Ljava/lang/String;
    :goto_22
    move-object/from16 v40, v3

    move-object/from16 v15, v35

    move/from16 v10, v36

    move/from16 v9, v37

    move/from16 v1, v38

    move/from16 v7, v39

    move/from16 v3, p1

    .line 1664
    .end local v35    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .end local v36    # "bitdepthChroma":I
    .end local v37    # "bitdepthLuma":I
    .end local v38    # "colorRange":I
    .end local v39    # "stereoMode":I
    .end local p1    # "pixelWidthHeightRatioFromPasp":Z
    .local v1, "colorRange":I
    .local v3, "pixelWidthHeightRatioFromPasp":Z
    .local v7, "stereoMode":I
    .restart local v9    # "bitdepthLuma":I
    .restart local v10    # "bitdepthChroma":I
    .restart local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .restart local v40    # "mimeType":Ljava/lang/String;
    :goto_23
    add-int v11, p7, v11

    .line 1665
    .end local v2    # "childAtomType":I
    .end local v5    # "childStartPosition":I
    .end local p7    # "childPosition":I
    .local v11, "childPosition":I
    move/from16 v2, p3

    move-object/from16 v4, p8

    move/from16 p1, v3

    move/from16 v5, v26

    move/from16 v14, v32

    move-object/from16 v3, v40

    goto/16 :goto_4

    .line 1357
    .end local v32    # "atomType":I
    .end local v40    # "mimeType":Ljava/lang/String;
    .local v3, "mimeType":Ljava/lang/String;
    .local v14, "atomType":I
    .restart local p1    # "pixelWidthHeightRatioFromPasp":Z
    :cond_3e
    move/from16 v38, v1

    move-object/from16 v40, v3

    move/from16 v39, v7

    move/from16 v37, v9

    move/from16 v36, v10

    move/from16 p7, v11

    move-object/from16 v28, v13

    move/from16 v32, v14

    move-object/from16 v35, v15

    const/4 v14, 0x0

    .line 1668
    .end local v1    # "colorRange":I
    .end local v3    # "mimeType":Ljava/lang/String;
    .end local v7    # "stereoMode":I
    .end local v9    # "bitdepthLuma":I
    .end local v10    # "bitdepthChroma":I
    .end local v11    # "childPosition":I
    .end local v13    # "codecs":Ljava/lang/String;
    .end local v14    # "atomType":I
    .end local v15    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .restart local v28    # "codecs":Ljava/lang/String;
    .restart local v32    # "atomType":I
    .restart local v35    # "vpsData":Landroidx/media3/container/NalUnitUtil$H265VpsData;
    .restart local v36    # "bitdepthChroma":I
    .restart local v37    # "bitdepthLuma":I
    .restart local v38    # "colorRange":I
    .restart local v39    # "stereoMode":I
    .restart local v40    # "mimeType":Ljava/lang/String;
    .restart local p7    # "childPosition":I
    :goto_24
    if-nez v40, :cond_3f

    .line 1669
    return-void

    .line 1672
    :cond_3f
    new-instance v1, Landroidx/media3/common/Format$Builder;

    invoke-direct {v1}, Landroidx/media3/common/Format$Builder;-><init>()V

    .line 1674
    move/from16 v2, p4

    invoke-virtual {v1, v2}, Landroidx/media3/common/Format$Builder;->setId(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1675
    move-object/from16 v3, v40

    .end local v40    # "mimeType":Ljava/lang/String;
    .restart local v3    # "mimeType":Ljava/lang/String;
    invoke-virtual {v1, v3}, Landroidx/media3/common/Format$Builder;->setSampleMimeType(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1676
    move-object/from16 v13, v28

    .end local v28    # "codecs":Ljava/lang/String;
    .restart local v13    # "codecs":Ljava/lang/String;
    invoke-virtual {v1, v13}, Landroidx/media3/common/Format$Builder;->setCodecs(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1677
    move/from16 v4, v26

    .end local v26    # "width":I
    .local v4, "width":I
    invoke-virtual {v1, v4}, Landroidx/media3/common/Format$Builder;->setWidth(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1678
    move/from16 v5, v25

    .end local v25    # "height":I
    .local v5, "height":I
    invoke-virtual {v1, v5}, Landroidx/media3/common/Format$Builder;->setHeight(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1679
    move/from16 v7, v24

    .end local v24    # "decodedWidth":I
    .local v7, "decodedWidth":I
    invoke-virtual {v1, v7}, Landroidx/media3/common/Format$Builder;->setDecodedWidth(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1680
    move/from16 v9, v23

    .end local v23    # "decodedHeight":I
    .local v9, "decodedHeight":I
    invoke-virtual {v1, v9}, Landroidx/media3/common/Format$Builder;->setDecodedHeight(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1681
    move/from16 v10, v22

    .end local v22    # "pixelWidthHeightRatio":F
    .local v10, "pixelWidthHeightRatio":F
    invoke-virtual {v1, v10}, Landroidx/media3/common/Format$Builder;->setPixelWidthHeightRatio(F)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1682
    move/from16 v11, p6

    invoke-virtual {v1, v11}, Landroidx/media3/common/Format$Builder;->setRotationDegrees(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1683
    move-object/from16 v15, v21

    .end local v21    # "projectionData":[B
    .local v15, "projectionData":[B
    invoke-virtual {v1, v15}, Landroidx/media3/common/Format$Builder;->setProjectionData([B)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1684
    move/from16 v14, v39

    .end local v39    # "stereoMode":I
    .local v14, "stereoMode":I
    invoke-virtual {v1, v14}, Landroidx/media3/common/Format$Builder;->setStereoMode(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1685
    invoke-virtual {v1, v12}, Landroidx/media3/common/Format$Builder;->setInitializationData(Ljava/util/List;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1686
    move/from16 v0, v18

    .end local v18    # "maxNumReorderSamples":I
    .local v0, "maxNumReorderSamples":I
    invoke-virtual {v1, v0}, Landroidx/media3/common/Format$Builder;->setMaxNumReorderSamples(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1687
    move/from16 v0, v30

    .end local v30    # "maxSubLayers":I
    .local v0, "maxSubLayers":I
    .restart local v18    # "maxNumReorderSamples":I
    invoke-virtual {v1, v0}, Landroidx/media3/common/Format$Builder;->setMaxSubLayers(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1688
    move/from16 v21, v0

    move-object/from16 v0, v17

    .end local v17    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .local v0, "drmInitData":Landroidx/media3/common/DrmInitData;
    .local v21, "maxSubLayers":I
    invoke-virtual {v1, v0}, Landroidx/media3/common/Format$Builder;->setDrmInitData(Landroidx/media3/common/DrmInitData;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1689
    move-object/from16 v0, p5

    .end local v0    # "drmInitData":Landroidx/media3/common/DrmInitData;
    .restart local v17    # "drmInitData":Landroidx/media3/common/DrmInitData;
    invoke-virtual {v1, v0}, Landroidx/media3/common/Format$Builder;->setLanguage(Ljava/lang/String;)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    new-instance v0, Landroidx/media3/common/ColorInfo$Builder;

    invoke-direct {v0}, Landroidx/media3/common/ColorInfo$Builder;-><init>()V

    .line 1694
    invoke-virtual {v0, v8}, Landroidx/media3/common/ColorInfo$Builder;->setColorSpace(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v0

    .line 1695
    move/from16 v2, v38

    .end local v38    # "colorRange":I
    .local v2, "colorRange":I
    invoke-virtual {v0, v2}, Landroidx/media3/common/ColorInfo$Builder;->setColorRange(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v0

    .line 1696
    invoke-virtual {v0, v6}, Landroidx/media3/common/ColorInfo$Builder;->setColorTransfer(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v0

    .line 1697
    if-eqz v29, :cond_40

    invoke-virtual/range {v29 .. v29}, Ljava/nio/ByteBuffer;->array()[B

    move-result-object v16

    move/from16 v38, v2

    move-object/from16 v2, v16

    goto :goto_25

    :cond_40
    move/from16 v38, v2

    const/4 v2, 0x0

    .end local v2    # "colorRange":I
    .restart local v38    # "colorRange":I
    :goto_25
    invoke-virtual {v0, v2}, Landroidx/media3/common/ColorInfo$Builder;->setHdrStaticInfo([B)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v0

    .line 1698
    move/from16 v2, v37

    .end local v37    # "bitdepthLuma":I
    .local v2, "bitdepthLuma":I
    invoke-virtual {v0, v2}, Landroidx/media3/common/ColorInfo$Builder;->setLumaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v0

    .line 1699
    move/from16 v2, v36

    .end local v36    # "bitdepthChroma":I
    .local v2, "bitdepthChroma":I
    .restart local v37    # "bitdepthLuma":I
    invoke-virtual {v0, v2}, Landroidx/media3/common/ColorInfo$Builder;->setChromaBitdepth(I)Landroidx/media3/common/ColorInfo$Builder;

    move-result-object v0

    .line 1700
    invoke-virtual {v0}, Landroidx/media3/common/ColorInfo$Builder;->build()Landroidx/media3/common/ColorInfo;

    move-result-object v0

    .line 1692
    invoke-virtual {v1, v0}, Landroidx/media3/common/Format$Builder;->setColorInfo(Landroidx/media3/common/ColorInfo;)Landroidx/media3/common/Format$Builder;

    move-result-object v0

    .line 1703
    .local v0, "formatBuilder":Landroidx/media3/common/Format$Builder;
    if-eqz v20, :cond_41

    .line 1704
    nop

    .line 1705
    invoke-static/range {v20 .. v20}, Landroidx/media3/extractor/mp4/BoxParser$BtrtData;->access$1500(Landroidx/media3/extractor/mp4/BoxParser$BtrtData;)J

    move-result-wide v22

    invoke-static/range {v22 .. v23}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v1

    invoke-virtual {v0, v1}, Landroidx/media3/common/Format$Builder;->setAverageBitrate(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1706
    invoke-static/range {v20 .. v20}, Landroidx/media3/extractor/mp4/BoxParser$BtrtData;->access$1400(Landroidx/media3/extractor/mp4/BoxParser$BtrtData;)J

    move-result-wide v22

    move/from16 v36, v2

    .end local v2    # "bitdepthChroma":I
    .restart local v36    # "bitdepthChroma":I
    invoke-static/range {v22 .. v23}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v2

    invoke-virtual {v1, v2}, Landroidx/media3/common/Format$Builder;->setPeakBitrate(I)Landroidx/media3/common/Format$Builder;

    goto :goto_26

    .line 1707
    .end local v36    # "bitdepthChroma":I
    .restart local v2    # "bitdepthChroma":I
    :cond_41
    move/from16 v36, v2

    .end local v2    # "bitdepthChroma":I
    .restart local v36    # "bitdepthChroma":I
    if-eqz v19, :cond_42

    .line 1708
    nop

    .line 1709
    invoke-static/range {v19 .. v19}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$1700(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)J

    move-result-wide v1

    invoke-static {v1, v2}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v1

    invoke-virtual {v0, v1}, Landroidx/media3/common/Format$Builder;->setAverageBitrate(I)Landroidx/media3/common/Format$Builder;

    move-result-object v1

    .line 1710
    invoke-static/range {v19 .. v19}, Landroidx/media3/extractor/mp4/BoxParser$EsdsData;->access$1600(Landroidx/media3/extractor/mp4/BoxParser$EsdsData;)J

    move-result-wide v22

    invoke-static/range {v22 .. v23}, Lcom/google/common/primitives/Ints;->saturatedCast(J)I

    move-result v2

    invoke-virtual {v1, v2}, Landroidx/media3/common/Format$Builder;->setPeakBitrate(I)Landroidx/media3/common/Format$Builder;

    .line 1713
    :cond_42
    :goto_26
    invoke-virtual {v0}, Landroidx/media3/common/Format$Builder;->build()Landroidx/media3/common/Format;

    move-result-object v1

    move-object/from16 v2, p8

    iput-object v1, v2, Landroidx/media3/extractor/mp4/BoxParser$StsdData;->format:Landroidx/media3/common/Format;

    .line 1714
    return-void

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private static parseXyz(Landroidx/media3/common/util/ParsableByteArray;)Landroidx/media3/common/Metadata;
    .locals 11
    .param p0, "xyzBox"    # Landroidx/media3/common/util/ParsableByteArray;

    .line 898
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableByteArray;->readShort()S

    move-result v0

    .line 899
    .local v0, "length":I
    const/4 v1, 0x2

    invoke-virtual {p0, v1}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 900
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableByteArray;->readString(I)Ljava/lang/String;

    move-result-object v1

    .line 902
    .local v1, "location":Ljava/lang/String;
    const/16 v2, 0x2b

    invoke-virtual {v1, v2}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v2

    .line 903
    .local v2, "plusSignIndex":I
    const/16 v3, 0x2d

    invoke-virtual {v1, v3}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v3

    .line 904
    .local v3, "minusSignIndex":I
    invoke-static {v2, v3}, Ljava/lang/Math;->max(II)I

    move-result v4

    .line 906
    .local v4, "latitudeEndIndex":I
    const/4 v5, 0x0

    :try_start_0
    invoke-virtual {v1, v5, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Ljava/lang/Float;->parseFloat(Ljava/lang/String;)F

    move-result v6

    .line 907
    .local v6, "latitude":F
    nop

    .line 908
    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v7

    const/4 v8, 0x1

    sub-int/2addr v7, v8

    invoke-virtual {v1, v4, v7}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v7

    invoke-static {v7}, Ljava/lang/Float;->parseFloat(Ljava/lang/String;)F

    move-result v7

    .line 909
    .local v7, "longitude":F
    new-instance v9, Landroidx/media3/common/Metadata;

    new-array v8, v8, [Landroidx/media3/common/Metadata$Entry;

    new-instance v10, Landroidx/media3/container/Mp4LocationData;

    invoke-direct {v10, v6, v7}, Landroidx/media3/container/Mp4LocationData;-><init>(FF)V

    aput-object v10, v8, v5

    invoke-direct {v9, v8}, Landroidx/media3/common/Metadata;-><init>([Landroidx/media3/common/Metadata$Entry;)V
    :try_end_0
    .catch Ljava/lang/IndexOutOfBoundsException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/NumberFormatException; {:try_start_0 .. :try_end_0} :catch_0

    return-object v9

    .line 910
    .end local v6    # "latitude":F
    .end local v7    # "longitude":F
    :catch_0
    move-exception v5

    goto :goto_0

    :catch_1
    move-exception v5

    .line 912
    .local v5, "exception":Ljava/lang/RuntimeException;
    :goto_0
    const/4 v6, 0x0

    return-object v6
.end method

.method private static vobsubYuvToRgb(I)I
    .locals 10
    .param p0, "yuv"    # I

    .line 1272
    shr-int/lit8 v0, p0, 0x10

    const/16 v1, 0xff

    and-int/2addr v0, v1

    .line 1273
    .local v0, "y":I
    shr-int/lit8 v2, p0, 0x8

    and-int/2addr v2, v1

    .line 1274
    .local v2, "v":I
    and-int/lit16 v3, p0, 0xff

    .line 1276
    .local v3, "u":I
    add-int/lit8 v4, v2, -0x80

    mul-int/lit16 v4, v4, 0x36fb

    div-int/lit16 v4, v4, 0x2710

    add-int/2addr v4, v0

    .line 1277
    .local v4, "r":I
    add-int/lit8 v5, v3, -0x80

    mul-int/lit16 v5, v5, 0xd7f

    div-int/lit16 v5, v5, 0x2710

    sub-int v5, v0, v5

    add-int/lit8 v6, v2, -0x80

    mul-int/lit16 v6, v6, 0x1c01

    div-int/lit16 v6, v6, 0x2710

    sub-int/2addr v5, v6

    .line 1278
    .local v5, "g":I
    add-int/lit8 v6, v3, -0x80

    mul-int/lit16 v6, v6, 0x457e

    div-int/lit16 v6, v6, 0x2710

    add-int/2addr v6, v0

    .line 1280
    .local v6, "b":I
    const/4 v7, 0x0

    invoke-static {v4, v7, v1}, Landroidx/media3/common/util/Util;->constrainValue(III)I

    move-result v8

    shl-int/lit8 v8, v8, 0x10

    .line 1281
    invoke-static {v5, v7, v1}, Landroidx/media3/common/util/Util;->constrainValue(III)I

    move-result v9

    shl-int/lit8 v9, v9, 0x8

    or-int/2addr v8, v9

    .line 1282
    invoke-static {v6, v7, v1}, Landroidx/media3/common/util/Util;->constrainValue(III)I

    move-result v1

    or-int/2addr v1, v8

    .line 1280
    return v1
.end method
