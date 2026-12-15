.class public Ldev/axmol/lib/AxmolRenderer;
.super Ljava/lang/Object;
.source "AxmolRenderer.java"

# interfaces
.implements Landroid/opengl/GLSurfaceView$Renderer;


# static fields
.field private static FPS_CONTROL_THRESHOLD:J = 0x0L

.field private static final NANOSECONDSPERMICROSECOND:J = 0xf4240L

.field private static final NANOSECONDSPERSECOND:J = 0x3b9aca00L

.field private static gNativeInitialized:Z

.field private static gNativeIsPaused:Z

.field private static sAnimationInterval:J


# instance fields
.field private mLastTickInNanoSeconds:J

.field private mScreenHeight:I

.field private mScreenWidth:I

.field private mSurfaceCreated:Z


# direct methods
.method static constructor <clinit>()V
    .locals 2

    .line 40
    const-wide/32 v0, 0xfe502c

    sput-wide v0, Ldev/axmol/lib/AxmolRenderer;->sAnimationInterval:J

    .line 41
    const-wide/32 v0, 0xcb735

    sput-wide v0, Ldev/axmol/lib/AxmolRenderer;->FPS_CONTROL_THRESHOLD:J

    .line 50
    const/4 v0, 0x0

    sput-boolean v0, Ldev/axmol/lib/AxmolRenderer;->gNativeInitialized:Z

    .line 51
    sput-boolean v0, Ldev/axmol/lib/AxmolRenderer;->gNativeIsPaused:Z

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 31
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 52
    const/4 v0, 0x0

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolRenderer;->mSurfaceCreated:Z

    return-void
.end method

.method private static native nativeDeleteBackward(I)V
.end method

.method private static native nativeGetContentText()Ljava/lang/String;
.end method

.method private static native nativeInit(II)V
.end method

.method private static native nativeInsertText(Ljava/lang/String;)V
.end method

.method private static native nativeKeyEvent(IZ)Z
.end method

.method private static native nativeOnContextLost(Z)V
.end method

.method private static native nativeOnPause()V
.end method

.method private static native nativeOnResume()V
.end method

.method private static native nativeOnSurfaceChanged(II)V
.end method

.method private static native nativeRender()V
.end method

.method private static native nativeTouchesBegin(IFF)V
.end method

