.class Lcom/google/common/graph/AbstractBaseGraph$3;
.super Lcom/google/common/graph/AbstractNetwork;
.source "AbstractBaseGraph.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/google/common/graph/AbstractBaseGraph;->asNetwork()Lcom/google/common/graph/Network;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Lcom/google/common/graph/AbstractNetwork<",
        "TN;",
        "Lcom/google/common/graph/EndpointPair<",
        "TN;>;>;"
    }
.end annotation


# instance fields
.field final synthetic this$0:Lcom/google/common/graph/AbstractBaseGraph;


# direct methods
.method constructor <init>(Lcom/google/common/graph/AbstractBaseGraph;)V
    .locals 0
    .param p1, "this$0"    # Lcom/google/common/graph/AbstractBaseGraph;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            "this$0"
        }
    .end annotation

    .line 181
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    iput-object p1, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-direct {p0}, Lcom/google/common/graph/AbstractNetwork;-><init>()V

    return-void
.end method


# virtual methods
.method public adjacentEdges(Lcom/google/common/graph/EndpointPair;)Ljava/util/Set;
    .locals 4
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "edge"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;)",
            "Ljava/util/Set<",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;>;"
        }
    .end annotation

    .line 290
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "edge":Lcom/google/common/graph/EndpointPair;, "Lcom/google/common/graph/EndpointPair<TN;>;"
    invoke-static {p1}, Lcom/google/common/base/Preconditions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    .line 291
    invoke-virtual {p0}, Lcom/google/common/graph/AbstractBaseGraph$3;->edges()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0, p1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    invoke-static {v0}, Lcom/google/common/base/Preconditions;->checkArgument(Z)V

    .line 292
    invoke-virtual {p1}, Lcom/google/common/graph/EndpointPair;->nodeU()Ljava/lang/Object;

    move-result-object v0

    .line 293
    .local v0, "nodeU":Ljava/lang/Object;, "TN;"
    invoke-virtual {p1}, Lcom/google/common/graph/EndpointPair;->nodeV()Ljava/lang/Object;

    move-result-object v1

    .line 294
    .local v1, "nodeV":Ljava/lang/Object;, "TN;"
    nop

    .line 295
    invoke-virtual {p0, v0}, Lcom/google/common/graph/AbstractBaseGraph$3;->incidentEdges(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v2

    invoke-virtual {p0, v1}, Lcom/google/common/graph/AbstractBaseGraph$3;->incidentEdges(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v3

    invoke-static {v2, v3}, Lcom/google/common/collect/Sets;->union(Ljava/util/Set;Ljava/util/Set;)Lcom/google/common/collect/Sets$SetView;

    move-result-object v2

    .line 296
    .local v2, "endpointPairIncidentEdges":Ljava/util/Set;, "Ljava/util/Set<Lcom/google/common/graph/EndpointPair<TN;>;>;"
    nop

    .line 297
    invoke-static {p1}, Lcom/google/common/collect/ImmutableSet;->of(Ljava/lang/Object;)Lcom/google/common/collect/ImmutableSet;

    move-result-object v3

    invoke-static {v2, v3}, Lcom/google/common/collect/Sets;->difference(Ljava/util/Set;Ljava/util/Set;)Lcom/google/common/collect/Sets$SetView;

    move-result-object v3

    .line 296
    invoke-virtual {p0, v3, v0, v1}, Lcom/google/common/graph/AbstractBaseGraph$3;->nodePairInvalidatableSet(Ljava/util/Set;Ljava/lang/Object;Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v3

    return-object v3
.end method

.method public bridge synthetic adjacentEdges(Ljava/lang/Object;)Ljava/util/Set;
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1000
        }
        names = {
            "edge"
        }
    .end annotation

    .line 181
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    check-cast p1, Lcom/google/common/graph/EndpointPair;

    invoke-virtual {p0, p1}, Lcom/google/common/graph/AbstractBaseGraph$3;->adjacentEdges(Lcom/google/common/graph/EndpointPair;)Ljava/util/Set;

    move-result-object p1

    return-object p1
.end method

.method public adjacentNodes(Ljava/lang/Object;)Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "node"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(TN;)",
            "Ljava/util/Set<",
            "TN;>;"
        }
    .end annotation

    .line 230
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "node":Ljava/lang/Object;, "TN;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0, p1}, Lcom/google/common/graph/AbstractBaseGraph;->adjacentNodes(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v0

    return-object v0
.end method

.method public allowsParallelEdges()Z
    .locals 1

    .line 210
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    const/4 v0, 0x0

    return v0
.end method

.method public allowsSelfLoops()Z
    .locals 1

    .line 215
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0}, Lcom/google/common/graph/AbstractBaseGraph;->allowsSelfLoops()Z

    move-result v0

    return v0
