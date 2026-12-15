.class public final synthetic Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/view/View$OnClickListener;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lorg/cocos2dx/lua/AppActivity;"
    method = "lambda$showAccountLoginDialog$6"
    proto = "(Ljava/lang/String;Landroid/app/Activity;Landroid/widget/TextView;Landroid/view/View;)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Ljava/lang/String;

.field public final synthetic f$1:Landroid/app/Activity;

.field public final synthetic f$2:Landroid/widget/TextView;


# direct methods
.method public synthetic constructor <init>(Ljava/lang/String;Landroid/app/Activity;Landroid/widget/TextView;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;->f$0:Ljava/lang/String;

    iput-object p2, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;->f$1:Landroid/app/Activity;

    iput-object p3, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;->f$2:Landroid/widget/TextView;

    return-void
.end method


# virtual methods
.method public final onClick(Landroid/view/View;)V
    .locals 3

    .line 0
    iget-object v0, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;->f$0:Ljava/lang/String;

    iget-object v1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;->f$1:Landroid/app/Activity;

    iget-object v2, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;->f$2:Landroid/widget/TextView;

    invoke-static {v0, v1, v2, p1}, Lorg/cocos2dx/lua/AppActivity;->lambda$showAccountLoginDialog$6(Ljava/lang/String;Landroid/app/Activity;Landroid/widget/TextView;Landroid/view/View;)V

    return-void
.end method
