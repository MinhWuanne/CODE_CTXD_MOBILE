.class public Lorg/cocos2dx/lua/AppActivity;
.super Ljava/lang/Object;
.source "AppActivity.java"


# static fields
.field private static final REQ_RECORD_AUDIO:I = 0xfa1

.field private static final TAG:Ljava/lang/String; = "QQSGVoice"

.field private static sCurrentRecordFile:Ljava/io/File;

.field private static sCurrentVoiceId:Ljava/lang/String;

.field private static final sIoExec:Ljava/util/concurrent/ExecutorService;

.field private static sIsRecording:Z

.field private static final sMainHandler:Landroid/os/Handler;

.field private static sPlayer:Landroid/media/MediaPlayer;

.field private static sRecordStartMs:J

.field private static sRecorder:Landroid/media/MediaRecorder;

.field private static sSentVolume:Z

.field private static volatile sSpeechCallbackId:I

.field private static sUsingFallbackSilent:Z

.field private static volatile sVoiceServerUrl:Ljava/lang/String;

.field private static final sVolumeTicker:Ljava/lang/Runnable;


# direct methods
.method public static synthetic $r8$lambda$9wo27-1SCi6dPYKZFnrRpRHwGk4()V
    .locals 0

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->finishRecordingInternal()V

    return-void
.end method

.method public static synthetic $r8$lambda$_iTSaDvD0tKh_bHVSYsBe4xNrZY()V
    .locals 0

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->cleanChatDirInternal()V

    return-void
.end method

.method public static synthetic $r8$lambda$exJBk2cuL2Br-GTy7C2rBfX5vOA()V
    .locals 0

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->stopPlaybackInternal()V

    return-void
.end method

.method static bridge synthetic -$$Nest$sfgetsIsRecording()Z
    .locals 1

    sget-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sIsRecording:Z

    return v0
.end method

.method static bridge synthetic -$$Nest$sfgetsMainHandler()Landroid/os/Handler;
    .locals 1

    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetsRecorder()Landroid/media/MediaRecorder;
    .locals 1

    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetsUsingFallbackSilent()Z
    .locals 1

    sget-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sUsingFallbackSilent:Z

    return v0
.end method

.method static bridge synthetic -$$Nest$sfputsSentVolume(Z)V
    .locals 0

    sput-boolean p0, Lorg/cocos2dx/lua/AppActivity;->sSentVolume:Z

    return-void
.end method

.method static bridge synthetic -$$Nest$smemitSpeechEvent(ILorg/json/JSONObject;)V
    .locals 0

    invoke-static {p0, p1}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V

    return-void
.end method

