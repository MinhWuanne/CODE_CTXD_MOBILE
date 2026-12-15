.class public Ldev/axmol/app/AppActivity;
.super Ldev/axmol/lib/AxmolActivity;
.source "AppActivity.java"


# static fields
.field private static sAppContext:Landroid/content/Context;

.field private static sInstance:Ldev/axmol/app/AppActivity;


# direct methods
.method static constructor <clinit>()V
    .locals 0

    .line 24
    invoke-static {}, Ldev/axmol/lib/SharedLoader;->load()V

    .line 25
    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 19
    invoke-direct {p0}, Ldev/axmol/lib/AxmolActivity;-><init>()V

    return-void
.end method

.method public static getAppContext()Landroid/content/Context;
    .locals 1

    .line 28
    sget-object v0, Ldev/axmol/app/AppActivity;->sAppContext:Landroid/content/Context;

    return-object v0
.end method

.method public static getInstance()Ldev/axmol/app/AppActivity;
    .locals 1

    .line 32
    sget-object v0, Ldev/axmol/app/AppActivity;->sInstance:Ldev/axmol/app/AppActivity;

    return-object v0
.end method

.method static synthetic lambda$onCreate$0(Landroid/window/SplashScreenView;)V
    .locals 0
    .param p0, "splashScreenView"    # Landroid/window/SplashScreenView;

    .line 51
    invoke-virtual {p0}, Landroid/window/SplashScreenView;->remove()V

    return-void
.end method

.method static synthetic lambda$showFullScreenSplashOverlay$0(Landroid/widget/ImageView;)V
    .locals 3
    .param p0, "splashView"    # Landroid/widget/ImageView;

    .line 69
    invoke-virtual {p0}, Landroid/widget/ImageView;->animate()Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    .line 70
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/view/ViewPropertyAnimator;->alpha(F)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    .line 71
    const-wide/16 v1, 0x15e

    invoke-virtual {v0, v1, v2}, Landroid/view/ViewPropertyAnimator;->setDuration(J)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    new-instance v1, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0}, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda0;-><init>(Landroid/widget/ImageView;)V

    .line 72
    invoke-virtual {v0, v1}, Landroid/view/ViewPropertyAnimator;->withEndAction(Ljava/lang/Runnable;)Landroid/view/ViewPropertyAnimator;

    move-result-object v0

    .line 78
    invoke-virtual {v0}, Landroid/view/ViewPropertyAnimator;->start()V

    .line 79
    return-void
.end method

.method static synthetic lambda$showFullScreenSplashOverlay$1(Landroid/widget/ImageView;)V
    .locals 1
    .param p0, "splashView"    # Landroid/widget/ImageView;

    .line 73
    invoke-virtual {p0}, Landroid/widget/ImageView;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    check-cast v0, Landroid/view/ViewGroup;

    .line 74
    .local v0, "parent":Landroid/view/ViewGroup;
    if-eqz v0, :cond_0

    .line 75
    invoke-virtual {v0, p0}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    .line 77
    :cond_0
    return-void
.end method

