.class Ldev/axmol/lib/AxmolHandler$1;
.super Ljava/lang/Object;
.source "AxmolHandler.java"

# interfaces
.implements Landroid/content/DialogInterface$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolHandler;->showDialog(Landroid/os/Message;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolHandler;


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolHandler;)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolHandler;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 80
    iput-object p1, p0, Ldev/axmol/lib/AxmolHandler$1;->this$0:Ldev/axmol/lib/AxmolHandler;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/content/DialogInterface;I)V
    .locals 0
    .param p1, "dialog"    # Landroid/content/DialogInterface;
    .param p2, "which"    # I

    .line 86
    return-void
.end method
