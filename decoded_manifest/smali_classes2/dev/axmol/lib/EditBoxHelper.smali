.class public Ldev/axmol/lib/EditBoxHelper;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"


# static fields
.field private static final TAG:Ljava/lang/String;

.field private static mActivity:Ldev/axmol/lib/AxmolActivity;

.field private static mEditBoxArray:Landroid/util/SparseArray;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/util/SparseArray<",
            "Ldev/axmol/lib/AxmolEditBox;",
            ">;"
        }
    .end annotation
.end field

.field private static mFrameLayout:Ldev/axmol/lib/ResizeLayout;

.field private static mPadding:F

.field private static mViewTag:I


# direct methods
.method static bridge synthetic -$$Nest$sfgetTAG()Ljava/lang/String;
    .locals 1

    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->TAG:Ljava/lang/String;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetmActivity()Ldev/axmol/lib/AxmolActivity;
    .locals 1

    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetmEditBoxArray()Landroid/util/SparseArray;
    .locals 1

    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mEditBoxArray:Landroid/util/SparseArray;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$sfgetmFrameLayout()Ldev/axmol/lib/ResizeLayout;
    .locals 1

    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$smcloseKeyboardOnUiThread(I)V
    .locals 0

    invoke-static {p0}, Ldev/axmol/lib/EditBoxHelper;->closeKeyboardOnUiThread(I)V

    return-void
.end method

.method static bridge synthetic -$$Nest$smopenKeyboardOnUiThread(I)V
    .locals 0

    invoke-static {p0}, Ldev/axmol/lib/EditBoxHelper;->openKeyboardOnUiThread(I)V

    return-void
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 50
    const-class v0, Ldev/axmol/lib/EditBoxHelper;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/EditBoxHelper;->TAG:Ljava/lang/String;

    .line 55
    const/4 v0, 0x0

    sput v0, Ldev/axmol/lib/EditBoxHelper;->mViewTag:I

    .line 56
    const/high16 v0, 0x40a00000    # 5.0f

    sput v0, Ldev/axmol/lib/EditBoxHelper;->mPadding:F

    return-void
.end method

.method public constructor <init>(Ldev/axmol/lib/ResizeLayout;)V
    .locals 1
    .param p1, "layout"    # Ldev/axmol/lib/ResizeLayout;

    .line 74
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 75
    sput-object p1, Ldev/axmol/lib/EditBoxHelper;->mFrameLayout:Ldev/axmol/lib/ResizeLayout;

    .line 77
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    sput-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    .line 78
    new-instance v0, Landroid/util/SparseArray;

    invoke-direct {v0}, Landroid/util/SparseArray;-><init>()V

    sput-object v0, Ldev/axmol/lib/EditBoxHelper;->mEditBoxArray:Landroid/util/SparseArray;

    .line 79
    return-void
.end method

.method public static __editBoxEditingChanged(ILjava/lang/String;)V
    .locals 0
    .param p0, "index"    # I
    .param p1, "text"    # Ljava/lang/String;

    .line 65
    invoke-static {p0, p1}, Ldev/axmol/lib/EditBoxHelper;->editBoxEditingChanged(ILjava/lang/String;)V

    .line 66
    return-void
.end method

.method public static __editBoxEditingDidBegin(I)V
    .locals 0
    .param p0, "index"    # I

    .line 60
    invoke-static {p0}, Ldev/axmol/lib/EditBoxHelper;->editBoxEditingDidBegin(I)V

    .line 61
    return-void
.end method

.method public static __editBoxEditingDidEnd(ILjava/lang/String;I)V
    .locals 0
    .param p0, "index"    # I
    .param p1, "text"    # Ljava/lang/String;
    .param p2, "action"    # I

    .line 70
    invoke-static {p0, p1, p2}, Ldev/axmol/lib/EditBoxHelper;->editBoxEditingDidEnd(ILjava/lang/String;I)V

    .line 71
    return-void
.end method

.method public static closeKeyboard(I)V
    .locals 2
    .param p0, "index"    # I

    .line 456
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$16;

    invoke-direct {v1, p0}, Ldev/axmol/lib/EditBoxHelper$16;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 462
    return-void
.end method

