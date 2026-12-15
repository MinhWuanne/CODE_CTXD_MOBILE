.class Ldev/axmol/lib/GameControllerAdapter$2;
.super Ljava/lang/Object;
.source "GameControllerAdapter.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/GameControllerAdapter;->onDisconnected(Ljava/lang/String;I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$controller:I

.field final synthetic val$vendorName:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 66
    iput-object p1, p0, Ldev/axmol/lib/GameControllerAdapter$2;->val$vendorName:Ljava/lang/String;

    iput p2, p0, Ldev/axmol/lib/GameControllerAdapter$2;->val$controller:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 70
    iget-object v0, p0, Ldev/axmol/lib/GameControllerAdapter$2;->val$vendorName:Ljava/lang/String;

    iget v1, p0, Ldev/axmol/lib/GameControllerAdapter$2;->val$controller:I

    invoke-static {v0, v1}, Ldev/axmol/lib/GameControllerAdapter;->-$$Nest$smnativeControllerDisconnected(Ljava/lang/String;I)V

    .line 71
    return-void
.end method
