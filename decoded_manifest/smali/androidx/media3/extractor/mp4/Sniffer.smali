.class public final Landroidx/media3/extractor/mp4/Sniffer;
.super Ljava/lang/Object;
.source "Sniffer.java"


# static fields
.field public static final BRAND_HEIC:I = 0x68656963

.field public static final BRAND_QUICKTIME:I = 0x71742020

.field private static final COMPATIBLE_BRANDS:[I

.field private static final SEARCH_LENGTH:I = 0x1000


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 43
    const/16 v0, 0x1d

    new-array v0, v0, [I

    fill-array-data v0, :array_0

    sput-object v0, Landroidx/media3/extractor/mp4/Sniffer;->COMPATIBLE_BRANDS:[I

    return-void

    :array_0
    .array-data 4
        0x69736f6d
        0x69736f32
        0x69736f33
        0x69736f34
        0x69736f35
        0x69736f36
        0x69736f39
        0x61766331
        0x68766331
        0x68657631
        0x61763031
        0x6d703431
        0x6d703432
        0x33673261
        0x33673262
        0x33677236
        0x33677336
        0x33676536
        0x33676736
        0x4d345620    # 1.8909645E8f
        0x4d344120    # 1.8901043E8f
        0x66347620
        0x6b646469
        0x4d345650
        0x71742020
        0x4d534e56    # 2.215704E8f
        0x64627931
        0x69736d6c
        0x70696666
    .end array-data
.end method

.method private constructor <init>()V
    .locals 0

    .line 249
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 251
    return-void
.end method

.method private static isCompatibleBrand(IZ)Z
    .locals 6
    .param p0, "brand"    # I
    .param p1, "acceptHeic"    # Z

    .line 235
    ushr-int/lit8 v0, p0, 0x8

    const v1, 0x336770

    const/4 v2, 0x1

    if-ne v0, v1, :cond_0

    .line 237
    return v2

    .line 238
    :cond_0
    const v0, 0x68656963

    if-ne p0, v0, :cond_1

    if-eqz p1, :cond_1

    .line 239
    return v2

    .line 241
    :cond_1
    sget-object v0, Landroidx/media3/extractor/mp4/Sniffer;->COMPATIBLE_BRANDS:[I

    array-length v1, v0

    const/4 v3, 0x0

    const/4 v4, 0x0

    :goto_0
    if-ge v4, v1, :cond_3

    aget v5, v0, v4

    .line 242
    .local v5, "compatibleBrand":I
    if-ne v5, p0, :cond_2

    .line 243
    return v2

    .line 241
    .end local v5    # "compatibleBrand":I
    :cond_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 246
    :cond_3
    return v3
.end method

.method public static sniffFragmented(Landroidx/media3/extractor/ExtractorInput;)Landroidx/media3/extractor/SniffFailure;
    .locals 2
    .param p0, "input"    # Landroidx/media3/extractor/ExtractorInput;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 88
    const/4 v0, 0x1

    const/4 v1, 0x0

    invoke-static {p0, v0, v1}, Landroidx/media3/extractor/mp4/Sniffer;->sniffInternal(Landroidx/media3/extractor/ExtractorInput;ZZ)Landroidx/media3/extractor/SniffFailure;

    move-result-object v0

    return-object v0
.end method

.method private static sniffInternal(Landroidx/media3/extractor/ExtractorInput;ZZ)Landroidx/media3/extractor/SniffFailure;
    .locals 25
    .param p0, "input"    # Landroidx/media3/extractor/ExtractorInput;
    .param p1, "fragmented"    # Z
    .param p2, "acceptHeic"    # Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 111
    move-object/from16 v0, p0

    move/from16 v1, p2

    invoke-interface {v0}, Landroidx/media3/extractor/ExtractorInput;->getLength()J

    move-result-wide v2

    .line 114
    .local v2, "inputLength":J
    const-wide/16 v4, 0x1000

    const-wide/16 v6, -0x1

    cmp-long v8, v2, v6

    if-eqz v8, :cond_1

    cmp-long v8, v2, v4

    if-lez v8, :cond_0

    goto :goto_0

    .line 116
    :cond_0
    move-wide v4, v2

    goto :goto_1

    .line 115
    :cond_1
    :goto_0
    nop

    .line 116
    :goto_1
    long-to-int v5, v4

    .line 118
    .local v5, "bytesToSearch":I
    new-instance v4, Landroidx/media3/common/util/ParsableByteArray;

    const/16 v8, 0x40

    invoke-direct {v4, v8}, Landroidx/media3/common/util/ParsableByteArray;-><init>(I)V

    .line 119
    .local v4, "buffer":Landroidx/media3/common/util/ParsableByteArray;
    const/4 v8, 0x0

    .line 120
    .local v8, "bytesSearched":I
    const/4 v9, 0x0

    .line 121
    .local v9, "foundGoodFileType":Z
    const/4 v10, 0x0

    .line 122
    .local v10, "isFragmented":Z
    :goto_2
    if-ge v8, v5, :cond_15

    .line 124
    const/16 v11, 0x8

    .line 125
    .local v11, "headerSize":I
    invoke-virtual {v4, v11}, Landroidx/media3/common/util/ParsableByteArray;->reset(I)V

    .line 126
    nop

    .line 127
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v12

    const/4 v13, 0x0

    const/4 v14, 0x1

    invoke-interface {v0, v12, v13, v11, v14}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BIIZ)Z

    move-result v12

    .line 128
    .local v12, "success":Z
    if-nez v12, :cond_2

    .line 130
    move-wide/from16 v20, v2

    move-object/from16 v18, v4

    move v13, v8

    move/from16 v19, v9

    move/from16 v22, v10

    goto/16 :goto_9

    .line 132
    :cond_2
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedInt()J

    move-result-wide v14

    .line 133
    .local v14, "atomSize":J
    move-wide/from16 v16, v6

    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v6

    .line 134
    .local v6, "atomType":I
    const-wide/16 v18, 0x1

    const/16 v7, 0x8

    cmp-long v20, v14, v18

    if-nez v20, :cond_3

    .line 136
    const/16 v11, 0x10

    .line 137
    nop

    .line 138
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v13

    .line 137
    invoke-interface {v0, v13, v7, v7}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BII)V

    .line 139
    const/16 v13, 0x10

    invoke-virtual {v4, v13}, Landroidx/media3/common/util/ParsableByteArray;->setLimit(I)V

    .line 140
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->readLong()J

    move-result-wide v14

    move v13, v8

    goto :goto_3

    .line 141
    :cond_3
    const-wide/16 v19, 0x0

    cmp-long v13, v14, v19

    if-nez v13, :cond_5

    .line 143
    invoke-interface {v0}, Landroidx/media3/extractor/ExtractorInput;->getLength()J

    move-result-wide v19

    .line 144
    .local v19, "fileEndPosition":J
    cmp-long v13, v19, v16

    if-eqz v13, :cond_4

    .line 145
    invoke-interface {v0}, Landroidx/media3/extractor/ExtractorInput;->getPeekPosition()J

    move-result-wide v21

    sub-long v21, v19, v21

    move v13, v8

    .end local v8    # "bytesSearched":I
    .local v13, "bytesSearched":I
    int-to-long v7, v11

    add-long v14, v21, v7

    goto :goto_3

    .line 144
    .end local v13    # "bytesSearched":I
    .restart local v8    # "bytesSearched":I
    :cond_4
    move v13, v8

    .end local v8    # "bytesSearched":I
    .restart local v13    # "bytesSearched":I
    goto :goto_3

    .line 141
    .end local v13    # "bytesSearched":I
    .end local v19    # "fileEndPosition":J
    .restart local v8    # "bytesSearched":I
    :cond_5
    move v13, v8

    .line 149
    .end local v8    # "bytesSearched":I
    .restart local v13    # "bytesSearched":I
    :goto_3
    int-to-long v7, v11

    cmp-long v19, v14, v7

    if-gez v19, :cond_6

    .line 151
    new-instance v7, Landroidx/media3/extractor/mp4/AtomSizeTooSmallSniffFailure;

    invoke-direct {v7, v6, v14, v15, v11}, Landroidx/media3/extractor/mp4/AtomSizeTooSmallSniffFailure;-><init>(IJI)V

    return-object v7

    .line 153
    :cond_6
    add-int v8, v13, v11

    .line 155
    .end local v13    # "bytesSearched":I
    .restart local v8    # "bytesSearched":I
    const v7, 0x6d6f6f76

    if-ne v6, v7, :cond_9

    .line 158
    long-to-int v7, v14

    add-int/2addr v5, v7

    .line 159
    cmp-long v7, v2, v16

    if-eqz v7, :cond_7

    move/from16 v19, v9

    move v7, v10

    .end local v9    # "foundGoodFileType":Z
    .end local v10    # "isFragmented":Z
    .local v7, "isFragmented":Z
    .local v19, "foundGoodFileType":Z
    int-to-long v9, v5

    cmp-long v13, v9, v2

    if-lez v13, :cond_8

    .line 161
    long-to-int v5, v2

    move v10, v7

    move-wide/from16 v6, v16

    move/from16 v9, v19

    goto/16 :goto_2

    .line 159
    .end local v7    # "isFragmented":Z
    .end local v19    # "foundGoodFileType":Z
    .restart local v9    # "foundGoodFileType":Z
    .restart local v10    # "isFragmented":Z
    :cond_7
    move/from16 v19, v9

    move v7, v10

    .line 122
    .end local v6    # "atomType":I
    .end local v9    # "foundGoodFileType":Z
    .end local v10    # "isFragmented":Z
    .end local v11    # "headerSize":I
    .end local v12    # "success":Z
    .end local v14    # "atomSize":J
    .restart local v7    # "isFragmented":Z
    .restart local v19    # "foundGoodFileType":Z
    :cond_8
    move v10, v7

    move-wide/from16 v6, v16

    move/from16 v9, v19

    goto/16 :goto_2

    .line 167
    .end local v7    # "isFragmented":Z
    .end local v19    # "foundGoodFileType":Z
    .restart local v6    # "atomType":I
    .restart local v9    # "foundGoodFileType":Z
    .restart local v10    # "isFragmented":Z
    .restart local v11    # "headerSize":I
    .restart local v12    # "success":Z
    .restart local v14    # "atomSize":J
    :cond_9
    move/from16 v19, v9

    move v7, v10

    .end local v9    # "foundGoodFileType":Z
    .end local v10    # "isFragmented":Z
    .restart local v7    # "isFragmented":Z
    .restart local v19    # "foundGoodFileType":Z
    const v9, 0x6d6f6f66

    if-eq v6, v9, :cond_14

    const v9, 0x6d766578

    if-ne v6, v9, :cond_a

    move-wide/from16 v20, v2

    move-object/from16 v18, v4

    move/from16 v22, v7

    goto/16 :goto_8

    .line 173
    :cond_a
    const v9, 0x6d646174

    if-ne v6, v9, :cond_b

    .line 176
    const/4 v9, 0x1

    .end local v19    # "foundGoodFileType":Z
    .restart local v9    # "foundGoodFileType":Z
    goto :goto_4

    .line 173
    .end local v9    # "foundGoodFileType":Z
    .restart local v19    # "foundGoodFileType":Z
    :cond_b
    move/from16 v9, v19

    .line 179
    .end local v19    # "foundGoodFileType":Z
    .restart local v9    # "foundGoodFileType":Z
    :goto_4
    move-wide/from16 v20, v2

    .end local v2    # "inputLength":J
    .local v20, "inputLength":J
    int-to-long v2, v8

    add-long/2addr v2, v14

    move-wide/from16 v23, v2

    int-to-long v2, v11

    sub-long v2, v23, v2

    move-wide/from16 v23, v2

    int-to-long v2, v5

    cmp-long v10, v23, v2

    if-ltz v10, :cond_c

    .line 181
    move-object/from16 v18, v4

    move v10, v7

    goto/16 :goto_a

    .line 184
    :cond_c
    int-to-long v2, v11

    sub-long v2, v14, v2

    long-to-int v3, v2

    .line 185
    .local v3, "atomDataSize":I
    add-int/2addr v8, v3

    .line 186
    const v2, 0x66747970

    if-ne v6, v2, :cond_13

    .line 188
    const/16 v2, 0x8

    if-ge v3, v2, :cond_d

    .line 189
    new-instance v10, Landroidx/media3/extractor/mp4/AtomSizeTooSmallSniffFailure;

    move/from16 v22, v7

    move v13, v8

    .end local v7    # "isFragmented":Z
    .end local v8    # "bytesSearched":I
    .restart local v13    # "bytesSearched":I
    .local v22, "isFragmented":Z
    int-to-long v7, v3

    invoke-direct {v10, v6, v7, v8, v2}, Landroidx/media3/extractor/mp4/AtomSizeTooSmallSniffFailure;-><init>(IJI)V

    return-object v10

    .line 191
    .end local v13    # "bytesSearched":I
    .end local v22    # "isFragmented":Z
    .restart local v7    # "isFragmented":Z
    .restart local v8    # "bytesSearched":I
    :cond_d
    move/from16 v22, v7

    move v13, v8

    .end local v7    # "isFragmented":Z
    .end local v8    # "bytesSearched":I
    .restart local v13    # "bytesSearched":I
    .restart local v22    # "isFragmented":Z
    invoke-virtual {v4, v3}, Landroidx/media3/common/util/ParsableByteArray;->reset(I)V

    .line 192
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v2

    const/4 v7, 0x0

    invoke-interface {v0, v2, v7, v3}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BII)V

    .line 193
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v2

    .line 194
    .local v2, "majorBrand":I
    invoke-static {v2, v1}, Landroidx/media3/extractor/mp4/Sniffer;->isCompatibleBrand(IZ)Z

    move-result v7

    if-eqz v7, :cond_e

    .line 195
    const/4 v9, 0x1

    .line 198
    :cond_e
    const/4 v7, 0x4

    invoke-virtual {v4, v7}, Landroidx/media3/common/util/ParsableByteArray;->skipBytes(I)V

    .line 199
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->bytesLeft()I

    move-result v8

    div-int/2addr v8, v7

    .line 200
    .local v8, "compatibleBrandsCount":I
    const/4 v7, 0x0

    .line 201
    .local v7, "compatibleBrands":[I
    if-nez v9, :cond_11

    if-lez v8, :cond_11

    .line 202
    new-array v7, v8, [I

    .line 203
    const/4 v10, 0x0

    .local v10, "i":I
    :goto_5
    if-ge v10, v8, :cond_10

    .line 204
    invoke-virtual {v4}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v18

    aput v18, v7, v10

    .line 205
    move-object/from16 v18, v4

    .end local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .local v18, "buffer":Landroidx/media3/common/util/ParsableByteArray;
    aget v4, v7, v10

    invoke-static {v4, v1}, Landroidx/media3/extractor/mp4/Sniffer;->isCompatibleBrand(IZ)Z

    move-result v4

    if-eqz v4, :cond_f

    .line 206
    const/4 v9, 0x1

    .line 207
    goto :goto_6

    .line 203
    :cond_f
    add-int/lit8 v10, v10, 0x1

    move-object/from16 v4, v18

    goto :goto_5

    .end local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    :cond_10
    move-object/from16 v18, v4

    .end local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    goto :goto_6

    .line 201
    .end local v10    # "i":I
    .end local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    :cond_11
    move-object/from16 v18, v4

    .line 211
    .end local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    :goto_6
    if-nez v9, :cond_12

    .line 213
    new-instance v4, Landroidx/media3/extractor/mp4/UnsupportedBrandsSniffFailure;

    invoke-direct {v4, v2, v7}, Landroidx/media3/extractor/mp4/UnsupportedBrandsSniffFailure;-><init>(I[I)V

    return-object v4

    .line 215
    .end local v2    # "majorBrand":I
    .end local v7    # "compatibleBrands":[I
    .end local v8    # "compatibleBrandsCount":I
    :cond_12
    goto :goto_7

    .end local v13    # "bytesSearched":I
    .end local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .end local v22    # "isFragmented":Z
    .restart local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .local v7, "isFragmented":Z
    .local v8, "bytesSearched":I
    :cond_13
    move-object/from16 v18, v4

    move/from16 v22, v7

    move v13, v8

    .end local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .end local v7    # "isFragmented":Z
    .end local v8    # "bytesSearched":I
    .restart local v13    # "bytesSearched":I
    .restart local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v22    # "isFragmented":Z
    if-eqz v3, :cond_12

    .line 217
    invoke-interface {v0, v3}, Landroidx/media3/extractor/ExtractorInput;->advancePeekPosition(I)V

    .line 219
    .end local v3    # "atomDataSize":I
    .end local v6    # "atomType":I
    .end local v11    # "headerSize":I
    .end local v12    # "success":Z
    .end local v14    # "atomSize":J
    :goto_7
    move v8, v13

    move-wide/from16 v6, v16

    move-object/from16 v4, v18

    move-wide/from16 v2, v20

    move/from16 v10, v22

    goto/16 :goto_2

    .line 167
    .end local v9    # "foundGoodFileType":Z
    .end local v13    # "bytesSearched":I
    .end local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .end local v20    # "inputLength":J
    .end local v22    # "isFragmented":Z
    .local v2, "inputLength":J
    .restart local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v6    # "atomType":I
    .restart local v7    # "isFragmented":Z
    .restart local v8    # "bytesSearched":I
    .restart local v11    # "headerSize":I
    .restart local v12    # "success":Z
    .restart local v14    # "atomSize":J
    .restart local v19    # "foundGoodFileType":Z
    :cond_14
    move-wide/from16 v20, v2

    move-object/from16 v18, v4

    move/from16 v22, v7

    .line 169
    .end local v2    # "inputLength":J
    .end local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .end local v7    # "isFragmented":Z
    .restart local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v20    # "inputLength":J
    .restart local v22    # "isFragmented":Z
    :goto_8
    const/4 v10, 0x1

    .line 170
    .end local v22    # "isFragmented":Z
    .local v10, "isFragmented":Z
    move/from16 v9, v19

    goto :goto_a

    .line 122
    .end local v6    # "atomType":I
    .end local v11    # "headerSize":I
    .end local v12    # "success":Z
    .end local v14    # "atomSize":J
    .end local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .end local v19    # "foundGoodFileType":Z
    .end local v20    # "inputLength":J
    .restart local v2    # "inputLength":J
    .restart local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v9    # "foundGoodFileType":Z
    :cond_15
    move-wide/from16 v20, v2

    move-object/from16 v18, v4

    move v13, v8

    move/from16 v19, v9

    move/from16 v22, v10

    .line 220
    .end local v2    # "inputLength":J
    .end local v4    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .end local v8    # "bytesSearched":I
    .end local v9    # "foundGoodFileType":Z
    .end local v10    # "isFragmented":Z
    .restart local v13    # "bytesSearched":I
    .restart local v18    # "buffer":Landroidx/media3/common/util/ParsableByteArray;
    .restart local v19    # "foundGoodFileType":Z
    .restart local v20    # "inputLength":J
    .restart local v22    # "isFragmented":Z
    :goto_9
    move v8, v13

    move/from16 v9, v19

    move/from16 v10, v22

    .end local v13    # "bytesSearched":I
    .end local v19    # "foundGoodFileType":Z
    .end local v22    # "isFragmented":Z
    .restart local v8    # "bytesSearched":I
    .restart local v9    # "foundGoodFileType":Z
    .restart local v10    # "isFragmented":Z
    :goto_a
    if-nez v9, :cond_16

    .line 221
    sget-object v2, Landroidx/media3/extractor/mp4/NoDeclaredBrandSniffFailure;->INSTANCE:Landroidx/media3/extractor/mp4/NoDeclaredBrandSniffFailure;

    return-object v2

    .line 222
    :cond_16
    move/from16 v2, p1

    if-eq v2, v10, :cond_18

    .line 223
    if-eqz v10, :cond_17

    .line 224
    sget-object v3, Landroidx/media3/extractor/mp4/IncorrectFragmentationSniffFailure;->FILE_FRAGMENTED:Landroidx/media3/extractor/mp4/IncorrectFragmentationSniffFailure;

    goto :goto_b

    .line 225
    :cond_17
    sget-object v3, Landroidx/media3/extractor/mp4/IncorrectFragmentationSniffFailure;->FILE_NOT_FRAGMENTED:Landroidx/media3/extractor/mp4/IncorrectFragmentationSniffFailure;

    .line 223
    :goto_b
    return-object v3

    .line 227
    :cond_18
    const/4 v3, 0x0

    return-object v3
.end method

.method public static sniffUnfragmented(Landroidx/media3/extractor/ExtractorInput;Z)Landroidx/media3/extractor/SniffFailure;
    .locals 1
    .param p0, "input"    # Landroidx/media3/extractor/ExtractorInput;
    .param p1, "acceptHeic"    # Z
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 105
    const/4 v0, 0x0

    invoke-static {p0, v0, p1}, Landroidx/media3/extractor/mp4/Sniffer;->sniffInternal(Landroidx/media3/extractor/ExtractorInput;ZZ)Landroidx/media3/extractor/SniffFailure;

    move-result-object v0

    return-object v0
.end method
