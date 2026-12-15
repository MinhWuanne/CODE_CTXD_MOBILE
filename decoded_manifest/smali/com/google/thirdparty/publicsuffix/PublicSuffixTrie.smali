.class public final Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;
.super Ljava/lang/Object;
.source "PublicSuffixTrie.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;
    }
.end annotation


# static fields
.field static final CHILDREN_MASK:I = 0x7ff

.field static final EXACT_SHIFT:I = 0xe

.field static final EXCLUSION_MASK:I = 0x1

.field static final EXCLUSION_SHIFT:I = 0xb

.field static final NODE_SIZE:I = 0x3

.field static final TYPE_MASK:I = 0x3

.field static final WILDCARD_SHIFT:I = 0xc


# instance fields
.field final stringPool:Ljava/lang/CharSequence;

.field final trieData:Ljava/lang/CharSequence;


# direct methods
.method constructor <init>(Lcom/google/common/collect/ImmutableList;Lcom/google/common/collect/ImmutableList;I)V
    .locals 1
    .param p3, "chunkShift"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0,
            0x0
        }
        names = {
            "trieDataChunks",
            "stringPoolChunks",
            "chunkShift"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/collect/ImmutableList<",
            "Ljava/lang/CharSequence;",
            ">;",
            "Lcom/google/common/collect/ImmutableList<",
            "Ljava/lang/CharSequence;",
            ">;I)V"
        }
    .end annotation

    .line 89
    .local p1, "trieDataChunks":Lcom/google/common/collect/ImmutableList;, "Lcom/google/common/collect/ImmutableList<Ljava/lang/CharSequence;>;"
    .local p2, "stringPoolChunks":Lcom/google/common/collect/ImmutableList;, "Lcom/google/common/collect/ImmutableList<Ljava/lang/CharSequence;>;"
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 90
    new-instance v0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;

    invoke-direct {v0, p1, p3}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;-><init>(Lcom/google/common/collect/ImmutableList;I)V

    iput-object v0, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->trieData:Ljava/lang/CharSequence;

    .line 91
    new-instance v0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;

    invoke-direct {v0, p2, p3}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie$ChunksCharSequence;-><init>(Lcom/google/common/collect/ImmutableList;I)V

    iput-object v0, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->stringPool:Ljava/lang/CharSequence;

    .line 92
    return-void
.end method

.method private compareLabel(Ljava/lang/String;I)I
    .locals 7
    .param p1, "label"    # Ljava/lang/String;
    .param p2, "offset"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "label",
            "offset"
        }
    .end annotation

    .line 212
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    .line 213
    .local v0, "labelLen":I
    iget-object v1, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->stringPool:Ljava/lang/CharSequence;

    invoke-interface {v1, p2}, Ljava/lang/CharSequence;->charAt(I)C

    move-result v1

    .line 214
    .local v1, "nodeLabelLen":I
    invoke-static {v1, v0}, Ljava/lang/Math;->min(II)I

    move-result v2

    .line 215
    .local v2, "minLen":I
    const/4 v3, 0x0

    .local v3, "i":I
    :goto_0
    if-ge v3, v2, :cond_1

    .line 216
    invoke-virtual {p1, v3}, Ljava/lang/String;->charAt(I)C

    move-result v4

    .line 217
    .local v4, "c1":C
    iget-object v5, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->stringPool:Ljava/lang/CharSequence;

    add-int/lit8 v6, p2, 0x1

    add-int/2addr v6, v3

    invoke-interface {v5, v6}, Ljava/lang/CharSequence;->charAt(I)C

    move-result v5

    .line 218
    .local v5, "c2":C
    if-eq v4, v5, :cond_0

    .line 219
    sub-int v6, v4, v5

    return v6

    .line 215
    .end local v4    # "c1":C
    .end local v5    # "c2":C
    :cond_0
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 222
    .end local v3    # "i":I
    :cond_1
    sub-int v3, v0, v1

    return v3
.end method

