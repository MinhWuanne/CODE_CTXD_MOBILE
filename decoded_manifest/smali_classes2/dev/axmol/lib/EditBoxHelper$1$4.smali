.class Ldev/axmol/lib/EditBoxHelper$1$4;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Landroid/widget/TextView$OnEditorActionListener;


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

    .line 202
    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$1$4;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$1$4;->val$index:I

    iput-object p1, p0, Ldev/axmol/lib/EditBoxHelper$1$4;->this$0:Ldev/axmol/lib/EditBoxHelper$1;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onEditorAction(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z
    .locals 2
    .param p1, "v"    # Landroid/widget/TextView;
    .param p2, "actionId"    # I
    .param p3, "event"    # Landroid/view/KeyEvent;

    .line 205
    const/4 v0, 0x5

    if-ne p2, v0, :cond_0

    .line 206
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$4;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    const/4 v1, 0x1

    iput v1, v0, Ldev/axmol/lib/AxmolEditBox;->endAction:I

    .line 207
    iget v0, p0, Ldev/axmol/lib/EditBoxHelper$1$4;->val$index:I

    invoke-static {v0}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$smcloseKeyboardOnUiThread(I)V

    .line 208
    return v1

    .line 209
    :cond_0
    const/4 v0, 0x6

    const/4 v1, 0x3

    if-eq p2, v0, :cond_1

    const/4 v0, 0x4

    if-eq p2, v0, :cond_1

    if-eq p2, v1, :cond_1

    const/4 v0, 0x2

    if-ne p2, v0, :cond_2

    .line 210
    :cond_1
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$4;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iput v1, v0, Ldev/axmol/lib/AxmolEditBox;->endAction:I

    .line 211
    iget v0, p0, Ldev/axmol/lib/EditBoxHelper$1$4;->val$index:I

    invoke-static {v0}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$smcloseKeyboardOnUiThread(I)V

    .line 213
    :cond_2
    const/4 v0, 0x0

    return v0
.end method