.end method

.method public asGraph()Lcom/google/common/graph/Graph;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Lcom/google/common/graph/Graph<",
            "TN;>;"
        }
    .end annotation

    .line 194
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    instance-of v0, v0, Lcom/google/common/graph/Graph;

    .line 196
    iget-object v1, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    .line 194
    if-eqz v0, :cond_0

    .line 195
    check-cast v1, Lcom/google/common/graph/Graph;

    return-object v1

    .line 196
    :cond_0
    instance-of v0, v1, Lcom/google/common/graph/ValueGraph;

    if-eqz v0, :cond_1

    .line 197
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    check-cast v0, Lcom/google/common/graph/ValueGraph;

    invoke-interface {v0}, Lcom/google/common/graph/ValueGraph;->asGraph()Lcom/google/common/graph/Graph;

    move-result-object v0

    return-object v0

    .line 199
    :cond_1
    new-instance v0, Ljava/lang/UnsupportedOperationException;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Unexpected graph type: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    .line 200
    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/UnsupportedOperationException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method public edgeOrder()Lcom/google/common/graph/ElementOrder;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Lcom/google/common/graph/ElementOrder<",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;>;"
        }
    .end annotation

    .line 225
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    invoke-static {}, Lcom/google/common/graph/ElementOrder;->unordered()Lcom/google/common/graph/ElementOrder;

    move-result-object v0

    return-object v0
.end method

.method public edges()Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Set<",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;>;"
        }
    .end annotation

    .line 189
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0}, Lcom/google/common/graph/AbstractBaseGraph;->edges()Ljava/util/Set;

    move-result-object v0

    return-object v0
.end method

.method public inEdges(Ljava/lang/Object;)Ljava/util/Set;
    .locals 2
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "node"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(TN;)",
            "Ljava/util/Set<",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;>;"
        }
    .end annotation

    .line 250
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "node":Ljava/lang/Object;, "TN;"
    invoke-static {p1}, Lcom/google/common/base/Preconditions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    .line 251
    invoke-virtual {p0}, Lcom/google/common/graph/AbstractBaseGraph$3;->nodes()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0, p1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    invoke-static {v0}, Lcom/google/common/base/Preconditions;->checkArgument(Z)V

    .line 252
    new-instance v0, Lcom/google/common/graph/AbstractBaseGraph$3$1;

    sget-object v1, Lcom/google/common/graph/IncidentEdgeSet$EdgeType;->INCOMING:Lcom/google/common/graph/IncidentEdgeSet$EdgeType;

    invoke-direct {v0, p0, p0, p1, v1}, Lcom/google/common/graph/AbstractBaseGraph$3$1;-><init>(Lcom/google/common/graph/AbstractBaseGraph$3;Lcom/google/common/graph/ArchetypeGraph;Ljava/lang/Object;Lcom/google/common/graph/IncidentEdgeSet$EdgeType;)V

    .line 265
    .local v0, "incident":Lcom/google/common/graph/IncidentEdgeSet;, "Lcom/google/common/graph/IncidentEdgeSet<TN;>;"
    invoke-virtual {p0, v0, p1}, Lcom/google/common/graph/AbstractBaseGraph$3;->nodeInvalidatableSet(Ljava/util/Set;Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v1

    return-object v1
.end method

.method public incidentEdges(Ljava/lang/Object;)Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "node"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(TN;)",
            "Ljava/util/Set<",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;>;"
        }
    .end annotation

    .line 245
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "node":Ljava/lang/Object;, "TN;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0, p1}, Lcom/google/common/graph/AbstractBaseGraph;->incidentEdges(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v0

    return-object v0
.end method

.method public incidentNodes(Lcom/google/common/graph/EndpointPair;)Lcom/google/common/graph/EndpointPair;
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "edge"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;)",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;"
        }
    .end annotation

    .line 302
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "edge":Lcom/google/common/graph/EndpointPair;, "Lcom/google/common/graph/EndpointPair<TN;>;"
    invoke-static {p1}, Lcom/google/common/base/Preconditions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    .line 303
    invoke-virtual {p0}, Lcom/google/common/graph/AbstractBaseGraph$3;->edges()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0, p1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    invoke-static {v0}, Lcom/google/common/base/Preconditions;->checkArgument(Z)V

    .line 304
    return-object p1
.end method

.method public bridge synthetic incidentNodes(Ljava/lang/Object;)Lcom/google/common/graph/EndpointPair;
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1000
        }
        names = {
            "edge"
        }
    .end annotation

    .line 181
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    check-cast p1, Lcom/google/common/graph/EndpointPair;

    invoke-virtual {p0, p1}, Lcom/google/common/graph/AbstractBaseGraph$3;->incidentNodes(Lcom/google/common/graph/EndpointPair;)Lcom/google/common/graph/EndpointPair;

    move-result-object p1

    return-object p1
