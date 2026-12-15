.class Ldev/axmol/lib/EditBoxHelper$1$1;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Landroid/text/TextWatcher;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper$1;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/EditBoxHelper$1;

.field final synthetic val$editBox:Ldev/axmol/lib/AxmolEditBox;

.field final synthetic val$index:I


# direct methods
.method constructor <init>(Ldev/axmol/lib/EditBoxHelper$1;Ldev/axmol/lib/AxmolEditBox;I)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/EditBoxHelper$1;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 118
    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$1$1;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$1$1;->val$index:I

    iput-object p1, p0, Ldev/axmol/lib/EditBoxHelper$1$1;->this$0:Ldev/axmol/lib/EditBoxHelper$1;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public afterTextChanged(Landroid/text/Editable;)V
    .locals 2
    .param p1, "s"    # Landroid/text/Editable;

    .line 132
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$1;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolEditBox;->getChangedTextProgrammatically()Ljava/lang/Boolean;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v0

    if-nez v0, :cond_0

    .line 133
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$1;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolEditBox;->getTag()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Boolean;

    invoke-virtual {v0}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 134
    new-instance v0, Ldev/axmol/lib/EditBoxHelper$1$1$1;

    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$1$1;->val$index:I

    invoke-direct {v0, p0, v1, p1}, Ldev/axmol/lib/EditBoxHelper$1$1$1;-><init>(Ldev/axmol/lib/EditBoxHelper$1$1;ILandroid/text/Editable;)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 143
    :cond_0
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$1;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    const/4 v1, 0x0

    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setChangedTextProgrammatically(Ljava/lang/Boolean;)V

    .line 145
    return-void
.end method

.method public beforeTextChanged(Ljava/lang/CharSequence;III)V
    .locals 0
    .param p1, "s"    # Ljava/lang/CharSequence;
    .param p2, "start"    # I
    .param p3, "count"    # I
    .param p4, "after"    # I

    .line 121
    return-void
.end method

.method public onTextChanged(Ljava/lang/CharSequence;III)V
    .locals 0
    .param p1, "s"    # Ljava/lang/CharSequence;
    .param p2, "start"    # I
    .param p3, "before"    # I
    .param p4, "count"    # I

    .line 126
    return-void
.end method
