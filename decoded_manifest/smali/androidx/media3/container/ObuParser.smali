.class public final Landroidx/media3/container/ObuParser;
.super Ljava/lang/Object;
.source "ObuParser.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Landroidx/media3/container/ObuParser$Obu;,
        Landroidx/media3/container/ObuParser$NotYetImplementedException;,
        Landroidx/media3/container/ObuParser$FrameHeader;,
        Landroidx/media3/container/ObuParser$SequenceHeader;
    }
.end annotation


# static fields
.field public static final OBU_FRAME:I = 0x6

.field public static final OBU_FRAME_HEADER:I = 0x3

.field public static final OBU_METADATA:I = 0x5

.field public static final OBU_PADDING:I = 0xf

.field public static final OBU_SEQUENCE_HEADER:I = 0x1

.field public static final OBU_TEMPORAL_DELIMITER:I = 0x2


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 499
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 501
    return-void
.end method

.method static synthetic access$100(Landroidx/media3/common/util/ParsableBitArray;)V
    .locals 0
    .param p0, "x0"    # Landroidx/media3/common/util/ParsableBitArray;

    .line 35
    invoke-static {p0}, Landroidx/media3/container/ObuParser;->skipUvlc(Landroidx/media3/common/util/ParsableBitArray;)V

    return-void
.end method

.method static synthetic access$200(Z)V
    .locals 0
    .param p0, "x0"    # Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/container/ObuParser$NotYetImplementedException;
        }
    .end annotation

    .line 35
    invoke-static {p0}, Landroidx/media3/container/ObuParser;->throwWhenFeatureRequired(Z)V

    return-void
.end method

.method private static leb128(Ljava/nio/ByteBuffer;)I
    .locals 5
    .param p0, "data"    # Ljava/nio/ByteBuffer;

    .line 111
    const/4 v0, 0x0

    .line 112
    .local v0, "value":I
    const/4 v1, 0x0

    .local v1, "i":I
    :goto_0
    const/16 v2, 0x8

    if-ge v1, v2, :cond_1

    .line 113
    invoke-virtual {p0}, Ljava/nio/ByteBuffer;->get()B

    move-result v2

    .line 114
    .local v2, "leb128Byte":I
    and-int/lit8 v3, v2, 0x7f

    mul-int/lit8 v4, v1, 0x7

    shl-int/2addr v3, v4

    or-int/2addr v0, v3

    .line 115
    and-int/lit16 v3, v2, 0x80

    if-nez v3, :cond_0

    .line 116
    goto :goto_1

    .line 112
    .end local v2    # "leb128Byte":I
    :cond_0
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 119
    .end local v1    # "i":I
    :cond_1
    :goto_1
    return v0
.end method

.method private static skipUvlc(Landroidx/media3/common/util/ParsableBitArray;)V
    .locals 2
    .param p0, "parsableBitArray"    # Landroidx/media3/common/util/ParsableBitArray;

    .line 389
    const/4 v0, 0x0

    .line 391
    .local v0, "leadingZeros":I
    :goto_0
    invoke-virtual {p0}, Landroidx/media3/common/util/ParsableBitArray;->readBit()Z

    move-result v1

    .line 392
    .local v1, "done":Z
    if-eqz v1, :cond_1

    .line 393
    nop

    .line 399
    .end local v1    # "done":Z
    const/16 v1, 0x20

    if-ge v0, v1, :cond_0

    .line 400
    invoke-virtual {p0, v0}, Landroidx/media3/common/util/ParsableBitArray;->skipBits(I)V

    .line 402
    :cond_0
    return-void

    .line 395
    .restart local v1    # "done":Z
    :cond_1
    nop

    .end local v1    # "done":Z
    add-int/lit8 v0, v0, 0x1

    .line 396
    goto :goto_0
.end method

