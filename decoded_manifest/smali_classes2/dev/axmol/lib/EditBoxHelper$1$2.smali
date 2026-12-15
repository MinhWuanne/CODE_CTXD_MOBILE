.class Ldev/axmol/lib/EditBoxHelper$1$2;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Landroid/view/View$OnFocusChangeListener;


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

    .line 149
    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$index:I

    iput-object p1, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->this$0:Ldev/axmol/lib/EditBoxHelper$1;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onFocusChange(Landroid/view/View;Z)V
    .locals 5
    .param p1, "v"    # Landroid/view/View;
    .param p2, "hasFocus"    # Z

    .line 153
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    const/4 v1, 0x1

    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v2

    invoke-virtual {v0, v2}, Ldev/axmol/lib/AxmolEditBox;->setTag(Ljava/lang/Object;)V

    .line 154
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    const/4 v2, 0x0

    invoke-static {v2}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v3

    invoke-virtual {v0, v3}, Ldev/axmol/lib/AxmolEditBox;->setChangedTextProgrammatically(Ljava/lang/Boolean;)V

    .line 155
    if-eqz p2, :cond_0

    .line 156
    new-instance v0, Ldev/axmol/lib/EditBoxHelper$1$2$1;

    iget-object v2, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$index:I

    invoke-direct {v0, p0, v2, v3}, Ldev/axmol/lib/EditBoxHelper$1$2$1;-><init>(Ldev/axmol/lib/EditBoxHelper$1$2;Ldev/axmol/lib/AxmolEditBox;I)V

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 163
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iget-object v2, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolEditBox;->getText()Landroid/text/Editable;

    move-result-object v2

    invoke-interface {v2}, Landroid/text/Editable;->length()I

    move-result v2

    invoke-virtual {v0, v2}, Ldev/axmol/lib/AxmolEditBox;->setSelection(I)V

    .line 164
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmFrameLayout()Ldev/axmol/lib/ResizeLayout;

    move-result-object v0

    invoke-virtual {v0, v1}, Ldev/axmol/lib/ResizeLayout;->setEnableForceDoLayout(Z)V

    .line 165
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmActivity()Ldev/axmol/lib/AxmolActivity;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolActivity;->getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v0

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->setSoftKeyboardShown(Z)V

    .line 166
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetTAG()Ljava/lang/String;

    move-result-object v0

    const-string v1, "edit box get focus"

    invoke-static {v0, v1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 168
    :cond_0
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setVisibility(I)V

    .line 171
    new-instance v0, Ljava/lang/String;

    iget-object v1, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    invoke-virtual {v1}, Ldev/axmol/lib/AxmolEditBox;->getText()Landroid/text/Editable;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/lang/String;-><init>(Ljava/lang/String;)V

    .line 172
    .local v0, "text":Ljava/lang/String;
    new-instance v1, Ldev/axmol/lib/EditBoxHelper$1$2$2;

    iget-object v3, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iget v4, p0, Ldev/axmol/lib/EditBoxHelper$1$2;->val$index:I

    invoke-direct {v1, p0, v3, v4, v0}, Ldev/axmol/lib/EditBoxHelper$1$2$2;-><init>(Ldev/axmol/lib/EditBoxHelper$1$2;Ldev/axmol/lib/AxmolEditBox;ILjava/lang/String;)V

    invoke-static {v1}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 179
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmActivity()Ldev/axmol/lib/AxmolActivity;

    move-result-object v1

    invoke-virtual {v1}, Ldev/axmol/lib/AxmolActivity;->hideVirtualButton()V

    .line 180
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmFrameLayout()Ldev/axmol/lib/ResizeLayout;

    move-result-object v1

    invoke-virtual {v1, v2}, Ldev/axmol/lib/ResizeLayout;->setEnableForceDoLayout(Z)V

    .line 181
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetTAG()Ljava/lang/String;

    move-result-object v1

    const-string v2, "edit box lose focus"

    invoke-static {v1, v2}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 183
    .end local v0    # "text":Ljava/lang/String;
    :goto_0
    return-void
.end method
