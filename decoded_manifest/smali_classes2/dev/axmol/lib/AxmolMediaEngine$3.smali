.class Ldev/axmol/lib/AxmolMediaEngine$3;
.super Ljava/lang/Object;
.source "AxmolMediaEngine.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolMediaEngine;->onPlaybackStateChanged(I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolMediaEngine;


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolMediaEngine;)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolMediaEngine;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 464
    iput-object p1, p0, Ldev/axmol/lib/AxmolMediaEngine$3;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 6

    .line 467
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine$3;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v0}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmPlayer(Ldev/axmol/lib/AxmolMediaEngine;)Landroidx/media3/exoplayer/ExoPlayer;

    move-result-object v0

    if-nez v0, :cond_0

    return-void

    .line 468
    :cond_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolMediaEngine$3;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v0}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmNativeObj(Ldev/axmol/lib/AxmolMediaEngine;)J

    move-result-wide v0

    iget-object v2, p0, Ldev/axmol/lib/AxmolMediaEngine$3;->this$0:Ldev/axmol/lib/AxmolMediaEngine;

    invoke-static {v2}, Ldev/axmol/lib/AxmolMediaEngine;->-$$Nest$fgetmPlayer(Ldev/axmol/lib/AxmolMediaEngine;)Landroidx/media3/exoplayer/ExoPlayer;

    move-result-object v2

    invoke-interface {v2}, Landroidx/media3/exoplayer/ExoPlayer;->getContentDuration()J

    move-result-wide v2

    long-to-double v2, v2

    const-wide v4, 0x408f400000000000L    # 1000.0

    div-double/2addr v2, v4

    invoke-static {v0, v1, v2, v3}, Ldev/axmol/lib/AxmolMediaEngine;->nativeStoreDuration(JD)V

    .line 469
    return-void
.end method
