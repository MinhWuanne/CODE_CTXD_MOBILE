.class Ldev/axmol/lib/EditBoxHelper$9;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper;->setText(ILjava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$index:I

.field final synthetic val$text:Ljava/lang/String;


# direct methods
.method constructor <init>(ILjava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 334
    iput p1, p0, Ldev/axmol/lib/EditBoxHelper$9;->val$index:I

    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$9;->val$text:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 337
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmEditBoxArray()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$9;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolEditBox;

    .line 338
    .local v0, "editBox":Ldev/axmol/lib/AxmolEditBox;
    if-eqz v0, :cond_0

    .line 339
    const/4 v1, 0x1

    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setChangedTextProgrammatically(Ljava/lang/Boolean;)V

    .line 340
    iget-object v1, p0, Ldev/axmol/lib/EditBoxHelper$9;->val$text:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setText(Ljava/lang/CharSequence;)V

    .line 341
    invoke-virtual {v0}, Ldev/axmol/lib/AxmolEditBox;->getText()Landroid/text/Editable;

    move-result-object v1

    invoke-interface {v1}, Landroid/text/Editable;->length()I

    move-result v1

    .line 342
    .local v1, "position":I
    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setSelection(I)V

    .line 344
    .end local v1    # "position":I
    :cond_0
    return-void
.end method
