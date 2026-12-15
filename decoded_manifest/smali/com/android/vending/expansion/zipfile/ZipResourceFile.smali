.class public Lcom/android/vending/expansion/zipfile/ZipResourceFile;
.super Ljava/lang/Object;
.source "ZipResourceFile.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    }
.end annotation


# static fields
.field static final LOGV:Z = false

.field static final LOG_TAG:Ljava/lang/String; = "zipro"

.field static final kCDECRC:I = 0x10

.field static final kCDECommentLen:I = 0x20

.field static final kCDECompLen:I = 0x14

.field static final kCDEExtraLen:I = 0x1e

.field static final kCDELen:I = 0x2e

.field static final kCDELocalOffset:I = 0x2a

.field static final kCDEMethod:I = 0xa

.field static final kCDEModWhen:I = 0xc

.field static final kCDENameLen:I = 0x1c

.field static final kCDESignature:I = 0x2014b50

.field static final kCDEUncompLen:I = 0x18

.field static final kCompressDeflated:I = 0x8

.field static final kCompressStored:I = 0x0

.field static final kEOCDFileOffset:I = 0x10

.field static final kEOCDLen:I = 0x16

.field static final kEOCDNumEntries:I = 0x8

.field static final kEOCDSignature:I = 0x6054b50

.field static final kEOCDSize:I = 0xc

.field static final kLFHExtraLen:I = 0x1c

.field static final kLFHLen:I = 0x1e

.field static final kLFHNameLen:I = 0x1a

.field static final kLFHSignature:I = 0x4034b50

.field static final kMaxCommentLen:I = 0xffff

.field static final kMaxEOCDSearch:I = 0x10015

.field static final kZipEntryAdj:I = 0x2710


# instance fields
.field private mHashMap:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/lang/String;",
            "Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;",
            ">;"
        }
    .end annotation
.end field

.field mLEByteBuffer:Ljava/nio/ByteBuffer;

.field public mZipFiles:Ljava/util/HashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/HashMap<",
            "Ljava/io/File;",
            "Ljava/util/zip/ZipFile;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method public constructor <init>(Ljava/lang/String;)V
    .locals 1
    .param p1, "zipFileName"    # Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 188
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 183
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mHashMap:Ljava/util/HashMap;

    .line 186
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mZipFiles:Ljava/util/HashMap;

    .line 262
    const/4 v0, 0x4

    invoke-static {v0}, Ljava/nio/ByteBuffer;->allocate(I)Ljava/nio/ByteBuffer;

    move-result-object v0

    iput-object v0, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mLEByteBuffer:Ljava/nio/ByteBuffer;

    .line 189
    invoke-virtual {p0, p1}, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->addPatchFile(Ljava/lang/String;)V

    .line 190
    return-void
.end method

