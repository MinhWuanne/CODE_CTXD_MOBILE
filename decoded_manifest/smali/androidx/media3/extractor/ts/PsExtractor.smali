.class public final Landroidx/media3/extractor/ts/PsExtractor;
.super Ljava/lang/Object;
.source "PsExtractor.java"

# interfaces
.implements Landroidx/media3/extractor/Extractor;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    }
.end annotation


# static fields
.field public static final AUDIO_STREAM:I = 0xc0

.field public static final AUDIO_STREAM_MASK:I = 0xe0

.field public static final FACTORY:Landroidx/media3/extractor/ExtractorsFactory;

.field private static final MAX_SEARCH_LENGTH:J = 0x100000L

.field private static final MAX_SEARCH_LENGTH_AFTER_AUDIO_AND_VIDEO_FOUND:J = 0x2000L

.field private static final MAX_STREAM_ID_PLUS_ONE:I = 0x100

.field static final MPEG_PROGRAM_END_CODE:I = 0x1b9

.field static final PACKET_START_CODE_PREFIX:I = 0x1

.field static final PACK_START_CODE:I = 0x1ba

.field public static final PRIVATE_STREAM_1:I = 0xbd

.field static final SYSTEM_HEADER_START_CODE:I = 0x1bb

.field public static final VIDEO_STREAM:I = 0xe0

.field public static final VIDEO_STREAM_MASK:I = 0xf0


# instance fields
.field private final durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

.field private foundAllTracks:Z

.field private foundAudioTrack:Z

.field private foundVideoTrack:Z

.field private hasOutputSeekMap:Z

.field private lastTrackPosition:J

.field private output:Landroidx/media3/extractor/ExtractorOutput;

.field private psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

.field private final psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

.field private final psPayloadReaders:Landroid/util/SparseArray;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/util/SparseArray<",
            "Landroidx/media3/extractor/ts/PsExtractor$PesReader;",
            ">;"
        }
    .end annotation
.end field

.field private final timestampAdjuster:Landroidx/media3/common/util/TimestampAdjuster;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 44
    new-instance v0, Landroidx/media3/extractor/ts/PsExtractor$$ExternalSyntheticLambda0;

    invoke-direct {v0}, Landroidx/media3/extractor/ts/PsExtractor$$ExternalSyntheticLambda0;-><init>()V

    sput-object v0, Landroidx/media3/extractor/ts/PsExtractor;->FACTORY:Landroidx/media3/extractor/ExtractorsFactory;

    return-void
.end method

.method public constructor <init>()V
    .locals 3

    .line 80
    new-instance v0, Landroidx/media3/common/util/TimestampAdjuster;

    const-wide/16 v1, 0x0

    invoke-direct {v0, v1, v2}, Landroidx/media3/common/util/TimestampAdjuster;-><init>(J)V

    invoke-direct {p0, v0}, Landroidx/media3/extractor/ts/PsExtractor;-><init>(Landroidx/media3/common/util/TimestampAdjuster;)V

    .line 81
    return-void
.end method

.method public constructor <init>(Landroidx/media3/common/util/TimestampAdjuster;)V
    .locals 2
    .param p1, "timestampAdjuster"    # Landroidx/media3/common/util/TimestampAdjuster;

    .line 83
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 84
    iput-object p1, p0, Landroidx/media3/extractor/ts/PsExtractor;->timestampAdjuster:Landroidx/media3/common/util/TimestampAdjuster;

    .line 85
    new-instance v0, Landroidx/media3/common/util/ParsableByteArray;

    const/16 v1, 0x1000

    invoke-direct {v0, v1}, Landroidx/media3/common/util/ParsableByteArray;-><init>(I)V

    iput-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    .line 86
    new-instance v0, Landroid/util/SparseArray;

    invoke-direct {v0}, Landroid/util/SparseArray;-><init>()V

    iput-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->psPayloadReaders:Landroid/util/SparseArray;

    .line 87
    new-instance v0, Landroidx/media3/extractor/ts/PsDurationReader;

    invoke-direct {v0}, Landroidx/media3/extractor/ts/PsDurationReader;-><init>()V

    iput-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

    .line 88
    return-void
