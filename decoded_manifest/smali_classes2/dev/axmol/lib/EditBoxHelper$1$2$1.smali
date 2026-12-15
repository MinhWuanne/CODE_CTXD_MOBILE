.class Ldev/axmol/lib/EditBoxHelper$1$2$1;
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


# direct methods
.method constructor <init>(Ldev/axmol/lib/EditBoxHelper$1$2;Ldev/axmol/lib/AxmolEditBox;I)V
    .locals 0
    .param p1, "this$1"    # Ldev/axmol/lib/EditBoxHelper$1$2;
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

    .line 156
    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$1$2$1;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$1$2$1;->val$index:I

    iput-object p1, p0, Ldev/axmol/lib/EditBoxHelper$1$2$1;->this$1:Ldev/axmol/lib/EditBoxHelper$1$2;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 159
    iget-object v0, p0, Ldev/axmol/lib/EditBoxHelper$1$2$1;->val$editBox:Ldev/axmol/lib/AxmolEditBox;

    const/4 v1, 0x0

    iput v1, v0, Ldev/axmol/lib/AxmolEditBox;->endAction:I

    .line 160
    iget v0, p0, Ldev/axmol/lib/EditBoxHelper$1$2$1;->val$index:I

    invoke-static {v0}, Ldev/axmol/lib/EditBoxHelper;->__editBoxEditingDidBegin(I)V

    .line 161
    return-void
.end method
