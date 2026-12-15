.class Ldev/axmol/lib/AxmolEngine$1;
.super Ljava/lang/Object;
.source "AxmolEngine.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolEngine;->queueOperation(JJ)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$op:J

.field final synthetic val$param:J


# direct methods
.method constructor <init>(JJ)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 136
    iput-wide p1, p0, Ldev/axmol/lib/AxmolEngine$1;->val$op:J

    iput-wide p3, p0, Ldev/axmol/lib/AxmolEngine$1;->val$param:J

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 139
    iget-wide v0, p0, Ldev/axmol/lib/AxmolEngine$1;->val$op:J

    iget-wide v2, p0, Ldev/axmol/lib/AxmolEngine$1;->val$param:J

    invoke-static {v0, v1, v2, v3}, Ldev/axmol/lib/AxmolEngine;->nativeCall0(JJ)V

    .line 140
    return-void
.end method