.method private static closeKeyboardOnUiThread(I)V
    .locals 4
    .param p0, "index"    # I

    .line 438
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-eq v0, v1, :cond_0

    .line 439
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->TAG:Ljava/lang/String;

    const-string v1, "closeKeyboardOnUiThread doesn\'t run on UI thread!"

    invoke-static {v0, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 440
    return-void

    .line 443
    :cond_0
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v0

    const-string v1, "input_method"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/view/inputmethod/InputMethodManager;

    .line 444
    .local v0, "imm":Landroid/view/inputmethod/InputMethodManager;
    sget-object v1, Ldev/axmol/lib/EditBoxHelper;->mEditBoxArray:Landroid/util/SparseArray;

    invoke-virtual {v1, p0}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ldev/axmol/lib/AxmolEditBox;

    .line 445
    .local v1, "editBox":Ldev/axmol/lib/AxmolEditBox;
    if-eqz v1, :cond_1

    .line 446
    invoke-virtual {v1}, Ldev/axmol/lib/AxmolEditBox;->getWindowToken()Landroid/os/IBinder;

    move-result-object v2

    const/4 v3, 0x0

    invoke-virtual {v0, v2, v3}, Landroid/view/inputmethod/InputMethodManager;->hideSoftInputFromWindow(Landroid/os/IBinder;I)Z

    .line 447
    sget-object v2, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolActivity;->getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v2

    invoke-virtual {v2, v3}, Ldev/axmol/lib/AxmolGLSurfaceView;->setSoftKeyboardShown(Z)V

    .line 448
    sget-object v2, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolActivity;->getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v2

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolGLSurfaceView;->requestFocus()Z

    .line 450
    sget-object v2, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolActivity;->hideVirtualButton()V

    .line 452
    :cond_1
    return-void
.end method

.method public static createEditBox(IIIIF)I
    .locals 8
    .param p0, "left"    # I
    .param p1, "top"    # I
    .param p2, "width"    # I
    .param p3, "height"    # I
    .param p4, "scaleX"    # F

    .line 86
    sget v6, Ldev/axmol/lib/EditBoxHelper;->mViewTag:I

    .line 87
    .local v6, "index":I
    sget-object v7, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v0, Ldev/axmol/lib/EditBoxHelper$1;

    move v2, p0

    move v3, p1

    move v4, p2

    move v5, p3

    move v1, p4

    .end local p0    # "left":I
    .end local p1    # "top":I
    .end local p2    # "width":I
    .end local p3    # "height":I
    .end local p4    # "scaleX":F
    .local v1, "scaleX":F
    .local v2, "left":I
    .local v3, "top":I
    .local v4, "width":I
    .local v5, "height":I
    invoke-direct/range {v0 .. v6}, Ldev/axmol/lib/EditBoxHelper$1;-><init>(FIIIII)V

    invoke-virtual {v7, v0}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 220
    sget p0, Ldev/axmol/lib/EditBoxHelper;->mViewTag:I

    add-int/lit8 p1, p0, 0x1

    sput p1, Ldev/axmol/lib/EditBoxHelper;->mViewTag:I

    return p0
.end method

.method private static native editBoxEditingChanged(ILjava/lang/String;)V
.end method

.method private static native editBoxEditingDidBegin(I)V
.end method

.method private static native editBoxEditingDidEnd(ILjava/lang/String;I)V
.end method

.method public static getPadding(F)I
    .locals 1
    .param p0, "scaleX"    # F

    .line 82
    sget v0, Ldev/axmol/lib/EditBoxHelper;->mPadding:F

    mul-float v0, v0, p0

    float-to-int v0, v0

    return v0
.end method

.method public static openKeyboard(I)V
    .locals 2
    .param p0, "index"    # I

    .line 413
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$15;

    invoke-direct {v1, p0}, Ldev/axmol/lib/EditBoxHelper$15;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 419
    return-void
.end method

.method private static openKeyboardOnUiThread(I)V
    .locals 4
    .param p0, "index"    # I

    .line 422
    invoke-static {}, Landroid/os/Looper;->myLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v1

    if-eq v0, v1, :cond_0

    .line 423
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->TAG:Ljava/lang/String;

    const-string v1, "openKeyboardOnUiThread doesn\'t run on UI thread!"

    invoke-static {v0, v1}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 424
    return-void

    .line 427
    :cond_0
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v0

    const-string v1, "input_method"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/view/inputmethod/InputMethodManager;

    .line 428
    .local v0, "imm":Landroid/view/inputmethod/InputMethodManager;
    sget-object v1, Ldev/axmol/lib/EditBoxHelper;->mEditBoxArray:Landroid/util/SparseArray;

    invoke-virtual {v1, p0}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ldev/axmol/lib/AxmolEditBox;

    .line 429
    .local v1, "editBox":Ldev/axmol/lib/AxmolEditBox;
    if-eqz v1, :cond_1

    .line 430
    invoke-virtual {v1}, Ldev/axmol/lib/AxmolEditBox;->requestFocus()Z

    .line 431
    sget-object v2, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolActivity;->getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v2

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolGLSurfaceView;->requestLayout()V

    .line 432
    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/view/inputmethod/InputMethodManager;->showSoftInput(Landroid/view/View;I)Z

    .line 433
    sget-object v2, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolActivity;->getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v2

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Ldev/axmol/lib/AxmolGLSurfaceView;->setSoftKeyboardShown(Z)V

    .line 435
    :cond_1
    return-void
.end method

.method public static removeEditBox(I)V
    .locals 2
    .param p0, "index"    # I

    .line 224
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$2;

    invoke-direct {v1, p0}, Ldev/axmol/lib/EditBoxHelper$2;-><init>(I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 235
    return-void
.end method

.method public static setEditBoxViewRect(IIIII)V
    .locals 7
    .param p0, "index"    # I
    .param p1, "left"    # I
    .param p2, "top"    # I
    .param p3, "maxWidth"    # I
    .param p4, "maxHeight"    # I

    .line 398
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$14;

    move v2, p0

    move v3, p1

    move v4, p2

    move v5, p3

    move v6, p4

    .end local p0    # "index":I
    .end local p1    # "left":I
    .end local p2    # "top":I
    .end local p3    # "maxWidth":I
    .end local p4    # "maxHeight":I
    .local v2, "index":I
    .local v3, "left":I
    .local v4, "top":I
    .local v5, "maxWidth":I
    .local v6, "maxHeight":I
    invoke-direct/range {v1 .. v6}, Ldev/axmol/lib/EditBoxHelper$14;-><init>(IIIII)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 407
    return-void
.end method

.method public static setFont(ILjava/lang/String;F)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "fontName"    # Ljava/lang/String;
    .param p2, "fontSize"    # F

    .line 238
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$3;

    invoke-direct {v1, p0, p1, p2}, Ldev/axmol/lib/EditBoxHelper$3;-><init>(ILjava/lang/String;F)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 270
    return-void
.end method

.method public static setFontColor(IIIII)V
    .locals 7
    .param p0, "index"    # I
    .param p1, "red"    # I
    .param p2, "green"    # I
    .param p3, "blue"    # I
    .param p4, "alpha"    # I

    .line 273
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$4;

    move v2, p0

    move v4, p1

    move v5, p2

    move v6, p3

    move v3, p4

    .end local p0    # "index":I
    .end local p1    # "red":I
    .end local p2    # "green":I
    .end local p3    # "blue":I
    .end local p4    # "alpha":I
    .local v2, "index":I
    .local v3, "alpha":I
    .local v4, "red":I
    .local v5, "green":I
    .local v6, "blue":I
    invoke-direct/range {v1 .. v6}, Ldev/axmol/lib/EditBoxHelper$4;-><init>(IIIII)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 282
    return-void
.end method

.method public static setInputFlag(II)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "inputFlag"    # I

    .line 385
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$13;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$13;-><init>(II)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 394
    return-void
.end method

.method public static setInputMode(II)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "inputMode"    # I

    .line 373
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$12;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$12;-><init>(II)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 382
    return-void
.end method

.method public static setMaxLength(II)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "maxLength"    # I

    .line 309
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$7;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$7;-><init>(II)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 318
    return-void
.end method

.method public static setPlaceHolderText(ILjava/lang/String;)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "text"    # Ljava/lang/String;

    .line 285
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$5;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$5;-><init>(ILjava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 294
    return-void
.end method

.method public static setPlaceHolderTextColor(IIIII)V
    .locals 7
    .param p0, "index"    # I
    .param p1, "red"    # I
    .param p2, "green"    # I
    .param p3, "blue"    # I
    .param p4, "alpha"    # I

    .line 297
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$6;

    move v2, p0

    move v4, p1

    move v5, p2

    move v6, p3

    move v3, p4

    .end local p0    # "index":I
    .end local p1    # "red":I
    .end local p2    # "green":I
    .end local p3    # "blue":I
    .end local p4    # "alpha":I
    .local v2, "index":I
    .local v3, "alpha":I
    .local v4, "red":I
    .local v5, "green":I
    .local v6, "blue":I
    invoke-direct/range {v1 .. v6}, Ldev/axmol/lib/EditBoxHelper$6;-><init>(IIIII)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 306
    return-void
.end method

.method public static setReturnType(II)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "returnType"    # I

    .line 349
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$10;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$10;-><init>(II)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 358
    return-void
.end method

.method public static setText(ILjava/lang/String;)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "text"    # Ljava/lang/String;

    .line 334
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$9;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$9;-><init>(ILjava/lang/String;)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 346
    return-void
.end method

.method public static setTextHorizontalAlignment(II)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "alignment"    # I

    .line 361
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$11;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$11;-><init>(II)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 370
    return-void
.end method

.method public static setVisible(IZ)V
    .locals 2
    .param p0, "index"    # I
    .param p1, "visible"    # Z

    .line 321
    sget-object v0, Ldev/axmol/lib/EditBoxHelper;->mActivity:Ldev/axmol/lib/AxmolActivity;

    new-instance v1, Ldev/axmol/lib/EditBoxHelper$8;

    invoke-direct {v1, p0, p1}, Ldev/axmol/lib/EditBoxHelper$8;-><init>(IZ)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolActivity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 330
    return-void
.end method