.method private static native nativeTouchesCancel([I[F[F)V
.end method

.method private static native nativeTouchesEnd(IFF)V
.end method

.method private static native nativeTouchesMove([I[F[F)V
.end method

.method public static setAnimationInterval(F)V
    .locals 2
    .param p0, "interval"    # F

    .line 63
    const v0, 0x4e6e6b28    # 1.0E9f

    mul-float v0, v0, p0

    float-to-long v0, v0

    sput-wide v0, Ldev/axmol/lib/AxmolRenderer;->sAnimationInterval:J

    .line 64
    return-void
.end method


# virtual methods
.method public getContentText()Ljava/lang/String;
    .locals 1

    .line 194
    invoke-static {}, Ldev/axmol/lib/AxmolRenderer;->nativeGetContentText()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public handleActionCancel([I[F[F)V
    .locals 0
    .param p1, "ids"    # [I
    .param p2, "xs"    # [F
    .param p3, "ys"    # [F

    .line 145
    invoke-static {p1, p2, p3}, Ldev/axmol/lib/AxmolRenderer;->nativeTouchesCancel([I[F[F)V

    .line 146
    return-void
.end method

.method public handleActionDown(IFF)V
    .locals 0
    .param p1, "id"    # I
    .param p2, "x"    # F
    .param p3, "y"    # F

    .line 137
    invoke-static {p1, p2, p3}, Ldev/axmol/lib/AxmolRenderer;->nativeTouchesBegin(IFF)V

    .line 138
    return-void
.end method

.method public handleActionMove([I[F[F)V
    .locals 0
    .param p1, "ids"    # [I
    .param p2, "xs"    # [F
    .param p3, "ys"    # [F

    .line 149
    invoke-static {p1, p2, p3}, Ldev/axmol/lib/AxmolRenderer;->nativeTouchesMove([I[F[F)V

    .line 150
    return-void
.end method

.method public handleActionUp(IFF)V
    .locals 0
    .param p1, "id"    # I
    .param p2, "x"    # F
    .param p3, "y"    # F

    .line 141
    invoke-static {p1, p2, p3}, Ldev/axmol/lib/AxmolRenderer;->nativeTouchesEnd(IFF)V

    .line 142
    return-void
.end method

.method public handleDeleteBackward(I)V
    .locals 0
    .param p1, "numChars"    # I

    .line 190
    invoke-static {p1}, Ldev/axmol/lib/AxmolRenderer;->nativeDeleteBackward(I)V

    .line 191
    return-void
.end method

.method public handleInsertText(Ljava/lang/String;)V
    .locals 0
    .param p1, "text"    # Ljava/lang/String;

    .line 186
    invoke-static {p1}, Ldev/axmol/lib/AxmolRenderer;->nativeInsertText(Ljava/lang/String;)V

    .line 187
    return-void
.end method

.method public handleKeyDown(I)V
    .locals 1
    .param p1, "keyCode"    # I

    .line 153
    const/4 v0, 0x1

    invoke-static {p1, v0}, Ldev/axmol/lib/AxmolRenderer;->nativeKeyEvent(IZ)Z

    .line 154
    return-void
.end method

.method public handleKeyUp(I)V
    .locals 1
    .param p1, "keyCode"    # I

    .line 157
    const/4 v0, 0x0

    invoke-static {p1, v0}, Ldev/axmol/lib/AxmolRenderer;->nativeKeyEvent(IZ)Z

    .line 158
    return-void
.end method

.method public handleOnPause()V
    .locals 1

    .line 167
    sget-boolean v0, Ldev/axmol/lib/AxmolRenderer;->gNativeInitialized:Z

    if-nez v0, :cond_0

    .line 168
    return-void

    .line 170
    :cond_0
    invoke-static {}, Ldev/axmol/lib/AxmolRenderer;->nativeOnPause()V

    .line 171
    const/4 v0, 0x1

    sput-boolean v0, Ldev/axmol/lib/AxmolRenderer;->gNativeIsPaused:Z

    .line 172
    return-void
.end method

.method public handleOnResume()V
    .locals 1

    .line 175
    sget-boolean v0, Ldev/axmol/lib/AxmolRenderer;->gNativeIsPaused:Z

    if-eqz v0, :cond_0

    .line 176
    invoke-static {}, Ldev/axmol/lib/AxmolRenderer;->nativeOnResume()V

    .line 177
    const/4 v0, 0x0

    sput-boolean v0, Ldev/axmol/lib/AxmolRenderer;->gNativeIsPaused:Z

    .line 179
    :cond_0
    return-void
.end method

.method public onDrawFrame(Ljavax/microedition/khronos/opengles/GL10;)V
    .locals 6
    .param p1, "gl"    # Ljavax/microedition/khronos/opengles/GL10;

    .line 101
    invoke-static {}, Ldev/axmol/lib/AxmolRenderer;->nativeRender()V

    .line 106
    sget-wide v0, Ldev/axmol/lib/AxmolRenderer;->sAnimationInterval:J

    sget-wide v2, Ldev/axmol/lib/AxmolRenderer;->FPS_CONTROL_THRESHOLD:J

    cmp-long v4, v0, v2

    if-lez v4, :cond_1

    .line 107
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v0

    iget-wide v2, p0, Ldev/axmol/lib/AxmolRenderer;->mLastTickInNanoSeconds:J

    sub-long/2addr v0, v2

    .line 109
    .local v0, "interval":J
    sget-wide v2, Ldev/axmol/lib/AxmolRenderer;->sAnimationInterval:J

    cmp-long v4, v0, v2

    if-gez v4, :cond_0

    .line 111
    :try_start_0
    sget-wide v2, Ldev/axmol/lib/AxmolRenderer;->sAnimationInterval:J

    sub-long/2addr v2, v0

    const-wide/32 v4, 0xf4240

    div-long/2addr v2, v4

    invoke-static {v2, v3}, Ljava/lang/Thread;->sleep(J)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 113
    goto :goto_0

    .line 112
    :catch_0
    move-exception v2

    .line 116
    :cond_0
    :goto_0
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v2

    iput-wide v2, p0, Ldev/axmol/lib/AxmolRenderer;->mLastTickInNanoSeconds:J

    .line 118
    .end local v0    # "interval":J
    :cond_1
    return-void
.end method

.method public onSurfaceChanged(Ljavax/microedition/khronos/opengles/GL10;II)V
    .locals 0
    .param p1, "GL10"    # Ljavax/microedition/khronos/opengles/GL10;
    .param p2, "width"    # I
    .param p3, "height"    # I

    .line 93
    invoke-static {p2, p3}, Ldev/axmol/lib/AxmolRenderer;->nativeOnSurfaceChanged(II)V

    .line 94
    return-void
.end method

.method public onSurfaceCreated(Ljavax/microedition/khronos/opengles/GL10;Ljavax/microedition/khronos/egl/EGLConfig;)V
    .locals 3
    .param p1, "GL10"    # Ljavax/microedition/khronos/opengles/GL10;
    .param p2, "EGLConfig"    # Ljavax/microedition/khronos/egl/EGLConfig;

    .line 77
    iget v0, p0, Ldev/axmol/lib/AxmolRenderer;->mScreenWidth:I

    iget v1, p0, Ldev/axmol/lib/AxmolRenderer;->mScreenHeight:I

    invoke-static {v0, v1}, Ldev/axmol/lib/AxmolRenderer;->nativeInit(II)V

    .line 78
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v0

    iput-wide v0, p0, Ldev/axmol/lib/AxmolRenderer;->mLastTickInNanoSeconds:J

    .line 80
    iget-boolean v0, p0, Ldev/axmol/lib/AxmolRenderer;->mSurfaceCreated:Z

    const/4 v1, 0x1

    xor-int/2addr v0, v1

    .line 81
    .local v0, "isWarmStart":Z
    iput-boolean v1, p0, Ldev/axmol/lib/AxmolRenderer;->mSurfaceCreated:Z

    .line 83
    sget-boolean v2, Ldev/axmol/lib/AxmolRenderer;->gNativeInitialized:Z

    if-eqz v2, :cond_0

    .line 85
    invoke-static {v0}, Ldev/axmol/lib/AxmolRenderer;->nativeOnContextLost(Z)V

    goto :goto_0

    .line 87
    :cond_0
    sput-boolean v1, Ldev/axmol/lib/AxmolRenderer;->gNativeInitialized:Z

    .line 89
    :goto_0
    return-void
.end method

.method public setScreenWidthAndHeight(II)V
    .locals 0
    .param p1, "surfaceWidth"    # I
    .param p2, "surfaceHeight"    # I

    .line 67
    iput p1, p0, Ldev/axmol/lib/AxmolRenderer;->mScreenWidth:I

    .line 68
    iput p2, p0, Ldev/axmol/lib/AxmolRenderer;->mScreenHeight:I

    .line 69
    return-void
.end method
