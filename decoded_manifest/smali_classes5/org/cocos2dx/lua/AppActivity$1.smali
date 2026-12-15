.class Lorg/cocos2dx/lua/AppActivity$1;
.super Ljava/lang/Object;
.source "AppActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lorg/cocos2dx/lua/AppActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .locals 0

    .line 67
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 70
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$sfgetsIsRecording()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 71
    :cond_0
    const/4 v0, 0x5

    .line 72
    .local v0, "vol":I
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$sfgetsRecorder()Landroid/media/MediaRecorder;

    move-result-object v1

    const/4 v2, 0x1

    if-eqz v1, :cond_1

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$sfgetsUsingFallbackSilent()Z

    move-result v1

    if-nez v1, :cond_1

    .line 74
    :try_start_0
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$sfgetsRecorder()Landroid/media/MediaRecorder;

    move-result-object v1

    invoke-virtual {v1}, Landroid/media/MediaRecorder;->getMaxAmplitude()I

    move-result v1

    .line 75
    .local v1, "amp":I
    div-int/lit16 v3, v1, 0x3e8

    add-int/lit8 v3, v3, 0x2

    const/16 v4, 0x1e

    invoke-static {v4, v3}, Ljava/lang/Math;->min(II)I

    move-result v3

    invoke-static {v2, v3}, Ljava/lang/Math;->max(II)I

    move-result v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    move v0, v3

    .line 78
    .end local v1    # "amp":I
    goto :goto_0

    .line 76
    :catch_0
    move-exception v1

    .line 77
    .local v1, "ignored":Ljava/lang/Exception;
    const/4 v0, 0x3

    .line 80
    .end local v1    # "ignored":Ljava/lang/Exception;
    :cond_1
    :goto_0
    invoke-static {v2}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$sfputsSentVolume(Z)V

    .line 82
    :try_start_1
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    .line 83
    .local v1, "msg":Lorg/json/JSONObject;
    const-string v2, "volume"

    invoke-virtual {v1, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 84
    const/16 v2, 0xfa0

    invoke-static {v2, v1}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$smemitSpeechEvent(ILorg/json/JSONObject;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 86
    .end local v1    # "msg":Lorg/json/JSONObject;
    goto :goto_1

    .line 85
    :catch_1
    move-exception v1

    .line 87
    :goto_1
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$sfgetsIsRecording()Z

    move-result v1

    if-eqz v1, :cond_2

    .line 88
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->-$$Nest$sfgetsMainHandler()Landroid/os/Handler;

    move-result-object v1

    const-wide/16 v2, 0x96

    invoke-virtual {v1, p0, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 90
    :cond_2
    return-void
.end method
