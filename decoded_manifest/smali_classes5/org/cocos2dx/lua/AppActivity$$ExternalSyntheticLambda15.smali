.class public final synthetic Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda15;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/content/DialogInterface$OnCancelListener;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lorg/cocos2dx/lua/AppActivity;"
    method = "lambda$showAccountLoginDialog$2"
    proto = "(ILandroid/content/DialogInterface;)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:I


# direct methods
.method public synthetic constructor <init>(I)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput p1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda15;->f$0:I

    return-void
.end method


# virtual methods
.method public final onCancel(Landroid/content/DialogInterface;)V
    .locals 1

    .line 0
    iget v0, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda15;->f$0:I

    invoke-static {v0, p1}, Lorg/cocos2dx/lua/AppActivity;->lambda$showAccountLoginDialog$2(ILandroid/content/DialogInterface;)V

    return-void
.end method