.method static constructor <clinit>()V
    .locals 3

    .line 52
    const/4 v0, 0x0

    sput v0, Lorg/cocos2dx/lua/AppActivity;->sSpeechCallbackId:I

    .line 53
    const-string v1, "http://192.168.1.104:8088/voice"

    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sVoiceServerUrl:Ljava/lang/String;

    .line 55
    new-instance v1, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v2

    invoke-direct {v1, v2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    .line 56
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v1

    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sIoExec:Ljava/util/concurrent/ExecutorService;

    .line 58
    const/4 v1, 0x0

    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    .line 59
    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sPlayer:Landroid/media/MediaPlayer;

    .line 60
    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sCurrentVoiceId:Ljava/lang/String;

    .line 61
    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sCurrentRecordFile:Ljava/io/File;

    .line 62
    const-wide/16 v1, 0x0

    sput-wide v1, Lorg/cocos2dx/lua/AppActivity;->sRecordStartMs:J

    .line 63
    sput-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sIsRecording:Z

    .line 64
    sput-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sSentVolume:Z

    .line 65
    sput-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sUsingFallbackSilent:Z

    .line 67
    new-instance v0, Lorg/cocos2dx/lua/AppActivity$1;

    invoke-direct {v0}, Lorg/cocos2dx/lua/AppActivity$1;-><init>()V

    sput-object v0, Lorg/cocos2dx/lua/AppActivity;->sVolumeTicker:Ljava/lang/Runnable;

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 46
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static callSpeakingFunction(Ljava/lang/String;Ljava/lang/String;)V
    .locals 5
    .param p0, "func"    # Ljava/lang/String;
    .param p1, "var"    # Ljava/lang/String;

    .line 121
    if-nez p0, :cond_0

    return-void

    .line 122
    :cond_0
    if-nez p1, :cond_1

    const-string v0, ""

    goto :goto_0

    :cond_1
    move-object v0, p1

    .line 123
    .local v0, "arg":Ljava/lang/String;
    :goto_0
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "callSpeakingFunction func="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " var="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v2, "QQSGVoice"

    invoke-static {v2, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 124
    invoke-virtual {p0}, Ljava/lang/String;->hashCode()I

    move-result v1

    const/4 v3, 0x1

    const/4 v4, 0x0

    sparse-switch v1, :sswitch_data_0

    :cond_2
    goto/16 :goto_1

    :sswitch_0
    const-string v1, "playRecordedFile"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/16 v1, 0x8

    goto/16 :goto_2

    :sswitch_1
    const-string v1, "registerListener"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x1

    goto :goto_2

    :sswitch_2
    const-string v1, "stopPlayFile"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/16 v1, 0x9

    goto :goto_2

    :sswitch_3
    const-string v1, "downloadObject"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x7

    goto :goto_2

    :sswitch_4
    const-string v1, "speakingStop"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x4

    goto :goto_2

    :sswitch_5
    const-string v1, "cleanObjects"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/16 v1, 0xa

    goto :goto_2

    :sswitch_6
    const-string v1, "deregisterListener"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x2

    goto :goto_2

    :sswitch_7
    const-string v1, "speakingStart"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x3

    goto :goto_2

    :sswitch_8
    const-string v1, "setVoiceServerUrl"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x0

    goto :goto_2

    :sswitch_9
    const-string v1, "uploadObject"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x6

    goto :goto_2

    :sswitch_a
    const-string v1, "speakingCancel"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    const/4 v1, 0x5

    goto :goto_2

    :goto_1
    const/4 v1, -0x1

    :goto_2
    packed-switch v1, :pswitch_data_0

    .line 161
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Unhandled speaking function: "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v2, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    goto/16 :goto_4

    .line 158
    :pswitch_0
    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sIoExec:Ljava/util/concurrent/ExecutorService;

    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda13;

    invoke-direct {v2}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda13;-><init>()V

    invoke-interface {v1, v2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 159
    goto :goto_4

    .line 155
    :pswitch_1
    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda12;

    invoke-direct {v2}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda12;-><init>()V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 156
    goto :goto_4

    .line 152
    :pswitch_2
    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda11;

    invoke-direct {v2, v0}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda11;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 153
    goto :goto_4

    .line 149
    :pswitch_3
    invoke-static {v0}, Lorg/cocos2dx/lua/AppActivity;->downloadObjectInternal(Ljava/lang/String;)V

    .line 150
    goto :goto_4

    .line 146
    :pswitch_4
    invoke-static {v0}, Lorg/cocos2dx/lua/AppActivity;->uploadObjectInternal(Ljava/lang/String;)V

    .line 147
    goto :goto_4

    .line 140
    :pswitch_5
    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda10;

    invoke-direct {v2}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda10;-><init>()V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 144
    goto :goto_4

    .line 137
    :pswitch_6
    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda9;

    invoke-direct {v2}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda9;-><init>()V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 138
    goto :goto_4

    .line 134
    :pswitch_7
    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda8;

    invoke-direct {v2, v0}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda8;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 135
    goto :goto_4

    .line 132
    :pswitch_8
    goto :goto_4

    .line 126
    :pswitch_9
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_4

    .line 127
    const-string v1, "/"

    invoke-virtual {v0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    sub-int/2addr v1, v3

    invoke-virtual {v0, v4, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    goto :goto_3

    :cond_3
    move-object v1, v0

    :goto_3
    sput-object v1, Lorg/cocos2dx/lua/AppActivity;->sVoiceServerUrl:Ljava/lang/String;

    .line 164
    :cond_4
    :goto_4
    return-void

    nop

    :sswitch_data_0
    .sparse-switch
        -0x6e479296 -> :sswitch_a
        -0x6c72a760 -> :sswitch_9
        -0x397220e4 -> :sswitch_8
        -0x2bef188e -> :sswitch_7
        -0x21871108 -> :sswitch_6
        -0x3dc4d75 -> :sswitch_5
        0x6d742f2 -> :sswitch_4
        0x1e99d1e7 -> :sswitch_3
        0x2a0684f2 -> :sswitch_2
        0x42780477 -> :sswitch_1
        0x7ebeeba0 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_9
        :pswitch_8
        :pswitch_8
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private static cleanChatDirInternal()V
    .locals 5

    .line 499
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->getChatDir()Ljava/io/File;

    move-result-object v0

    .line 500
    .local v0, "dir":Ljava/io/File;
    invoke-virtual {v0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v1

    .line 501
    .local v1, "files":[Ljava/io/File;
    if-eqz v1, :cond_0

    .line 502
    array-length v2, v1

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_0

    aget-object v4, v1, v3

    .line 504
    .local v4, "f":Ljava/io/File;
    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    .line 502
    .end local v4    # "f":Ljava/io/File;
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 507
    :cond_0
    return-void
.end method

.method private static downloadObjectInternal(Ljava/lang/String;)V
    .locals 4
    .param p0, "remoteUrl"    # Ljava/lang/String;

    .line 404
    invoke-static {p0}, Lorg/cocos2dx/lua/AppActivity;->extractVoiceId(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 405
    .local v0, "voiceId":Ljava/lang/String;
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ".mp3"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 406
    .local v1, "fileName":Ljava/lang/String;
    sget-object v2, Lorg/cocos2dx/lua/AppActivity;->sIoExec:Ljava/util/concurrent/ExecutorService;

    new-instance v3, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda5;

    invoke-direct {v3, v1, p0}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda5;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    invoke-interface {v2, v3}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 444
    return-void
.end method

.method private static emitSpeechEvent(ILorg/json/JSONObject;)V
    .locals 4
    .param p0, "action"    # I
    .param p1, "msg"    # Lorg/json/JSONObject;

    .line 167
    sget v0, Lorg/cocos2dx/lua/AppActivity;->sSpeechCallbackId:I

    .line 168
    .local v0, "cb":I
    if-gtz v0, :cond_0

    return-void

    .line 170
    :cond_0
    :try_start_0
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    .line 171
    .local v1, "root":Lorg/json/JSONObject;
    const-string v2, "action"

    invoke-virtual {v1, v2, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 172
    const-string v2, "msg"

    if-eqz p1, :cond_1

    move-object v3, p1

    goto :goto_0

    :cond_1
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    :goto_0
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 173
    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v0, v2}, Lorg/cocos2dx/lua/AppActivity;->nativeOnLuaCallback(ILjava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 176
    .end local v1    # "root":Lorg/json/JSONObject;
    goto :goto_1

    .line 174
    :catch_0
    move-exception v1

    .line 175
    .local v1, "e":Ljava/lang/Exception;
    const-string v2, "QQSGVoice"

    const-string v3, "emitSpeechEvent error"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 177
    .end local v1    # "e":Ljava/lang/Exception;
    :goto_1
    return-void
.end method

.method private static extractVoiceId(Ljava/lang/String;)Ljava/lang/String;
    .locals 6
    .param p0, "pathOrUrl"    # Ljava/lang/String;

    .line 191
    const-string v0, ""

    if-nez p0, :cond_0

    return-object v0

    .line 192
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 193
    .local v1, "s":Ljava/lang/String;
    const/16 v2, 0x2f

    invoke-virtual {v1, v2}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v2

    .line 194
    .local v2, "slash":I
    if-ltz v2, :cond_1

    add-int/lit8 v3, v2, 0x1

    invoke-virtual {v1, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v1

    .line 195
    :cond_1
    const/16 v3, 0x3f

    invoke-virtual {v1, v3}, Ljava/lang/String;->indexOf(I)I

    move-result v3

    .line 196
    .local v3, "q":I
    const/4 v4, 0x0

    if-ltz v3, :cond_2

    invoke-virtual {v1, v4, v3}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    .line 197
    :cond_2
    const-string v5, ".wav"

    invoke-virtual {v1, v5}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_3

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v5

    add-int/lit8 v5, v5, -0x4

    invoke-virtual {v1, v4, v5}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    .line 198
    :cond_3
    const-string v5, ".mp3"

    invoke-virtual {v1, v5}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_4

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v5

    add-int/lit8 v5, v5, -0x4

    invoke-virtual {v1, v4, v5}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    .line 199
    :cond_4
    const/16 v5, 0x23

    invoke-virtual {v1, v5}, Ljava/lang/String;->indexOf(I)I

    move-result v5

    .line 200
    .local v5, "hash":I
    if-ltz v5, :cond_5

    invoke-virtual {v1, v4, v5}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    .line 201
    :cond_5
    const-string v4, "[^A-Za-z0-9_\\-]"

    invoke-virtual {v1, v4, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method private static finishRecordingInternal()V
    .locals 11

    .line 259
    sget-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sIsRecording:Z

    if-nez v0, :cond_0

    return-void

    .line 260
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    sget-wide v2, Lorg/cocos2dx/lua/AppActivity;->sRecordStartMs:J

    sub-long/2addr v0, v2

    const-wide/16 v2, 0x1f4

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    .line 261
    .local v0, "elapsedMs":J
    long-to-double v2, v0

    const-wide v4, 0x408f400000000000L    # 1000.0

    div-double/2addr v2, v4

    invoke-static {v2, v3}, Ljava/lang/Math;->round(D)J

    move-result-wide v2

    long-to-int v3, v2

    const/4 v2, 0x1

    invoke-static {v2, v3}, Ljava/lang/Math;->max(II)I

    move-result v3

    .line 262
    .local v3, "seconds":I
    sget-object v4, Lorg/cocos2dx/lua/AppActivity;->sCurrentRecordFile:Ljava/io/File;

    .line 263
    .local v4, "outFile":Ljava/io/File;
    sget-boolean v5, Lorg/cocos2dx/lua/AppActivity;->sUsingFallbackSilent:Z

    .line 264
    .local v5, "needFallback":Z
    const/4 v6, 0x0

    invoke-static {v6}, Lorg/cocos2dx/lua/AppActivity;->stopRecordingInternal(Z)V

    .line 266
    if-eqz v4, :cond_2

    if-nez v5, :cond_1

    invoke-virtual {v4}, Ljava/io/File;->exists()Z

    move-result v6

    if-eqz v6, :cond_1

    invoke-virtual {v4}, Ljava/io/File;->length()J

    move-result-wide v6

    const-wide/16 v8, 0x40

    cmp-long v10, v6, v8

    if-gez v10, :cond_2

    .line 267
    :cond_1
    const/4 v6, 0x5

    invoke-static {v3, v6}, Ljava/lang/Math;->min(II)I

    move-result v6

    invoke-static {v4, v6}, Lorg/cocos2dx/lua/AppActivity;->writeSilentWavFile(Ljava/io/File;I)V

    .line 270
    :cond_2
    sget-boolean v6, Lorg/cocos2dx/lua/AppActivity;->sSentVolume:Z

    if-nez v6, :cond_3

    .line 272
    :try_start_0
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    .line 273
    .local v6, "v":Lorg/json/JSONObject;
    const-string v7, "volume"

    const/16 v8, 0xa

    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 274
    const/16 v7, 0xfa0

    invoke-static {v7, v6}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 276
    .end local v6    # "v":Lorg/json/JSONObject;
    goto :goto_0

    .line 275
    :catch_0
    move-exception v6

    .line 280
    :cond_3
    :goto_0
    :try_start_1
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    .line 281
    .local v6, "endMsg":Lorg/json/JSONObject;
    const-string v7, "time"

    invoke-virtual {v6, v7, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 282
    const/16 v7, 0xfa2

    invoke-static {v7, v6}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 284
    .end local v6    # "endMsg":Lorg/json/JSONObject;
    goto :goto_1

    .line 283
    :catch_1
    move-exception v6

    .line 287
    :goto_1
    :try_start_2
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    .line 288
    .local v6, "resMsg":Lorg/json/JSONObject;
    const-string v7, "text"

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "[Tho\u1ea1i "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, "s]"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 289
    const-string v7, "isLast"

    invoke-virtual {v6, v7, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 290
    const/16 v2, 0xfa3

    invoke-static {v2, v6}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_2

    .line 292
    .end local v6    # "resMsg":Lorg/json/JSONObject;
    goto :goto_2

    .line 291
    :catch_2
    move-exception v2

    .line 293
    :goto_2
    return-void
.end method

.method private static getChatDir()Ljava/io/File;
    .locals 4

    .line 180
    invoke-static {}, Ldev/axmol/app/AppActivity;->getAppContext()Landroid/content/Context;

    move-result-object v0

    .line 181
    .local v0, "ctx":Landroid/content/Context;
    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v1

    goto :goto_0

    :cond_0
    new-instance v1, Ljava/io/File;

    const-string v2, "/data/local/tmp"

    invoke-direct {v1, v2}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 182
    .local v1, "base":Ljava/io/File;
    :goto_0
    new-instance v2, Ljava/io/File;

    const-string v3, "Chat"

    invoke-direct {v2, v1, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 183
    .local v2, "dir":Ljava/io/File;
    invoke-virtual {v2}, Ljava/io/File;->exists()Z

    move-result v3

    if-nez v3, :cond_1

    .line 185
    invoke-virtual {v2}, Ljava/io/File;->mkdirs()Z

    .line 187
    :cond_1
    return-object v2
.end method

.method public static getManifestValue(Ljava/lang/String;I)Ljava/lang/String;
    .locals 5
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "luaCallbackId"    # I

    .line 94
    invoke-static {}, Ldev/axmol/app/AppActivity;->getAppContext()Landroid/content/Context;

    move-result-object v0

    .line 95
    .local v0, "ctx":Landroid/content/Context;
    const-string v1, "null"

    if-nez v0, :cond_0

    return-object v1

    .line 97
    :cond_0
    :try_start_0
    invoke-virtual {v0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v2

    .line 98
    invoke-virtual {v0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v3

    const/16 v4, 0x80

    invoke-virtual {v2, v3, v4}, Landroid/content/pm/PackageManager;->getApplicationInfo(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;

    move-result-object v2

    .line 99
    .local v2, "ai":Landroid/content/pm/ApplicationInfo;
    iget-object v3, v2, Landroid/content/pm/ApplicationInfo;->metaData:Landroid/os/Bundle;

    if-eqz v3, :cond_2

    iget-object v3, v2, Landroid/content/pm/ApplicationInfo;->metaData:Landroid/os/Bundle;

    invoke-virtual {v3, p0}, Landroid/os/Bundle;->containsKey(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_2

    .line 100
    iget-object v3, v2, Landroid/content/pm/ApplicationInfo;->metaData:Landroid/os/Bundle;

    invoke-virtual {v3, p0}, Landroid/os/Bundle;->get(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    .line 101
    .local v3, "val":Ljava/lang/Object;
    if-eqz v3, :cond_1

    invoke-static {v3}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :cond_1
    return-object v1

    .line 104
    .end local v2    # "ai":Landroid/content/pm/ApplicationInfo;
    .end local v3    # "val":Ljava/lang/Object;
    :cond_2
    goto :goto_0

    .line 103
    :catch_0
    move-exception v2

    .line 105
    :goto_0
    return-object v1
.end method

.method static synthetic lambda$callSpeakingFunction$0(Ljava/lang/String;)V
    .locals 0
    .param p0, "arg"    # Ljava/lang/String;

    .line 134
    invoke-static {p0}, Lorg/cocos2dx/lua/AppActivity;->startRecordingInternal(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic lambda$callSpeakingFunction$1()V
    .locals 2

    .line 141
    const/4 v0, 0x1

    invoke-static {v0}, Lorg/cocos2dx/lua/AppActivity;->stopRecordingInternal(Z)V

    .line 142
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/16 v1, 0xfa8

    invoke-static {v1, v0}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V

    .line 143
    return-void
.end method

.method static synthetic lambda$callSpeakingFunction$2(Ljava/lang/String;)V
    .locals 0
    .param p0, "arg"    # Ljava/lang/String;

    .line 152
    invoke-static {p0}, Lorg/cocos2dx/lua/AppActivity;->playRecordedFileInternal(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic lambda$downloadObjectInternal$0(Ljava/lang/String;Ljava/lang/String;)V
    .locals 10
    .param p0, "fileName"    # Ljava/lang/String;
    .param p1, "remoteUrl"    # Ljava/lang/String;

    .line 407
    new-instance v0, Ljava/io/File;

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->getChatDir()Ljava/io/File;

    move-result-object v1

    invoke-direct {v0, v1, p0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 408
    .local v0, "localFile":Ljava/io/File;
    const/4 v1, 0x0

    .line 409
    .local v1, "code":I
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v2

    const-wide/16 v4, 0x0

    cmp-long v6, v2, v4

    if-nez v6, :cond_6

    .line 411
    :cond_0
    if-eqz p1, :cond_1

    :try_start_0
    const-string v2, "http"

    invoke-virtual {p1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 412
    move-object v2, p1

    goto :goto_0

    .line 413
    :cond_1
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v3, Lorg/cocos2dx/lua/AppActivity;->sVoiceServerUrl:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "/files/"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "UTF-8"

    invoke-static {p0, v3}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    :goto_0
    nop

    .line 414
    .local v2, "urlStr":Ljava/lang/String;
    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, v2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v3

    check-cast v3, Ljava/net/HttpURLConnection;

    .line 415
    .local v3, "conn":Ljava/net/HttpURLConnection;
    const/16 v4, 0xfa0

    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 416
    const/16 v4, 0x1770

    invoke-virtual {v3, v4}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 417
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v4

    .line 418
    .local v4, "httpCode":I
    const/16 v5, 0xc8

    if-ne v4, v5, :cond_5

    .line 419
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v5
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 420
    .local v5, "is":Ljava/io/InputStream;
    :try_start_1
    new-instance v6, Ljava/io/FileOutputStream;

    invoke-direct {v6, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 421
    .local v6, "fos":Ljava/io/FileOutputStream;
    const/16 v7, 0x1000

    :try_start_2
    new-array v7, v7, [B

    .line 423
    .local v7, "buf":[B
    :goto_1
    invoke-virtual {v5, v7}, Ljava/io/InputStream;->read([B)I

    move-result v8

    move v9, v8

    .local v9, "n":I
    if-lez v8, :cond_2

    .line 424
    const/4 v8, 0x0

    invoke-virtual {v6, v7, v8, v9}, Ljava/io/FileOutputStream;->write([BII)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 426
    .end local v7    # "buf":[B
    .end local v9    # "n":I
    :cond_2
    :try_start_3
    invoke-virtual {v6}, Ljava/io/FileOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .end local v6    # "fos":Ljava/io/FileOutputStream;
    if-eqz v5, :cond_3

    :try_start_4
    invoke-virtual {v5}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 419
    .end local v5    # "is":Ljava/io/InputStream;
    :cond_3
    goto :goto_4

    .restart local v5    # "is":Ljava/io/InputStream;
    .restart local v6    # "fos":Ljava/io/FileOutputStream;
    :catchall_0
    move-exception v7

    :try_start_5
    invoke-virtual {v6}, Ljava/io/FileOutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v8

    :try_start_6
    invoke-virtual {v7, v8}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    .end local v0    # "localFile":Ljava/io/File;
    .end local v1    # "code":I
    .end local v2    # "urlStr":Ljava/lang/String;
    .end local v3    # "conn":Ljava/net/HttpURLConnection;
    .end local v4    # "httpCode":I
    .end local v5    # "is":Ljava/io/InputStream;
    .end local p0    # "fileName":Ljava/lang/String;
    .end local p1    # "remoteUrl":Ljava/lang/String;
    :goto_2
    throw v7
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .end local v6    # "fos":Ljava/io/FileOutputStream;
    .restart local v0    # "localFile":Ljava/io/File;
    .restart local v1    # "code":I
    .restart local v2    # "urlStr":Ljava/lang/String;
    .restart local v3    # "conn":Ljava/net/HttpURLConnection;
    .restart local v4    # "httpCode":I
    .restart local v5    # "is":Ljava/io/InputStream;
    .restart local p0    # "fileName":Ljava/lang/String;
    .restart local p1    # "remoteUrl":Ljava/lang/String;
    :catchall_2
    move-exception v6

    if-eqz v5, :cond_4

    :try_start_7
    invoke-virtual {v5}, Ljava/io/InputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception v7

    :try_start_8
    invoke-virtual {v6, v7}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    .end local v0    # "localFile":Ljava/io/File;
    .end local v1    # "code":I
    .end local p0    # "fileName":Ljava/lang/String;
    .end local p1    # "remoteUrl":Ljava/lang/String;
    :cond_4
    :goto_3
    throw v6

    .line 428
    .end local v5    # "is":Ljava/io/InputStream;
    .restart local v0    # "localFile":Ljava/io/File;
    .restart local v1    # "code":I
    .restart local p0    # "fileName":Ljava/lang/String;
    .restart local p1    # "remoteUrl":Ljava/lang/String;
    :cond_5
    const/4 v1, -0x1

    .line 430
    :goto_4
    invoke-virtual {v3}, Ljava/net/HttpURLConnection;->disconnect()V
    :try_end_8
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_8} :catch_0

    .line 434
    .end local v2    # "urlStr":Ljava/lang/String;
    .end local v3    # "conn":Ljava/net/HttpURLConnection;
    .end local v4    # "httpCode":I
    goto :goto_5

    .line 431
    :catch_0
    move-exception v2

    .line 432
    .local v2, "e":Ljava/lang/Exception;
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Voice download failed: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v2}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "QQSGVoice"

    invoke-static {v4, v3}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 433
    const/4 v1, -0x1

    .line 437
    .end local v2    # "e":Ljava/lang/Exception;
    :cond_6
    :goto_5
    :try_start_9
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    .line 438
    .local v2, "msg":Lorg/json/JSONObject;
    const-string v3, "code"

    invoke-virtual {v2, v3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 439
    const-string v3, "name"

    invoke-virtual {v2, v3, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 440
    const/16 v3, 0xfa6

    invoke-static {v3, v2}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V
    :try_end_9
    .catch Ljava/lang/Exception; {:try_start_9 .. :try_end_9} :catch_1

    .line 442
    .end local v2    # "msg":Lorg/json/JSONObject;
    goto :goto_6

    .line 441
    :catch_1
    move-exception v2

    .line 443
    :goto_6
    return-void
.end method

.method static synthetic lambda$playRecordedFileInternal$0()V
    .locals 2

    .line 452
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/16 v1, 0xfa9

    invoke-static {v1, v0}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V

    return-void
.end method

.method static synthetic lambda$playRecordedFileInternal$1(Landroid/media/MediaPlayer;)V
    .locals 2
    .param p0, "player"    # Landroid/media/MediaPlayer;

    .line 465
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->stopPlaybackInternal()V

    .line 466
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/16 v1, 0xfa9

    invoke-static {v1, v0}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V

    .line 467
    return-void
.end method

.method static synthetic lambda$playRecordedFileInternal$2(Landroid/media/MediaPlayer;II)Z
    .locals 2
    .param p0, "player"    # Landroid/media/MediaPlayer;
    .param p1, "what"    # I
    .param p2, "extra"    # I

    .line 469
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "MediaPlayer error what="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " extra="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "QQSGVoice"

    invoke-static {v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 470
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->stopPlaybackInternal()V

    .line 471
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/16 v1, 0xfa9

    invoke-static {v1, v0}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V

    .line 472
    const/4 v0, 0x1

    return v0
.end method

.method static synthetic lambda$playRecordedFileInternal$3()V
    .locals 2

    .line 480
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const/16 v1, 0xfa9

    invoke-static {v1, v0}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V

    return-void
.end method

.method static synthetic lambda$showAccountLoginDialog$0(ILjava/lang/String;Ljava/lang/String;)V
    .locals 28
    .param p0, "callbackId"    # I
    .param p1, "defaultUser"    # Ljava/lang/String;
    .param p2, "baseUrl"    # Ljava/lang/String;

    .line 529
    move/from16 v8, p0

    invoke-static {}, Ldev/axmol/app/AppActivity;->getInstance()Ldev/axmol/app/AppActivity;

    move-result-object v9

    .line 530
    .local v9, "act":Landroid/app/Activity;
    if-eqz v9, :cond_3

    invoke-virtual {v9}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_0

    move-object/from16 v0, p2

    goto/16 :goto_0

    .line 534
    :cond_0
    invoke-virtual {v9}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;

    move-result-object v0

    iget v10, v0, Landroid/util/DisplayMetrics;->density:F

    .line 535
    .local v10, "dp":F
    const/high16 v0, 0x41900000    # 18.0f

    mul-float v1, v10, v0

    float-to-int v11, v1

    .line 537
    .local v11, "pad":I
    new-instance v1, Landroid/widget/LinearLayout;

    invoke-direct {v1, v9}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    move-object v12, v1

    .line 538
    .local v12, "root":Landroid/widget/LinearLayout;
    const/4 v1, 0x1

    invoke-virtual {v12, v1}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 539
    const/high16 v2, 0x41600000    # 14.0f

    mul-float v3, v10, v2

    float-to-int v3, v3

    invoke-virtual {v12, v11, v11, v11, v3}, Landroid/widget/LinearLayout;->setPadding(IIII)V

    .line 540
    new-instance v3, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v3}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    move-object v13, v3

    .line 541
    .local v13, "bg":Landroid/graphics/drawable/GradientDrawable;
    const-string v3, "#141923"

    invoke-static {v3}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v13, v3}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 542
    mul-float v2, v2, v10

    invoke-virtual {v13, v2}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 543
    const/high16 v2, 0x3fc00000    # 1.5f

    mul-float v2, v2, v10

    float-to-int v2, v2

    const-string v3, "#D4A24C"

    invoke-static {v3}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v13, v2, v3}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    .line 544
    invoke-virtual {v12, v13}, Landroid/widget/LinearLayout;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 546
    new-instance v2, Landroid/widget/TextView;

    invoke-direct {v2, v9}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    move-object v14, v2

    .line 547
    .local v14, "title":Landroid/widget/TextView;
    const-string v2, "\u0110\u0102NG NH\u1eacP T\u00c0I KHO\u1ea2N"

    invoke-virtual {v14, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 548
    const-string v2, "#F5C451"

    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v14, v2}, Landroid/widget/TextView;->setTextColor(I)V

    .line 549
    invoke-virtual {v14, v0}, Landroid/widget/TextView;->setTextSize(F)V

    .line 550
    const/16 v0, 0x11

    invoke-virtual {v14, v0}, Landroid/widget/TextView;->setGravity(I)V

    .line 551
    const/high16 v2, 0x40800000    # 4.0f

    mul-float v3, v10, v2

    float-to-int v3, v3

    const/4 v4, 0x0

    invoke-virtual {v14, v4, v4, v4, v3}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 552
    invoke-virtual {v12, v14}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 554
    new-instance v3, Landroid/widget/TextView;

    invoke-direct {v3, v9}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    move-object v15, v3

    .line 555
    .local v15, "sub":Landroid/widget/TextView;
    const-string v3, "D\u00f9ng chung t\u00e0i kho\u1ea3n Web Quy\u1ec1n Khuynh Tam Qu\u1ed1c"

    invoke-virtual {v15, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 556
    const-string v3, "#9BA7B4"

    invoke-static {v3}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v15, v3}, Landroid/widget/TextView;->setTextColor(I)V

    .line 557
    const/high16 v3, 0x41480000    # 12.5f

    invoke-virtual {v15, v3}, Landroid/widget/TextView;->setTextSize(F)V

    .line 558
    invoke-virtual {v15, v0}, Landroid/widget/TextView;->setGravity(I)V

    .line 559
    const/high16 v5, 0x41400000    # 12.0f

    mul-float v6, v10, v5

    float-to-int v6, v6

    invoke-virtual {v15, v4, v4, v4, v6}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 560
    invoke-virtual {v12, v15}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 562
    new-instance v6, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v6}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    .line 563
    .local v6, "inputBg":Landroid/graphics/drawable/GradientDrawable;
    const-string v7, "#0D1117"

    invoke-static {v7}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v7

    invoke-virtual {v6, v7}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 564
    const/high16 v7, 0x41000000    # 8.0f

    const/high16 v16, 0x40800000    # 4.0f

    mul-float v2, v10, v7

    invoke-virtual {v6, v2}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 565
    const/high16 v2, 0x3f800000    # 1.0f

    const/high16 v17, 0x41400000    # 12.0f

    mul-float v5, v10, v2

    float-to-int v5, v5

    const-string v18, "#30363D"

    const/high16 v19, 0x41000000    # 8.0f

    invoke-static/range {v18 .. v18}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v7

    invoke-virtual {v6, v5, v7}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    .line 567
    new-instance v5, Landroid/widget/EditText;

    invoke-direct {v5, v9}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    .line 568
    .local v5, "edtUser":Landroid/widget/EditText;
    const-string v7, "T\u00e0i kho\u1ea3n (VD: t\u00e0i kho\u1ea3n t\u1ea1o tr\u00ean Web)"

    invoke-virtual {v5, v7}, Landroid/widget/EditText;->setHint(Ljava/lang/CharSequence;)V

    .line 569
    const-string v7, "#6E7681"

    const/high16 v18, 0x3f800000    # 1.0f

    invoke-static {v7}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v5, v2}, Landroid/widget/EditText;->setHintTextColor(I)V

    .line 570
    const/4 v2, -0x1

    invoke-virtual {v5, v2}, Landroid/widget/EditText;->setTextColor(I)V

    .line 571
    invoke-virtual {v5, v1}, Landroid/widget/EditText;->setSingleLine(Z)V

    .line 572
    invoke-virtual {v6}, Landroid/graphics/drawable/GradientDrawable;->getConstantState()Landroid/graphics/drawable/Drawable$ConstantState;

    move-result-object v20

    invoke-virtual/range {v20 .. v20}, Landroid/graphics/drawable/Drawable$ConstantState;->newDrawable()Landroid/graphics/drawable/Drawable;

    move-result-object v20

    invoke-virtual/range {v20 .. v20}, Landroid/graphics/drawable/Drawable;->mutate()Landroid/graphics/drawable/Drawable;

    move-result-object v0

    invoke-virtual {v5, v0}, Landroid/widget/EditText;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 573
    mul-float v0, v10, v17

    float-to-int v0, v0

    const/high16 v20, 0x41200000    # 10.0f

    mul-float v4, v10, v20

    float-to-int v4, v4

    mul-float v3, v10, v17

    float-to-int v3, v3

    mul-float v1, v10, v20

    float-to-int v1, v1

    invoke-virtual {v5, v0, v4, v3, v1}, Landroid/widget/EditText;->setPadding(IIII)V

    .line 574
    if-eqz p1, :cond_1

    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_1

    .line 575
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v5, v0}, Landroid/widget/EditText;->setText(Ljava/lang/CharSequence;)V

    .line 576
    invoke-virtual {v5}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v0

    invoke-interface {v0}, Landroid/text/Editable;->length()I

    move-result v0

    invoke-virtual {v5, v0}, Landroid/widget/EditText;->setSelection(I)V

    .line 578
    :cond_1
    new-instance v0, Landroid/widget/LinearLayout$LayoutParams;

    const/4 v1, -0x2

    invoke-direct {v0, v2, v1}, Landroid/widget/LinearLayout$LayoutParams;-><init>(II)V

    .line 580
    .local v0, "lpInput":Landroid/widget/LinearLayout$LayoutParams;
    mul-float v1, v10, v20

    float-to-int v1, v1

    iput v1, v0, Landroid/widget/LinearLayout$LayoutParams;->bottomMargin:I

    .line 581
    invoke-virtual {v12, v5, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 583
    new-instance v3, Landroid/widget/EditText;

    invoke-direct {v3, v9}, Landroid/widget/EditText;-><init>(Landroid/content/Context;)V

    .line 584
    .local v3, "edtPass":Landroid/widget/EditText;
    const-string v1, "M\u1eadt kh\u1ea9u"

    invoke-virtual {v3, v1}, Landroid/widget/EditText;->setHint(Ljava/lang/CharSequence;)V

    .line 585
    invoke-static {v7}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v3, v1}, Landroid/widget/EditText;->setHintTextColor(I)V

    .line 586
    invoke-virtual {v3, v2}, Landroid/widget/EditText;->setTextColor(I)V

    .line 587
    const/4 v1, 0x1

    invoke-virtual {v3, v1}, Landroid/widget/EditText;->setSingleLine(Z)V

    .line 588
    const/16 v1, 0x81

    invoke-virtual {v3, v1}, Landroid/widget/EditText;->setInputType(I)V

    .line 589
    invoke-virtual {v6}, Landroid/graphics/drawable/GradientDrawable;->getConstantState()Landroid/graphics/drawable/Drawable$ConstantState;

    move-result-object v1

    invoke-virtual {v1}, Landroid/graphics/drawable/Drawable$ConstantState;->newDrawable()Landroid/graphics/drawable/Drawable;

    move-result-object v1

    invoke-virtual {v1}, Landroid/graphics/drawable/Drawable;->mutate()Landroid/graphics/drawable/Drawable;

    move-result-object v1

    invoke-virtual {v3, v1}, Landroid/widget/EditText;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 590
    mul-float v1, v10, v17

    float-to-int v1, v1

    mul-float v4, v10, v20

    float-to-int v4, v4

    mul-float v7, v10, v17

    float-to-int v7, v7

    mul-float v2, v10, v20

    float-to-int v2, v2

    invoke-virtual {v3, v1, v4, v7, v2}, Landroid/widget/EditText;->setPadding(IIII)V

    .line 591
    invoke-virtual {v12, v3, v0}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 593
    new-instance v1, Landroid/widget/CheckBox;

    invoke-direct {v1, v9}, Landroid/widget/CheckBox;-><init>(Landroid/content/Context;)V

    .line 594
    .local v1, "chkShow":Landroid/widget/CheckBox;
    const-string v2, "Hi\u1ec7n m\u1eadt kh\u1ea9u"

    invoke-virtual {v1, v2}, Landroid/widget/CheckBox;->setText(Ljava/lang/CharSequence;)V

    .line 595
    const-string v2, "#C9D1D9"

    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v1, v2}, Landroid/widget/CheckBox;->setTextColor(I)V

    .line 596
    const/high16 v2, 0x41500000    # 13.0f

    invoke-virtual {v1, v2}, Landroid/widget/CheckBox;->setTextSize(F)V

    .line 597
    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda14;

    invoke-direct {v2, v3}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda14;-><init>(Landroid/widget/EditText;)V

    invoke-virtual {v1, v2}, Landroid/widget/CheckBox;->setOnCheckedChangeListener(Landroid/widget/CompoundButton$OnCheckedChangeListener;)V

    .line 606
    invoke-virtual {v12, v1}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 608
    new-instance v4, Landroid/widget/TextView;

    invoke-direct {v4, v9}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    .line 609
    .local v4, "tvStatus":Landroid/widget/TextView;
    const-string v2, "#FF7B72"

    invoke-static {v2}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v2

    invoke-virtual {v4, v2}, Landroid/widget/TextView;->setTextColor(I)V

    .line 610
    const/high16 v2, 0x41480000    # 12.5f

    invoke-virtual {v4, v2}, Landroid/widget/TextView;->setTextSize(F)V

    .line 611
    mul-float v2, v10, v16

    float-to-int v2, v2

    mul-float v7, v10, v19

    float-to-int v7, v7

    move-object/from16 v20, v0

    const/4 v0, 0x0

    .end local v0    # "lpInput":Landroid/widget/LinearLayout$LayoutParams;
    .local v20, "lpInput":Landroid/widget/LinearLayout$LayoutParams;
    invoke-virtual {v4, v0, v2, v0, v7}, Landroid/widget/TextView;->setPadding(IIII)V

    .line 612
    const/16 v2, 0x8

    invoke-virtual {v4, v2}, Landroid/widget/TextView;->setVisibility(I)V

    .line 613
    invoke-virtual {v12, v4}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 615
    new-instance v2, Landroid/widget/LinearLayout;

    invoke-direct {v2, v9}, Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V

    .line 616
    .local v2, "btnRow":Landroid/widget/LinearLayout;
    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->setOrientation(I)V

    .line 617
    const/16 v0, 0x11

    invoke-virtual {v2, v0}, Landroid/widget/LinearLayout;->setGravity(I)V

    .line 619
    new-instance v0, Landroid/widget/Button;

    invoke-direct {v0, v9}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 620
    .local v0, "btnLogin":Landroid/widget/Button;
    const-string v7, "\u0110\u0103ng nh\u1eadp"

    invoke-virtual {v0, v7}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 621
    const-string v7, "#11161F"

    invoke-static {v7}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v7

    invoke-virtual {v0, v7}, Landroid/widget/Button;->setTextColor(I)V

    .line 622
    new-instance v7, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v7}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    .line 623
    .local v7, "goldBg":Landroid/graphics/drawable/GradientDrawable;
    const-string v21, "#E5B24C"

    move-object/from16 v23, v1

    .end local v1    # "chkShow":Landroid/widget/CheckBox;
    .local v23, "chkShow":Landroid/widget/CheckBox;
    invoke-static/range {v21 .. v21}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {v7, v1}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 624
    mul-float v1, v10, v19

    invoke-virtual {v7, v1}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 625
    invoke-virtual {v0, v7}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 627
    new-instance v1, Landroid/widget/Button;

    invoke-direct {v1, v9}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 628
    .local v1, "btnReg":Landroid/widget/Button;
    move-object/from16 v25, v3

    .end local v3    # "edtPass":Landroid/widget/EditText;
    .local v25, "edtPass":Landroid/widget/EditText;
    const-string v3, "\u0110\u0103ng k\u00fd nhanh"

    invoke-virtual {v1, v3}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 629
    const/4 v3, -0x1

    invoke-virtual {v1, v3}, Landroid/widget/Button;->setTextColor(I)V

    .line 630
    new-instance v3, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v3}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    .line 631
    .local v3, "blueBg":Landroid/graphics/drawable/GradientDrawable;
    const-string v17, "#2563EB"

    move-object/from16 v26, v4

    .end local v4    # "tvStatus":Landroid/widget/TextView;
    .local v26, "tvStatus":Landroid/widget/TextView;
    invoke-static/range {v17 .. v17}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v4

    invoke-virtual {v3, v4}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 632
    mul-float v4, v10, v19

    invoke-virtual {v3, v4}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 633
    invoke-virtual {v1, v3}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 635
    new-instance v4, Landroid/widget/Button;

    invoke-direct {v4, v9}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    .line 636
    .local v4, "btnWeb":Landroid/widget/Button;
    move-object/from16 v17, v3

    .end local v3    # "blueBg":Landroid/graphics/drawable/GradientDrawable;
    .local v17, "blueBg":Landroid/graphics/drawable/GradientDrawable;
    const-string v3, "M\u1edf Web"

    invoke-virtual {v4, v3}, Landroid/widget/Button;->setText(Ljava/lang/CharSequence;)V

    .line 637
    invoke-static/range {v21 .. v21}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v3

    invoke-virtual {v4, v3}, Landroid/widget/Button;->setTextColor(I)V

    .line 638
    new-instance v3, Landroid/graphics/drawable/GradientDrawable;

    invoke-direct {v3}, Landroid/graphics/drawable/GradientDrawable;-><init>()V

    .line 639
    .local v3, "darkBtnBg":Landroid/graphics/drawable/GradientDrawable;
    const-string v21, "#1F2937"

    move-object/from16 v27, v5

    .end local v5    # "edtUser":Landroid/widget/EditText;
    .local v27, "edtUser":Landroid/widget/EditText;
    invoke-static/range {v21 .. v21}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v5

    invoke-virtual {v3, v5}, Landroid/graphics/drawable/GradientDrawable;->setColor(I)V

    .line 640
    mul-float v5, v10, v19

    invoke-virtual {v3, v5}, Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V

    .line 641
    mul-float v5, v10, v18

    float-to-int v5, v5

    const-string v19, "#4B5563"

    move-object/from16 v21, v6

    .end local v6    # "inputBg":Landroid/graphics/drawable/GradientDrawable;
    .local v21, "inputBg":Landroid/graphics/drawable/GradientDrawable;
    invoke-static/range {v19 .. v19}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v6

    invoke-virtual {v3, v5, v6}, Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V

    .line 642
    invoke-virtual {v4, v3}, Landroid/widget/Button;->setBackground(Landroid/graphics/drawable/Drawable;)V

    .line 644
    new-instance v5, Landroid/widget/LinearLayout$LayoutParams;

    const/high16 v6, 0x42280000    # 42.0f

    mul-float v6, v6, v10

    float-to-int v6, v6

    move-object/from16 v19, v3

    move-object/from16 v18, v7

    const/high16 v3, 0x3f800000    # 1.0f

    const/4 v7, 0x0

    .end local v3    # "darkBtnBg":Landroid/graphics/drawable/GradientDrawable;
    .end local v7    # "goldBg":Landroid/graphics/drawable/GradientDrawable;
    .local v18, "goldBg":Landroid/graphics/drawable/GradientDrawable;
    .local v19, "darkBtnBg":Landroid/graphics/drawable/GradientDrawable;
    invoke-direct {v5, v7, v6, v3}, Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V

    move-object v3, v5

    .line 645
    .local v3, "lpBtn":Landroid/widget/LinearLayout$LayoutParams;
    mul-float v5, v10, v16

    float-to-int v5, v5

    mul-float v6, v10, v16

    float-to-int v6, v6

    invoke-virtual {v3, v5, v7, v6, v7}, Landroid/widget/LinearLayout$LayoutParams;->setMargins(IIII)V

    .line 646
    invoke-virtual {v2, v0, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 647
    invoke-virtual {v2, v1, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 648
    invoke-virtual {v2, v4, v3}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 649
    invoke-virtual {v12, v2}, Landroid/widget/LinearLayout;->addView(Landroid/view/View;)V

    .line 651
    new-instance v5, Landroid/app/AlertDialog$Builder;

    invoke-direct {v5, v9}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    .line 652
    invoke-virtual {v5, v12}, Landroid/app/AlertDialog$Builder;->setView(Landroid/view/View;)Landroid/app/AlertDialog$Builder;

    move-result-object v5

    .line 653
    const/4 v6, 0x1

    invoke-virtual {v5, v6}, Landroid/app/AlertDialog$Builder;->setCancelable(Z)Landroid/app/AlertDialog$Builder;

    move-result-object v5

    .line 654
    invoke-virtual {v5}, Landroid/app/AlertDialog$Builder;->create()Landroid/app/AlertDialog;

    move-result-object v7

    .line 655
    .local v7, "dialog":Landroid/app/AlertDialog;
    invoke-virtual {v7}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v5

    if-eqz v5, :cond_2

    .line 656
    invoke-virtual {v7}, Landroid/app/AlertDialog;->getWindow()Landroid/view/Window;

    move-result-object v5

    const v6, 0x106000d

    invoke-virtual {v5, v6}, Landroid/view/Window;->setBackgroundDrawableResource(I)V

    .line 658
    :cond_2
    new-instance v5, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda15;

    invoke-direct {v5, v8}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda15;-><init>(I)V

    invoke-virtual {v7, v5}, Landroid/app/AlertDialog;->setOnCancelListener(Landroid/content/DialogInterface$OnCancelListener;)V

    .line 662
    const/4 v6, 0x1

    new-array v5, v6, [Ljava/lang/Runnable;

    .line 663
    .local v5, "submitAction":[Ljava/lang/Runnable;
    move-object v6, v5

    move-object v5, v0

    .end local v0    # "btnLogin":Landroid/widget/Button;
    .local v5, "btnLogin":Landroid/widget/Button;
    .local v6, "submitAction":[Ljava/lang/Runnable;
    new-instance v0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda16;

    move-object/from16 v16, v2

    move-object/from16 v24, v3

    move-object/from16 v22, v19

    move-object/from16 v3, v25

    move-object/from16 v2, v27

    move-object/from16 v25, v6

    move/from16 v19, v10

    move-object/from16 v6, p2

    move-object v10, v4

    move-object/from16 v4, v26

    .end local v6    # "submitAction":[Ljava/lang/Runnable;
    .end local v26    # "tvStatus":Landroid/widget/TextView;
    .end local v27    # "edtUser":Landroid/widget/EditText;
    .local v2, "edtUser":Landroid/widget/EditText;
    .local v3, "edtPass":Landroid/widget/EditText;
    .local v4, "tvStatus":Landroid/widget/TextView;
    .local v10, "btnWeb":Landroid/widget/Button;
    .local v16, "btnRow":Landroid/widget/LinearLayout;
    .local v19, "dp":F
    .local v22, "darkBtnBg":Landroid/graphics/drawable/GradientDrawable;
    .local v24, "lpBtn":Landroid/widget/LinearLayout$LayoutParams;
    .local v25, "submitAction":[Ljava/lang/Runnable;
    invoke-direct/range {v0 .. v8}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda16;-><init>(Landroid/widget/Button;Landroid/widget/EditText;Landroid/widget/EditText;Landroid/widget/TextView;Landroid/widget/Button;Ljava/lang/String;Landroid/app/AlertDialog;I)V

    .line 741
    .local v0, "doAuth":Landroid/view/View$OnClickListener;
    invoke-virtual {v5, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 742
    invoke-virtual {v1, v0}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 743
    new-instance v6, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;

    move-object/from16 v26, v0

    move-object/from16 v0, p2

    .end local v0    # "doAuth":Landroid/view/View$OnClickListener;
    .local v26, "doAuth":Landroid/view/View$OnClickListener;
    invoke-direct {v6, v0, v9, v4}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda17;-><init>(Ljava/lang/String;Landroid/app/Activity;Landroid/widget/TextView;)V

    invoke-virtual {v10, v6}, Landroid/widget/Button;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    .line 753
    invoke-virtual {v7}, Landroid/app/AlertDialog;->show()V

    .line 754
    return-void

    .line 530
    .end local v1    # "btnReg":Landroid/widget/Button;
    .end local v2    # "edtUser":Landroid/widget/EditText;
    .end local v3    # "edtPass":Landroid/widget/EditText;
    .end local v4    # "tvStatus":Landroid/widget/TextView;
    .end local v5    # "btnLogin":Landroid/widget/Button;
    .end local v7    # "dialog":Landroid/app/AlertDialog;
    .end local v10    # "btnWeb":Landroid/widget/Button;
    .end local v11    # "pad":I
    .end local v12    # "root":Landroid/widget/LinearLayout;
    .end local v13    # "bg":Landroid/graphics/drawable/GradientDrawable;
    .end local v14    # "title":Landroid/widget/TextView;
    .end local v15    # "sub":Landroid/widget/TextView;
    .end local v16    # "btnRow":Landroid/widget/LinearLayout;
    .end local v17    # "blueBg":Landroid/graphics/drawable/GradientDrawable;
    .end local v18    # "goldBg":Landroid/graphics/drawable/GradientDrawable;
    .end local v19    # "dp":F
    .end local v20    # "lpInput":Landroid/widget/LinearLayout$LayoutParams;
    .end local v21    # "inputBg":Landroid/graphics/drawable/GradientDrawable;
    .end local v22    # "darkBtnBg":Landroid/graphics/drawable/GradientDrawable;
    .end local v23    # "chkShow":Landroid/widget/CheckBox;
    .end local v24    # "lpBtn":Landroid/widget/LinearLayout$LayoutParams;
    .end local v25    # "submitAction":[Ljava/lang/Runnable;
    .end local v26    # "doAuth":Landroid/view/View$OnClickListener;
    :cond_3
    move-object/from16 v0, p2

    .line 531
    :goto_0
    if-lez v8, :cond_4

    const-string v1, "{\"ok\":false,\"cancelled\":true}"

    invoke-static {v8, v1}, Lorg/cocos2dx/lua/AppActivity;->nativeOnLuaCallback(ILjava/lang/String;)V

    .line 532
    :cond_4
    return-void
.end method

.method static synthetic lambda$showAccountLoginDialog$1(Landroid/widget/EditText;Landroid/widget/CompoundButton;Z)V
    .locals 2
    .param p0, "edtPass"    # Landroid/widget/EditText;
    .param p1, "btn"    # Landroid/widget/CompoundButton;
    .param p2, "checked"    # Z

    .line 598
    invoke-virtual {p0}, Landroid/widget/EditText;->getSelectionEnd()I

    move-result v0

    .line 599
    .local v0, "pos":I
    if-eqz p2, :cond_0

    .line 600
    const/16 v1, 0x91

    invoke-virtual {p0, v1}, Landroid/widget/EditText;->setInputType(I)V

    goto :goto_0

    .line 602
    :cond_0
    const/16 v1, 0x81

    invoke-virtual {p0, v1}, Landroid/widget/EditText;->setInputType(I)V

    .line 604
    :goto_0
    if-ltz v0, :cond_1

    invoke-virtual {p0}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v1

    invoke-interface {v1}, Landroid/text/Editable;->length()I

    move-result v1

    if-gt v0, v1, :cond_1

    invoke-virtual {p0, v0}, Landroid/widget/EditText;->setSelection(I)V

    .line 605
    :cond_1
    return-void
.end method

.method static synthetic lambda$showAccountLoginDialog$2(ILandroid/content/DialogInterface;)V
    .locals 1
    .param p0, "callbackId"    # I
    .param p1, "d"    # Landroid/content/DialogInterface;

    .line 659
    if-lez p0, :cond_0

    const-string v0, "{\"ok\":false,\"cancelled\":true}"

    invoke-static {p0, v0}, Lorg/cocos2dx/lua/AppActivity;->nativeOnLuaCallback(ILjava/lang/String;)V

    .line 660
    :cond_0
    return-void
.end method

.method static synthetic lambda$showAccountLoginDialog$3(Landroid/widget/Button;Landroid/widget/EditText;Landroid/widget/EditText;Landroid/widget/TextView;Landroid/widget/Button;Ljava/lang/String;Landroid/app/AlertDialog;ILandroid/view/View;)V
    .locals 12
    .param p0, "btnReg"    # Landroid/widget/Button;
    .param p1, "edtUser"    # Landroid/widget/EditText;
    .param p2, "edtPass"    # Landroid/widget/EditText;
    .param p3, "tvStatus"    # Landroid/widget/TextView;
    .param p4, "btnLogin"    # Landroid/widget/Button;
    .param p5, "baseUrl"    # Ljava/lang/String;
    .param p6, "dialog"    # Landroid/app/AlertDialog;
    .param p7, "callbackId"    # I
    .param p8, "v"    # Landroid/view/View;

    .line 664
    const/4 v0, 0x0

    move-object/from16 v10, p8

    if-ne v10, p0, :cond_0

    const/4 v1, 0x1

    const/4 v2, 0x1

    goto :goto_0

    :cond_0
    const/4 v2, 0x0

    .line 665
    .local v2, "isReg":Z
    :goto_0
    invoke-virtual {p1}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v3

    .line 666
    .local v3, "user":Ljava/lang/String;
    invoke-virtual {p2}, Landroid/widget/EditText;->getText()Landroid/text/Editable;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v4

    .line 667
    .local v4, "pass":Ljava/lang/String;
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_3

    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_1

    goto :goto_2

    .line 673
    :cond_1
    move-object/from16 v5, p4

    invoke-virtual {v5, v0}, Landroid/widget/Button;->setEnabled(Z)V

    .line 674
    invoke-virtual {p0, v0}, Landroid/widget/Button;->setEnabled(Z)V

    .line 675
    if-eqz v2, :cond_2

    const-string v1, "\u0110ang \u0111\u0103ng k\u00fd t\u00e0i kho\u1ea3n..."

    goto :goto_1

    :cond_2
    const-string v1, "\u0110ang x\u00e1c th\u1ef1c t\u00e0i kho\u1ea3n..."

    :goto_1
    invoke-virtual {p3, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 676
    const-string v1, "#93C5FD"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {p3, v1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 677
    invoke-virtual {p3, v0}, Landroid/widget/TextView;->setVisibility(I)V

    .line 679
    sget-object v11, Lorg/cocos2dx/lua/AppActivity;->sIoExec:Ljava/util/concurrent/ExecutorService;

    new-instance v0, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;

    move-object v6, p0

    move-object v7, p3

    move-object/from16 v1, p5

    move-object/from16 v8, p6

    move/from16 v9, p7

    invoke-direct/range {v0 .. v9}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda18;-><init>(Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;Landroid/widget/Button;Landroid/widget/Button;Landroid/widget/TextView;Landroid/app/AlertDialog;I)V

    invoke-interface {v11, v0}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 739
    return-void

    .line 668
    :cond_3
    :goto_2
    const-string v1, "Vui l\u00f2ng nh\u1eadp \u0111\u1ea7y \u0111\u1ee7 t\u00e0i kho\u1ea3n v\u00e0 m\u1eadt kh\u1ea9u."

    invoke-virtual {p3, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 669
    const-string v1, "#FF7B72"

    invoke-static {v1}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v1

    invoke-virtual {p3, v1}, Landroid/widget/TextView;->setTextColor(I)V

    .line 670
    invoke-virtual {p3, v0}, Landroid/widget/TextView;->setVisibility(I)V

    .line 671
    return-void
.end method

.method static synthetic lambda$showAccountLoginDialog$4(Ljava/lang/String;ZLjava/lang/String;Ljava/lang/String;Landroid/widget/Button;Landroid/widget/Button;Landroid/widget/TextView;Landroid/app/AlertDialog;I)V
    .locals 18
    .param p0, "baseUrl"    # Ljava/lang/String;
    .param p1, "isReg"    # Z
    .param p2, "user"    # Ljava/lang/String;
    .param p3, "pass"    # Ljava/lang/String;
    .param p4, "btnLogin"    # Landroid/widget/Button;
    .param p5, "btnReg"    # Landroid/widget/Button;
    .param p6, "tvStatus"    # Landroid/widget/TextView;
    .param p7, "dialog"    # Landroid/app/AlertDialog;
    .param p8, "callbackId"    # I

    .line 680
    move-object/from16 v1, p0

    const-string v0, "UTF-8"

    const/4 v2, 0x0

    .line 681
    .local v2, "errMsg":Ljava/lang/String;
    const-string v3, ""

    .line 683
    .local v3, "userId":Ljava/lang/String;
    :try_start_0
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    if-eqz p1, :cond_0

    const-string v5, "/api/register.php"

    goto :goto_0

    :cond_0
    const-string v5, "/api/login.php"

    :goto_0
    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    .line 684
    .local v4, "endpoint":Ljava/lang/String;
    new-instance v5, Ljava/net/URL;

    invoke-direct {v5, v4}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 685
    .local v5, "url":Ljava/net/URL;
    invoke-virtual {v5}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v6

    check-cast v6, Ljava/net/HttpURLConnection;

    .line 686
    .local v6, "conn":Ljava/net/HttpURLConnection;
    const-string v7, "POST"

    invoke-virtual {v6, v7}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 687
    const/16 v7, 0x1770

    invoke-virtual {v6, v7}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 688
    invoke-virtual {v6, v7}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 689
    const/4 v7, 0x1

    invoke-virtual {v6, v7}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    .line 690
    const-string v7, "Content-Type"

    const-string v8, "application/x-www-form-urlencoded; charset=UTF-8"

    invoke-virtual {v6, v7, v8}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 691
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "username="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_2

    move-object/from16 v15, p2

    :try_start_1
    invoke-static {v15, v0}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, "&password="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 692
    move-object/from16 v8, p3

    :try_start_2
    invoke-static {v8, v0}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v7, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    .line 693
    .local v7, "body":Ljava/lang/String;
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v9
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 694
    .local v9, "os":Ljava/io/OutputStream;
    :try_start_3
    invoke-virtual {v7, v0}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v10

    invoke-virtual {v9, v10}, Ljava/io/OutputStream;->write([B)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 695
    if-eqz v9, :cond_1

    :try_start_4
    invoke-virtual {v9}, Ljava/io/OutputStream;->close()V

    .line 696
    .end local v9    # "os":Ljava/io/OutputStream;
    :cond_1
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v9

    const/16 v10, 0x190

    if-ge v9, v10, :cond_2

    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v9

    goto :goto_1

    :cond_2
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->getErrorStream()Ljava/io/InputStream;

    move-result-object v9

    .line 697
    .local v9, "is":Ljava/io/InputStream;
    :goto_1
    new-instance v10, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v10}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 698
    .local v10, "bos":Ljava/io/ByteArrayOutputStream;
    const/4 v11, 0x0

    if-eqz v9, :cond_4

    .line 699
    const/16 v12, 0x800

    new-array v12, v12, [B

    .line 701
    .local v12, "buf":[B
    :goto_2
    invoke-virtual {v9, v12}, Ljava/io/InputStream;->read([B)I

    move-result v13

    move v14, v13

    .local v14, "n":I
    if-lez v13, :cond_3

    invoke-virtual {v10, v12, v11, v14}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_2

    .line 702
    :cond_3
    invoke-virtual {v9}, Ljava/io/InputStream;->close()V

    .line 704
    .end local v12    # "buf":[B
    .end local v14    # "n":I
    :cond_4
    invoke-virtual {v10, v0}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 705
    .local v0, "respStr":Ljava/lang/String;
    new-instance v12, Lorg/json/JSONObject;

    invoke-direct {v12, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 706
    .local v12, "json":Lorg/json/JSONObject;
    const-string v13, "success"

    invoke-virtual {v12, v13, v11}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;Z)Z

    move-result v11

    if-eqz v11, :cond_5

    .line 707
    const-string v11, "user_id"

    const-string v13, ""

    invoke-virtual {v12, v11, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    move-object v3, v11

    goto :goto_3

    .line 709
    :cond_5
    const-string v11, "message"

    const-string v13, "\u0110\u0103ng nh\u1eadp th\u1ea5t b\u1ea1i."

    invoke-virtual {v12, v11, v13}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    move-object v2, v11

    .line 713
    .end local v0    # "respStr":Ljava/lang/String;
    .end local v4    # "endpoint":Ljava/lang/String;
    .end local v5    # "url":Ljava/net/URL;
    .end local v6    # "conn":Ljava/net/HttpURLConnection;
    .end local v7    # "body":Ljava/lang/String;
    .end local v9    # "is":Ljava/io/InputStream;
    .end local v10    # "bos":Ljava/io/ByteArrayOutputStream;
    .end local v12    # "json":Lorg/json/JSONObject;
    :goto_3
    goto :goto_7

    .line 693
    .restart local v4    # "endpoint":Ljava/lang/String;
    .restart local v5    # "url":Ljava/net/URL;
    .restart local v6    # "conn":Ljava/net/HttpURLConnection;
    .restart local v7    # "body":Ljava/lang/String;
    .local v9, "os":Ljava/io/OutputStream;
    :catchall_0
    move-exception v0

    move-object v10, v0

    if-eqz v9, :cond_6

    :try_start_5
    invoke-virtual {v9}, Ljava/io/OutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_4

    :catchall_1
    move-exception v0

    :try_start_6
    invoke-virtual {v10, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    .end local v2    # "errMsg":Ljava/lang/String;
    .end local v3    # "userId":Ljava/lang/String;
    .end local p0    # "baseUrl":Ljava/lang/String;
    .end local p1    # "isReg":Z
    .end local p2    # "user":Ljava/lang/String;
    .end local p3    # "pass":Ljava/lang/String;
    .end local p4    # "btnLogin":Landroid/widget/Button;
    .end local p5    # "btnReg":Landroid/widget/Button;
    .end local p6    # "tvStatus":Landroid/widget/TextView;
    .end local p7    # "dialog":Landroid/app/AlertDialog;
    .end local p8    # "callbackId":I
    :cond_6
    :goto_4
    throw v10
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_6 .. :try_end_6} :catch_0

    .line 711
    .end local v4    # "endpoint":Ljava/lang/String;
    .end local v5    # "url":Ljava/net/URL;
    .end local v6    # "conn":Ljava/net/HttpURLConnection;
    .end local v7    # "body":Ljava/lang/String;
    .end local v9    # "os":Ljava/io/OutputStream;
    .restart local v2    # "errMsg":Ljava/lang/String;
    .restart local v3    # "userId":Ljava/lang/String;
    .restart local p0    # "baseUrl":Ljava/lang/String;
    .restart local p1    # "isReg":Z
    .restart local p2    # "user":Ljava/lang/String;
    .restart local p3    # "pass":Ljava/lang/String;
    .restart local p4    # "btnLogin":Landroid/widget/Button;
    .restart local p5    # "btnReg":Landroid/widget/Button;
    .restart local p6    # "tvStatus":Landroid/widget/TextView;
    .restart local p7    # "dialog":Landroid/app/AlertDialog;
    .restart local p8    # "callbackId":I
    :catch_0
    move-exception v0

    goto :goto_6

    :catch_1
    move-exception v0

    goto :goto_5

    :catch_2
    move-exception v0

    move-object/from16 v15, p2

    :goto_5
    move-object/from16 v8, p3

    .line 712
    .local v0, "ex":Ljava/lang/Exception;
    :goto_6
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Kh\u00f4ng k\u1ebft n\u1ed1i \u0111\u01b0\u1ee3c Web ("

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, "): "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 714
    .end local v0    # "ex":Ljava/lang/Exception;
    :goto_7
    move-object v11, v2

    .line 715
    .local v11, "finalErr":Ljava/lang/String;
    move-object/from16 v17, v3

    .line 716
    .local v17, "finalUid":Ljava/lang/String;
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v8, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;

    move-object/from16 v16, p3

    move-object/from16 v9, p4

    move-object/from16 v10, p5

    move-object/from16 v12, p6

    move-object/from16 v13, p7

    move/from16 v14, p8

    invoke-direct/range {v8 .. v17}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda6;-><init>(Landroid/widget/Button;Landroid/widget/Button;Ljava/lang/String;Landroid/widget/TextView;Landroid/app/AlertDialog;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0, v8}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 738
    return-void
.end method

.method static synthetic lambda$showAccountLoginDialog$5(Landroid/widget/Button;Landroid/widget/Button;Ljava/lang/String;Landroid/widget/TextView;Landroid/app/AlertDialog;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    .param p0, "btnLogin"    # Landroid/widget/Button;
    .param p1, "btnReg"    # Landroid/widget/Button;
    .param p2, "finalErr"    # Ljava/lang/String;
    .param p3, "tvStatus"    # Landroid/widget/TextView;
    .param p4, "dialog"    # Landroid/app/AlertDialog;
    .param p5, "callbackId"    # I
    .param p6, "user"    # Ljava/lang/String;
    .param p7, "pass"    # Ljava/lang/String;
    .param p8, "finalUid"    # Ljava/lang/String;

    .line 717
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Landroid/widget/Button;->setEnabled(Z)V

    .line 718
    invoke-virtual {p1, v0}, Landroid/widget/Button;->setEnabled(Z)V

    .line 719
    if-eqz p2, :cond_0

    .line 720
    invoke-virtual {p3, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 721
    const-string v0, "#FF7B72"

    invoke-static {v0}, Landroid/graphics/Color;->parseColor(Ljava/lang/String;)I

    move-result v0

    invoke-virtual {p3, v0}, Landroid/widget/TextView;->setTextColor(I)V

    .line 722
    const/4 v0, 0x0

    invoke-virtual {p3, v0}, Landroid/widget/TextView;->setVisibility(I)V

    goto :goto_0

    .line 724
    :cond_0
    invoke-virtual {p4}, Landroid/app/AlertDialog;->dismiss()V

    .line 725
    if-lez p5, :cond_1

    .line 727
    :try_start_0
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    .line 728
    .local v1, "out":Lorg/json/JSONObject;
    const-string v2, "ok"

    invoke-virtual {v1, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 729
    const-string v0, "username"

    invoke-virtual {v1, v0, p6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 730
    const-string v0, "password"

    invoke-virtual {v1, v0, p7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 731
    const-string v0, "user_id"

    invoke-virtual {v1, v0, p8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 732
    invoke-virtual {v1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {p5, v0}, Lorg/cocos2dx/lua/AppActivity;->nativeOnLuaCallback(ILjava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 734
    .end local v1    # "out":Lorg/json/JSONObject;
    goto :goto_0

    .line 733
    :catch_0
    move-exception v0

    .line 737
    :cond_1
    :goto_0
    return-void
.end method

.method static synthetic lambda$showAccountLoginDialog$6(Ljava/lang/String;Landroid/app/Activity;Landroid/widget/TextView;Landroid/view/View;)V
    .locals 4
    .param p0, "baseUrl"    # Ljava/lang/String;
    .param p1, "act"    # Landroid/app/Activity;
    .param p2, "tvStatus"    # Landroid/widget/TextView;
    .param p3, "v"    # Landroid/view/View;

    .line 745
    :try_start_0
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.VIEW"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "/auth.php?mode=register"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    .line 746
    .local v0, "intent":Landroid/content/Intent;
    invoke-virtual {p1, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 750
    .end local v0    # "intent":Landroid/content/Intent;
    goto :goto_0

    .line 747
    :catch_0
    move-exception v0

    .line 748
    .local v0, "ex":Ljava/lang/Exception;
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Kh\u00f4ng m\u1edf \u0111\u01b0\u1ee3c tr\u00ecnh duy\u1ec7t: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p2, v1}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 749
    const/4 v1, 0x0

    invoke-virtual {p2, v1}, Landroid/widget/TextView;->setVisibility(I)V

    .line 751
    .end local v0    # "ex":Ljava/lang/Exception;
    :goto_0
    return-void
.end method

.method static synthetic lambda$uploadObjectInternal$0(Ljava/lang/String;)V
    .locals 9
    .param p0, "fileName"    # Ljava/lang/String;

    .line 369
    const-string v0, "QQSGVoice"

    new-instance v1, Ljava/io/File;

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->getChatDir()Ljava/io/File;

    move-result-object v2

    invoke-direct {v1, v2, p0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 370
    .local v1, "localFile":Ljava/io/File;
    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v2

    const/4 v3, 0x1

    if-eqz v2, :cond_0

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v4

    const-wide/16 v6, 0x0

    cmp-long v2, v4, v6

    if-nez v2, :cond_1

    .line 371
    :cond_0
    invoke-static {v1, v3}, Lorg/cocos2dx/lua/AppActivity;->writeSilentWavFile(Ljava/io/File;I)V

    .line 373
    :cond_1
    const/4 v2, 0x0

    .line 375
    .local v2, "code":I
    :try_start_0
    invoke-static {v1}, Lorg/cocos2dx/lua/AppActivity;->readAllBytes(Ljava/io/File;)[B

    move-result-object v4

    .line 376
    .local v4, "bytes":[B
    new-instance v5, Ljava/net/URL;

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v7, Lorg/cocos2dx/lua/AppActivity;->sVoiceServerUrl:Ljava/lang/String;

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, "/upload.php?name="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, "UTF-8"

    invoke-static {p0, v7}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v5, v6}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    .line 377
    .local v5, "url":Ljava/net/URL;
    invoke-virtual {v5}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v6

    check-cast v6, Ljava/net/HttpURLConnection;

    .line 378
    .local v6, "conn":Ljava/net/HttpURLConnection;
    const-string v7, "POST"

    invoke-virtual {v6, v7}, Ljava/net/HttpURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 379
    invoke-virtual {v6, v3}, Ljava/net/HttpURLConnection;->setDoOutput(Z)V

    .line 380
    const/16 v3, 0xfa0

    invoke-virtual {v6, v3}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    .line 381
    const/16 v3, 0x1770

    invoke-virtual {v6, v3}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    .line 382
    const-string v3, "Content-Type"

    const-string v7, "application/octet-stream"

    invoke-virtual {v6, v3, v7}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 383
    array-length v3, v4

    invoke-virtual {v6, v3}, Ljava/net/HttpURLConnection;->setFixedLengthStreamingMode(I)V

    .line 384
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 385
    .local v3, "os":Ljava/io/OutputStream;
    :try_start_1
    invoke-virtual {v3, v4}, Ljava/io/OutputStream;->write([B)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 386
    if-eqz v3, :cond_2

    :try_start_2
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V

    .line 387
    .end local v3    # "os":Ljava/io/OutputStream;
    :cond_2
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v3

    .line 388
    .local v3, "httpCode":I
    invoke-virtual {v6}, Ljava/net/HttpURLConnection;->disconnect()V

    .line 389
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "Uploaded voice "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, " bytes="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    array-length v8, v4

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, " http="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-static {v0, v7}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 392
    nop

    .end local v3    # "httpCode":I
    .end local v4    # "bytes":[B
    .end local v5    # "url":Ljava/net/URL;
    .end local v6    # "conn":Ljava/net/HttpURLConnection;
    goto :goto_1

    .line 384
    .local v3, "os":Ljava/io/OutputStream;
    .restart local v4    # "bytes":[B
    .restart local v5    # "url":Ljava/net/URL;
    .restart local v6    # "conn":Ljava/net/HttpURLConnection;
    :catchall_0
    move-exception v7

    if-eqz v3, :cond_3

    :try_start_3
    invoke-virtual {v3}, Ljava/io/OutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception v8

    :try_start_4
    invoke-virtual {v7, v8}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    .end local v1    # "localFile":Ljava/io/File;
    .end local v2    # "code":I
    .end local p0    # "fileName":Ljava/lang/String;
    :cond_3
    :goto_0
    throw v7
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 390
    .end local v3    # "os":Ljava/io/OutputStream;
    .end local v4    # "bytes":[B
    .end local v5    # "url":Ljava/net/URL;
    .end local v6    # "conn":Ljava/net/HttpURLConnection;
    .restart local v1    # "localFile":Ljava/io/File;
    .restart local v2    # "code":I
    .restart local p0    # "fileName":Ljava/lang/String;
    :catch_0
    move-exception v3

    .line 391
    .local v3, "e":Ljava/lang/Exception;
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "Voice HTTP upload failed (keeping local copy): "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v3}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v0, v4}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 394
    .end local v3    # "e":Ljava/lang/Exception;
    :goto_1
    :try_start_5
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    .line 395
    .local v0, "msg":Lorg/json/JSONObject;
    const-string v3, "code"

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 396
    const-string v3, "name"

    invoke-virtual {v0, v3, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 397
    const/16 v3, 0xfa7

    invoke-static {v3, v0}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_1

    .line 399
    .end local v0    # "msg":Lorg/json/JSONObject;
    goto :goto_2

    .line 398
    :catch_1
    move-exception v0

    .line 400
    :goto_2
    return-void
.end method

.method private static native nativeOnLuaCallback(ILjava/lang/String;)V
.end method

.method private static playRecordedFileInternal(Ljava/lang/String;)V
    .locals 10
    .param p0, "relPath"    # Ljava/lang/String;

    .line 447
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->stopPlaybackInternal()V

    .line 448
    invoke-static {p0}, Lorg/cocos2dx/lua/AppActivity;->extractVoiceId(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 449
    .local v0, "voiceId":Ljava/lang/String;
    new-instance v1, Ljava/io/File;

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->getChatDir()Ljava/io/File;

    move-result-object v2

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ".mp3"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 450
    .local v1, "file":Ljava/io/File;
    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v2

    const-wide/16 v3, 0x12c

    const-string v5, "QQSGVoice"

    if-eqz v2, :cond_1

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v6

    const-wide/16 v8, 0x0

    cmp-long v2, v6, v8

    if-nez v2, :cond_0

    goto :goto_1

    .line 456
    :cond_0
    :try_start_0
    new-instance v2, Landroid/media/MediaPlayer;

    invoke-direct {v2}, Landroid/media/MediaPlayer;-><init>()V

    .line 457
    .local v2, "mp":Landroid/media/MediaPlayer;
    nop

    .line 458
    new-instance v6, Landroid/media/AudioAttributes$Builder;

    invoke-direct {v6}, Landroid/media/AudioAttributes$Builder;-><init>()V

    .line 459
    const/4 v7, 0x1

    invoke-virtual {v6, v7}, Landroid/media/AudioAttributes$Builder;->setUsage(I)Landroid/media/AudioAttributes$Builder;

    move-result-object v6

    .line 460
    invoke-virtual {v6, v7}, Landroid/media/AudioAttributes$Builder;->setContentType(I)Landroid/media/AudioAttributes$Builder;

    move-result-object v6

    .line 461
    invoke-virtual {v6}, Landroid/media/AudioAttributes$Builder;->build()Landroid/media/AudioAttributes;

    move-result-object v6

    .line 458
    invoke-virtual {v2, v6}, Landroid/media/MediaPlayer;->setAudioAttributes(Landroid/media/AudioAttributes;)V

    .line 463
    invoke-virtual {v1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v2, v6}, Landroid/media/MediaPlayer;->setDataSource(Ljava/lang/String;)V

    .line 464
    new-instance v6, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda1;

    invoke-direct {v6}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda1;-><init>()V

    invoke-virtual {v2, v6}, Landroid/media/MediaPlayer;->setOnCompletionListener(Landroid/media/MediaPlayer$OnCompletionListener;)V

    .line 468
    new-instance v6, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda2;

    invoke-direct {v6}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda2;-><init>()V

    invoke-virtual {v2, v6}, Landroid/media/MediaPlayer;->setOnErrorListener(Landroid/media/MediaPlayer$OnErrorListener;)V

    .line 474
    invoke-virtual {v2}, Landroid/media/MediaPlayer;->prepare()V

    .line 475
    invoke-virtual {v2}, Landroid/media/MediaPlayer;->start()V

    .line 476
    sput-object v2, Lorg/cocos2dx/lua/AppActivity;->sPlayer:Landroid/media/MediaPlayer;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 481
    .end local v2    # "mp":Landroid/media/MediaPlayer;
    goto :goto_0

    .line 477
    :catch_0
    move-exception v2

    .line 478
    .local v2, "e":Ljava/lang/Exception;
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "playRecordedFile failed: "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v2}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v5, v6}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 479
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->stopPlaybackInternal()V

    .line 480
    sget-object v5, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v6, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda3;

    invoke-direct {v6}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda3;-><init>()V

    invoke-virtual {v5, v6, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 482
    .end local v2    # "e":Ljava/lang/Exception;
    :goto_0
    return-void

    .line 451
    :cond_1
    :goto_1
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "playRecordedFile missing: "

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v5, v2}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 452
    sget-object v2, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v5, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda0;

    invoke-direct {v5}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda0;-><init>()V

    invoke-virtual {v2, v5, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 453
    return-void
.end method

.method private static readAllBytes(Ljava/io/File;)[B
    .locals 5
    .param p0, "f"    # Ljava/io/File;
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 510
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 511
    .local v0, "bos":Ljava/io/ByteArrayOutputStream;
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    .line 512
    .local v1, "fis":Ljava/io/FileInputStream;
    const/16 v2, 0x1000

    :try_start_0
    new-array v2, v2, [B

    .line 514
    .local v2, "buf":[B
    :goto_0
    invoke-virtual {v1, v2}, Ljava/io/FileInputStream;->read([B)I

    move-result v3

    move v4, v3

    .local v4, "n":I
    if-lez v3, :cond_0

    .line 515
    const/4 v3, 0x0

    invoke-virtual {v0, v2, v3, v4}, Ljava/io/ByteArrayOutputStream;->write([BII)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 517
    .end local v2    # "buf":[B
    .end local v4    # "n":I
    :cond_0
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V

    .line 518
    .end local v1    # "fis":Ljava/io/FileInputStream;
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v1

    return-object v1

    .line 511
    .restart local v1    # "fis":Ljava/io/FileInputStream;
    :catchall_0
    move-exception v2

    :try_start_1
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v3

    invoke-virtual {v2, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw v2
.end method

.method private static releaseRecorderQuietly()V
    .locals 1

    .line 312
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    if-eqz v0, :cond_0

    .line 314
    :try_start_0
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    invoke-virtual {v0}, Landroid/media/MediaRecorder;->reset()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 316
    goto :goto_0

    .line 315
    :catch_0
    move-exception v0

    .line 318
    :goto_0
    :try_start_1
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    invoke-virtual {v0}, Landroid/media/MediaRecorder;->release()V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 320
    goto :goto_1

    .line 319
    :catch_1
    move-exception v0

    .line 321
    :goto_1
    const/4 v0, 0x0

    sput-object v0, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    .line 323
    :cond_0
    return-void
.end method

.method public static showAccountLoginDialog(Ljava/lang/String;Ljava/lang/String;I)V
    .locals 3
    .param p0, "defaultUser"    # Ljava/lang/String;
    .param p1, "webBaseUrl"    # Ljava/lang/String;
    .param p2, "callbackId"    # I

    .line 525
    if-eqz p1, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_1

    .line 526
    const-string v0, "/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    add-int/lit8 v0, v0, -0x1

    const/4 v1, 0x0

    invoke-virtual {p1, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    :cond_0
    move-object v0, p1

    goto :goto_0

    .line 527
    :cond_1
    const-string v0, "http://192.168.1.104:8088/qqsg"

    :goto_0
    nop

    .line 528
    .local v0, "baseUrl":Ljava/lang/String;
    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    new-instance v2, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda4;

    invoke-direct {v2, p2, p0, v0}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda4;-><init>(ILjava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 755
    return-void
.end method

.method public static speakingRegister(I)V
    .locals 2
    .param p0, "luaCallbackId"    # I

    .line 109
    sput p0, Lorg/cocos2dx/lua/AppActivity;->sSpeechCallbackId:I

    .line 110
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "speakingRegister callbackId="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "QQSGVoice"

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 111
    return-void
.end method

.method public static speechDeregister()V
    .locals 2

    .line 114
    const-string v0, "QQSGVoice"

    const-string v1, "speechDeregister"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 115
    const/4 v0, 0x1

    invoke-static {v0}, Lorg/cocos2dx/lua/AppActivity;->stopRecordingInternal(Z)V

    .line 116
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->stopPlaybackInternal()V

    .line 117
    const/4 v0, 0x0

    sput v0, Lorg/cocos2dx/lua/AppActivity;->sSpeechCallbackId:I

    .line 118
    return-void
.end method

.method private static startRecordingInternal(Ljava/lang/String;)V
    .locals 8
    .param p0, "voiceId"    # Ljava/lang/String;

    .line 205
    const/4 v0, 0x1

    invoke-static {v0}, Lorg/cocos2dx/lua/AppActivity;->stopRecordingInternal(Z)V

    .line 206
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->stopPlaybackInternal()V

    .line 208
    invoke-static {}, Ldev/axmol/app/AppActivity;->getAppContext()Landroid/content/Context;

    move-result-object v1

    .line 209
    .local v1, "ctx":Landroid/content/Context;
    const/16 v2, 0xfa1

    if-eqz v1, :cond_1

    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v4, 0x17

    if-lt v3, v4, :cond_1

    .line 210
    const-string v3, "android.permission.RECORD_AUDIO"

    invoke-virtual {v1, v3}, Landroid/content/Context;->checkSelfPermission(Ljava/lang/String;)I

    move-result v4

    if-eqz v4, :cond_1

    .line 211
    invoke-static {}, Ldev/axmol/app/AppActivity;->getInstance()Ldev/axmol/app/AppActivity;

    move-result-object v0

    .line 212
    .local v0, "act":Landroid/app/Activity;
    if-eqz v0, :cond_0

    .line 213
    filled-new-array {v3}, [Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3, v2}, Landroid/app/Activity;->requestPermissions([Ljava/lang/String;I)V

    .line 216
    :cond_0
    :try_start_0
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    .line 217
    .local v2, "err":Lorg/json/JSONObject;
    const-string v3, "code"

    const/16 v4, 0x4e26

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    .line 218
    const-string v3, "error"

    const-string v4, "RECORD_AUDIO permission required"

    invoke-virtual {v2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 219
    const/16 v3, 0xfa4

    invoke-static {v3, v2}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 221
    .end local v2    # "err":Lorg/json/JSONObject;
    goto :goto_0

    .line 220
    :catch_0
    move-exception v2

    .line 222
    :goto_0
    return-void

    .line 226
    .end local v0    # "act":Landroid/app/Activity;
    :cond_1
    invoke-static {p0}, Lorg/cocos2dx/lua/AppActivity;->extractVoiceId(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 227
    .local v3, "cleanId":Ljava/lang/String;
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_2

    .line 228
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "voice_"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    invoke-virtual {v4, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 230
    :cond_2
    sput-object v3, Lorg/cocos2dx/lua/AppActivity;->sCurrentVoiceId:Ljava/lang/String;

    .line 231
    new-instance v4, Ljava/io/File;

    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->getChatDir()Ljava/io/File;

    move-result-object v5

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, ".mp3"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v4, v5, v6}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    sput-object v4, Lorg/cocos2dx/lua/AppActivity;->sCurrentRecordFile:Ljava/io/File;

    .line 232
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    sput-wide v4, Lorg/cocos2dx/lua/AppActivity;->sRecordStartMs:J

    .line 233
    sput-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sIsRecording:Z

    .line 234
    const/4 v4, 0x0

    sput-boolean v4, Lorg/cocos2dx/lua/AppActivity;->sSentVolume:Z

    .line 235
    sput-boolean v4, Lorg/cocos2dx/lua/AppActivity;->sUsingFallbackSilent:Z

    .line 238
    :try_start_1
    new-instance v4, Landroid/media/MediaRecorder;

    invoke-direct {v4}, Landroid/media/MediaRecorder;-><init>()V

    .line 239
    .local v4, "mr":Landroid/media/MediaRecorder;
    invoke-virtual {v4, v0}, Landroid/media/MediaRecorder;->setAudioSource(I)V

    .line 240
    const/4 v5, 0x2

    invoke-virtual {v4, v5}, Landroid/media/MediaRecorder;->setOutputFormat(I)V

    .line 241
    const/4 v5, 0x3

    invoke-virtual {v4, v5}, Landroid/media/MediaRecorder;->setAudioEncoder(I)V

    .line 242
    const/16 v5, 0x3e80

    invoke-virtual {v4, v5}, Landroid/media/MediaRecorder;->setAudioSamplingRate(I)V

    .line 243
    const/16 v5, 0x5dc0

    invoke-virtual {v4, v5}, Landroid/media/MediaRecorder;->setAudioEncodingBitRate(I)V

    .line 244
    sget-object v5, Lorg/cocos2dx/lua/AppActivity;->sCurrentRecordFile:Ljava/io/File;

    invoke-virtual {v5}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Landroid/media/MediaRecorder;->setOutputFile(Ljava/lang/String;)V

    .line 245
    invoke-virtual {v4}, Landroid/media/MediaRecorder;->prepare()V

    .line 246
    invoke-virtual {v4}, Landroid/media/MediaRecorder;->start()V

    .line 247
    sput-object v4, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 252
    .end local v4    # "mr":Landroid/media/MediaRecorder;
    goto :goto_1

    .line 248
    :catch_1
    move-exception v4

    .line 249
    .local v4, "e":Ljava/lang/Exception;
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "MediaRecorder unavailable on device/emulator, using silent WAV fallback: "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v4}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    const-string v6, "QQSGVoice"

    invoke-static {v6, v5}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 250
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->releaseRecorderQuietly()V

    .line 251
    sput-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sUsingFallbackSilent:Z

    .line 254
    .end local v4    # "e":Ljava/lang/Exception;
    :goto_1
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    invoke-static {v2, v0}, Lorg/cocos2dx/lua/AppActivity;->emitSpeechEvent(ILorg/json/JSONObject;)V

    .line 255
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    sget-object v2, Lorg/cocos2dx/lua/AppActivity;->sVolumeTicker:Ljava/lang/Runnable;

    const-wide/16 v4, 0x64

    invoke-virtual {v0, v2, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 256
    return-void
.end method

.method private static stopPlaybackInternal()V
    .locals 1

    .line 485
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sPlayer:Landroid/media/MediaPlayer;

    if-eqz v0, :cond_1

    .line 487
    :try_start_0
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sPlayer:Landroid/media/MediaPlayer;

    invoke-virtual {v0}, Landroid/media/MediaPlayer;->isPlaying()Z

    move-result v0

    if-eqz v0, :cond_0

    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sPlayer:Landroid/media/MediaPlayer;

    invoke-virtual {v0}, Landroid/media/MediaPlayer;->stop()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 489
    :cond_0
    goto :goto_0

    .line 488
    :catch_0
    move-exception v0

    .line 491
    :goto_0
    :try_start_1
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sPlayer:Landroid/media/MediaPlayer;

    invoke-virtual {v0}, Landroid/media/MediaPlayer;->release()V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    .line 493
    goto :goto_1

    .line 492
    :catch_1
    move-exception v0

    .line 494
    :goto_1
    const/4 v0, 0x0

    sput-object v0, Lorg/cocos2dx/lua/AppActivity;->sPlayer:Landroid/media/MediaPlayer;

    .line 496
    :cond_1
    return-void
.end method

.method private static stopRecordingInternal(Z)V
    .locals 2
    .param p0, "deleteFile"    # Z

    .line 296
    const/4 v0, 0x0

    sput-boolean v0, Lorg/cocos2dx/lua/AppActivity;->sIsRecording:Z

    .line 297
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sMainHandler:Landroid/os/Handler;

    sget-object v1, Lorg/cocos2dx/lua/AppActivity;->sVolumeTicker:Ljava/lang/Runnable;

    invoke-virtual {v0, v1}, Landroid/os/Handler;->removeCallbacks(Ljava/lang/Runnable;)V

    .line 298
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    if-eqz v0, :cond_0

    .line 300
    :try_start_0
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sRecorder:Landroid/media/MediaRecorder;

    invoke-virtual {v0}, Landroid/media/MediaRecorder;->stop()V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 302
    goto :goto_0

    .line 301
    :catch_0
    move-exception v0

    .line 303
    :goto_0
    invoke-static {}, Lorg/cocos2dx/lua/AppActivity;->releaseRecorderQuietly()V

    .line 305
    :cond_0
    if-eqz p0, :cond_1

    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sCurrentRecordFile:Ljava/io/File;

    if-eqz v0, :cond_1

    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sCurrentRecordFile:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 307
    sget-object v0, Lorg/cocos2dx/lua/AppActivity;->sCurrentRecordFile:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 309
    :cond_1
    return-void
.end method

.method private static uploadObjectInternal(Ljava/lang/String;)V
    .locals 4
    .param p0, "relPath"    # Ljava/lang/String;

    .line 366
    invoke-static {p0}, Lorg/cocos2dx/lua/AppActivity;->extractVoiceId(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 367
    .local v0, "voiceId":Ljava/lang/String;
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, ".mp3"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 368
    .local v1, "fileName":Ljava/lang/String;
    sget-object v2, Lorg/cocos2dx/lua/AppActivity;->sIoExec:Ljava/util/concurrent/ExecutorService;

    new-instance v3, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda7;

    invoke-direct {v3, v1}, Lorg/cocos2dx/lua/AppActivity$$ExternalSyntheticLambda7;-><init>(Ljava/lang/String;)V

    invoke-interface {v2, v3}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V

    .line 401
    return-void
.end method

.method private static writeLeInt([BII)V
    .locals 2
    .param p0, "buf"    # [B
    .param p1, "off"    # I
    .param p2, "val"    # I

    .line 359
    and-int/lit16 v0, p2, 0xff

    int-to-byte v0, v0

    aput-byte v0, p0, p1

    .line 360
    add-int/lit8 v0, p1, 0x1

    shr-int/lit8 v1, p2, 0x8

    and-int/lit16 v1, v1, 0xff

    int-to-byte v1, v1

    aput-byte v1, p0, v0

    .line 361
    add-int/lit8 v0, p1, 0x2

    shr-int/lit8 v1, p2, 0x10

    and-int/lit16 v1, v1, 0xff

    int-to-byte v1, v1

    aput-byte v1, p0, v0

    .line 362
    add-int/lit8 v0, p1, 0x3

    shr-int/lit8 v1, p2, 0x18

    and-int/lit16 v1, v1, 0xff

    int-to-byte v1, v1

    aput-byte v1, p0, v0

    .line 363
    return-void
.end method

.method private static writeSilentWavFile(Ljava/io/File;I)V
    .locals 11
    .param p0, "file"    # Ljava/io/File;
    .param p1, "seconds"    # I

    .line 326
    if-nez p0, :cond_0

    return-void

    .line 327
    :cond_0
    const/16 v0, 0x1f40

    .line 328
    .local v0, "sampleRate":I
    div-int/lit8 v1, v0, 0x2

    const/4 v2, 0x1

    invoke-static {v2, p1}, Ljava/lang/Math;->max(II)I

    move-result v3

    mul-int v3, v3, v0

    invoke-static {v1, v3}, Ljava/lang/Math;->max(II)I

    move-result v1

    .line 329
    .local v1, "numSamples":I
    mul-int/lit8 v3, v1, 0x2

    .line 330
    .local v3, "dataSize":I
    const/16 v4, 0x2c

    new-array v4, v4, [B

    .line 331
    .local v4, "header":[B
    const/16 v5, 0x52

    const/4 v6, 0x0

    aput-byte v5, v4, v6

    const/16 v5, 0x49

    aput-byte v5, v4, v2

    const/4 v5, 0x2

    const/16 v7, 0x46

    aput-byte v7, v4, v5

    const/4 v8, 0x3

    aput-byte v7, v4, v8

    .line 332
    add-int/lit8 v7, v3, 0x24

    const/4 v8, 0x4

    invoke-static {v4, v8, v7}, Lorg/cocos2dx/lua/AppActivity;->writeLeInt([BII)V

    .line 333
    const/16 v7, 0x8

    const/16 v8, 0x57

    aput-byte v8, v4, v7

    const/16 v7, 0x9

    const/16 v8, 0x41

    aput-byte v8, v4, v7

    const/16 v7, 0xa

    const/16 v8, 0x56

    aput-byte v8, v4, v7

    const/16 v7, 0xb

    const/16 v8, 0x45

    aput-byte v8, v4, v7

    .line 334
    const/16 v7, 0xc

    const/16 v8, 0x66

    aput-byte v8, v4, v7

    const/16 v7, 0xd

    const/16 v8, 0x6d

    aput-byte v8, v4, v7

    const/16 v7, 0xe

    const/16 v8, 0x74

    aput-byte v8, v4, v7

    const/16 v7, 0xf

    const/16 v9, 0x20

    aput-byte v9, v4, v7

    .line 335
    const/16 v7, 0x10

    invoke-static {v4, v7, v7}, Lorg/cocos2dx/lua/AppActivity;->writeLeInt([BII)V

    .line 336
    const/16 v10, 0x14

    aput-byte v2, v4, v10

    const/16 v10, 0x15

    aput-byte v6, v4, v10

    .line 337
    const/16 v10, 0x16

    aput-byte v2, v4, v10

    const/16 v2, 0x17

    aput-byte v6, v4, v2

    .line 338
    const/16 v2, 0x18

    invoke-static {v4, v2, v0}, Lorg/cocos2dx/lua/AppActivity;->writeLeInt([BII)V

    .line 339
    mul-int/lit8 v2, v0, 0x2

    const/16 v10, 0x1c

    invoke-static {v4, v10, v2}, Lorg/cocos2dx/lua/AppActivity;->writeLeInt([BII)V

    .line 340
    aput-byte v5, v4, v9

    const/16 v2, 0x21

    aput-byte v6, v4, v2

    .line 341
    const/16 v2, 0x22

    aput-byte v7, v4, v2

    const/16 v2, 0x23

    aput-byte v6, v4, v2

    .line 342
    const/16 v2, 0x64

    const/16 v5, 0x24

    aput-byte v2, v4, v5

    const/16 v2, 0x25

    const/16 v5, 0x61

    aput-byte v5, v4, v2

    const/16 v2, 0x26

    aput-byte v8, v4, v2

    const/16 v2, 0x27

    aput-byte v5, v4, v2

    .line 343
    const/16 v2, 0x28

    invoke-static {v4, v2, v3}, Lorg/cocos2dx/lua/AppActivity;->writeLeInt([BII)V

    .line 344
    :try_start_0
    new-instance v2, Ljava/io/FileOutputStream;

    invoke-direct {v2, p0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 345
    .local v2, "fos":Ljava/io/FileOutputStream;
    :try_start_1
    invoke-virtual {v2, v4}, Ljava/io/FileOutputStream;->write([B)V

    .line 346
    const/16 v5, 0x1000

    new-array v5, v5, [B

    .line 347
    .local v5, "zeros":[B
    move v7, v3

    .line 348
    .local v7, "rem":I
    :goto_0
    if-lez v7, :cond_1

    .line 349
    array-length v8, v5

    invoke-static {v8, v7}, Ljava/lang/Math;->min(II)I

    move-result v8

    .line 350
    .local v8, "chunk":I
    invoke-virtual {v2, v5, v6, v8}, Ljava/io/FileOutputStream;->write([BII)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 351
    sub-int/2addr v7, v8

    .line 352
    .end local v8    # "chunk":I
    goto :goto_0

    .line 353
    .end local v5    # "zeros":[B
    .end local v7    # "rem":I
    :cond_1
    :try_start_2
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 355
    .end local v2    # "fos":Ljava/io/FileOutputStream;
    goto :goto_2

    .line 344
    .restart local v2    # "fos":Ljava/io/FileOutputStream;
    :catchall_0
    move-exception v5

    :try_start_3
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v6

    :try_start_4
    invoke-virtual {v5, v6}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    .end local v0    # "sampleRate":I
    .end local v1    # "numSamples":I
    .end local v3    # "dataSize":I
    .end local v4    # "header":[B
    .end local p0    # "file":Ljava/io/File;
    .end local p1    # "seconds":I
    :goto_1
    throw v5
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_4} :catch_0

    .line 353
    .end local v2    # "fos":Ljava/io/FileOutputStream;
    .restart local v0    # "sampleRate":I
    .restart local v1    # "numSamples":I
    .restart local v3    # "dataSize":I
    .restart local v4    # "header":[B
    .restart local p0    # "file":Ljava/io/File;
    .restart local p1    # "seconds":I
    :catch_0
    move-exception v2

    .line 354
    .local v2, "e":Ljava/lang/Exception;
    const-string v5, "QQSGVoice"

    const-string v6, "writeSilentWavFile error"

    invoke-static {v5, v6, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 356
    .end local v2    # "e":Ljava/lang/Exception;
    :goto_2
    return-void
.end method