.method private static read4LE(Ljava/io/RandomAccessFile;)I
    .locals 1
    .param p0, "f"    # Ljava/io/RandomAccessFile;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/EOFException;,
            Ljava/io/IOException;
        }
    .end annotation

    .line 265
    invoke-virtual {p0}, Ljava/io/RandomAccessFile;->readInt()I

    move-result v0

    invoke-static {v0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->swapEndian(I)I

    move-result v0

    return v0
.end method

.method private static swapEndian(I)I
    .locals 2
    .param p0, "i"    # I

    .line 50
    and-int/lit16 v0, p0, 0xff

    shl-int/lit8 v0, v0, 0x18

    const v1, 0xff00

    and-int/2addr v1, p0

    shl-int/lit8 v1, v1, 0x8

    add-int/2addr v0, v1

    const/high16 v1, 0xff0000

    and-int/2addr v1, p0

    ushr-int/lit8 v1, v1, 0x8

    add-int/2addr v0, v1

    ushr-int/lit8 v1, p0, 0x18

    and-int/lit16 v1, v1, 0xff

    add-int/2addr v0, v1

    return v0
.end method

.method private static swapEndian(S)I
    .locals 2
    .param p0, "i"    # S

    .line 57
    and-int/lit16 v0, p0, 0xff

    shl-int/lit8 v0, v0, 0x8

    const v1, 0xff00

    and-int/2addr v1, p0

    ushr-int/lit8 v1, v1, 0x8

    or-int/2addr v0, v1

    return v0
.end method


# virtual methods
.method addPatchFile(Ljava/lang/String;)V
    .locals 36
    .param p1, "zipFileName"    # Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 274
    move-object/from16 v0, p1

    new-instance v1, Ljava/io/File;

    invoke-direct {v1, v0}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 275
    .local v1, "file":Ljava/io/File;
    new-instance v2, Ljava/io/RandomAccessFile;

    const-string v3, "r"

    invoke-direct {v2, v1, v3}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 276
    .local v2, "f":Ljava/io/RandomAccessFile;
    invoke-virtual {v2}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v3

    .line 278
    .local v3, "fileLength":J
    const-wide/16 v5, 0x16

    cmp-long v7, v3, v5

    if-ltz v7, :cond_b

    .line 282
    const-wide/32 v5, 0x10015

    .line 283
    .local v5, "readAmount":J
    cmp-long v7, v5, v3

    if-lez v7, :cond_0

    .line 284
    move-wide v5, v3

    .line 289
    :cond_0
    const-wide/16 v7, 0x0

    invoke-virtual {v2, v7, v8}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 291
    invoke-static {v2}, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->read4LE(Ljava/io/RandomAccessFile;)I

    move-result v7

    .line 292
    .local v7, "header":I
    const v8, 0x6054b50

    const-string/jumbo v9, "zipro"

    if-eq v7, v8, :cond_a

    .line 295
    const v10, 0x4034b50

    if-ne v7, v10, :cond_9

    .line 309
    sub-long v10, v3, v5

    .line 311
    .local v10, "searchStart":J
    invoke-virtual {v2, v10, v11}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 312
    long-to-int v12, v5

    invoke-static {v12}, Ljava/nio/ByteBuffer;->allocate(I)Ljava/nio/ByteBuffer;

    move-result-object v12

    .line 313
    .local v12, "bbuf":Ljava/nio/ByteBuffer;
    invoke-virtual {v12}, Ljava/nio/ByteBuffer;->array()[B

    move-result-object v13

    .line 314
    .local v13, "buffer":[B
    invoke-virtual {v2, v13}, Ljava/io/RandomAccessFile;->readFully([B)V

    .line 315
    sget-object v14, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v12, v14}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    .line 326
    array-length v14, v13

    add-int/lit8 v14, v14, -0x16

    .local v14, "eocdIdx":I
    :goto_0
    if-ltz v14, :cond_3

    .line 327
    aget-byte v15, v13, v14

    const/16 v8, 0x50

    if-ne v15, v8, :cond_1

    invoke-virtual {v12, v14}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result v8

    const v15, 0x6054b50

    if-ne v8, v15, :cond_2

    .line 332
    goto :goto_1

    .line 327
    :cond_1
    const v15, 0x6054b50

    .line 326
    :cond_2
    add-int/lit8 v14, v14, -0x1

    const v8, 0x6054b50

    goto :goto_0

    .line 336
    :cond_3
    :goto_1
    if-gez v14, :cond_4

    .line 337
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v15, "Zip: EOCD not found, "

    invoke-virtual {v8, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v15, " is not zip"

    invoke-virtual {v8, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-static {v9, v8}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 345
    :cond_4
    add-int/lit8 v8, v14, 0x8

    invoke-virtual {v12, v8}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result v8

    .line 346
    .local v8, "numEntries":I
    add-int/lit8 v15, v14, 0xc

    invoke-virtual {v12, v15}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result v15

    move-wide/from16 v16, v3

    .end local v3    # "fileLength":J
    .local v16, "fileLength":J
    int-to-long v3, v15

    const-wide v18, 0xffffffffL

    and-long v24, v3, v18

    .line 347
    .local v24, "dirSize":J
    add-int/lit8 v3, v14, 0x10

    invoke-virtual {v12, v3}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result v3

    int-to-long v3, v3

    and-long v22, v3, v18

    .line 350
    .local v22, "dirOffset":J
    add-long v3, v22, v24

    const-string v15, ")"

    cmp-long v20, v3, v16

    if-gtz v20, :cond_8

    .line 355
    if-eqz v8, :cond_7

    .line 365
    invoke-virtual {v2}, Ljava/io/RandomAccessFile;->getChannel()Ljava/nio/channels/FileChannel;

    move-result-object v20

    sget-object v21, Ljava/nio/channels/FileChannel$MapMode;->READ_ONLY:Ljava/nio/channels/FileChannel$MapMode;

    .line 366
    invoke-virtual/range {v20 .. v25}, Ljava/nio/channels/FileChannel;->map(Ljava/nio/channels/FileChannel$MapMode;JJ)Ljava/nio/MappedByteBuffer;

    move-result-object v3

    .line 367
    move-wide/from16 v20, v5

    move-wide/from16 v4, v24

    move-wide/from16 v34, v22

    move/from16 v22, v7

    move-wide/from16 v6, v34

    .end local v5    # "readAmount":J
    .end local v7    # "header":I
    .end local v24    # "dirSize":J
    .local v3, "directoryMap":Ljava/nio/MappedByteBuffer;
    .local v4, "dirSize":J
    .local v6, "dirOffset":J
    .local v20, "readAmount":J
    .local v22, "header":I
    move-wide/from16 v23, v10

    .end local v10    # "searchStart":J
    .local v23, "searchStart":J
    sget-object v10, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v3, v10}, Ljava/nio/MappedByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    .line 369
    const v10, 0xffff

    new-array v11, v10, [B

    .line 375
    .local v11, "tempBuf":[B
    const/16 v25, 0x0

    .line 380
    .local v25, "currentOffset":I
    const/16 v26, 0x1e

    const v27, 0xffff

    invoke-static/range {v26 .. v26}, Ljava/nio/ByteBuffer;->allocate(I)Ljava/nio/ByteBuffer;

    move-result-object v10

    .line 381
    .local v10, "buf":Ljava/nio/ByteBuffer;
    move-object/from16 v26, v12

    .end local v12    # "bbuf":Ljava/nio/ByteBuffer;
    .local v26, "bbuf":Ljava/nio/ByteBuffer;
    sget-object v12, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v10, v12}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    .line 383
    const/4 v12, 0x0

    move/from16 v34, v25

    move-object/from16 v25, v13

    move/from16 v13, v34

    .local v12, "i":I
    .local v13, "currentOffset":I
    .local v25, "buffer":[B
    :goto_2
    if-ge v12, v8, :cond_6

    .line 384
    move/from16 v28, v8

    .end local v8    # "numEntries":I
    .local v28, "numEntries":I
    invoke-virtual {v3, v13}, Ljava/nio/MappedByteBuffer;->getInt(I)I

    move-result v8

    move/from16 v29, v12

    .end local v12    # "i":I
    .local v29, "i":I
    const v12, 0x2014b50

    if-ne v8, v12, :cond_5

    .line 390
    add-int/lit8 v8, v13, 0x1c

    invoke-virtual {v3, v8}, Ljava/nio/MappedByteBuffer;->getShort(I)S

    move-result v8

    and-int v8, v8, v27

    .line 391
    .local v8, "fileNameLen":I
    add-int/lit8 v12, v13, 0x1e

    invoke-virtual {v3, v12}, Ljava/nio/MappedByteBuffer;->getShort(I)S

    move-result v12

    and-int v12, v12, v27

    .line 392
    .local v12, "extraLen":I
    move/from16 v30, v12

    .end local v12    # "extraLen":I
    .local v30, "extraLen":I
    add-int/lit8 v12, v13, 0x20

    invoke-virtual {v3, v12}, Ljava/nio/MappedByteBuffer;->getShort(I)S

    move-result v12

    and-int v12, v12, v27

    .line 396
    .local v12, "commentLen":I
    move/from16 v31, v12

    .end local v12    # "commentLen":I
    .local v31, "commentLen":I
    add-int/lit8 v12, v13, 0x2e

    invoke-virtual {v3, v12}, Ljava/nio/MappedByteBuffer;->position(I)Ljava/nio/Buffer;

    .line 397
    const/4 v12, 0x0

    invoke-virtual {v3, v11, v12, v8}, Ljava/nio/MappedByteBuffer;->get([BII)Ljava/nio/ByteBuffer;

    .line 398
    invoke-virtual {v3, v12}, Ljava/nio/MappedByteBuffer;->position(I)Ljava/nio/Buffer;

    .line 401
    move/from16 v32, v14

    .end local v14    # "eocdIdx":I
    .local v32, "eocdIdx":I
    new-instance v14, Ljava/lang/String;

    invoke-direct {v14, v11, v12, v8}, Ljava/lang/String;-><init>([BII)V

    .line 406
    .local v14, "str":Ljava/lang/String;
    new-instance v12, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    invoke-direct {v12, v0, v1, v14}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;-><init>(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;)V

    .line 407
    .local v12, "ze":Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    add-int/lit8 v0, v13, 0xa

    invoke-virtual {v3, v0}, Ljava/nio/MappedByteBuffer;->getShort(I)S

    move-result v0

    and-int v0, v0, v27

    iput v0, v12, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mMethod:I

    .line 408
    add-int/lit8 v0, v13, 0xc

    invoke-virtual {v3, v0}, Ljava/nio/MappedByteBuffer;->getInt(I)I

    move-result v0

    move-object/from16 v33, v1

    .end local v1    # "file":Ljava/io/File;
    .local v33, "file":Ljava/io/File;
    int-to-long v0, v0

    and-long v0, v0, v18

    iput-wide v0, v12, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mWhenModified:J

    .line 409
    add-int/lit8 v0, v13, 0x10

    invoke-virtual {v3, v0}, Ljava/nio/MappedByteBuffer;->getLong(I)J

    move-result-wide v0

    and-long v0, v0, v18

    iput-wide v0, v12, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mCRC32:J

    .line 410
    add-int/lit8 v0, v13, 0x14

    invoke-virtual {v3, v0}, Ljava/nio/MappedByteBuffer;->getLong(I)J

    move-result-wide v0

    and-long v0, v0, v18

    iput-wide v0, v12, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mCompressedLength:J

    .line 411
    add-int/lit8 v0, v13, 0x18

    invoke-virtual {v3, v0}, Ljava/nio/MappedByteBuffer;->getLong(I)J

    move-result-wide v0

    and-long v0, v0, v18

    iput-wide v0, v12, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mUncompressedLength:J

    .line 412
    add-int/lit8 v0, v13, 0x2a

    invoke-virtual {v3, v0}, Ljava/nio/MappedByteBuffer;->getInt(I)I

    move-result v0

    int-to-long v0, v0

    and-long v0, v0, v18

    iput-wide v0, v12, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mLocalHdrOffset:J

    .line 415
    invoke-virtual {v10}, Ljava/nio/ByteBuffer;->clear()Ljava/nio/Buffer;

    .line 416
    invoke-virtual {v12, v2, v10}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->setOffsetFromFile(Ljava/io/RandomAccessFile;Ljava/nio/ByteBuffer;)V

    .line 419
    move-object/from16 v0, p0

    iget-object v1, v0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mHashMap:Ljava/util/HashMap;

    invoke-virtual {v1, v14, v12}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 422
    add-int/lit8 v1, v8, 0x2e

    add-int v1, v1, v30

    add-int v1, v1, v31

    add-int/2addr v13, v1

    .line 383
    .end local v8    # "fileNameLen":I
    .end local v12    # "ze":Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    .end local v14    # "str":Ljava/lang/String;
    .end local v30    # "extraLen":I
    .end local v31    # "commentLen":I
    add-int/lit8 v12, v29, 0x1

    move-object/from16 v0, p1

    move/from16 v8, v28

    move/from16 v14, v32

    move-object/from16 v1, v33

    .end local v29    # "i":I
    .local v12, "i":I
    goto/16 :goto_2

    .line 385
    .end local v12    # "i":I
    .end local v32    # "eocdIdx":I
    .end local v33    # "file":Ljava/io/File;
    .restart local v1    # "file":Ljava/io/File;
    .local v14, "eocdIdx":I
    .restart local v29    # "i":I
    :cond_5
    move-object/from16 v33, v1

    .end local v1    # "file":Ljava/io/File;
    .restart local v33    # "file":Ljava/io/File;
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "Missed a central dir sig (at "

    invoke-virtual {v1, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v13}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v9, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 386
    new-instance v1, Ljava/io/IOException;

    invoke-direct {v1}, Ljava/io/IOException;-><init>()V

    throw v1

    .line 427
    .end local v28    # "numEntries":I
    .end local v29    # "i":I
    .end local v33    # "file":Ljava/io/File;
    .restart local v1    # "file":Ljava/io/File;
    .local v8, "numEntries":I
    :cond_6
    return-void

    .line 356
    .end local v3    # "directoryMap":Ljava/nio/MappedByteBuffer;
    .end local v4    # "dirSize":J
    .end local v6    # "dirOffset":J
    .end local v11    # "tempBuf":[B
    .end local v20    # "readAmount":J
    .end local v23    # "searchStart":J
    .end local v25    # "buffer":[B
    .end local v26    # "bbuf":Ljava/nio/ByteBuffer;
    .restart local v5    # "readAmount":J
    .restart local v7    # "header":I
    .local v10, "searchStart":J
    .local v12, "bbuf":Ljava/nio/ByteBuffer;
    .local v13, "buffer":[B
    .local v22, "dirOffset":J
    .restart local v24    # "dirSize":J
    :cond_7
    move-object/from16 v33, v1

    .end local v1    # "file":Ljava/io/File;
    .restart local v33    # "file":Ljava/io/File;
    const-string v1, "empty archive?"

    invoke-static {v9, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 357
    new-instance v1, Ljava/io/IOException;

    invoke-direct {v1}, Ljava/io/IOException;-><init>()V

    throw v1

    .line 351
    .end local v33    # "file":Ljava/io/File;
    .restart local v1    # "file":Ljava/io/File;
    :cond_8
    move-object/from16 v33, v1

    move-wide/from16 v4, v24

    move-wide/from16 v34, v22

    move-wide/from16 v6, v34

    .end local v1    # "file":Ljava/io/File;
    .end local v22    # "dirOffset":J
    .end local v24    # "dirSize":J
    .restart local v4    # "dirSize":J
    .restart local v6    # "dirOffset":J
    .restart local v33    # "file":Ljava/io/File;
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "bad offsets (dir "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, ", size "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, ", eocd "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v14}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v9, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 353
    new-instance v1, Ljava/io/IOException;

    invoke-direct {v1}, Ljava/io/IOException;-><init>()V

    throw v1

    .line 296
    .end local v4    # "dirSize":J
    .end local v6    # "dirOffset":J
    .end local v8    # "numEntries":I
    .end local v10    # "searchStart":J
    .end local v12    # "bbuf":Ljava/nio/ByteBuffer;
    .end local v13    # "buffer":[B
    .end local v14    # "eocdIdx":I
    .end local v16    # "fileLength":J
    .end local v33    # "file":Ljava/io/File;
    .restart local v1    # "file":Ljava/io/File;
    .local v3, "fileLength":J
    :cond_9
    move-object/from16 v33, v1

    .end local v1    # "file":Ljava/io/File;
    .restart local v33    # "file":Ljava/io/File;
    const-string v1, "Not a Zip archive"

    invoke-static {v9, v1}, Landroid/util/Log;->v(Ljava/lang/String;Ljava/lang/String;)I

    .line 297
    new-instance v1, Ljava/io/IOException;

    invoke-direct {v1}, Ljava/io/IOException;-><init>()V

    throw v1

    .line 293
    .end local v33    # "file":Ljava/io/File;
    .restart local v1    # "file":Ljava/io/File;
    :cond_a
    move-object/from16 v33, v1

    .end local v1    # "file":Ljava/io/File;
    .restart local v33    # "file":Ljava/io/File;
    const-string v1, "Found Zip archive, but it looks empty"

    invoke-static {v9, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 294
    new-instance v1, Ljava/io/IOException;

    invoke-direct {v1}, Ljava/io/IOException;-><init>()V

    throw v1

    .line 279
    .end local v5    # "readAmount":J
    .end local v7    # "header":I
    .end local v33    # "file":Ljava/io/File;
    .restart local v1    # "file":Ljava/io/File;
    :cond_b
    move-object/from16 v33, v1

    .end local v1    # "file":Ljava/io/File;
    .restart local v33    # "file":Ljava/io/File;
    new-instance v1, Ljava/io/IOException;

    invoke-direct {v1}, Ljava/io/IOException;-><init>()V

    throw v1
.end method

.method public getAllEntries()[Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    .locals 2

    .line 210
    iget-object v0, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mHashMap:Ljava/util/HashMap;

    invoke-virtual {v0}, Ljava/util/HashMap;->values()Ljava/util/Collection;

    move-result-object v0

    .line 211
    .local v0, "values":Ljava/util/Collection;, "Ljava/util/Collection<Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;>;"
    invoke-interface {v0}, Ljava/util/Collection;->size()I

    move-result v1

    new-array v1, v1, [Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    invoke-interface {v0, v1}, Ljava/util/Collection;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object v1

    check-cast v1, [Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    return-object v1
.end method

.method public getAssetFileDescriptor(Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;
    .locals 2
    .param p1, "assetPath"    # Ljava/lang/String;

    .line 226
    iget-object v0, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mHashMap:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    .line 227
    .local v0, "entry":Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    if-eqz v0, :cond_0

    .line 228
    invoke-virtual {v0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->getAssetFileDescriptor()Landroid/content/res/AssetFileDescriptor;

    move-result-object v1

    return-object v1

    .line 230
    :cond_0
    const/4 v1, 0x0

    return-object v1
.end method

.method getEntriesAt(Ljava/lang/String;)[Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    .locals 7
    .param p1, "path"    # Ljava/lang/String;

    .line 193
    new-instance v0, Ljava/util/Vector;

    invoke-direct {v0}, Ljava/util/Vector;-><init>()V

    .line 194
    .local v0, "zev":Ljava/util/Vector;, "Ljava/util/Vector<Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;>;"
    iget-object v1, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mHashMap:Ljava/util/HashMap;

    invoke-virtual {v1}, Ljava/util/HashMap;->values()Ljava/util/Collection;

    move-result-object v1

    .line 195
    .local v1, "values":Ljava/util/Collection;, "Ljava/util/Collection<Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;>;"
    if-nez p1, :cond_0

    .line 196
    const-string p1, ""

    .line 197
    :cond_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    .line 198
    .local v2, "length":I
    invoke-interface {v1}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_0
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_2

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    .line 199
    .local v4, "ze":Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    iget-object v5, v4, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mFileName:Ljava/lang/String;

    invoke-virtual {v5, p1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_1

    .line 200
    iget-object v5, v4, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->mFileName:Ljava/lang/String;

    const/16 v6, 0x2f

    invoke-virtual {v5, v6, v2}, Ljava/lang/String;->indexOf(II)I

    move-result v5

    const/4 v6, -0x1

    if-ne v6, v5, :cond_1

    .line 201
    invoke-virtual {v0, v4}, Ljava/util/Vector;->add(Ljava/lang/Object;)Z

    .line 204
    .end local v4    # "ze":Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    :cond_1
    goto :goto_0

    .line 205
    :cond_2
    invoke-virtual {v0}, Ljava/util/Vector;->size()I

    move-result v3

    new-array v3, v3, [Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    .line 206
    .local v3, "entries":[Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    invoke-virtual {v0, v3}, Ljava/util/Vector;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object v4

    check-cast v4, [Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    return-object v4
.end method

.method public getInputStream(Ljava/lang/String;)Ljava/io/InputStream;
    .locals 5
    .param p1, "assetPath"    # Ljava/lang/String;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 243
    iget-object v0, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mHashMap:Ljava/util/HashMap;

    invoke-virtual {v0, p1}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;

    .line 244
    .local v0, "entry":Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;
    if-eqz v0, :cond_2

    .line 245
    invoke-virtual {v0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->isUncompressed()Z

    move-result v1

    if-eqz v1, :cond_0

    .line 246
    invoke-virtual {v0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->getAssetFileDescriptor()Landroid/content/res/AssetFileDescriptor;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/res/AssetFileDescriptor;->createInputStream()Ljava/io/FileInputStream;

    move-result-object v1

    return-object v1

    .line 248
    :cond_0
    iget-object v1, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mZipFiles:Ljava/util/HashMap;

    invoke-virtual {v0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->getZipFile()Ljava/io/File;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/util/HashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/zip/ZipFile;

    .line 250
    .local v1, "zf":Ljava/util/zip/ZipFile;
    if-nez v1, :cond_1

    .line 251
    new-instance v2, Ljava/util/zip/ZipFile;

    invoke-virtual {v0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->getZipFile()Ljava/io/File;

    move-result-object v3

    const/4 v4, 0x1

    invoke-direct {v2, v3, v4}, Ljava/util/zip/ZipFile;-><init>(Ljava/io/File;I)V

    move-object v1, v2

    .line 252
    iget-object v2, p0, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->mZipFiles:Ljava/util/HashMap;

    invoke-virtual {v0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile$ZipEntryRO;->getZipFile()Ljava/io/File;

    move-result-object v3

    invoke-virtual {v2, v3, v1}, Ljava/util/HashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 254
    :cond_1
    invoke-virtual {v1, p1}, Ljava/util/zip/ZipFile;->getEntry(Ljava/lang/String;)Ljava/util/zip/ZipEntry;

    move-result-object v2

    .line 255
    .local v2, "zi":Ljava/util/zip/ZipEntry;
    if-eqz v2, :cond_2

    .line 256
    invoke-virtual {v1, v2}, Ljava/util/zip/ZipFile;->getInputStream(Ljava/util/zip/ZipEntry;)Ljava/io/InputStream;

    move-result-object v3

    return-object v3

    .line 259
    .end local v1    # "zf":Ljava/util/zip/ZipFile;
    .end local v2    # "zi":Ljava/util/zip/ZipEntry;
    :cond_2
    const/4 v1, 0x0

    return-object v1
.end method
