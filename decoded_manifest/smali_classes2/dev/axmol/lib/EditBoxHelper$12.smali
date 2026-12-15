.class Ldev/axmol/lib/EditBoxHelper$12;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper;->setInputMode(II)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$index:I

.field final synthetic val$inputMode:I


# direct methods
.method constructor <init>(II)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 373
    iput p1, p0, Ldev/axmol/lib/EditBoxHelper$12;->val$index:I

    iput p2, p0, Ldev/axmol/lib/EditBoxHelper$12;->val$inputMode:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 376
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmEditBoxArray()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$12;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolEditBox;

    .line 377
    .local v0, "editBox":Ldev/axmol/lib/AxmolEditBox;
    if-eqz v0, :cond_0

    .line 378
    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$12;->val$inputMode:I

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setInputMode(I)V

    .line 380
    :cond_0
    return-void
.end method
