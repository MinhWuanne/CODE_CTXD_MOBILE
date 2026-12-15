.class Ldev/axmol/lib/EditBoxHelper$15;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper;->openKeyboard(I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$index:I


# direct methods
.method constructor <init>(I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 413
    iput p1, p0, Ldev/axmol/lib/EditBoxHelper$15;->val$index:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 416
    iget v0, p0, Ldev/axmol/lib/EditBoxHelper$15;->val$index:I

    invoke-static {v0}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$smopenKeyboardOnUiThread(I)V

    .line 417
    return-void
.end method
