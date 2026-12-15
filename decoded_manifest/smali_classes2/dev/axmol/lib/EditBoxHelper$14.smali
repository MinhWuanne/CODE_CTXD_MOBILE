.class Ldev/axmol/lib/EditBoxHelper$14;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper;->setEditBoxViewRect(IIIII)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$index:I

.field final synthetic val$left:I

.field final synthetic val$maxHeight:I

.field final synthetic val$maxWidth:I

.field final synthetic val$top:I


# direct methods
.method constructor <init>(IIIII)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 398
    iput p1, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$index:I

    iput p2, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$left:I

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$top:I

    iput p4, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$maxWidth:I

    iput p5, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$maxHeight:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 401
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmEditBoxArray()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolEditBox;

    .line 402
    .local v0, "editBox":Ldev/axmol/lib/AxmolEditBox;
    if-eqz v0, :cond_0

    .line 403
    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$left:I

    iget v2, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$top:I

    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$maxWidth:I

    iget v4, p0, Ldev/axmol/lib/EditBoxHelper$14;->val$maxHeight:I

    invoke-virtual {v0, v1, v2, v3, v4}, Ldev/axmol/lib/AxmolEditBox;->setEditBoxViewRect(IIII)V

    .line 405
    :cond_0
    return-void
.end method