.method public static split(Ljava/nio/ByteBuffer;)Ljava/util/List;
    .locals 10
    .param p0, "sample"    # Ljava/nio/ByteBuffer;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/nio/ByteBuffer;",
            ")",
            "Ljava/util/List<",
            "Landroidx/media3/container/ObuParser$Obu;",
            ">;"
        }
    .end annotation

    .line 84
    invoke-virtual {p0}, Ljava/nio/ByteBuffer;->asReadOnlyBuffer()Ljava/nio/ByteBuffer;

    move-result-object v0

    .line 85
    .local v0, "readOnlySample":Ljava/nio/ByteBuffer;
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1}, Ljava/util/ArrayList;-><init>()V

    .line 86
    .local v1, "obuList":Ljava/util/List;, "Ljava/util/List<Landroidx/media3/container/ObuParser$Obu;>;"
    :goto_0
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->hasRemaining()Z

    move-result v2

    if-eqz v2, :cond_2

    .line 87
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->get()B

    move-result v2

    .line 88
    .local v2, "headerByte":I
    shr-int/lit8 v3, v2, 0x3

    and-int/lit8 v3, v3, 0xf

    .line 89
    .local v3, "obuType":I
    shr-int/lit8 v4, v2, 0x2

    and-int/lit8 v4, v4, 0x1

    .line 90
    .local v4, "extensionFlag":I
    if-eqz v4, :cond_0

    .line 91
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->get()B

    .line 93
    :cond_0
    shr-int/lit8 v5, v2, 0x1

    and-int/lit8 v5, v5, 0x1

    .line 95
    .local v5, "obuHasSizeField":I
    if-eqz v5, :cond_1

    .line 96
    invoke-static {v0}, Landroidx/media3/container/ObuParser;->leb128(Ljava/nio/ByteBuffer;)I

    move-result v6

    .local v6, "obuSize":I
    goto :goto_1

    .line 100
    .end local v6    # "obuSize":I
    :cond_1
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->remaining()I

    move-result v6

    .line 102
    .restart local v6    # "obuSize":I
    :goto_1
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->duplicate()Ljava/nio/ByteBuffer;

    move-result-object v7

    .line 103
    .local v7, "payload":Ljava/nio/ByteBuffer;
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->position()I

    move-result v8

    add-int/2addr v8, v6

    invoke-virtual {v7, v8}, Ljava/nio/ByteBuffer;->limit(I)Ljava/nio/Buffer;

    .line 104
    new-instance v8, Landroidx/media3/container/ObuParser$Obu;

    const/4 v9, 0x0

    invoke-direct {v8, v3, v7, v9}, Landroidx/media3/container/ObuParser$Obu;-><init>(ILjava/nio/ByteBuffer;Landroidx/media3/container/ObuParser$1;)V

    invoke-interface {v1, v8}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 105
    invoke-virtual {v0}, Ljava/nio/ByteBuffer;->position()I

    move-result v8

    add-int/2addr v8, v6

    invoke-virtual {v0, v8}, Ljava/nio/ByteBuffer;->position(I)Ljava/nio/Buffer;

    .line 106
    .end local v2    # "headerByte":I
    .end local v3    # "obuType":I
    .end local v4    # "extensionFlag":I
    .end local v5    # "obuHasSizeField":I
    .end local v6    # "obuSize":I
    .end local v7    # "payload":Ljava/nio/ByteBuffer;
    goto :goto_0

    .line 107
    :cond_2
    return-object v1
.end method

.method private static throwWhenFeatureRequired(Z)V
    .locals 2
    .param p0, "expression"    # Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Landroidx/media3/container/ObuParser$NotYetImplementedException;
        }
    .end annotation

    .line 492
    if-nez p0, :cond_0

    .line 495
    return-void

    .line 493
    :cond_0
    new-instance v0, Landroidx/media3/container/ObuParser$NotYetImplementedException;

    const/4 v1, 0x0

    invoke-direct {v0, v1}, Landroidx/media3/container/ObuParser$NotYetImplementedException;-><init>(Landroidx/media3/container/ObuParser$1;)V

    throw v0
.end method
