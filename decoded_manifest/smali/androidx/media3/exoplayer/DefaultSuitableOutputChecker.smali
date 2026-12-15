.class final Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;
.super Ljava/lang/Object;
.source "DefaultSuitableOutputChecker.java"

# interfaces
.implements Landroidx/media3/exoplayer/SuitableOutputChecker;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$ImplApi35;,
        Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$ImplApi23;
    }
.end annotation


# instance fields
.field private final impl:Landroidx/media3/exoplayer/SuitableOutputChecker;


# direct methods
.method public constructor <init>()V
    .locals 3

    .line 51
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 52
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x23

    const/4 v2, 0x0

    if-lt v0, v1, :cond_0

    .line 53
    new-instance v0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$ImplApi35;

    invoke-direct {v0, v2}, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$ImplApi35;-><init>(Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$1;)V

    iput-object v0, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    goto :goto_0

    .line 54
    :cond_0
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_1

    .line 55
    new-instance v0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$ImplApi23;

    invoke-direct {v0, v2}, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$ImplApi23;-><init>(Landroidx/media3/exoplayer/DefaultSuitableOutputChecker$1;)V

    iput-object v0, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    goto :goto_0

    .line 57
    :cond_1
    iput-object v2, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    .line 59
    :goto_0
    return-void
.end method


# virtual methods
.method public disable()V
    .locals 1

    .line 75
    iget-object v0, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    if-eqz v0, :cond_0

    .line 76
    iget-object v0, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    invoke-interface {v0}, Landroidx/media3/exoplayer/SuitableOutputChecker;->disable()V

    .line 78
    :cond_0
    return-void
.end method

.method public enable(Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;Landroid/content/Context;Landroid/os/Looper;Landroid/os/Looper;Landroidx/media3/common/util/Clock;)V
    .locals 7
    .param p1, "callback"    # Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;
    .param p2, "context"    # Landroid/content/Context;
    .param p3, "callbackLooper"    # Landroid/os/Looper;
    .param p4, "backgroundLooper"    # Landroid/os/Looper;
    .param p5, "clock"    # Landroidx/media3/common/util/Clock;

    .line 68
    iget-object v0, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    if-eqz v0, :cond_0

    .line 69
    iget-object v1, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    move-object v2, p1

    move-object v3, p2

    move-object v4, p3

    move-object v5, p4

    move-object v6, p5

    .end local p1    # "callback":Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;
    .end local p2    # "context":Landroid/content/Context;
    .end local p3    # "callbackLooper":Landroid/os/Looper;
    .end local p4    # "backgroundLooper":Landroid/os/Looper;
    .end local p5    # "clock":Landroidx/media3/common/util/Clock;
    .local v2, "callback":Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;
    .local v3, "context":Landroid/content/Context;
    .local v4, "callbackLooper":Landroid/os/Looper;
    .local v5, "backgroundLooper":Landroid/os/Looper;
    .local v6, "clock":Landroidx/media3/common/util/Clock;
    invoke-interface/range {v1 .. v6}, Landroidx/media3/exoplayer/SuitableOutputChecker;->enable(Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;Landroid/content/Context;Landroid/os/Looper;Landroid/os/Looper;Landroidx/media3/common/util/Clock;)V

    goto :goto_0

    .line 68
    .end local v2    # "callback":Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;
    .end local v3    # "context":Landroid/content/Context;
    .end local v4    # "callbackLooper":Landroid/os/Looper;
    .end local v5    # "backgroundLooper":Landroid/os/Looper;
    .end local v6    # "clock":Landroidx/media3/common/util/Clock;
    .restart local p1    # "callback":Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;
    .restart local p2    # "context":Landroid/content/Context;
    .restart local p3    # "callbackLooper":Landroid/os/Looper;
    .restart local p4    # "backgroundLooper":Landroid/os/Looper;
    .restart local p5    # "clock":Landroidx/media3/common/util/Clock;
    :cond_0
    move-object v2, p1

    move-object v3, p2

    move-object v4, p3

    move-object v5, p4

    move-object v6, p5

    .line 71
    .end local p1    # "callback":Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;
    .end local p2    # "context":Landroid/content/Context;
    .end local p3    # "callbackLooper":Landroid/os/Looper;
    .end local p4    # "backgroundLooper":Landroid/os/Looper;
    .end local p5    # "clock":Landroidx/media3/common/util/Clock;
    .restart local v2    # "callback":Landroidx/media3/exoplayer/SuitableOutputChecker$Callback;
    .restart local v3    # "context":Landroid/content/Context;
    .restart local v4    # "callbackLooper":Landroid/os/Looper;
    .restart local v5    # "backgroundLooper":Landroid/os/Looper;
    .restart local v6    # "clock":Landroidx/media3/common/util/Clock;
    :goto_0
    return-void
.end method

.method public isSelectedOutputSuitableForPlayback()Z
    .locals 1

    .line 82
    iget-object v0, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    if-eqz v0, :cond_1

    iget-object v0, p0, Landroidx/media3/exoplayer/DefaultSuitableOutputChecker;->impl:Landroidx/media3/exoplayer/SuitableOutputChecker;

    invoke-interface {v0}, Landroidx/media3/exoplayer/SuitableOutputChecker;->isSelectedOutputSuitableForPlayback()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v0, 0x1

    :goto_1
    return v0
.end method