.end method

.method public isDirected()Z
    .locals 1

    .line 205
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0}, Lcom/google/common/graph/AbstractBaseGraph;->isDirected()Z

    move-result v0

    return v0
.end method

.method public nodeOrder()Lcom/google/common/graph/ElementOrder;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Lcom/google/common/graph/ElementOrder<",
            "TN;>;"
        }
    .end annotation

    .line 220
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0}, Lcom/google/common/graph/AbstractBaseGraph;->nodeOrder()Lcom/google/common/graph/ElementOrder;

    move-result-object v0

    return-object v0
.end method

.method public nodes()Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Set<",
            "TN;>;"
        }
    .end annotation

    .line 184
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0}, Lcom/google/common/graph/AbstractBaseGraph;->nodes()Ljava/util/Set;

    move-result-object v0

    return-object v0
.end method

.method public outEdges(Ljava/lang/Object;)Ljava/util/Set;
    .locals 2
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "node"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(TN;)",
            "Ljava/util/Set<",
            "Lcom/google/common/graph/EndpointPair<",
            "TN;>;>;"
        }
    .end annotation

    .line 270
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "node":Ljava/lang/Object;, "TN;"
    invoke-static {p1}, Lcom/google/common/base/Preconditions;->checkNotNull(Ljava/lang/Object;)Ljava/lang/Object;

    .line 271
    invoke-virtual {p0}, Lcom/google/common/graph/AbstractBaseGraph$3;->nodes()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0, p1}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v0

    invoke-static {v0}, Lcom/google/common/base/Preconditions;->checkArgument(Z)V

    .line 272
    new-instance v0, Lcom/google/common/graph/AbstractBaseGraph$3$2;

    sget-object v1, Lcom/google/common/graph/IncidentEdgeSet$EdgeType;->OUTGOING:Lcom/google/common/graph/IncidentEdgeSet$EdgeType;

    invoke-direct {v0, p0, p0, p1, v1}, Lcom/google/common/graph/AbstractBaseGraph$3$2;-><init>(Lcom/google/common/graph/AbstractBaseGraph$3;Lcom/google/common/graph/ArchetypeGraph;Ljava/lang/Object;Lcom/google/common/graph/IncidentEdgeSet$EdgeType;)V

    .line 285
    .local v0, "incident":Lcom/google/common/graph/IncidentEdgeSet;, "Lcom/google/common/graph/IncidentEdgeSet<TN;>;"
    invoke-virtual {p0, v0, p1}, Lcom/google/common/graph/AbstractBaseGraph$3;->nodeInvalidatableSet(Ljava/util/Set;Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v1

    return-object v1
.end method

.method public bridge synthetic predecessors(Ljava/lang/Object;)Ljava/lang/Iterable;
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1000
        }
        names = {
            "node"
        }
    .end annotation

    .line 181
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    invoke-virtual {p0, p1}, Lcom/google/common/graph/AbstractBaseGraph$3;->predecessors(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object p1

    return-object p1
.end method

.method public predecessors(Ljava/lang/Object;)Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "node"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(TN;)",
            "Ljava/util/Set<",
            "TN;>;"
        }
    .end annotation

    .line 235
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "node":Ljava/lang/Object;, "TN;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0, p1}, Lcom/google/common/graph/AbstractBaseGraph;->predecessors(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v0

    return-object v0
.end method

.method public bridge synthetic successors(Ljava/lang/Object;)Ljava/lang/Iterable;
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1000
        }
        names = {
            "node"
        }
    .end annotation

    .line 181
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    invoke-virtual {p0, p1}, Lcom/google/common/graph/AbstractBaseGraph$3;->successors(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object p1

    return-object p1
.end method

.method public successors(Ljava/lang/Object;)Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "node"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(TN;)",
            "Ljava/util/Set<",
            "TN;>;"
        }
    .end annotation

    .line 240
    .local p0, "this":Lcom/google/common/graph/AbstractBaseGraph$3;, "Lcom/google/common/graph/AbstractBaseGraph$3;"
    .local p1, "node":Ljava/lang/Object;, "TN;"
    iget-object v0, p0, Lcom/google/common/graph/AbstractBaseGraph$3;->this$0:Lcom/google/common/graph/AbstractBaseGraph;

    invoke-virtual {v0, p1}, Lcom/google/common/graph/AbstractBaseGraph;->successors(Ljava/lang/Object;)Ljava/util/Set;

    move-result-object v0

    return-object v0
.end method
