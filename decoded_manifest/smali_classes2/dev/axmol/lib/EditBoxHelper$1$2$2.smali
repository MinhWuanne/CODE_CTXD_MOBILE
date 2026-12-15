.class Ldev/axmol/lib/EditBoxHelper$1$2$2;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper$1$2;->onFocusChange(Landroid/view/View;Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ldev/axmol/lib/EditBoxHelper$1$2;

.field final synthetic val$editBox:Ldev/axmol/lib/AxmolEditBox;

.field final synthetic val$index:I

.field final synthetic val$text:Ljava/lang/String;


# direct methods
.method constructor <init>(Ldev/axmol/lib/EditBoxHelper$1$2;Ldev/axmol/lib/AxmolEditBox;ILjava/lang/String;)V
    .locals 0
    .param p1, "this$1"    # Ldev/axmol/lib/EditBoxHelper$1$2;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
            null,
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

    .line 172
    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$1$2$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$1$2$2;->val$index:I

    iput-object p4, p0, Ldev/axmol/lib/EditBoxHelper$1$2$2;->val$text:Ljava/lang/String;

    iput-object p1, p0, Ldev/axmol/lib/EditBoxHelper$1$2$2;->this$1:Ldev/axmol/lib/EditBoxHelper$1$2;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 175
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$2$2;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iget v0, v0, Ldev/axmol/lib/AxmolEditBox;->endAction:I

    .line 176
    .local v0, "action":I
    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$1$2$2;->val$index:I

    iget-object v2, p0, Ldev/axmol/lib/EditBoxHelper$1$2$2;->val$text:Ljava/lang/String;

    invoke-static {v1, v2, v0}, Ldev/axmol/lib/EditBoxHelper;->__editBoxEditingDidEnd(ILjava/lang/String;I)V

    .line 177
    return-void
.end method
