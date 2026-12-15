.class public abstract Ldev/axmol/lib/AxmolActivity;
.super Landroidx/appcompat/app/AppCompatActivity;
.source "AxmolActivity.java"

# interfaces
.implements Ldev/axmol/lib/AxmolEngine$AxmolEngineListener;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;
    }
.end annotation


# static fields
.field static final synthetic $assertionsDisabled:Z

.field private static final TAG:Ljava/lang/String;

.field private static sContext:Ldev/axmol/lib/AxmolActivity;


# instance fields
.field private mEditBoxHelper:Ldev/axmol/lib/EditBoxHelper;

.field protected mFrameLayout:Ldev/axmol/lib/ResizeLayout;

.field private mGLContextAttrs:[I

.field private mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

.field private mHandler:Ldev/axmol/lib/AxmolHandler;

.field private mWebViewHelper:Ldev/axmol/lib/WebViewHelper;

.field private showVirtualButton:Z


# direct methods
.method static bridge synthetic -$$Nest$fgetmGLSurfaceView(Ldev/axmol/lib/AxmolActivity;)Ldev/axmol/lib/AxmolGLSurfaceView;
    .locals 0

    iget-object p0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    return-object p0
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 57
    nop

    .line 62
    const-class v0, Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    .line 71
    const/4 v0, 0x0

    sput-object v0, Ldev/axmol/lib/AxmolActivity;->sContext:Ldev/axmol/lib/AxmolActivity;

    return-void
.end method

.method public constructor <init>()V
    .locals 2

    .line 57
    invoke-direct {p0}, Landroidx/appcompat/app/AppCompatActivity;-><init>()V

    .line 68
    const/4 v0, 0x0

    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    .line 69
    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLContextAttrs:[I

    .line 70
    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mHandler:Ldev/axmol/lib/AxmolHandler;

    .line 72
    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mWebViewHelper:Ldev/axmol/lib/WebViewHelper;

    .line 73
    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mEditBoxHelper:Ldev/axmol/lib/EditBoxHelper;

    .line 74
    const/4 v1, 0x0

    iput-boolean v1, p0, Ldev/axmol/lib/AxmolActivity;->showVirtualButton:Z

    .line 287
    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    return-void
.end method

.method public static getContext()Landroid/content/Context;
    .locals 1

    .line 81
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->sContext:Ldev/axmol/lib/AxmolActivity;

    return-object v0
.end method

.method private static native getGLContextAttrs()[I
.end method

.method private static isAndroidEmulator()Z
    .locals 6

    .line 381
    sget-object v0, Landroid/os/Build;->MODEL:Ljava/lang/String;

    .line 382
    .local v0, "model":Ljava/lang/String;
    sget-object v1, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "model="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 383
    sget-object v1, Landroid/os/Build;->PRODUCT:Ljava/lang/String;

    .line 384
    .local v1, "product":Ljava/lang/String;
    sget-object v2, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "product="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 385
    const/4 v2, 0x0

    .line 386
    .local v2, "isEmulator":Z
    if-eqz v1, :cond_2

    .line 387
    const-string v3, "sdk"

    invoke-virtual {v1, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_1

    const-string v3, "_sdk"

    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v3

    if-nez v3, :cond_1

    const-string v3, "sdk_"

    invoke-virtual {v1, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v3

    if-eqz v3, :cond_0

    goto :goto_0

    :cond_0
    const/4 v3, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v3, 0x1

    :goto_1
    move v2, v3

    .line 389
    :cond_2
    sget-object v3, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "isEmulator="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v3, v4}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 390
    return v2
.end method

.method private static isDeviceAsleep()Z
    .locals 2

    .line 399
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v0

    const-string v1, "power"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/os/PowerManager;

    .line 400
    .local v0, "powerManager":Landroid/os/PowerManager;
    if-nez v0, :cond_0

    .line 401
    const/4 v1, 0x0

    return v1

    .line 403
    :cond_0
    nop

    .line 404
    invoke-virtual {v0}, Landroid/os/PowerManager;->isInteractive()Z

    move-result v1

    xor-int/lit8 v1, v1, 0x1

    return v1
.end method

.method private static isDeviceLocked()Z
    .locals 2

    .line 394
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v0

    const-string v1, "keyguard"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/KeyguardManager;

    .line 395
    .local v0, "keyguardManager":Landroid/app/KeyguardManager;
    invoke-virtual {v0}, Landroid/app/KeyguardManager;->isKeyguardLocked()Z

    move-result v1

    return v1
.end method


# virtual methods
.method public getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;
    .locals 1

    .line 77
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    return-object v0
.end method

.method protected hideVirtualButton()V
    .locals 13

    .line 346
    iget-boolean v0, p0, Ldev/axmol/lib/AxmolActivity;->showVirtualButton:Z

    if-eqz v0, :cond_0

    .line 347
    return-void

    .line 350
    :cond_0
    nop

    .line 353
    const-class v0, Landroid/view/View;

    .line 356
    .local v0, "viewClass":Ljava/lang/Class;
    :try_start_0
    const-string v1, "SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION"

    invoke-static {v0, v1}, Ldev/axmol/lib/ReflectionHelper;->getConstantValue(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    .line 357
    .local v1, "SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION":I
    const-string v2, "SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN"

    invoke-static {v0, v2}, Ldev/axmol/lib/ReflectionHelper;->getConstantValue(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Integer;

    invoke-virtual {v2}, Ljava/lang/Integer;->intValue()I

    move-result v2

    .line 358
    .local v2, "SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN":I
    const-string v3, "SYSTEM_UI_FLAG_HIDE_NAVIGATION"

    invoke-static {v0, v3}, Ldev/axmol/lib/ReflectionHelper;->getConstantValue(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Integer;

    invoke-virtual {v3}, Ljava/lang/Integer;->intValue()I

    move-result v3

    .line 359
    .local v3, "SYSTEM_UI_FLAG_HIDE_NAVIGATION":I
    const-string v4, "SYSTEM_UI_FLAG_FULLSCREEN"

    invoke-static {v0, v4}, Ldev/axmol/lib/ReflectionHelper;->getConstantValue(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/Integer;

    invoke-virtual {v4}, Ljava/lang/Integer;->intValue()I

    move-result v4

    .line 360
    .local v4, "SYSTEM_UI_FLAG_FULLSCREEN":I
    const-string v5, "SYSTEM_UI_FLAG_IMMERSIVE_STICKY"

    invoke-static {v0, v5}, Ldev/axmol/lib/ReflectionHelper;->getConstantValue(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v5

    .line 361
    .local v5, "SYSTEM_UI_FLAG_IMMERSIVE_STICKY":I
    const-string v6, "SYSTEM_UI_FLAG_LAYOUT_STABLE"

    invoke-static {v0, v6}, Ldev/axmol/lib/ReflectionHelper;->getConstantValue(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/Integer;

    invoke-virtual {v6}, Ljava/lang/Integer;->intValue()I

    move-result v6

    .line 364
    .local v6, "SYSTEM_UI_FLAG_LAYOUT_STABLE":I
    or-int v7, v6, v1

    or-int/2addr v7, v2

    or-int/2addr v7, v3

    or-int/2addr v7, v4

    or-int/2addr v7, v5

    invoke-static {v7}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    const/4 v8, 0x1

    new-array v9, v8, [Ljava/lang/Object;

    const/4 v10, 0x0

    aput-object v7, v9, v10

    .line 370
    .local v9, "parameters":[Ljava/lang/Object;
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->getWindow()Landroid/view/Window;

    move-result-object v7

    invoke-virtual {v7}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v7

    const-string v11, "setSystemUiVisibility"

    new-array v8, v8, [Ljava/lang/Class;

    sget-object v12, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v12, v8, v10

    invoke-static {v7, v11, v8, v9}, Ldev/axmol/lib/ReflectionHelper;->invokeInstanceMethod(Ljava/lang/Object;Ljava/lang/String;[Ljava/lang/Class;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catch Ljava/lang/NullPointerException; {:try_start_0 .. :try_end_0} :catch_0

    .line 376
    nop

    .end local v1    # "SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION":I
    .end local v2    # "SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN":I
    .end local v3    # "SYSTEM_UI_FLAG_HIDE_NAVIGATION":I
    .end local v4    # "SYSTEM_UI_FLAG_FULLSCREEN":I
    .end local v5    # "SYSTEM_UI_FLAG_IMMERSIVE_STICKY":I
    .end local v6    # "SYSTEM_UI_FLAG_LAYOUT_STABLE":I
    .end local v9    # "parameters":[Ljava/lang/Object;
    goto :goto_0

    .line 374
    :catch_0
    move-exception v1

    .line 375
    .local v1, "e":Ljava/lang/NullPointerException;
    sget-object v2, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v3, "hideVirtualButton"

    invoke-static {v2, v3, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 378
    .end local v0    # "viewClass":Ljava/lang/Class;
    .end local v1    # "e":Ljava/lang/NullPointerException;
    :goto_0
    return-void
.end method

.method public impactOccurred(I)V
    .locals 1
    .param p1, "style"    # I

    .line 95
    const/4 v0, 0x1

    .line 96
    .local v0, "feedback":I
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolActivity;->performHapticFeedback(I)V

    .line 97
    return-void
.end method

.method public init()V
    .locals 5

    .line 294
    new-instance v0, Landroid/view/ViewGroup$LayoutParams;

    const/4 v1, -0x1

    invoke-direct {v0, v1, v1}, Landroid/view/ViewGroup$LayoutParams;-><init>(II)V

    .line 298
    .local v0, "framelayout_params":Landroid/view/ViewGroup$LayoutParams;
    new-instance v2, Ldev/axmol/lib/ResizeLayout;

    invoke-direct {v2, p0}, Ldev/axmol/lib/ResizeLayout;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    .line 300
    iget-object v2, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    invoke-virtual {v2, v0}, Ldev/axmol/lib/ResizeLayout;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 303
    new-instance v2, Landroid/view/ViewGroup$LayoutParams;

    const/4 v3, -0x2

    invoke-direct {v2, v1, v3}, Landroid/view/ViewGroup$LayoutParams;-><init>(II)V

    .line 306
    .local v2, "edittext_layout_params":Landroid/view/ViewGroup$LayoutParams;
    new-instance v1, Ldev/axmol/lib/AxmolEditBox;

    invoke-direct {v1, p0}, Ldev/axmol/lib/AxmolEditBox;-><init>(Landroid/content/Context;)V

    .line 307
    .local v1, "edittext":Ldev/axmol/lib/AxmolEditBox;
    invoke-virtual {v1, v2}, Ldev/axmol/lib/AxmolEditBox;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 308
    const/16 v3, 0x8

    invoke-virtual {v1, v3}, Ldev/axmol/lib/AxmolEditBox;->setVisibility(I)V

    .line 310
    iget-object v3, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    invoke-virtual {v3, v1}, Ldev/axmol/lib/ResizeLayout;->addView(Landroid/view/View;)V

    .line 313
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->onCreateView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v3

    iput-object v3, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    .line 314
    iget-object v3, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    const/4 v4, 0x1

    invoke-virtual {v3, v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->setPreserveEGLContextOnPause(Z)V

    .line 317
    iget-object v3, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    iget-object v4, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v3, v4}, Ldev/axmol/lib/ResizeLayout;->addView(Landroid/view/View;)V

    .line 324
    iget-object v3, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    new-instance v4, Ldev/axmol/lib/AxmolRenderer;

    invoke-direct {v4}, Ldev/axmol/lib/AxmolRenderer;-><init>()V

    invoke-virtual {v3, v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->setRenderer(Landroid/opengl/GLSurfaceView$Renderer;)V

    .line 325
    iget-object v3, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v3, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->setEditText(Ldev/axmol/lib/AxmolEditBox;)V

    .line 328
    iget-object v3, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    invoke-virtual {p0, v3}, Ldev/axmol/lib/AxmolActivity;->setContentView(Landroid/view/View;)V

    .line 329
    return-void
.end method

.method public notificationOccurred(I)V
    .locals 2
    .param p1, "type"    # I

    .line 101
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    if-lt v0, v1, :cond_0

    .line 102
    packed-switch p1, :pswitch_data_0

    .line 108
    const/16 v0, 0x10

    .line 109
    .local v0, "feedback":I
    goto :goto_0

    .line 105
    .end local v0    # "feedback":I
    :pswitch_0
    const/16 v0, 0x11

    .line 106
    .restart local v0    # "feedback":I
    goto :goto_0

    .line 112
    .end local v0    # "feedback":I
    :cond_0
    const/4 v0, 0x1

    .line 114
    .restart local v0    # "feedback":I
    :goto_0
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolActivity;->performHapticFeedback(I)V

    .line 115
    return-void

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_0
        :pswitch_0
    .end packed-switch
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 2
    .param p1, "requestCode"    # I
    .param p2, "resultCode"    # I
    .param p3, "data"    # Landroid/content/Intent;

    .line 279
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getOnActivityResultListeners()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_0
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;

    .line 280
    .local v1, "listener":Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;
    invoke-interface {v1, p1, p2, p3}, Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;->onActivityResult(IILandroid/content/Intent;)Z

    .line 281
    .end local v1    # "listener":Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;
    goto :goto_0

    .line 283
    :cond_0
    invoke-super {p0, p1, p2, p3}, Landroidx/appcompat/app/AppCompatActivity;->onActivityResult(IILandroid/content/Intent;)V

    .line 284
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 2
    .param p1, "savedInstanceState"    # Landroid/os/Bundle;

    .line 154
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "onCreate()"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 155
    invoke-super {p0, p1}, Landroidx/appcompat/app/AppCompatActivity;->onCreate(Landroid/os/Bundle;)V

    .line 158
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->isTaskRoot()Z

    move-result v0

    if-nez v0, :cond_0

    .line 162
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->finish()V

    .line 163
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "[Workaround] Ignore the activity started from icon!"

    invoke-static {v0, v1}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 164
    return-void

    .line 167
    :cond_0
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->hideVirtualButton()V

    .line 169
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->onLoadNativeLibraries()V

    .line 171
    sput-object p0, Ldev/axmol/lib/AxmolActivity;->sContext:Ldev/axmol/lib/AxmolActivity;

    .line 172
    new-instance v0, Ldev/axmol/lib/AxmolHandler;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolHandler;-><init>(Ldev/axmol/lib/AxmolActivity;)V

    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mHandler:Ldev/axmol/lib/AxmolHandler;

    .line 174
    invoke-static {p0}, Ldev/axmol/lib/AxmolEngine;->init(Landroid/app/Activity;)V

    .line 176
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getGLContextAttrs()[I

    move-result-object v0

    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLContextAttrs:[I

    .line 177
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->init()V

    .line 179
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mWebViewHelper:Ldev/axmol/lib/WebViewHelper;

    if-nez v0, :cond_1

    .line 180
    new-instance v0, Ldev/axmol/lib/WebViewHelper;

    iget-object v1, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    invoke-direct {v0, v1}, Ldev/axmol/lib/WebViewHelper;-><init>(Landroid/widget/FrameLayout;)V

    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mWebViewHelper:Ldev/axmol/lib/WebViewHelper;

    .line 183
    :cond_1
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mEditBoxHelper:Ldev/axmol/lib/EditBoxHelper;

    if-nez v0, :cond_2

    .line 184
    new-instance v0, Ldev/axmol/lib/EditBoxHelper;

    iget-object v1, p0, Ldev/axmol/lib/AxmolActivity;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    invoke-direct {v0, v1}, Ldev/axmol/lib/EditBoxHelper;-><init>(Ldev/axmol/lib/ResizeLayout;)V

    iput-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mEditBoxHelper:Ldev/axmol/lib/EditBoxHelper;

    .line 187
    :cond_2
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    .line 188
    .local v0, "window":Landroid/view/Window;
    const/16 v1, 0x20

    invoke-virtual {v0, v1}, Landroid/view/Window;->setSoftInputMode(I)V

    .line 191
    const/4 v1, 0x3

    invoke-virtual {p0, v1}, Ldev/axmol/lib/AxmolActivity;->setVolumeControlStream(I)V

    .line 192
    return-void
.end method

.method public onCreateView()Ldev/axmol/lib/AxmolGLSurfaceView;
    .locals 3

    .line 333
    new-instance v0, Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolGLSurfaceView;-><init>(Landroid/content/Context;)V

    .line 339
    .local v0, "glSurfaceView":Ldev/axmol/lib/AxmolGLSurfaceView;
    new-instance v1, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;

    iget-object v2, p0, Ldev/axmol/lib/AxmolActivity;->mGLContextAttrs:[I

    invoke-direct {v1, p0, v2}, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;-><init>(Ldev/axmol/lib/AxmolActivity;[I)V

    .line 340
    .local v1, "chooser":Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;
    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->setEGLConfigChooser(Landroid/opengl/GLSurfaceView$EGLConfigChooser;)V

    .line 342
    return-object v0
.end method

.method protected onDestroy()V
    .locals 2

    .line 253
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "onDestroy()"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 254
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onDestroy()V

    .line 255
    return-void
.end method

.method protected onLoadNativeLibraries()V
    .locals 4

    .line 137
    :try_start_0
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0x80

    invoke-virtual {v0, v1, v2}, Landroid/content/pm/PackageManager;->getApplicationInfo(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;

    move-result-object v0

    .line 138
    .local v0, "ai":Landroid/content/pm/ApplicationInfo;
    iget-object v1, v0, Landroid/content/pm/ApplicationInfo;->metaData:Landroid/os/Bundle;

    .line 139
    .local v1, "bundle":Landroid/os/Bundle;
    const-string v2, "android.app.lib_name"

    invoke-virtual {v1, v2}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 140
    .local v2, "libName":Ljava/lang/String;
    if-eqz v2, :cond_0

    .line 141
    invoke-static {v2}, Ljava/lang/System;->loadLibrary(Ljava/lang/String;)V

    .line 145
    .end local v0    # "ai":Landroid/content/pm/ApplicationInfo;
    .end local v1    # "bundle":Landroid/os/Bundle;
    .end local v2    # "libName":Ljava/lang/String;
    goto :goto_0

    .line 140
    .restart local v0    # "ai":Landroid/content/pm/ApplicationInfo;
    .restart local v1    # "bundle":Landroid/os/Bundle;
    .restart local v2    # "libName":Ljava/lang/String;
    :cond_0
    new-instance v3, Ljava/lang/AssertionError;

    invoke-direct {v3}, Ljava/lang/AssertionError;-><init>()V

    throw v3
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 142
    .end local v0    # "ai":Landroid/content/pm/ApplicationInfo;
    .end local v1    # "bundle":Landroid/os/Bundle;
    .end local v2    # "libName":Ljava/lang/String;
    :catch_0
    move-exception v0

    .line 144
    .local v0, "e":Ljava/lang/Exception;
    sget-object v1, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v2, "Error loading native library"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    .line 146
    .end local v0    # "e":Ljava/lang/Exception;
    :goto_0
    return-void
.end method

.method protected onPause()V
    .locals 2

    .line 226
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "onPause()"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 228
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->onPause()V

    .line 229
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->setRenderMode(I)V

    .line 230
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->handleOnPause()V

    .line 232
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onPause()V

    .line 233
    return-void
.end method

.method protected onRestart()V
    .locals 2

    .line 247
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "onRestart()"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 248
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onRestart()V

    .line 249
    return-void
.end method

.method protected onResume()V
    .locals 2

    .line 215
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "onResume()"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 216
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onResume()V

    .line 218
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->hideVirtualButton()V

    .line 219
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->onResume()V

    .line 220
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->handleOnResume()V

    .line 221
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->setRenderMode(I)V

    .line 222
    return-void
.end method

.method protected onStart()V
    .locals 2

    .line 207
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "onStart()"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 208
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onStart()V

    .line 210
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->onResume()V

    .line 211
    return-void
.end method

.method protected onStop()V
    .locals 2

    .line 237
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    const-string v1, "onStop()"

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 239
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->waitForPauseToComplete()V

    .line 240
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->onPause()V

    .line 242
    invoke-super {p0}, Landroidx/appcompat/app/AppCompatActivity;->onStop()V

    .line 243
    return-void
.end method

.method public onWindowFocusChanged(Z)V
    .locals 3
    .param p1, "hasFocus"    # Z

    .line 259
    sget-object v0, Ldev/axmol/lib/AxmolActivity;->TAG:Ljava/lang/String;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "onWindowFocusChanged() hasFocus="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 260
    invoke-super {p0, p1}, Landroidx/appcompat/app/AppCompatActivity;->onWindowFocusChanged(Z)V

    .line 261
    return-void
.end method

.method protected performHapticFeedback(I)V
    .locals 1
    .param p1, "feedback"    # I

    .line 128
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v0

    invoke-virtual {v0, p1}, Landroid/view/View;->performHapticFeedback(I)Z

    .line 129
    return-void
.end method

.method public runOnGLThread(Ljava/lang/Runnable;)V
    .locals 0
    .param p1, "runnable"    # Ljava/lang/Runnable;
    .annotation runtime Ljava/lang/Deprecated;
    .end annotation

    .line 273
    invoke-static {p1}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 274
    return-void
.end method

.method public selectionChanged()V
    .locals 2

    .line 119
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    if-lt v0, v1, :cond_0

    .line 120
    const/4 v0, 0x4

    .local v0, "feedback":I
    goto :goto_0

    .line 122
    .end local v0    # "feedback":I
    :cond_0
    const/4 v0, 0x1

    .line 124
    .restart local v0    # "feedback":I
    :goto_0
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolActivity;->performHapticFeedback(I)V

    .line 125
    return-void
.end method

.method public setEnableVirtualButton(Z)V
    .locals 0
    .param p1, "value"    # Z

    .line 132
    iput-boolean p1, p0, Ldev/axmol/lib/AxmolActivity;->showVirtualButton:Z

    .line 133
    return-void
.end method

.method public setKeepScreenOn(Z)V
    .locals 2
    .param p1, "value"    # Z

    .line 85
    move v0, p1

    .line 86
    .local v0, "newValue":Z
    new-instance v1, Ldev/axmol/lib/AxmolActivity$1;

    invoke-direct {v1, p0, v0}, Ldev/axmol/lib/AxmolActivity$1;-><init>(Ldev/axmol/lib/AxmolActivity;Z)V

    invoke-virtual {p0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 92
    return-void
.end method

.method public showDialog(Ljava/lang/String;Ljava/lang/String;)V
    .locals 2
    .param p1, "pTitle"    # Ljava/lang/String;
    .param p2, "pMessage"    # Ljava/lang/String;

    .line 265
    new-instance v0, Landroid/os/Message;

    invoke-direct {v0}, Landroid/os/Message;-><init>()V

    .line 266
    .local v0, "msg":Landroid/os/Message;
    const/4 v1, 0x1

    iput v1, v0, Landroid/os/Message;->what:I

    .line 267
    new-instance v1, Ldev/axmol/lib/AxmolHandler$DialogMessage;

    invoke-direct {v1, p1, p2}, Ldev/axmol/lib/AxmolHandler$DialogMessage;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    iput-object v1, v0, Landroid/os/Message;->obj:Ljava/lang/Object;

    .line 268
    iget-object v1, p0, Ldev/axmol/lib/AxmolActivity;->mHandler:Ldev/axmol/lib/AxmolHandler;

    invoke-virtual {v1, v0}, Ldev/axmol/lib/AxmolHandler;->sendMessage(Landroid/os/Message;)Z

    .line 269
    return-void
.end method
