.class Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;
.super Ljava/lang/Object;
.source "PublicSuffixTrie.java"

# interfaces
.implements Ljava/lang/CharSequence;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0xa
    name = "ChunksCharSequence"
.end annotation


# instance fields
.field private final chunkMask:I

.field private final chunkShift:I

.field private final chunks:Lcom/google/common/collect/ImmutableList;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lcom/google/common/collect/ImmutableList<",
            "Ljava/lang/CharSequence;",
            ">;"
        }
    .end annotation
.end field

.field private final length:I


# direct methods
.method constructor <init>(Lcom/google/common/collect/ImmutableList;I)V
    .locals 4
    .param p2, "chunkShift"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "chunks",
            "chunkShift"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/collect/ImmutableList<",
            "Ljava/lang/CharSequence;",
            ">;I)V"
        }
    .end annotation

    .line 235
    .local p1, "chunks":Lcom/google/common/collect/ImmutableList;, "Lcom/google/common/collect/ImmutableList<Ljava/lang/CharSequence;>;"
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 236
    iput-object p1, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->chunks:Lcom/google/common/collect/ImmutableList;

    .line 237
    iput p2, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->chunkShift:I

    .line 238
    const/4 v0, 0x1

    shl-int v1, v0, p2

    sub-int/2addr v1, v0

    iput v1, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->chunkMask:I

    .line 239
    const/4 v0, 0x0

    .line 240
    .local v0, "total":I
    invoke-virtual {p1}, Lcom/google/common/collect/ImmutableList;->iterator()Lcom/google/common/collect/UnmodifiableIterator;

    move-result-object v1

    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/CharSequence;

    .line 241
    .local v2, "element":Ljava/lang/CharSequence;
    invoke-interface {v2}, Ljava/lang/CharSequence;->length()I

    move-result v3

    add-int/2addr v0, v3

    .line 242
    .end local v2    # "element":Ljava/lang/CharSequence;
    goto :goto_0

    .line 243
    :cond_0
    iput v0, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->length:I

    .line 244
    return-void
.end method


# virtual methods
.method public charAt(I)C
    .locals 2
    .param p1, "index"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "index"
        }
    .end annotation

    .line 253
    iget-object v0, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->chunks:Lcom/google/common/collect/ImmutableList;

    iget v1, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->chunkShift:I

    shr-int v1, p1, v1

    invoke-virtual {v0, v1}, Lcom/google/common/collect/ImmutableList;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/CharSequence;

    iget v1, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->chunkMask:I

    and-int/2addr v1, p1

    invoke-interface {v0, v1}, Ljava/lang/CharSequence;->charAt(I)C

    move-result v0

    return v0
.end method

.method public length()I
    .locals 1

    .line 248
    iget v0, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->length:I

    return v0
.end method

.method public subSequence(II)Ljava/lang/CharSequence;
    .locals 1
    .param p1, "start"    # I
    .param p2, "end"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "start",
            "end"
        }
    .end annotation

    .line 258
    new-instance v0, Ljava/lang/UnsupportedOperationException;

    invoke-direct {v0}, Ljava/lang/UnsupportedOperationException;-><init>()V

    throw v0
.end method

.method public toString()Ljava/lang/String;
    .locals 3

    .line 263
    new-instance v0, Ljava/lang/StringBuilder;

    iget v1, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->length:I

    invoke-direct {v0, v1}, Ljava/lang/StringBuilder;-><init>(I)V

    .line 264
    .local v0, "sb":Ljava/lang/StringBuilder;
    iget-object v1, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;->chunks:Lcom/google/common/collect/ImmutableList;

    invoke-virtual {v1}, Lcom/google/common/collect/ImmutableList;->iterator()Lcom/google/common/collect/UnmodifiableIterator;

    move-result-object v1

    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/CharSequence;

    .line 265
    .local v2, "chunk":Ljava/lang/CharSequence;
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/CharSequence;)Ljava/lang/StringBuilder;

    .line 266
    .end local v2    # "chunk":Ljava/lang/CharSequence;
    goto :goto_0

    .line 267
    :cond_0
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    return-object v1
.end method
