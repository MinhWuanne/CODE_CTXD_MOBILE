.class public Ldev/axmol/lib/AxmolHandler;
.super Landroid/os/Handler;
.source "AxmolHandler.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ldev/axmol/lib/AxmolHandler$DialogMessage;
    }
.end annotation


# static fields
.field public static final HANDLER_SHOW_DIALOG:I = 0x1


# instance fields
.field private mActivity:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Ldev/axmol/lib/AxmolActivity;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method public constructor <init>(Ldev/axmol/lib/AxmolActivity;)V
    .locals 1
    .param p1, "activity"    # Ldev/axmol/lib/AxmolActivity;

    .line 49
    invoke-direct {p0}, Landroid/os/Handler;-><init>()V

    .line 50
    new-instance v0, Ljava/lang/ref/WeakReference;

    invoke-direct {v0, p1}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    iput-object v0, p0, Ldev/axmol/lib/AxmolHandler;->mActivity:Ljava/lang/ref/WeakReference;

    .line 51
    return-void
.end method

.method private showDialog(Landroid/os/Message;)V
    .locals 5
    .param p1, "msg"    # Landroid/os/Message;

    .line 74
    iget-object v0, p0, Ldev/axmol/lib/AxmolHandler;->mActivity:Ljava/lang/ref/WeakReference;

    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    .line 75
    .local v0, "theActivity":Ldev/axmol/lib/AxmolActivity;
    iget-object v1, p1, Landroid/os/Message;->obj:Ljava/lang/Object;

    check-cast v1, Ldev/axmol/lib/AxmolHandler$DialogMessage;

    .line 76
    .local v1, "dialogMessage":Ldev/axmol/lib/AxmolHandler$DialogMessage;
    new-instance v2, Landroid/app/AlertDialog$Builder;

    invoke-direct {v2, v0}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    iget-object v3, v1, Ldev/axmol/lib/AxmolHandler$DialogMessage;->title:Ljava/lang/String;

    .line 77
    invoke-virtual {v2, v3}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v2

    iget-object v3, v1, Ldev/axmol/lib/AxmolHandler$DialogMessage;->message:Ljava/lang/String;

    .line 78
    invoke-virtual {v2, v3}, Landroid/app/AlertDialog$Builder;->setMessage(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    move-result-object v2

    new-instance v3, Ldev/axmol/lib/AxmolHandler$1;

    invoke-direct {v3, p0}, Ldev/axmol/lib/AxmolHandler$1;-><init>(Ldev/axmol/lib/AxmolHandler;)V

    .line 79
    const-string v4, "Ok"

    invoke-virtual {v2, v4, v3}, Landroid/app/AlertDialog$Builder;->setPositiveButton(Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    move-result-object v2

    .line 87
    invoke-virtual {v2}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v2

    invoke-virtual {v2}, Landroid/app/AlertDialog;->show()V

    .line 88
    return-void
.end method


# virtual methods
.method public handleMessage(Landroid/os/Message;)V
    .locals 1
    .param p1, "msg"    # Landroid/os/Message;

    .line 66
    iget v0, p1, Landroid/os/Message;->what:I

    packed-switch v0, :pswitch_data_0

    goto :goto_0

    .line 68
    :pswitch_0
    invoke-direct {p0, p1}, Ldev/axmol/lib/AxmolHandler;->showDialog(Landroid/os/Message;)V

    .line 71
    :goto_0
    return-void

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_0
    .end packed-switch
.end method