.end method

.method static synthetic lambda$static$0()[Landroidx/media3/extractor/Extractor;
    .locals 3

    .line 44
    const/4 v0, 0x1

    new-array v0, v0, [Landroidx/media3/extractor/Extractor;

    new-instance v1, Landroidx/media3/extractor/ts/PsExtractor;

    invoke-direct {v1}, Landroidx/media3/extractor/ts/PsExtractor;-><init>()V

    const/4 v2, 0x0

    aput-object v1, v0, v2

    return-object v0
.end method

.method private maybeOutputSeekMap(J)V
    .locals 11
    .param p1, "inputLength"    # J
    .annotation runtime Lorg/checkerframework/checker/nullness/qual/RequiresNonNull;
        value = {
            "output"
        }
    .end annotation

    .line 297
    iget-boolean v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->hasOutputSeekMap:Z

    if-nez v0, :cond_1

    .line 298
    const/4 v0, 0x1

    iput-boolean v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->hasOutputSeekMap:Z

    .line 299
    iget-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

    invoke-virtual {v0}, Landroidx/media3/extractor/ts/PsDurationReader;->getDurationUs()J

    move-result-wide v0

    const-wide v2, -0x7fffffffffffffffL    # -4.9E-324

    cmp-long v4, v0, v2

    if-eqz v4, :cond_0

    .line 300
    new-instance v5, Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    iget-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

    .line 302
    invoke-virtual {v0}, Landroidx/media3/extractor/ts/PsDurationReader;->getScrTimestampAdjuster()Landroidx/media3/common/util/TimestampAdjuster;

    move-result-object v6

    iget-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

    .line 303
    invoke-virtual {v0}, Landroidx/media3/extractor/ts/PsDurationReader;->getDurationUs()J

    move-result-wide v7

    move-wide v9, p1

    .end local p1    # "inputLength":J
    .local v9, "inputLength":J
    invoke-direct/range {v5 .. v10}, Landroidx/media3/extractor/ts/PsBinarySearchSeeker;-><init>(Landroidx/media3/common/util/TimestampAdjuster;JJ)V

    iput-object v5, p0, Landroidx/media3/extractor/ts/PsExtractor;->psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    .line 305
    iget-object p1, p0, Landroidx/media3/extractor/ts/PsExtractor;->output:Landroidx/media3/extractor/ExtractorOutput;

    iget-object p2, p0, Landroidx/media3/extractor/ts/PsExtractor;->psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    invoke-virtual {p2}, Landroidx/media3/extractor/ts/PsBinarySearchSeeker;->getSeekMap()Landroidx/media3/extractor/SeekMap;

    move-result-object p2

    invoke-interface {p1, p2}, Landroidx/media3/extractor/ExtractorOutput;->seekMap(Landroidx/media3/extractor/SeekMap;)V

    goto :goto_0

    .line 307
    .end local v9    # "inputLength":J
    .restart local p1    # "inputLength":J
    :cond_0
    move-wide v9, p1

    .end local p1    # "inputLength":J
    .restart local v9    # "inputLength":J
    iget-object p1, p0, Landroidx/media3/extractor/ts/PsExtractor;->output:Landroidx/media3/extractor/ExtractorOutput;

    new-instance p2, Landroidx/media3/extractor/SeekMap$Unseekable;

    iget-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

    invoke-virtual {v0}, Landroidx/media3/extractor/ts/PsDurationReader;->getDurationUs()J

    move-result-wide v0

    invoke-direct {p2, v0, v1}, Landroidx/media3/extractor/SeekMap$Unseekable;-><init>(J)V

    invoke-interface {p1, p2}, Landroidx/media3/extractor/ExtractorOutput;->seekMap(Landroidx/media3/extractor/SeekMap;)V

    goto :goto_0

    .line 297
    .end local v9    # "inputLength":J
    .restart local p1    # "inputLength":J
    :cond_1
    move-wide v9, p1

    .line 310
    .end local p1    # "inputLength":J
    .restart local v9    # "inputLength":J
    :goto_0
    return-void
.end method


# virtual methods
.method public synthetic getSniffFailureDetails()Ljava/util/List;
    .locals 1

    invoke-static {p0}, Landroidx/media3/extractor/Extractor$-CC;->$default$getSniffFailureDetails(Landroidx/media3/extractor/Extractor;)Ljava/util/List;

    move-result-object v0

    return-object v0
.end method

.method public synthetic getUnderlyingImplementation()Landroidx/media3/extractor/Extractor;
    .locals 1

    invoke-static {p0}, Landroidx/media3/extractor/Extractor$-CC;->$default$getUnderlyingImplementation(Landroidx/media3/extractor/Extractor;)Landroidx/media3/extractor/Extractor;

    move-result-object v0

    return-object v0
.end method

.method public init(Landroidx/media3/extractor/ExtractorOutput;)V
    .locals 0
    .param p1, "output"    # Landroidx/media3/extractor/ExtractorOutput;

    .line 136
    iput-object p1, p0, Landroidx/media3/extractor/ts/PsExtractor;->output:Landroidx/media3/extractor/ExtractorOutput;

    .line 137
    return-void
.end method

.method public read(Landroidx/media3/extractor/ExtractorInput;Landroidx/media3/extractor/PositionHolder;)I
    .locals 19
    .param p1, "input"    # Landroidx/media3/extractor/ExtractorInput;
    .param p2, "seekPosition"    # Landroidx/media3/extractor/PositionHolder;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 176
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    move-object/from16 v2, p2

    iget-object v3, v0, Landroidx/media3/extractor/ts/PsExtractor;->output:Landroidx/media3/extractor/ExtractorOutput;

    invoke-static {v3}, Landroidx/media3/common/util/Assertions;->checkStateNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    .line 178
    invoke-interface {v1}, Landroidx/media3/extractor/ExtractorInput;->getLength()J

    move-result-wide v3

    .line 179
    .local v3, "inputLength":J
    const/4 v5, 0x1

    const/4 v6, 0x0

    const-wide/16 v7, -0x1

    cmp-long v9, v3, v7

    if-eqz v9, :cond_0

    const/4 v9, 0x1

    goto :goto_0

    :cond_0
    const/4 v9, 0x0

    .line 180
    .local v9, "canReadDuration":Z
    :goto_0
    if-eqz v9, :cond_1

    iget-object v10, v0, Landroidx/media3/extractor/ts/PsExtractor;->durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

    invoke-virtual {v10}, Landroidx/media3/extractor/ts/PsDurationReader;->isDurationReadFinished()Z

    move-result v10

    if-nez v10, :cond_1

    .line 181
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->durationReader:Landroidx/media3/extractor/ts/PsDurationReader;

    invoke-virtual {v5, v1, v2}, Landroidx/media3/extractor/ts/PsDurationReader;->readDuration(Landroidx/media3/extractor/ExtractorInput;Landroidx/media3/extractor/PositionHolder;)I

    move-result v5

    return v5

    .line 183
    :cond_1
    invoke-direct {v0, v3, v4}, Landroidx/media3/extractor/ts/PsExtractor;->maybeOutputSeekMap(J)V

    .line 184
    iget-object v10, v0, Landroidx/media3/extractor/ts/PsExtractor;->psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    if-eqz v10, :cond_2

    iget-object v10, v0, Landroidx/media3/extractor/ts/PsExtractor;->psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    invoke-virtual {v10}, Landroidx/media3/extractor/ts/PsBinarySearchSeeker;->isSeeking()Z

    move-result v10

    if-eqz v10, :cond_2

    .line 185
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    invoke-virtual {v5, v1, v2}, Landroidx/media3/extractor/ts/PsBinarySearchSeeker;->handlePendingSeek(Landroidx/media3/extractor/ExtractorInput;Landroidx/media3/extractor/PositionHolder;)I

    move-result v5

    return v5

    .line 188
    :cond_2
    invoke-interface {v1}, Landroidx/media3/extractor/ExtractorInput;->resetPeekPosition()V

    .line 190
    cmp-long v10, v3, v7

    if-eqz v10, :cond_3

    invoke-interface {v1}, Landroidx/media3/extractor/ExtractorInput;->getPeekPosition()J

    move-result-wide v10

    sub-long v10, v3, v10

    goto :goto_1

    :cond_3
    move-wide v10, v7

    .line 191
    .local v10, "peekBytesLeft":J
    :goto_1
    const/4 v12, -0x1

    cmp-long v13, v10, v7

    if-eqz v13, :cond_4

    const-wide/16 v7, 0x4

    cmp-long v13, v10, v7

    if-gez v13, :cond_4

    .line 192
    return v12

    .line 195
    :cond_4
    iget-object v7, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v7}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v7

    const/4 v8, 0x4

    invoke-interface {v1, v7, v6, v8, v5}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BIIZ)Z

    move-result v7

    if-nez v7, :cond_5

    .line 196
    return v12

    .line 199
    :cond_5
    iget-object v7, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v7, v6}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 200
    iget-object v7, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v7}, Landroidx/media3/common/util/ParsableByteArray;->readInt()I

    move-result v7

    .line 201
    .local v7, "nextStartCode":I
    const/16 v8, 0x1b9

    if-ne v7, v8, :cond_6

    .line 202
    return v12

    .line 203
    :cond_6
    const/16 v8, 0x1ba

    if-ne v7, v8, :cond_7

    .line 205
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v5

    const/16 v8, 0xa

    invoke-interface {v1, v5, v6, v8}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BII)V

    .line 208
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    const/16 v8, 0x9

    invoke-virtual {v5, v8}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 211
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedByte()I

    move-result v5

    and-int/lit8 v5, v5, 0x7

    .line 214
    .local v5, "packStuffingLength":I
    add-int/lit8 v8, v5, 0xe

    invoke-interface {v1, v8}, Landroidx/media3/extractor/ExtractorInput;->skipFully(I)V

    .line 215
    return v6

    .line 216
    .end local v5    # "packStuffingLength":I
    :cond_7
    const/16 v8, 0x1bb

    const/4 v12, 0x2

    if-ne v7, v8, :cond_8

    .line 218
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v5

    invoke-interface {v1, v5, v6, v12}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BII)V

    .line 221
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5, v6}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 222
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v5

    .line 223
    .local v5, "systemHeaderLength":I
    add-int/lit8 v8, v5, 0x6

    invoke-interface {v1, v8}, Landroidx/media3/extractor/ExtractorInput;->skipFully(I)V

    .line 224
    return v6

    .line 225
    .end local v5    # "systemHeaderLength":I
    :cond_8
    and-int/lit16 v8, v7, -0x100

    shr-int/lit8 v8, v8, 0x8

    if-eq v8, v5, :cond_9

    .line 226
    invoke-interface {v1, v5}, Landroidx/media3/extractor/ExtractorInput;->skipFully(I)V

    .line 227
    return v6

    .line 232
    :cond_9
    and-int/lit16 v8, v7, 0xff

    .line 235
    .local v8, "streamId":I
    iget-object v13, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPayloadReaders:Landroid/util/SparseArray;

    invoke-virtual {v13, v8}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v13

    check-cast v13, Landroidx/media3/extractor/ts/PsExtractor$PesReader;

    .line 236
    .local v13, "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    iget-boolean v14, v0, Landroidx/media3/extractor/ts/PsExtractor;->foundAllTracks:Z

    if-nez v14, :cond_10

    .line 237
    if-nez v13, :cond_d

    .line 238
    const/4 v14, 0x0

    .line 239
    .local v14, "elementaryStreamReader":Landroidx/media3/extractor/ts/ElementaryStreamReader;
    const/16 v15, 0xbd

    const-string/jumbo v6, "video/mp2p"

    if-ne v8, v15, :cond_a

    .line 243
    new-instance v15, Landroidx/media3/extractor/ts/Ac3Reader;

    invoke-direct {v15, v6}, Landroidx/media3/extractor/ts/Ac3Reader;-><init>(Ljava/lang/String;)V

    move-object v14, v15

    .line 244
    iput-boolean v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->foundAudioTrack:Z

    .line 245
    move-object/from16 v17, v13

    .end local v13    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    .local v17, "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    invoke-interface {v1}, Landroidx/media3/extractor/ExtractorInput;->getPosition()J

    move-result-wide v12

    iput-wide v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->lastTrackPosition:J

    goto :goto_2

    .line 246
    .end local v17    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    .restart local v13    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    :cond_a
    move-object/from16 v17, v13

    .end local v13    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    .restart local v17    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    and-int/lit16 v12, v8, 0xe0

    const/16 v13, 0xc0

    if-ne v12, v13, :cond_b

    .line 247
    new-instance v12, Landroidx/media3/extractor/ts/MpegAudioReader;

    invoke-direct {v12, v6}, Landroidx/media3/extractor/ts/MpegAudioReader;-><init>(Ljava/lang/String;)V

    move-object v14, v12

    .line 248
    iput-boolean v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->foundAudioTrack:Z

    .line 249
    invoke-interface {v1}, Landroidx/media3/extractor/ExtractorInput;->getPosition()J

    move-result-wide v12

    iput-wide v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->lastTrackPosition:J

    goto :goto_2

    .line 250
    :cond_b
    and-int/lit16 v12, v8, 0xf0

    const/16 v13, 0xe0

    if-ne v12, v13, :cond_c

    .line 251
    new-instance v12, Landroidx/media3/extractor/ts/H262Reader;

    invoke-direct {v12, v6}, Landroidx/media3/extractor/ts/H262Reader;-><init>(Ljava/lang/String;)V

    move-object v14, v12

    .line 252
    iput-boolean v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->foundVideoTrack:Z

    .line 253
    invoke-interface {v1}, Landroidx/media3/extractor/ExtractorInput;->getPosition()J

    move-result-wide v12

    iput-wide v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->lastTrackPosition:J

    .line 255
    :cond_c
    :goto_2
    if-eqz v14, :cond_e

    .line 256
    new-instance v6, Landroidx/media3/extractor/ts/TsPayloadReader$TrackIdGenerator;

    const/16 v12, 0x100

    invoke-direct {v6, v8, v12}, Landroidx/media3/extractor/ts/TsPayloadReader$TrackIdGenerator;-><init>(II)V

    .line 257
    .local v6, "idGenerator":Landroidx/media3/extractor/ts/TsPayloadReader$TrackIdGenerator;
    iget-object v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->output:Landroidx/media3/extractor/ExtractorOutput;

    invoke-interface {v14, v12, v6}, Landroidx/media3/extractor/ts/ElementaryStreamReader;->createTracks(Landroidx/media3/extractor/ExtractorOutput;Landroidx/media3/extractor/ts/TsPayloadReader$TrackIdGenerator;)V

    .line 258
    new-instance v12, Landroidx/media3/extractor/ts/PsExtractor$PesReader;

    iget-object v13, v0, Landroidx/media3/extractor/ts/PsExtractor;->timestampAdjuster:Landroidx/media3/common/util/TimestampAdjuster;

    invoke-direct {v12, v14, v13}, Landroidx/media3/extractor/ts/PsExtractor$PesReader;-><init>(Landroidx/media3/extractor/ts/ElementaryStreamReader;Landroidx/media3/common/util/TimestampAdjuster;)V

    .line 259
    .end local v17    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    .local v12, "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    iget-object v13, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPayloadReaders:Landroid/util/SparseArray;

    invoke-virtual {v13, v8, v12}, Landroid/util/SparseArray;->put(ILjava/lang/Object;)V

    move-object v13, v12

    goto :goto_3

    .line 237
    .end local v6    # "idGenerator":Landroidx/media3/extractor/ts/TsPayloadReader$TrackIdGenerator;
    .end local v12    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    .end local v14    # "elementaryStreamReader":Landroidx/media3/extractor/ts/ElementaryStreamReader;
    .restart local v13    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    :cond_d
    move-object/from16 v17, v13

    .line 263
    .end local v13    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    .restart local v17    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    :cond_e
    move-object/from16 v13, v17

    .end local v17    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    .restart local v13    # "payloadReader":Landroidx/media3/extractor/ts/PsExtractor$PesReader;
    :goto_3
    iget-boolean v6, v0, Landroidx/media3/extractor/ts/PsExtractor;->foundAudioTrack:Z

    if-eqz v6, :cond_f

    iget-boolean v6, v0, Landroidx/media3/extractor/ts/PsExtractor;->foundVideoTrack:Z

    if-eqz v6, :cond_f

    .line 264
    iget-wide v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->lastTrackPosition:J

    const-wide/16 v17, 0x2000

    add-long v5, v5, v17

    goto :goto_4

    .line 265
    :cond_f
    const-wide/32 v5, 0x100000

    :goto_4
    nop

    .line 266
    .local v5, "maxSearchPosition":J
    invoke-interface {v1}, Landroidx/media3/extractor/ExtractorInput;->getPosition()J

    move-result-wide v17

    cmp-long v14, v17, v5

    if-lez v14, :cond_11

    .line 267
    const/4 v12, 0x1

    iput-boolean v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->foundAllTracks:Z

    .line 268
    iget-object v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->output:Landroidx/media3/extractor/ExtractorOutput;

    invoke-interface {v12}, Landroidx/media3/extractor/ExtractorOutput;->endTracks()V

    goto :goto_5

    .line 236
    .end local v5    # "maxSearchPosition":J
    :cond_10
    move-object/from16 v17, v13

    .line 273
    :cond_11
    :goto_5
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v5

    const/4 v6, 0x0

    const/4 v15, 0x2

    invoke-interface {v1, v5, v6, v15}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BII)V

    .line 274
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5, v6}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 275
    iget-object v5, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v5}, Landroidx/media3/common/util/ParsableByteArray;->readUnsignedShort()I

    move-result v5

    .line 276
    .local v5, "payloadLength":I
    add-int/lit8 v6, v5, 0x6

    .line 278
    .local v6, "pesLength":I
    if-nez v13, :cond_12

    .line 280
    invoke-interface {v1, v6}, Landroidx/media3/extractor/ExtractorInput;->skipFully(I)V

    goto :goto_6

    .line 282
    :cond_12
    iget-object v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v12, v6}, Landroidx/media3/common/util/ParsableByteArray;->reset(I)V

    .line 284
    iget-object v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v12}, Landroidx/media3/common/util/ParsableByteArray;->getData()[B

    move-result-object v12

    const/4 v14, 0x0

    invoke-interface {v1, v12, v14, v6}, Landroidx/media3/extractor/ExtractorInput;->readFully([BII)V

    .line 285
    iget-object v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    const/4 v14, 0x6

    invoke-virtual {v12, v14}, Landroidx/media3/common/util/ParsableByteArray;->setPosition(I)V

    .line 286
    iget-object v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v13, v12}, Landroidx/media3/extractor/ts/PsExtractor$PesReader;->consume(Landroidx/media3/common/util/ParsableByteArray;)V

    .line 287
    iget-object v12, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    iget-object v14, v0, Landroidx/media3/extractor/ts/PsExtractor;->psPacketBuffer:Landroidx/media3/common/util/ParsableByteArray;

    invoke-virtual {v14}, Landroidx/media3/common/util/ParsableByteArray;->capacity()I

    move-result v14

    invoke-virtual {v12, v14}, Landroidx/media3/common/util/ParsableByteArray;->setLimit(I)V

    .line 290
    :goto_6
    const/16 v16, 0x0

    return v16
.end method

.method public release()V
    .locals 0

    .line 172
    return-void
.end method

.method public seek(JJ)V
    .locals 8
    .param p1, "position"    # J
    .param p3, "timeUs"    # J

    .line 146
    iget-object v0, p0, Landroidx/media3/extractor/ts/PsExtractor;->timestampAdjuster:Landroidx/media3/common/util/TimestampAdjuster;

    invoke-virtual {v0}, Landroidx/media3/common/util/TimestampAdjuster;->getTimestampOffsetUs()J

    move-result-wide v0

    const/4 v2, 0x0

    const/4 v3, 0x1

    const-wide v4, -0x7fffffffffffffffL    # -4.9E-324

    cmp-long v6, v0, v4

    if-nez v6, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    .line 147
    .local v0, "resetTimestampAdjuster":Z
    :goto_0
    if-nez v0, :cond_2

    .line 148
    iget-object v1, p0, Landroidx/media3/extractor/ts/PsExtractor;->timestampAdjuster:Landroidx/media3/common/util/TimestampAdjuster;

    invoke-virtual {v1}, Landroidx/media3/common/util/TimestampAdjuster;->getFirstSampleTimestampUs()J

    move-result-wide v6

    .line 152
    .local v6, "adjusterFirstSampleTimestampUs":J
    cmp-long v1, v6, v4

    if-eqz v1, :cond_1

    const-wide/16 v4, 0x0

    cmp-long v1, v6, v4

    if-eqz v1, :cond_1

    cmp-long v1, v6, p3

    if-eqz v1, :cond_1

    const/4 v2, 0x1

    :cond_1
    move v0, v2

    .line 157
    .end local v6    # "adjusterFirstSampleTimestampUs":J
    :cond_2
    if-eqz v0, :cond_3

    .line 158
    iget-object v1, p0, Landroidx/media3/extractor/ts/PsExtractor;->timestampAdjuster:Landroidx/media3/common/util/TimestampAdjuster;

    invoke-virtual {v1, p3, p4}, Landroidx/media3/common/util/TimestampAdjuster;->reset(J)V

    .line 161
    :cond_3
    iget-object v1, p0, Landroidx/media3/extractor/ts/PsExtractor;->psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    if-eqz v1, :cond_4

    .line 162
    iget-object v1, p0, Landroidx/media3/extractor/ts/PsExtractor;->psBinarySearchSeeker:Landroidx/media3/extractor/ts/PsBinarySearchSeeker;

    invoke-virtual {v1, p3, p4}, Landroidx/media3/extractor/ts/PsBinarySearchSeeker;->setSeekTargetUs(J)V

    .line 164
    :cond_4
    const/4 v1, 0x0

    .local v1, "i":I
    :goto_1
    iget-object v2, p0, Landroidx/media3/extractor/ts/PsExtractor;->psPayloadReaders:Landroid/util/SparseArray;

    invoke-virtual {v2}, Landroid/util/SparseArray;->size()I

    move-result v2

    if-ge v1, v2, :cond_5

    .line 165
    iget-object v2, p0, Landroidx/media3/extractor/ts/PsExtractor;->psPayloadReaders:Landroid/util/SparseArray;

    invoke-virtual {v2, v1}, Landroid/util/SparseArray;->valueAt(I)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroidx/media3/extractor/ts/PsExtractor$PesReader;

    invoke-virtual {v2}, Landroidx/media3/extractor/ts/PsExtractor$PesReader;->seek()V

    .line 164
    add-int/lit8 v1, v1, 0x1

    goto :goto_1

    .line 167
    .end local v1    # "i":I
    :cond_5
    return-void
.end method

.method public sniff(Landroidx/media3/extractor/ExtractorInput;)Z
    .locals 9
    .param p1, "input"    # Landroidx/media3/extractor/ExtractorInput;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 94
    const/16 v0, 0xe

    new-array v1, v0, [B

    .line 95
    .local v1, "scratch":[B
    const/4 v2, 0x0

    invoke-interface {p1, v1, v2, v0}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BII)V

    .line 98
    aget-byte v0, v1, v2

    and-int/lit16 v0, v0, 0xff

    shl-int/lit8 v0, v0, 0x18

    const/4 v3, 0x1

    aget-byte v4, v1, v3

    and-int/lit16 v4, v4, 0xff

    shl-int/lit8 v4, v4, 0x10

    or-int/2addr v0, v4

    const/4 v4, 0x2

    aget-byte v5, v1, v4

    and-int/lit16 v5, v5, 0xff

    const/16 v6, 0x8

    shl-int/2addr v5, v6

    or-int/2addr v0, v5

    const/4 v5, 0x3

    aget-byte v7, v1, v5

    and-int/lit16 v7, v7, 0xff

    or-int/2addr v0, v7

    const/16 v7, 0x1ba

    if-eq v7, v0, :cond_0

    .line 103
    return v2

    .line 106
    :cond_0
    const/4 v0, 0x4

    aget-byte v7, v1, v0

    and-int/lit16 v7, v7, 0xc4

    const/16 v8, 0x44

    if-eq v7, v8, :cond_1

    .line 107
    return v2

    .line 110
    :cond_1
    const/4 v7, 0x6

    aget-byte v7, v1, v7

    and-int/2addr v7, v0

    if-eq v7, v0, :cond_2

    .line 111
    return v2

    .line 114
    :cond_2
    aget-byte v7, v1, v6

    and-int/2addr v7, v0

    if-eq v7, v0, :cond_3

    .line 115
    return v2

    .line 118
    :cond_3
    const/16 v0, 0x9

    aget-byte v0, v1, v0

    and-int/2addr v0, v3

    if-eq v0, v3, :cond_4

    .line 119
    return v2

    .line 122
    :cond_4
    const/16 v0, 0xc

    aget-byte v0, v1, v0

    and-int/2addr v0, v5

    if-eq v0, v5, :cond_5

    .line 123
    return v2

    .line 126
    :cond_5
    const/16 v0, 0xd

    aget-byte v0, v1, v0

    and-int/lit8 v0, v0, 0x7

    .line 127
    .local v0, "packStuffingLength":I
    invoke-interface {p1, v0}, Landroidx/media3/extractor/ExtractorInput;->advancePeekPosition(I)V

    .line 129
    invoke-interface {p1, v1, v2, v5}, Landroidx/media3/extractor/ExtractorInput;->peekFully([BII)V

    .line 130
    aget-byte v5, v1, v2

    and-int/lit16 v5, v5, 0xff

    shl-int/lit8 v5, v5, 0x10

    aget-byte v7, v1, v3

    and-int/lit16 v7, v7, 0xff

    shl-int/lit8 v6, v7, 0x8

    or-int/2addr v5, v6

    aget-byte v4, v1, v4

    and-int/lit16 v4, v4, 0xff

    or-int/2addr v4, v5

    if-ne v3, v4, :cond_6

    const/4 v2, 0x1

    :cond_6
    return v2
.end method