.method private findChild(IILjava/lang/String;)I
    .locals 5
    .param p1, "firstChild"    # I
    .param p2, "numChildren"    # I
    .param p3, "label"    # Ljava/lang/String;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0,
            0x0
        }
        names = {
            "firstChild",
            "numChildren",
            "label"
        }
    .end annotation

    .line 188
    move v0, p1

    .line 189
    .local v0, "low":I
    add-int v1, p1, p2

    add-int/lit8 v1, v1, -0x1

    .line 191
    .local v1, "high":I
    :goto_0
    if-gt v0, v1, :cond_2

    .line 192
    add-int v2, v0, v1

    ushr-int/lit8 v2, v2, 0x1

    .line 193
    .local v2, "mid":I
    iget-object v3, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->trieData:Ljava/lang/CharSequence;

    mul-int/lit8 v4, v2, 0x3

    invoke-interface {v3, v4}, Ljava/lang/CharSequence;->charAt(I)C

    move-result v3

    .line 194
    .local v3, "labelOffset":I
    invoke-direct {p0, p3, v3}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->compareLabel(Ljava/lang/String;I)I

    move-result v4

    .line 196
    .local v4, "cmp":I
    if-gez v4, :cond_0

    .line 197
    add-int/lit8 v1, v2, -0x1

    goto :goto_1

    .line 198
    :cond_0
    if-lez v4, :cond_1

    .line 199
    add-int/lit8 v0, v2, 0x1

    .line 203
    .end local v2    # "mid":I
    .end local v3    # "labelOffset":I
    .end local v4    # "cmp":I
    :goto_1
    goto :goto_0

    .line 201
    .restart local v2    # "mid":I
    .restart local v3    # "labelOffset":I
    .restart local v4    # "cmp":I
    :cond_1
    return v2

    .line 204
    .end local v2    # "mid":I
    .end local v3    # "labelOffset":I
    .end local v4    # "cmp":I
    :cond_2
    const/4 v2, -0x1

    return v2
.end method

.method private getExactMatchType(I)Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    .locals 1
    .param p1, "metadata"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "metadata"
        }
    .end annotation

    .line 166
    shr-int/lit8 v0, p1, 0xe

    and-int/lit8 v0, v0, 0x3

    invoke-direct {p0, v0}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->getType(I)Lcom/google/thirdparty/publicsuffix/PublicSuffixType;

    move-result-object v0

    return-object v0
.end method

.method private getType(I)Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    .locals 1
    .param p1, "typeBits"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "typeBits"
        }
    .end annotation

    .line 174
    const/4 v0, 0x1

    if-ne p1, v0, :cond_0

    .line 175
    sget-object v0, Lcom/google/thirdparty/publicsuffix/PublicSuffixType;->REGISTRY:Lcom/google/thirdparty/publicsuffix/PublicSuffixType;

    return-object v0

    .line 176
    :cond_0
    const/4 v0, 0x2

    if-ne p1, v0, :cond_1

    .line 177
    sget-object v0, Lcom/google/thirdparty/publicsuffix/PublicSuffixType;->PRIVATE:Lcom/google/thirdparty/publicsuffix/PublicSuffixType;

    return-object v0

    .line 179
    :cond_1
    const/4 v0, 0x0

    return-object v0
.end method

.method private getWildcardMatchType(I)Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    .locals 1
    .param p1, "metadata"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "metadata"
        }
    .end annotation

    .line 170
    shr-int/lit8 v0, p1, 0xc

    and-int/lit8 v0, v0, 0x3

    invoke-direct {p0, v0}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->getType(I)Lcom/google/thirdparty/publicsuffix/PublicSuffixType;

    move-result-object v0

    return-object v0
.end method

.method private static isExcludedMatch(I)Z
    .locals 2
    .param p0, "metadata"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "metadata"
        }
    .end annotation

    .line 162
    shr-int/lit8 v0, p0, 0xb

    const/4 v1, 0x1

    and-int/2addr v0, v1

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    :goto_0
    return v1
.end method

.method private static matchesType(Lcom/google/thirdparty/publicsuffix/PublicSuffixType;Lcom/google/thirdparty/publicsuffix/PublicSuffixType;)Z
    .locals 1
    .param p0, "desiredType"    # Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    .param p1, "actualType"    # Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "desiredType",
            "actualType"
        }
    .end annotation

    .line 158
    if-eqz p1, :cond_1

    if-eqz p0, :cond_0

    invoke-virtual {p0, p1}, Lcom/google/thirdparty/publicsuffix/PublicSuffixType;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    :cond_0
    const/4 v0, 0x1

    goto :goto_0

    :cond_1
    const/4 v0, 0x0

    :goto_0
    return v0
.end method


# virtual methods
.method public findSuffixIndex(Ljava/util/List;)I
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "labels"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;)I"
        }
    .end annotation

    .line 102
    .local p1, "labels":Ljava/util/List;, "Ljava/util/List<Ljava/lang/String;>;"
    const/4 v0, 0x0

    invoke-virtual {p0, p1, v0}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->findSuffixIndex(Ljava/util/List;Lcom/google/thirdparty/publicsuffix/PublicSuffixType;)I

    move-result v0

    return v0
