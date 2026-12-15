.class public final synthetic Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lorg/cocos2dx/lua/AppActivity;"
    method = "lambda$showAccountLoginDialog$5"
    proto = "(Landroid/widget/Button;Landroid/widget/Button;Ljava/lang/String;Landroid/widget/TextView;Landroid/app/AlertDialog;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Landroid/widget/Button;

.field public final synthetic f$1:Landroid/widget/Button;

.field public final synthetic f$2:Ljava/lang/String;

.field public final synthetic f$3:Landroid/widget/TextView;

.field public final synthetic f$4:Landroid/app/AlertDialog;

.field public final synthetic f$5:I

.field public final synthetic f$6:Ljava/lang/String;

.field public final synthetic f$7:Ljava/lang/String;

.field public final synthetic f$8:Ljava/lang/String;


# direct methods
.method public synthetic constructor <init>(Landroid/widget/Button;Landroid/widget/Button;Ljava/lang/String;Landroid/widget/TextView;Landroid/app/AlertDialog;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$0:Landroid/widget/Button;

    iput-object p2, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$1:Landroid/widget/Button;

    iput-object p3, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$2:Ljava/lang/String;

    iput-object p4, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$3:Landroid/widget/TextView;

    iput-object p5, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$4:Landroid/app/AlertDialog;

    iput p6, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$5:I

    iput-object p7, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$6:Ljava/lang/String;

    iput-object p8, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$7:Ljava/lang/String;

    iput-object p9, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$8:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 9

    .line 0
    iget-object v0, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$0:Landroid/widget/Button;

    iget-object v1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$1:Landroid/widget/Button;

    iget-object v2, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$2:Ljava/lang/String;

    iget-object v3, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$3:Landroid/widget/TextView;

    iget-object v4, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$4:Landroid/app/AlertDialog;

    iget v5, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$5:I

    iget-object v6, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$6:Ljava/lang/String;

    iget-object v7, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$7:Ljava/lang/String;

    iget-object v8, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;->f$8:Ljava/lang/String;

    invoke-static/range {v0 .. v8}, Lorg/cocos2dx/lua/AppActivity;->lambda$showAccountLoginDialog$5(Landroid/widget/Button;Landroid/widget/Button;Ljava/lang/String;Landroid/widget/TextView;Landroid/app/AlertDialog;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method
