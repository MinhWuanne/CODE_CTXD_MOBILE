.class Ldev/axmol/lib/AxmolEngine$3;
.super Ljava/lang/Object;
.source "AxmolEngine.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolEngine;->setEditTextDialogResult(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$bytesUTF8:[B


# direct methods
.method constructor <init>([B)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 416
    iput-object p1, p0, Ldev/axmol/lib/AxmolEngine$3;->val$bytesUTF8:[B

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 419
    iget-object v0, p0, Ldev/axmol/lib/AxmolEngine$3;->val$bytesUTF8:[B

    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->-$$Nest$smnativeSetEditTextDialogResult([B)V

    .line 420
    return-void
.end method
