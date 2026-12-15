.class Ldev/axmol/lib/AxmolEngine$4;
.super Ljava/lang/Object;
.source "AxmolEngine.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolEngine;->setPreferredOrientation(I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$androidOrientation:I


# direct methods
.method constructor <init>(I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 887
    iput p1, p0, Ldev/axmol/lib/AxmolEngine$4;->val$androidOrientation:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 890
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->-$$Nest$sfgetsActivity()Landroid/app/Activity;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/AxmolEngine$4;->val$androidOrientation:I

    invoke-virtual {v0, v1}, Landroid/app/Activity;->setRequestedOrientation(I)V

    .line 891
    return-void
.end method