.method private showFullScreenSplashOverlay()V
    .locals 7

    .line 58
    const v0, 0x1020002

    :try_start_0
    invoke-virtual {p0, v0}, Ldev/axmol/app/AppActivity;->findViewById(I)Landroid/view/View;

    move-result-object v0

    check-cast v0, Landroid/view/ViewGroup;

    .line 59
    .local v0, "content":Landroid/view/ViewGroup;
    if-nez v0, :cond_0

    return-void

    .line 60
    :cond_0
    new-instance v1, Landroid/widget/ImageView;

    invoke-direct {v1, p0}, Landroid/widget/ImageView;-><init>(Landroid/content/Context;)V

    .line 61
    .local v1, "splashView":Landroid/widget/ImageView;
    sget v2, Lcom/bf/xsg/R$drawable;->splash_bg:I

    invoke-virtual {v1, v2}, Landroid/widget/ImageView;->setImageResource(I)V

    .line 62
    sget-object v2, Landroid/widget/ImageView$ScaleType;->CENTER_CROP:Landroid/widget/ImageView$ScaleType;

    invoke-virtual {v1, v2}, Landroid/widget/ImageView;->setScaleType(Landroid/widget/ImageView$ScaleType;)V

    .line 63
    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroid/widget/ImageView;->setClickable(Z)V

    .line 64
    new-instance v2, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v3, -0x1

    invoke-direct {v2, v3, v3}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    .line 67
    .local v2, "params":Landroid/widget/FrameLayout$LayoutParams;
    invoke-virtual {v0, v1, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 68
    new-instance v3, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v4

    invoke-direct {v3, v4}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    new-instance v4, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda2;

    invoke-direct {v4, v1}, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda2;-><init>(Landroid/widget/ImageView;)V

    const-wide/16 v5, 0x5dc

    invoke-virtual {v3, v4, v5, v6}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 81
    nop

    .end local v0    # "content":Landroid/view/ViewGroup;
    .end local v1    # "splashView":Landroid/widget/ImageView;
    .end local v2    # "params":Landroid/widget/FrameLayout$LayoutParams;
    goto :goto_0

    .line 80
    :catchall_0
    move-exception v0

    .line 82
    :goto_0
    return-void
.end method


# virtual methods
.method protected onCreate(Landroid/os/Bundle;)V
    .locals 2
    .param p1, "savedInstanceState"    # Landroid/os/Bundle;

    .line 37
    sput-object p0, Ldev/axmol/app/AppActivity;->sInstance:Ldev/axmol/app/AppActivity;

    .line 38
    invoke-virtual {p0}, Ldev/axmol/app/AppActivity;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    sput-object v0, Ldev/axmol/app/AppActivity;->sAppContext:Landroid/content/Context;

    .line 39
    const/4 v0, 0x0

    invoke-super {p0, v0}, Ldev/axmol/lib/AxmolActivity;->setEnableVirtualButton(Z)V

    .line 40
    invoke-super {p0, p1}, Ldev/axmol/lib/AxmolActivity;->onCreate(Landroid/os/Bundle;)V

    .line 41
    invoke-virtual {p0}, Ldev/axmol/app/AppActivity;->isTaskRoot()Z

    move-result v0

    if-nez v0, :cond_0

    .line 42
    return-void

    .line 44
    :cond_0
    invoke-virtual {p0}, Ldev/axmol/app/AppActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    const/16 v1, 0x80

    invoke-virtual {v0, v1}, Landroid/view/Window;->addFlags(I)V

    .line 45
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1c

    if-lt v0, v1, :cond_1

    .line 46
    invoke-virtual {p0}, Ldev/axmol/app/AppActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/Window;->getAttributes()Landroid/view/WindowManager$LayoutParams;

    move-result-object v0

    .line 47
    .local v0, "lp":Landroid/view/WindowManager$LayoutParams;
    const/4 v1, 0x1

    iput v1, v0, Landroid/view/WindowManager$LayoutParams;->layoutInDisplayCutoutMode:I

    .line 48
    invoke-virtual {p0}, Ldev/axmol/app/AppActivity;->getWindow()Landroid/view/Window;

    move-result-object v1

    invoke-virtual {v1, v0}, Landroid/view/Window;->setAttributes(Landroid/view/WindowManager$LayoutParams;)V

    .line 50
    .end local v0    # "lp":Landroid/view/WindowManager$LayoutParams;
    :cond_1
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1f

    if-lt v0, v1, :cond_2

    .line 51
    invoke-virtual {p0}, Ldev/axmol/app/AppActivity;->getSplashScreen()Landroid/window/SplashScreen;

    move-result-object v0

    new-instance v1, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda1;

    invoke-direct {v1}, Ldev/axmol/app/AppActivity$$ExternalSyntheticLambda1;-><init>()V

    invoke-interface {v0, v1}, Landroid/window/SplashScreen;->setOnExitAnimationListener(Landroid/window/SplashScreen$OnExitAnimationListener;)V

    .line 53
    :cond_2
    invoke-direct {p0}, Ldev/axmol/app/AppActivity;->showFullScreenSplashOverlay()V

    .line 54
    return-void
.end method
