.class Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;
.super Ljava/lang/Object;
.source "AxmolActivity.java"

# interfaces
.implements Landroid/opengl/GLSurfaceView$EGLConfigChooser;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ldev/axmol/lib/AxmolActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x2
    name = "AxmolEGLConfigChooser"
.end annotation


# instance fields
.field private final EGL_OPENGL_ES2_BIT:I

.field private final EGL_OPENGL_ES3_BIT:I

.field private final mConfigAttributes:[I

.field final synthetic this$0:Ldev/axmol/lib/AxmolActivity;


# direct methods
.method public constructor <init>(Ldev/axmol/lib/AxmolActivity;IIIIIII)V
    .locals 0
    .param p2, "redSize"    # I
    .param p3, "greenSize"    # I
    .param p4, "blueSize"    # I
    .param p5, "alphaSize"    # I
    .param p6, "depthSize"    # I
    .param p7, "stencilSize"    # I
    .param p8, "multisamplingCount"    # I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0,
            0x0,
            0x0,
            0x0,
            0x0,
            0x0,
            0x0
        }
        names = {
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null
        }
    .end annotation

    .line 420
    iput-object p1, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->this$0:Ldev/axmol/lib/AxmolActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 417
    const/4 p1, 0x4

    iput p1, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->EGL_OPENGL_ES2_BIT:I

    .line 418
    const/16 p1, 0x40

    iput p1, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->EGL_OPENGL_ES3_BIT:I

    .line 421
    filled-new-array/range {p2 .. p8}, [I

    move-result-object p1

    iput-object p1, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    .line 422
    return-void
.end method

.method public constructor <init>(Ldev/axmol/lib/AxmolActivity;[I)V
    .locals 0
    .param p2, "attributes"    # [I
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0
        }
        names = {
            null,
            null
        }
    .end annotation

    .line 424
    iput-object p1, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->this$0:Ldev/axmol/lib/AxmolActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 417
    const/4 p1, 0x4

    iput p1, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->EGL_OPENGL_ES2_BIT:I

    .line 418
    const/16 p1, 0x40

    iput p1, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->EGL_OPENGL_ES3_BIT:I

    .line 425
    iput-object p2, p0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    .line 426
    return-void
.end method

.method private doChooseConfig(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;[I)Ljavax/microedition/khronos/egl/EGLConfig;
    .locals 7
    .param p1, "egl"    # Ljavax/microedition/khronos/egl/EGL10;
    .param p2, "display"    # Ljavax/microedition/khronos/egl/EGLDisplay;
    .param p3, "attributes"    # [I

    .line 490
    const/4 v0, 0x1

    new-array v4, v0, [Ljavax/microedition/khronos/egl/EGLConfig;

    .line 491
    .local v4, "configs":[Ljavax/microedition/khronos/egl/EGLConfig;
    new-array v6, v0, [I

    .line 492
    .local v6, "matchedConfigNum":[I
    const/4 v5, 0x1

    move-object v1, p1

    move-object v2, p2

    move-object v3, p3

    .end local p1    # "egl":Ljavax/microedition/khronos/egl/EGL10;
    .end local p2    # "display":Ljavax/microedition/khronos/egl/EGLDisplay;
    .end local p3    # "attributes":[I
    .local v1, "egl":Ljavax/microedition/khronos/egl/EGL10;
    .local v2, "display":Ljavax/microedition/khronos/egl/EGLDisplay;
    .local v3, "attributes":[I
    invoke-interface/range {v1 .. v6}, Ljavax/microedition/khronos/egl/EGL10;->eglChooseConfig(Ljavax/microedition/khronos/egl/EGLDisplay;[I[Ljavax/microedition/khronos/egl/EGLConfig;I[I)Z

    move-result p1

    .line 493
    .local p1, "result":Z
    if-eqz p1, :cond_0

    const/4 p2, 0x0

    aget p3, v6, p2

    if-lez p3, :cond_0

    .line 494
    aget-object p2, v4, p2

    return-object p2

    .line 496
    :cond_0
    const/4 p2, 0x0

    return-object p2
.end method


# virtual methods
.method public chooseConfig(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;)Ljavax/microedition/khronos/egl/EGLConfig;
    .locals 46
    .param p1, "egl"    # Ljavax/microedition/khronos/egl/EGL10;
    .param p2, "display"    # Ljavax/microedition/khronos/egl/EGLDisplay;

    .line 431
    move-object/from16 v0, p0

    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    const/4 v2, 0x0

    aget v4, v1, v2

    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    const/16 v22, 0x1

    aget v6, v1, v22

    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    const/16 v23, 0x2

    aget v8, v1, v23

    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    const/16 v24, 0x3

    aget v10, v1, v24

    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    const/4 v3, 0x4

    aget v12, v1, v3

    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    const/16 v25, 0x5

    aget v14, v1, v25

    .line 440
    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    const/16 v26, 0x6

    aget v1, v1, v26

    if-lez v1, :cond_0

    const/16 v16, 0x1

    goto :goto_0

    :cond_0
    const/16 v16, 0x0

    :goto_0
    iget-object v1, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v18, v1, v26

    const/16 v20, 0x4

    const/16 v21, 0x3038

    const/4 v1, 0x4

    const/16 v3, 0x3024

    const/16 v5, 0x3023

    const/16 v7, 0x3022

    const/16 v9, 0x3021

    const/16 v11, 0x3025

    const/16 v13, 0x3026

    const/16 v15, 0x3032

    const/16 v17, 0x3031

    const/16 v19, 0x3040

    filled-new-array/range {v3 .. v21}, [I

    move-result-object v3

    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v28, v4, v2

    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v30, v4, v22

    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v32, v4, v23

    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v34, v4, v24

    .line 451
    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v4, v4, v1

    const/16 v5, 0x10

    const/16 v6, 0x18

    if-lt v4, v6, :cond_1

    const/16 v36, 0x10

    goto :goto_1

    :cond_1
    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v4, v4, v1

    move/from16 v36, v4

    :goto_1
    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v38, v4, v25

    .line 453
    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v4, v4, v26

    if-lez v4, :cond_2

    const/16 v40, 0x1

    goto :goto_2

    :cond_2
    const/16 v40, 0x0

    :goto_2
    iget-object v4, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v42, v4, v26

    const/16 v44, 0x4

    const/16 v45, 0x3038

    const/16 v27, 0x3024

    const/16 v29, 0x3023

    const/16 v31, 0x3022

    const/16 v33, 0x3021

    const/16 v35, 0x3025

    const/16 v37, 0x3026

    const/16 v39, 0x3032

    const/16 v41, 0x3031

    const/16 v43, 0x3040

    filled-new-array/range {v27 .. v45}, [I

    move-result-object v4

    iget-object v7, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v27, v7, v2

    iget-object v7, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v29, v7, v22

    iget-object v7, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v31, v7, v23

    iget-object v7, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v33, v7, v24

    .line 464
    iget-object v7, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v7, v7, v1

    if-lt v7, v6, :cond_3

    const/16 v35, 0x10

    goto :goto_3

    :cond_3
    iget-object v5, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v5, v5, v1

    move/from16 v35, v5

    :goto_3
    iget-object v5, v0, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->mConfigAttributes:[I

    aget v37, v5, v25

    const/16 v43, 0x4

    const/16 v44, 0x3038

    const/16 v26, 0x3024

    const/16 v28, 0x3023

    const/16 v30, 0x3022

    const/16 v32, 0x3021

    const/16 v34, 0x3025

    const/16 v36, 0x3026

    const/16 v38, 0x3032

    const/16 v39, 0x0

    const/16 v40, 0x3031

    const/16 v41, 0x0

    const/16 v42, 0x3040

    filled-new-array/range {v26 .. v44}, [I

    move-result-object v5

    new-array v6, v1, [[I

    aput-object v3, v6, v2

    aput-object v4, v6, v22

    aput-object v5, v6, v23

    const/16 v3, 0x3040

    const/16 v4, 0x3038

    filled-new-array {v3, v1, v4}, [I

    move-result-object v1

    aput-object v1, v6, v24

    .line 478
    .local v6, "EGLAttributes":[[I
    const/4 v1, 0x0

    .line 479
    .local v1, "result":Ljavax/microedition/khronos/egl/EGLConfig;
    array-length v3, v6

    :goto_4
    if-ge v2, v3, :cond_5

    aget-object v4, v6, v2

    .line 480
    .local v4, "eglAtribute":[I
    move-object/from16 v5, p1

    move-object/from16 v7, p2

    invoke-direct {v0, v5, v7, v4}, Ldev/axmol/lib/AxmolActivity$AxmolEGLConfigChooser;->doChooseConfig(Ljavax/microedition/khronos/egl/EGL10;Ljavax/microedition/khronos/egl/EGLDisplay;[I)Ljavax/microedition/khronos/egl/EGLConfig;

    move-result-object v1

    .line 481
    if-eqz v1, :cond_4

    .line 482
    return-object v1

    .line 479
    .end local v4    # "eglAtribute":[I
    :cond_4
    add-int/lit8 v2, v2, 0x1

    goto :goto_4

    .line 485
    :cond_5
    move-object/from16 v5, p1

    move-object/from16 v7, p2

    const-string v2, "device_policy"

    const-string v3, "Can not select an EGLConfig for rendering."

    invoke-static {v2, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 486
    const/4 v2, 0x0

    return-object v2
.end method
