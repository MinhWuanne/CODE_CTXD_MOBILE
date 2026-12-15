.class final Lcom/google/common/collect/HashBiMap$EntryForValue;
.super Lcom/google/common/collect/AbstractMapEntry;
.source "HashBiMap.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/google/common/collect/HashBiMap;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "EntryForValue"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "<K:",
        "Ljava/lang/Object;",
        "V:",
        "Ljava/lang/Object;",
        ">",
        "Lcom/google/common/collect/AbstractMapEntry<",
        "TV;TK;>;"
    }
.end annotation


# instance fields
.field index:I

.field final obverse:Lcom/google/common/collect/HashBiMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lcom/google/common/collect/HashBiMap<",
            "TK;TV;>;"
        }
    .end annotation
.end field

.field final obverseValue:Ljava/lang/Object;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "TV;"
        }
    .end annotation
.end field


# direct methods
.method constructor <init>(Lcom/google/common/collect/HashBiMap;I)V
    .locals 1
    .param p2, "index"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "obverse",
            "index"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/collect/HashBiMap<",
            "TK;TV;>;I)V"
        }
    .end annotation

    .line 1114
    .local p0, "this":Lcom/google/common/collect/HashBiMap$EntryForValue;, "Lcom/google/common/collect/HashBiMap$EntryForValue<TK;TV;>;"
    .local p1, "obverse":Lcom/google/common/collect/HashBiMap;, "Lcom/google/common/collect/HashBiMap<TK;TV;>;"
    invoke-direct {p0}, Lcom/google/common/collect/AbstractMapEntry;-><init>()V

    .line 1115
    iput-object p1, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverse:Lcom/google/common/collect/HashBiMap;

    .line 1117
    invoke-static {p1}, Lcom/google/common/collect/HashBiMap;->access$800(Lcom/google/common/collect/HashBiMap;)[Ljava/lang/Object;

    move-result-object v0

    aget-object v0, v0, p2

    invoke-static {v0}, Lcom/google/common/collect/NullnessCasts;->uncheckedCastNullableTToT(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    iput-object v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverseValue:Ljava/lang/Object;

    .line 1118
    iput p2, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    .line 1119
    return-void
.end method

.method private updateIndex()V
    .locals 3

    .line 1122
    .local p0, "this":Lcom/google/common/collect/HashBiMap$EntryForValue;, "Lcom/google/common/collect/HashBiMap$EntryForValue<TK;TV;>;"
    iget v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    const/4 v1, -0x1

    if-eq v0, v1, :cond_0

    iget v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    iget-object v1, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverse:Lcom/google/common/collect/HashBiMap;

    .line 1123
    invoke-static {v1}, Lcom/google/common/collect/HashBiMap;->access$200(Lcom/google/common/collect/HashBiMap;)I

    move-result v1

    if-gt v0, v1, :cond_0

    iget-object v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverseValue:Ljava/lang/Object;

    iget-object v1, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverse:Lcom/google/common/collect/HashBiMap;

    .line 1124
    invoke-static {v1}, Lcom/google/common/collect/HashBiMap;->access$800(Lcom/google/common/collect/HashBiMap;)[Ljava/lang/Object;

    move-result-object v1

    iget v2, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    aget-object v1, v1, v2

    invoke-static {v0, v1}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 1125
    :cond_0
    iget-object v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverse:Lcom/google/common/collect/HashBiMap;

    iget-object v1, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverseValue:Ljava/lang/Object;

    invoke-static {v0, v1}, Lcom/google/common/collect/HashBiMap;->access$1600(Lcom/google/common/collect/HashBiMap;Ljava/lang/Object;)I

    move-result v0

    iput v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    .line 1127
    :cond_1
    return-void
.end method


# virtual methods
.method public getKey()Ljava/lang/Object;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()TV;"
        }
    .end annotation

    .line 1132
    .local p0, "this":Lcom/google/common/collect/HashBiMap$EntryForValue;, "Lcom/google/common/collect/HashBiMap$EntryForValue<TK;TV;>;"
    iget-object v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverseValue:Ljava/lang/Object;

    return-object v0
.end method

.method public getValue()Ljava/lang/Object;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()TK;"
        }
    .end annotation

    .line 1138
    .local p0, "this":Lcom/google/common/collect/HashBiMap$EntryForValue;, "Lcom/google/common/collect/HashBiMap$EntryForValue<TK;TV;>;"
    invoke-direct {p0}, Lcom/google/common/collect/HashBiMap$EntryForValue;->updateIndex()V

    .line 1140
    iget v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    const/4 v1, -0x1

    if-ne v0, v1, :cond_0

    invoke-static {}, Lcom/google/common/collect/NullnessCasts;->unsafeNull()Ljava/lang/Object;

    move-result-object v0

    goto :goto_0

    :cond_0
    iget-object v0, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverse:Lcom/google/common/collect/HashBiMap;

    invoke-static {v0}, Lcom/google/common/collect/HashBiMap;->access$500(Lcom/google/common/collect/HashBiMap;)[Ljava/lang/Object;

    move-result-object v0

    iget v1, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    aget-object v0, v0, v1

    invoke-static {v0}, Lcom/google/common/collect/NullnessCasts;->uncheckedCastNullableTToT(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    :goto_0
    return-object v0
.end method

.method public setValue(Ljava/lang/Object;)Ljava/lang/Object;
    .locals 5
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "value"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(TK;)TK;"
        }
    .end annotation

    .line 1146
    .local p0, "this":Lcom/google/common/collect/HashBiMap$EntryForValue;, "Lcom/google/common/collect/HashBiMap$EntryForValue<TK;TV;>;"
    .local p1, "value":Ljava/lang/Object;, "TK;"
    move-object v0, p1

    .line 1147
    .local v0, "obverseKey":Ljava/lang/Object;, "TK;"
    invoke-direct {p0}, Lcom/google/common/collect/HashBiMap$EntryForValue;->updateIndex()V

    .line 1148
    iget v1, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    .line 1152
    iget-object v2, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverse:Lcom/google/common/collect/HashBiMap;

    .line 1148
    const/4 v3, 0x0

    const/4 v4, -0x1

    if-ne v1, v4, :cond_0

    .line 1149
    iget-object v1, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverseValue:Ljava/lang/Object;

    invoke-static {v2, v1, v0, v3}, Lcom/google/common/collect/HashBiMap;->access$1300(Lcom/google/common/collect/HashBiMap;Ljava/lang/Object;Ljava/lang/Object;Z)Ljava/lang/Object;

    .line 1150
    invoke-static {}, Lcom/google/common/collect/NullnessCasts;->unsafeNull()Ljava/lang/Object;

    move-result-object v1

    return-object v1

    .line 1152
    :cond_0
    nop

    .line 1153
    invoke-static {v2}, Lcom/google/common/collect/HashBiMap;->access$500(Lcom/google/common/collect/HashBiMap;)[Ljava/lang/Object;

    move-result-object v1

    iget v2, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    aget-object v1, v1, v2

    invoke-static {v1}, Lcom/google/common/collect/NullnessCasts;->uncheckedCastNullableTToT(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    .line 1154
    .local v1, "oldObverseKey":Ljava/lang/Object;, "TK;"
    invoke-static {v1, v0}, Ljava/util/Objects;->equals(Ljava/lang/Object;Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 1155
    return-object v0

    .line 1157
    :cond_1
    iget-object v2, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->obverse:Lcom/google/common/collect/HashBiMap;

    iget v4, p0, Lcom/google/common/collect/HashBiMap$EntryForValue;->index:I

    invoke-static {v2, v4, v0, v3}, Lcom/google/common/collect/HashBiMap;->access$1700(Lcom/google/common/collect/HashBiMap;ILjava/lang/Object;Z)V

    .line 1158
    return-object v1
.end method
