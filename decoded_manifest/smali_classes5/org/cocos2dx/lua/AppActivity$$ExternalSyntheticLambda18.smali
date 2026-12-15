.class public final synthetic Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lorg/cocos2dx/lua/AppActivity;"
    method = "lambda$showAccountLoginDialog$4"
    proto = "(Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;Landroid/widget/Button;Landroid/widget/Button;Landroid/widget/TextView;Landroid/app/AlertDialog;I)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Ljava/lang/String;

.field public final synthetic f$1:Z

.field public final synthetic f$2:Ljava/lang/String;

.field public final synthetic f$3:Ljava/lang/String;

.field public final synthetic f$4:Landroid/widget/Button;

.field public final synthetic f$5:Landroid/widget/Button;

.field public final synthetic f$6:Landroid/widget/TextView;

.field public final synthetic f$7:Landroid/app/AlertDialog;

.field public final synthetic f$8:I


# direct methods
.method public synthetic constructor <init>(Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;Landroid/widget/Button;Landroid/widget/Button;Landroid/widget/TextView;Landroid/app/AlertDialog;I)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$0:Ljava/lang/String;

    iput-boolean p2, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$1:Z

    iput-object p3, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$2:Ljava/lang/String;

    iput-object p4, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$3:Ljava/lang/String;

    iput-object p5, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$4:Landroid/widget/Button;

    iput-object p6, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$5:Landroid/widget/Button;

    iput-object p7, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$6:Landroid/widget/TextView;

    iput-object p8, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$7:Landroid/app/AlertDialog;

    iput p9, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$8:I

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 9

    .line 0
    iget-object v0, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$0:Ljava/lang/String;

    iget-boolean v1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$1:Z

    iget-object v2, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$2:Ljava/lang/String;

    iget-object v3, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$3:Ljava/lang/String;

    iget-object v4, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$4:Landroid/widget/Button;

    iget-object v5, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$5:Landroid/widget/Button;

    iget-object v6, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$6:Landroid/widget/TextView;

    iget-object v7, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$7:Landroid/app/AlertDialog;

    iget v8, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;->f$8:I

    invoke-static/range {v0 .. v8}, Lorg/cocos2dx/lua/AppActivity;->lambda$showAccountLoginDialog$4(Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;Landroid/widget/Button;Landroid/widget/Button;Landroid/widget/TextView;Landroid/app/AlertDialog;I)V

    return-void
.end method
