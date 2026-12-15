.class public Ldev/axmol/lib/AxmolGLSurfaceView;
.super Landroid/opengl/GLSurfaceView;
.source "AxmolGLSurfaceView.java"


# static fields
.field private static final HANDLER_CLOSE_IME_KEYBOARD:I = 0x3

.field private static final HANDLER_OPEN_IME_KEYBOARD:I = 0x2

.field private static final TAG:Ljava/lang/String;

.field private static mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

.field private static sHandler:Landroid/os/Handler;

.field private static sTextInputWraper:Ldev/axmol/lib/TextInputWrapper;


# instance fields
.field private mEditText:Ldev/axmol/lib/AxmolEditBox;

.field private mMultipleTouchEnabled:Z

.field private mNativePauseComplete:Ljava/util/concurrent/CountDownLatch;

.field private mRenderer:Ldev/axmol/lib/AxmolRenderer;

.field private mSoftKeyboardShown:Z


# direct methods
.method static bridge synthetic -$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;
    .locals 0

    iget-object p0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mEditText:Ldev/axmol/lib/AxmolEditBox;

    return-object p0
.end method

.method static bridge synthetic -$$Nest$fgetmRenderer(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolRenderer;
    .locals 0

    iget-object p0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mRenderer:Ldev/axmol/lib/AxmolRenderer;

    return-object p0
.end method

.method static bridge synthetic -$$Nest$sfgetmGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;
    .locals 1

    sget-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetsTextInputWraper()Ldev/axmol/lib/TextInputWrapper;
    .locals 1

    sget-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->sTextInputWraper:Ldev/axmol/lib/TextInputWrapper;

    return-object v0
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 47
    const-class v0, Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->TAG:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 1
    .param p1, "context"    # Landroid/content/Context;

    .line 91
    invoke-direct {p0, p1}, Landroid/opengl/GLSurfaceView;-><init>(Landroid/content/Context;)V

    .line 65
    const/4 v0, 0x0

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mSoftKeyboardShown:Z

    .line 66
    const/4 v0, 0x1

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    .line 93
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolGLSurfaceView;->initView()V

    .line 94
    return-void
.end method

.method public constructor <init>(Landroid/content/Context;Landroid/util/AttributeSet;)V
    .locals 1
    .param p1, "context"    # Landroid/content/Context;
    .param p2, "attrs"    # Landroid/util/AttributeSet;

    .line 97
    invoke-direct {p0, p1, p2}, Landroid/opengl/GLSurfaceView;-><init>(Landroid/content/Context;Landroid/util/AttributeSet;)V

    .line 65
    const/4 v0, 0x0

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mSoftKeyboardShown:Z

    .line 66
    const/4 v0, 0x1

    iput-boolean v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    .line 99
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolGLSurfaceView;->initView()V

    .line 100
    return-void
.end method

.method public static closeIMEKeyboard()V
    .locals 2

    .line 447
    new-instance v0, Landroid/os/Message;

    invoke-direct {v0}, Landroid/os/Message;-><init>()V

    .line 448
    .local v0, "msg":Landroid/os/Message;
    const/4 v1, 0x3

    iput v1, v0, Landroid/os/Message;->what:I

    .line 449
    sget-object v1, Ldev/axmol/lib/AxmolGLSurfaceView;->sHandler:Landroid/os/Handler;

    invoke-virtual {v1, v0}, Landroid/os/Handler;->sendMessage(Landroid/os/Message;)Z

    .line 450
    return-void
.end method

.method private static dumpMotionEvent(Landroid/view/MotionEvent;)V
    .locals 10
    .param p0, "event"    # Landroid/view/MotionEvent;

    .line 471
    const-string v8, "8?"

    const-string v9, "9?"

    const-string v0, "DOWN"

    const-string v1, "UP"

    const-string v2, "MOVE"

    const-string v3, "CANCEL"

    const-string v4, "OUTSIDE"

    const-string v5, "POINTER_DOWN"

    const-string v6, "POINTER_UP"

    const-string v7, "7?"

    filled-new-array/range {v0 .. v9}, [Ljava/lang/String;

    move-result-object v0

    .line 472
    .local v0, "names":[Ljava/lang/String;
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    .line 473
    .local v1, "sb":Ljava/lang/StringBuilder;
    invoke-virtual {p0}, Landroid/view/MotionEvent;->getAction()I

    move-result v2

    .line 474
    .local v2, "action":I
    and-int/lit16 v3, v2, 0xff

    .line 475
    .local v3, "actionCode":I
    const-string v4, "event ACTION_"

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    aget-object v5, v0, v3

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 476
    const/4 v4, 0x5

    const-string v5, "(pid "

    if-eq v3, v4, :cond_0

    const/4 v4, 0x6

    if-ne v3, v4, :cond_1

    .line 477
    :cond_0
    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    shr-int/lit8 v6, v2, 0x8

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 478
    const-string v4, ")"

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 480
    :cond_1
    const-string v4, "["

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 481
    const/4 v4, 0x0

    .local v4, "i":I
    :goto_0
    invoke-virtual {p0}, Landroid/view/MotionEvent;->getPointerCount()I

    move-result v6

    if-ge v4, v6, :cond_3

    .line 482
    const-string v6, "#"

    invoke-virtual {v1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 483
    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {p0, v4}, Landroid/view/MotionEvent;->getPointerId(I)I

    move-result v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 484
    const-string v6, ")="

    invoke-virtual {v1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {p0, v4}, Landroid/view/MotionEvent;->getX(I)F

    move-result v7

    float-to-int v7, v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 485
    const-string v6, ","

    invoke-virtual {v1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {p0, v4}, Landroid/view/MotionEvent;->getY(I)F

    move-result v7

    float-to-int v7, v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    .line 486
    add-int/lit8 v6, v4, 0x1

    invoke-virtual {p0}, Landroid/view/MotionEvent;->getPointerCount()I

    move-result v7

    if-ge v6, v7, :cond_2

    .line 487
    const-string v6, ";"

    invoke-virtual {v1, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 481
    :cond_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 490
    .end local v4    # "i":I
    :cond_3
    const-string v4, "]"

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    .line 491
    sget-object v4, Ldev/axmol/lib/AxmolGLSurfaceView;->TAG:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 492
    return-void
.end method

.method private getContentText()Ljava/lang/String;
    .locals 1

    .line 172
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mRenderer:Ldev/axmol/lib/AxmolRenderer;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolRenderer;->getContentText()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public static getInstance()Ldev/axmol/lib/AxmolGLSurfaceView;
    .locals 1

    .line 153
    sget-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    return-object v0
.end method

.method public static openIMEKeyboard()V
    .locals 2

    .line 440
    new-instance v0, Landroid/os/Message;

    invoke-direct {v0}, Landroid/os/Message;-><init>()V

    .line 441
    .local v0, "msg":Landroid/os/Message;
    const/4 v1, 0x2

    iput v1, v0, Landroid/os/Message;->what:I

    .line 442
    sget-object v1, Ldev/axmol/lib/AxmolGLSurfaceView;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->getContentText()Ljava/lang/String;

    move-result-object v1

    iput-object v1, v0, Landroid/os/Message;->obj:Ljava/lang/Object;

    .line 443
    sget-object v1, Ldev/axmol/lib/AxmolGLSurfaceView;->sHandler:Landroid/os/Handler;

    invoke-virtual {v1, v0}, Landroid/os/Handler;->sendMessage(Landroid/os/Message;)Z

    .line 444
    return-void
.end method

.method public static queueAccelerometer(FFFJ)V
    .locals 7
    .param p0, "x"    # F
    .param p1, "y"    # F
    .param p2, "z"    # F
    .param p3, "timestamp"    # J

    .line 157
    sget-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    new-instance v1, Ldev/axmol/lib/AxmolGLSurfaceView$2;

    move v2, p0

    move v3, p1

    move v4, p2

    move-wide v5, p3

    .end local p0    # "x":F
    .end local p1    # "y":F
    .end local p2    # "z":F
    .end local p3    # "timestamp":J
    .local v2, "x":F
    .local v3, "y":F
    .local v4, "z":F
    .local v5, "timestamp":J
    invoke-direct/range {v1 .. v6}, Ldev/axmol/lib/AxmolGLSurfaceView$2;-><init>(FFFJ)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 163
    return-void
.end method


# virtual methods
.method public deleteBackward(I)V
    .locals 1
    .param p1, "numChars"    # I

    .line 462
    new-instance v0, Ldev/axmol/lib/AxmolGLSurfaceView$16;

    invoke-direct {v0, p0, p1}, Ldev/axmol/lib/AxmolGLSurfaceView$16;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;I)V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 468
    return-void
.end method

.method public getEditText()Ldev/axmol/lib/AxmolEditBox;
    .locals 1

    .line 176
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mEditText:Ldev/axmol/lib/AxmolEditBox;

    return-object v0
.end method

.method public handleOnPause()V
    .locals 2

    .line 414
    new-instance v0, Ljava/util/concurrent/CountDownLatch;

    const/4 v1, 0x1

    invoke-direct {v0, v1}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    iput-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mNativePauseComplete:Ljava/util/concurrent/CountDownLatch;

    .line 416
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mNativePauseComplete:Ljava/util/concurrent/CountDownLatch;

    .line 417
    .local v0, "complete":Ljava/util/concurrent/CountDownLatch;
    new-instance v1, Ldev/axmol/lib/AxmolGLSurfaceView$14;

    invoke-direct {v1, p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView$14;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;Ljava/util/concurrent/CountDownLatch;)V

    invoke-virtual {p0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 424
    return-void
.end method

.method public handleOnResume()V
    .locals 1

    .line 405
    new-instance v0, Ldev/axmol/lib/AxmolGLSurfaceView$13;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolGLSurfaceView$13;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;)V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 411
    return-void
.end method

.method protected initView()V
    .locals 1

    .line 103
    const/4 v0, 0x2

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->setEGLContextClientVersion(I)V

    .line 104
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->setFocusableInTouchMode(Z)V

    .line 106
    sput-object p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    .line 107
    new-instance v0, Ldev/axmol/lib/TextInputWrapper;

    invoke-direct {v0, p0}, Ldev/axmol/lib/TextInputWrapper;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;)V

    sput-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->sTextInputWraper:Ldev/axmol/lib/TextInputWrapper;

    .line 109
    new-instance v0, Ldev/axmol/lib/AxmolGLSurfaceView$1;

    invoke-direct {v0, p0}, Ldev/axmol/lib/AxmolGLSurfaceView$1;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;)V

    sput-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->sHandler:Landroid/os/Handler;

    .line 145
    return-void
.end method

.method public insertText(Ljava/lang/String;)V
    .locals 1
    .param p1, "pText"    # Ljava/lang/String;

    .line 453
    new-instance v0, Ldev/axmol/lib/AxmolGLSurfaceView$15;

    invoke-direct {v0, p0, p1}, Ldev/axmol/lib/AxmolGLSurfaceView$15;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 459
    return-void
.end method

.method public isMultipleTouchEnabled()Z
    .locals 1

    .line 79
    iget-boolean v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    return v0
.end method

.method public isSoftKeyboardShown()Z
    .locals 1

    .line 71
    iget-boolean v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mSoftKeyboardShown:Z

    return v0
.end method

.method public onKeyDown(ILandroid/view/KeyEvent;)Z
    .locals 1
    .param p1, "pKeyCode"    # I
    .param p2, "pKeyEvent"    # Landroid/view/KeyEvent;

    .line 354
    sparse-switch p1, :sswitch_data_0

    .line 372
    invoke-super {p0, p1, p2}, Landroid/opengl/GLSurfaceView;->onKeyDown(ILandroid/view/KeyEvent;)Z

    move-result v0

    return v0

    .line 364
    :sswitch_0
    new-instance v0, Ldev/axmol/lib/AxmolGLSurfaceView$11;

    invoke-direct {v0, p0, p1}, Ldev/axmol/lib/AxmolGLSurfaceView$11;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;I)V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 370
    const/4 v0, 0x1

    return v0

    :sswitch_data_0
    .sparse-switch
        0x4 -> :sswitch_0
        0x13 -> :sswitch_0
        0x14 -> :sswitch_0
        0x15 -> :sswitch_0
        0x16 -> :sswitch_0
        0x17 -> :sswitch_0
        0x42 -> :sswitch_0
        0x52 -> :sswitch_0
        0x55 -> :sswitch_0
    .end sparse-switch
.end method

.method public onKeyUp(ILandroid/view/KeyEvent;)Z
    .locals 1
    .param p1, "keyCode"    # I
    .param p2, "event"    # Landroid/view/KeyEvent;

    .line 378
    sparse-switch p1, :sswitch_data_0

    .line 396
    invoke-super {p0, p1, p2}, Landroid/opengl/GLSurfaceView;->onKeyUp(ILandroid/view/KeyEvent;)Z

    move-result v0

    return v0

    .line 388
    :sswitch_0
    new-instance v0, Ldev/axmol/lib/AxmolGLSurfaceView$12;

    invoke-direct {v0, p0, p1}, Ldev/axmol/lib/AxmolGLSurfaceView$12;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;I)V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 394
    const/4 v0, 0x1

    return v0

    :sswitch_data_0
    .sparse-switch
        0x4 -> :sswitch_0
        0x13 -> :sswitch_0
        0x14 -> :sswitch_0
        0x15 -> :sswitch_0
        0x16 -> :sswitch_0
        0x17 -> :sswitch_0
        0x42 -> :sswitch_0
        0x52 -> :sswitch_0
        0x55 -> :sswitch_0
    .end sparse-switch
.end method

.method protected onSizeChanged(IIII)V
    .locals 1
    .param p1, "pNewSurfaceWidth"    # I
    .param p2, "pNewSurfaceHeight"    # I
    .param p3, "pOldSurfaceWidth"    # I
    .param p4, "pOldSurfaceHeight"    # I

    .line 347
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolGLSurfaceView;->isInEditMode()Z

    move-result v0

    if-nez v0, :cond_0

    .line 348
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mRenderer:Ldev/axmol/lib/AxmolRenderer;

    invoke-virtual {v0, p1, p2}, Ldev/axmol/lib/AxmolRenderer;->setScreenWidthAndHeight(II)V

    .line 350
    :cond_0
    return-void
.end method

.method public onTouchEvent(Landroid/view/MotionEvent;)Z
    .locals 11
    .param p1, "pMotionEvent"    # Landroid/view/MotionEvent;

    .line 194
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getPointerCount()I

    move-result v0

    .line 195
    .local v0, "pointerNumber":I
    new-array v1, v0, [I

    .line 196
    .local v1, "ids":[I
    new-array v2, v0, [F

    .line 197
    .local v2, "xs":[F
    new-array v3, v0, [F

    .line 199
    .local v3, "ys":[F
    iget-boolean v4, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mSoftKeyboardShown:Z

    const/4 v5, 0x0

    if-eqz v4, :cond_1

    .line 200
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolGLSurfaceView;->getContext()Landroid/content/Context;

    move-result-object v4

    const-string v6, "input_method"

    invoke-virtual {v4, v6}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Landroid/view/inputmethod/InputMethodManager;

    .line 201
    .local v4, "imm":Landroid/view/inputmethod/InputMethodManager;
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolGLSurfaceView;->getContext()Landroid/content/Context;

    move-result-object v6

    check-cast v6, Landroid/app/Activity;

    invoke-virtual {v6}, Landroid/app/Activity;->getCurrentFocus()Landroid/view/View;

    move-result-object v6

    .line 202
    .local v6, "view":Landroid/view/View;
    if-eqz v6, :cond_0

    .line 203
    invoke-virtual {v6}, Landroid/view/View;->getWindowToken()Landroid/os/IBinder;

    move-result-object v7

    invoke-virtual {v4, v7, v5}, Landroid/view/inputmethod/InputMethodManager;->hideSoftInputFromWindow(Landroid/os/IBinder;I)Z

    .line 205
    :cond_0
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolGLSurfaceView;->requestFocus()Z

    .line 206
    iput-boolean v5, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mSoftKeyboardShown:Z

    .line 209
    .end local v4    # "imm":Landroid/view/inputmethod/InputMethodManager;
    .end local v6    # "view":Landroid/view/View;
    :cond_1
    const/4 v4, 0x0

    .local v4, "i":I
    :goto_0
    if-ge v4, v0, :cond_2

    .line 210
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getPointerId(I)I

    move-result v6

    aput v6, v1, v4

    .line 211
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getX(I)F

    move-result v6

    aput v6, v2, v4

    .line 212
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getY(I)F

    move-result v6

    aput v6, v3, v4

    .line 209
    add-int/lit8 v4, v4, 0x1

    goto :goto_0

    .line 215
    .end local v4    # "i":I
    :cond_2
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getAction()I

    move-result v4

    and-int/lit16 v4, v4, 0xff

    const/4 v6, 0x1

    packed-switch v4, :pswitch_data_0

    :pswitch_0
    goto/16 :goto_5

    .line 275
    :pswitch_1
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getAction()I

    move-result v4

    shr-int/lit8 v4, v4, 0x8

    .line 276
    .local v4, "indexPointUp":I
    iget-boolean v5, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    if-nez v5, :cond_3

    if-eqz v4, :cond_3

    .line 277
    goto/16 :goto_5

    .line 279
    :cond_3
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getPointerId(I)I

    move-result v5

    .line 280
    .local v5, "idPointerUp":I
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getX(I)F

    move-result v7

    .line 281
    .local v7, "xPointerUp":F
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getY(I)F

    move-result v8

    .line 283
    .local v8, "yPointerUp":F
    new-instance v9, Ldev/axmol/lib/AxmolGLSurfaceView$7;

    invoke-direct {v9, p0, v5, v7, v8}, Ldev/axmol/lib/AxmolGLSurfaceView$7;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;IFF)V

    invoke-virtual {p0, v9}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 289
    goto/16 :goto_5

    .line 217
    .end local v4    # "indexPointUp":I
    .end local v5    # "idPointerUp":I
    .end local v7    # "xPointerUp":F
    .end local v8    # "yPointerUp":F
    :pswitch_2
    invoke-virtual {p1}, Landroid/view/MotionEvent;->getAction()I

    move-result v4

    shr-int/lit8 v4, v4, 0x8

    .line 218
    .local v4, "indexPointerDown":I
    iget-boolean v5, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    if-nez v5, :cond_4

    if-eqz v4, :cond_4

    .line 219
    goto/16 :goto_5

    .line 221
    :cond_4
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getPointerId(I)I

    move-result v5

    .line 222
    .local v5, "idPointerDown":I
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getX(I)F

    move-result v7

    .line 223
    .local v7, "xPointerDown":F
    invoke-virtual {p1, v4}, Landroid/view/MotionEvent;->getY(I)F

    move-result v8

    .line 225
    .local v8, "yPointerDown":F
    new-instance v9, Ldev/axmol/lib/AxmolGLSurfaceView$3;

    invoke-direct {v9, p0, v5, v7, v8}, Ldev/axmol/lib/AxmolGLSurfaceView$3;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;IFF)V

    invoke-virtual {p0, v9}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 231
    goto/16 :goto_5

    .line 306
    .end local v4    # "indexPointerDown":I
    .end local v5    # "idPointerDown":I
    .end local v7    # "xPointerDown":F
    .end local v8    # "yPointerDown":F
    :pswitch_3
    iget-boolean v4, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    if-nez v4, :cond_7

    .line 308
    const/4 v4, 0x0

    .local v4, "i":I
    :goto_1
    if-ge v4, v0, :cond_6

    .line 309
    aget v7, v1, v4

    if-nez v7, :cond_5

    .line 310
    filled-new-array {v5}, [I

    move-result-object v7

    .line 311
    .local v7, "idsCancel":[I
    aget v8, v2, v4

    new-array v9, v6, [F

    aput v8, v9, v5

    .line 312
    .local v9, "xsCancel":[F
    aget v8, v3, v4

    new-array v10, v6, [F

    aput v8, v10, v5

    .line 313
    .local v10, "ysCancel":[F
    new-instance v5, Ldev/axmol/lib/AxmolGLSurfaceView$9;

    invoke-direct {v5, p0, v7, v9, v10}, Ldev/axmol/lib/AxmolGLSurfaceView$9;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;[I[F[F)V

    invoke-virtual {p0, v5}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 319
    goto :goto_2

    .line 308
    .end local v7    # "idsCancel":[I
    .end local v9    # "xsCancel":[F
    .end local v10    # "ysCancel":[F
    :cond_5
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .end local v4    # "i":I
    :cond_6
    :goto_2
    goto :goto_5

    .line 323
    :cond_7
    new-instance v4, Ldev/axmol/lib/AxmolGLSurfaceView$10;

    invoke-direct {v4, p0, v1, v2, v3}, Ldev/axmol/lib/AxmolGLSurfaceView$10;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;[I[F[F)V

    invoke-virtual {p0, v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    goto :goto_5

    .line 248
    :pswitch_4
    iget-boolean v4, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    if-nez v4, :cond_a

    .line 250
    const/4 v4, 0x0

    .restart local v4    # "i":I
    :goto_3
    if-ge v4, v0, :cond_9

    .line 251
    aget v7, v1, v4

    if-nez v7, :cond_8

    .line 252
    filled-new-array {v5}, [I

    move-result-object v7

    .line 253
    .local v7, "idsMove":[I
    aget v8, v2, v4

    new-array v9, v6, [F

    aput v8, v9, v5

    .line 254
    .local v9, "xsMove":[F
    aget v8, v3, v4

    new-array v10, v6, [F

    aput v8, v10, v5

    .line 255
    .local v10, "ysMove":[F
    new-instance v5, Ldev/axmol/lib/AxmolGLSurfaceView$5;

    invoke-direct {v5, p0, v7, v9, v10}, Ldev/axmol/lib/AxmolGLSurfaceView$5;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;[I[F[F)V

    invoke-virtual {p0, v5}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 261
    goto :goto_4

    .line 250
    .end local v7    # "idsMove":[I
    .end local v9    # "xsMove":[F
    .end local v10    # "ysMove":[F
    :cond_8
    add-int/lit8 v4, v4, 0x1

    goto :goto_3

    .end local v4    # "i":I
    :cond_9
    :goto_4
    goto :goto_5

    .line 265
    :cond_a
    new-instance v4, Ldev/axmol/lib/AxmolGLSurfaceView$6;

    invoke-direct {v4, p0, v1, v2, v3}, Ldev/axmol/lib/AxmolGLSurfaceView$6;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;[I[F[F)V

    invoke-virtual {p0, v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 272
    goto :goto_5

    .line 293
    :pswitch_5
    invoke-virtual {p1, v5}, Landroid/view/MotionEvent;->getPointerId(I)I

    move-result v4

    .line 294
    .local v4, "idUp":I
    aget v7, v2, v5

    .line 295
    .local v7, "xUp":F
    aget v5, v3, v5

    .line 297
    .local v5, "yUp":F
    new-instance v8, Ldev/axmol/lib/AxmolGLSurfaceView$8;

    invoke-direct {v8, p0, v4, v7, v5}, Ldev/axmol/lib/AxmolGLSurfaceView$8;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;IFF)V

    invoke-virtual {p0, v8}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 303
    goto :goto_5

    .line 235
    .end local v4    # "idUp":I
    .end local v5    # "yUp":F
    .end local v7    # "xUp":F
    :pswitch_6
    invoke-virtual {p1, v5}, Landroid/view/MotionEvent;->getPointerId(I)I

    move-result v4

    .line 236
    .local v4, "idDown":I
    aget v7, v2, v5

    .line 237
    .local v7, "xDown":F
    aget v5, v3, v5

    .line 239
    .local v5, "yDown":F
    new-instance v8, Ldev/axmol/lib/AxmolGLSurfaceView$4;

    invoke-direct {v8, p0, v4, v7, v5}, Ldev/axmol/lib/AxmolGLSurfaceView$4;-><init>(Ldev/axmol/lib/AxmolGLSurfaceView;IFF)V

    invoke-virtual {p0, v8}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 245
    nop

    .line 338
    .end local v4    # "idDown":I
    .end local v5    # "yDown":F
    .end local v7    # "xDown":F
    :goto_5
    return v6

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_0
        :pswitch_2
        :pswitch_1
    .end packed-switch
.end method

.method public setEditText(Ldev/axmol/lib/AxmolEditBox;)V
    .locals 2
    .param p1, "pEditText"    # Ldev/axmol/lib/AxmolEditBox;

    .line 180
    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mEditText:Ldev/axmol/lib/AxmolEditBox;

    .line 181
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mEditText:Ldev/axmol/lib/AxmolEditBox;

    if-eqz v0, :cond_0

    sget-object v0, Ldev/axmol/lib/AxmolGLSurfaceView;->sTextInputWraper:Ldev/axmol/lib/TextInputWrapper;

    if-eqz v0, :cond_0

    .line 182
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mEditText:Ldev/axmol/lib/AxmolEditBox;

    sget-object v1, Ldev/axmol/lib/AxmolGLSurfaceView;->sTextInputWraper:Ldev/axmol/lib/TextInputWrapper;

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setOnEditorActionListener(Landroid/widget/TextView$OnEditorActionListener;)V

    .line 183
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolGLSurfaceView;->requestFocus()Z

    .line 185
    :cond_0
    return-void
.end method

.method public setMultipleTouchEnabled(Z)V
    .locals 0
    .param p1, "multipleTouchEnabled"    # Z

    .line 83
    iput-boolean p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mMultipleTouchEnabled:Z

    .line 84
    return-void
.end method

.method public setRenderer(Landroid/opengl/GLSurfaceView$Renderer;)V
    .locals 1
    .param p1, "renderer"    # Landroid/opengl/GLSurfaceView$Renderer;

    .line 167
    move-object v0, p1

    check-cast v0, Ldev/axmol/lib/AxmolRenderer;

    iput-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mRenderer:Ldev/axmol/lib/AxmolRenderer;

    .line 168
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mRenderer:Ldev/axmol/lib/AxmolRenderer;

    invoke-super {p0, v0}, Landroid/opengl/GLSurfaceView;->setRenderer(Landroid/opengl/GLSurfaceView$Renderer;)V

    .line 169
    return-void
.end method

.method public setSoftKeyboardShown(Z)V
    .locals 0
    .param p1, "softKeyboardShown"    # Z

    .line 75
    iput-boolean p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mSoftKeyboardShown:Z

    .line 76
    return-void
.end method

.method public waitForPauseToComplete()V
    .locals 5

    .line 427
    nop

    :goto_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mNativePauseComplete:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->getCount()J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long v4, v0, v2

    if-lez v4, :cond_0

    .line 429
    :try_start_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView;->mNativePauseComplete:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->await()V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    .line 430
    :catch_0
    move-exception v0

    .line 431
    :goto_1
    goto :goto_0

    .line 433
    :cond_0
    return-void
.end method
