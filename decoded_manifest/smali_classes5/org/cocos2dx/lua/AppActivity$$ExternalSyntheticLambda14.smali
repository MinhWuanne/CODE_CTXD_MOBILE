.class public final synthetic Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda14;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/widget/CompoundButton$OnCheckedChangeListener;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lorg/cocos2dx/lua/AppActivity;"
    method = "lambda$showAccountLoginDialog$1"
    proto = "(Landroid/widget/EditText;Landroid/widget/CompoundButton;Z)V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Landroid/widget/EditText;


# direct methods
.method public synthetic constructor <init>(Landroid/widget/EditText;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda14;->f$0:Landroid/widget/EditText;

    return-void
.end method


# virtual methods
.method public final onCheckedChanged(Landroid/widget/CompoundButton;Z)V
    .locals 1

    .line 0
    iget-object v0, p0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda14;->f$0:Landroid/widget/EditText;

    invoke-static {v0, p1, p2}, Lorg/cocos2dx/lua/AppActivity;->lambda$showAccountLoginDialog$1(Landroid/widget/EditText;Landroid/widget/CompoundButton;Z)V

    return-void
.end method