.end method

.method public findSuffixIndex(Ljava/util/List;Lcom/google/thirdparty/publicsuffix/PublicSuffixType;)I
    .locals 10
    .param p2, "desiredType"    # Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "labels",
            "desiredType"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Ljava/lang/String;",
            ">;",
            "Lcom/google/thirdparty/publicsuffix/PublicSuffixType;",
            ")I"
        }
    .end annotation

    .line 115
    .local p1, "labels":Ljava/util/List;, "Ljava/util/List<Ljava/lang/String;>;"
    invoke-interface {p1}, Ljava/util/List;->size()I

    move-result v0

    .line 116
    .local v0, "partsSize":I
    const/4 v1, 0x0

    .line 117
    .local v1, "nodeIndex":I
    const/4 v2, -0x1

    .line 120
    .local v2, "bestResult":I
    add-int/lit8 v3, v0, -0x1

    .local v3, "i":I
    :goto_0
    if-ltz v3, :cond_4

    .line 122
    iget-object v4, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->trieData:Ljava/lang/CharSequence;

    mul-int/lit8 v5, v1, 0x3

    add-int/lit8 v5, v5, 0x1

    invoke-interface {v4, v5}, Ljava/lang/CharSequence;->charAt(I)C

    move-result v4

    .line 123
    .local v4, "firstChild":I
    iget-object v5, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->trieData:Ljava/lang/CharSequence;

    mul-int/lit8 v6, v1, 0x3

    add-int/lit8 v6, v6, 0x2

    invoke-interface {v5, v6}, Ljava/lang/CharSequence;->charAt(I)C

    move-result v5

    and-int/lit16 v5, v5, 0x7ff

    .line 125
    .local v5, "numChildren":I
    invoke-interface {p1, v3}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    invoke-direct {p0, v4, v5, v6}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->findChild(IILjava/lang/String;)I

    move-result v1

    .line 126
    const/4 v6, -0x1

    if-ne v1, v6, :cond_0

    .line 127
    goto :goto_1

    .line 131
    :cond_0
    iget-object v6, p0, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->trieData:Ljava/lang/CharSequence;

    mul-int/lit8 v7, v1, 0x3

    add-int/lit8 v7, v7, 0x2

    invoke-interface {v6, v7}, Ljava/lang/CharSequence;->charAt(I)C

    move-result v6

    .line 136
    .local v6, "metadata":I
    invoke-static {v6}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->isExcludedMatch(I)Z

    move-result v7

    if-eqz v7, :cond_1

    .line 137
    add-int/lit8 v2, v3, 0x1

    .line 141
    :cond_1
    invoke-direct {p0, v6}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->getExactMatchType(I)Lcom/google/thirdparty/publicsuffix/PublicSuffixType;

    move-result-object v7

    .line 142
    .local v7, "exactType":Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    invoke-static {p2, v7}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->matchesType(Lcom/google/thirdparty/publicsuffix/PublicSuffixType;Lcom/google/thirdparty/publicsuffix/PublicSuffixType;)Z

    move-result v8

    if-eqz v8, :cond_2

    .line 143
    move v2, v3

    .line 148
    :cond_2
    invoke-direct {p0, v6}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->getWildcardMatchType(I)Lcom/google/thirdparty/publicsuffix/PublicSuffixType;

    move-result-object v8

    .line 149
    .local v8, "wildcardType":Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    if-lez v3, :cond_3

    invoke-static {p2, v8}, Lcom/google/thirdparty/publicsuffix/PublicSuffixTrie;->matchesType(Lcom/google/thirdparty/publicsuffix/PublicSuffixType;Lcom/google/thirdparty/publicsuffix/PublicSuffixType;)Z

    move-result v9

    if-eqz v9, :cond_3

    .line 150
    add-int/lit8 v2, v3, -0x1

    .line 120
    .end local v4    # "firstChild":I
    .end local v5    # "numChildren":I
    .end local v6    # "metadata":I
    .end local v7    # "exactType":Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    .end local v8    # "wildcardType":Lcom/google/thirdparty/publicsuffix/PublicSuffixType;
    :cond_3
    add-int/lit8 v3, v3, -0x1

    goto :goto_0

    .line 153
    .end local v3    # "i":I
    :cond_4
    :goto_1
    return v2
.end method
