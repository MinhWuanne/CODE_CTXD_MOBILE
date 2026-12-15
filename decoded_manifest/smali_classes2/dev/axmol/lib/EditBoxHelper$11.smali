.class Ldev/axmol/lib/EditBoxHelper$11;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper;->setTextHorizontalAlignment(II)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$alignment:I

.field final synthetic val$index:I


# direct methods
.method constructor <init>(II)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 361
    iput p1, p0, Ldev/axmol/lib/EditBoxHelper$11;->val$index:I

    iput p2, p0, Ldev/axmol/lib/EditBoxHelper$11;->val$alignment:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 364
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmEditBoxArray()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$11;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolEditBox;

    .line 365
    .local v0, "editBox":Ldev/axmol/lib/AxmolEditBox;
    if-eqz v0, :cond_0

    .line 366
    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$11;->val$alignment:I

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setTextHorizontalAlignment(I)V

    .line 368
    :cond_0
    return-void
.end method
