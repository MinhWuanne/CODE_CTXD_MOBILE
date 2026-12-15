.class public final synthetic Lcom/google/common/graph/ArchetypeGraph$-CC;
.super Ljava/lang/Object;
.source "ArchetypeGraph.java"


# direct methods
.method public static bridge synthetic $default$predecessors(Lcom/google/common/graph/ArchetypeGraph;Ljava/lang/Object;)Ljava/lang/Iterable;
    .locals 0
    .param p0, "_this"    # Lcom/google/common/graph/ArchetypeGraph;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x1000
        }
        names = {
            "_this",
            "node"
        }
    .end annotation

    .line 28
    .local p0, "this":Lcom/google/common/graph/ArchetypeGraph;, "Lcom/google/common/graph/ArchetypeGraph<TN;>;"
    invoke-interface {p0, p1}, Lcom/google/common/graph/ArchetypeGraph;->predecessors(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object p1

    return-object p1
.end method

.method public static bridge synthetic $default$successors(Lcom/google/common/graph/ArchetypeGraph;Ljava/lang/Object;)Ljava/lang/Iterable;
    .locals 0
    .param p0, "_this"    # Lcom/google/common/graph/ArchetypeGraph;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x1000
        }
        names = {
            "_this",
            "node"
        }
    .end annotation

    .line 28
    .local p0, "this":Lcom/google/common/graph/ArchetypeGraph;, "Lcom/google/common/graph/ArchetypeGraph<TN;>;"
    invoke-interface {p0, p1}, Lcom/google/common/graph/ArchetypeGraph;->successors(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object p1

    return-object p1
.end method
