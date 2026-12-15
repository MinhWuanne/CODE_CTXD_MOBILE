.class final Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;
.super Ljava/lang/Object;
.source "WakeLockManager.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Landroidx/media3/exoplayer/WakeLockManager;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "WakeLockManagerInternal"
.end annotation


# instance fields
.field private final applicationContext:Landroid/content/Context;

.field private wakeLock:Landroid/os/PowerManager$WakeLock;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 0
    .param p1, "applicationContext"    # Landroid/content/Context;

    .line 103
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 104
    iput-object p1, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->applicationContext:Landroid/content/Context;

    .line 105
    return-void
.end method


# virtual methods
.method public updateWakeLock(ZZ)V
    .locals 3
    .param p1, "enabled"    # Z
    .param p2, "stayAwake"    # Z

    .line 112
    if-eqz p1, :cond_1

    iget-object v0, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->wakeLock:Landroid/os/PowerManager$WakeLock;

    if-nez v0, :cond_1

    .line 113
    iget-object v0, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->applicationContext:Landroid/content/Context;

    .line 114
    const-string v1, "power"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/os/PowerManager;

    .line 115
    .local v0, "powerManager":Landroid/os/PowerManager;
    if-nez v0, :cond_0

    .line 116
    const-string v1, "WakeLockManager"

    const-string v2, "PowerManager is null, therefore not creating the WakeLock."

    invoke-static {v1, v2}, Landroidx/media3/common/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)V

    .line 117
    return-void

    .line 119
    :cond_0
    const/4 v1, 0x1

    const-string v2, "ExoPlayer:WakeLockManager"

    invoke-virtual {v0, v1, v2}, Landroid/os/PowerManager;->newWakeLock(ILjava/lang/String;)Landroid/os/PowerManager$WakeLock;

    move-result-object v1

    iput-object v1, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->wakeLock:Landroid/os/PowerManager$WakeLock;

    .line 120
    iget-object v1, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->wakeLock:Landroid/os/PowerManager$WakeLock;

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/os/PowerManager$WakeLock;->setReferenceCounted(Z)V

    .line 123
    .end local v0    # "powerManager":Landroid/os/PowerManager;
    :cond_1
    iget-object v0, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->wakeLock:Landroid/os/PowerManager$WakeLock;

    if-nez v0, :cond_2

    .line 124
    return-void

    .line 127
    :cond_2
    if-eqz p1, :cond_3

    if-eqz p2, :cond_3

    .line 128
    iget-object v0, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->wakeLock:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->acquire()V

    goto :goto_0

    .line 130
    :cond_3
    iget-object v0, p0, Landroidx/media3/exoplayer/WakeLockManager$WakeLockManagerInternal;->wakeLock:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->release()V

    .line 132
    :goto_0
    return-void
.end method
