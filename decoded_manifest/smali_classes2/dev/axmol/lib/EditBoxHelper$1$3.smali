.class Ldev/axmol/lib/EditBoxHelper$1$3;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Landroid/view/View$OnKeyListener;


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

    .line 186
    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$1$3;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$1$3;->val$index:I

    iput-object p1, p0, Ldev/axmol/lib/EditBoxHelper$1$3;->this$0:Ldev/axmol/lib/EditBoxHelper$1;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onKey(Landroid/view/View;ILandroid/view/KeyEvent;)Z
    .locals 2
    .param p1, "v"    # Landroid/view/View;
    .param p2, "keyCode"    # I
    .param p3, "event"    # Landroid/view/KeyEvent;

    .line 189
    invoke-virtual {p3}, Landroid/view/KeyEvent;->getAction()I

    move-result v0

    if-nez v0, :cond_0

    const/16 v0, 0x42

    if-ne p2, v0, :cond_0

    .line 192
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$3;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolEditBox;->getInputType()I

    move-result v0

    const/high16 v1, 0x20000

    and-int/2addr v0, v1

    if-eq v0, v1, :cond_0

    .line 193
    iget v0, p0, Ldev/axmol/lib/EditBoxHelper$1$3;->val$index:I

    invoke-static {v0}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$smcloseKeyboardOnUiThread(I)V

    .line 194
    const/4 v0, 0x1

    return v0

    .line 197
    :cond_0
    const/4 v0, 0x0

    return v0
.end method
