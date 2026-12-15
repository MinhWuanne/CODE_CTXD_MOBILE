.class Ldev/axmol/lib/EditBoxHelper$1$1$1;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper$1$1;->afterTextChanged(Landroid/text/Editable;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ldev/axmol/lib/EditBoxHelper$1$1;

.field final synthetic val$index:I

.field final synthetic val$s:Landroid/text/Editable;


# direct methods
.method constructor <init>(Ldev/axmol/lib/EditBoxHelper$1$1;ILandroid/text/Editable;)V
    .locals 0
    .param p1, "this$1"    # Ldev/axmol/lib/EditBoxHelper$1$1;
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

    .line 134
    iput p2, p0, Ldev/axmol/lib/EditBoxHelper$1$1$1;->val$index:I

    iput-object p3, p0, Ldev/axmol/lib/EditBoxHelper$1$1$1;->val$s:Landroid/text/Editable;

    iput-object p1, p0, Ldev/axmol/lib/EditBoxHelper$1$1$1;->this$1:Ldev/axmol/lib/EditBoxHelper$1$1;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 137
    iget v0, p0, Ldev/axmol/lib/EditBoxHelper$1$1$1;->val$index:I

    iget-object v1, p0, Ldev/axmol/lib/EditBoxHelper$1$1$1;->val$s:Landroid/text/Editable;

    invoke-virtual {v1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Ldev/axmol/lib/EditBoxHelper;->__editBoxEditingChanged(ILjava/lang/String;)V

    .line 138
    return-void
.end method
