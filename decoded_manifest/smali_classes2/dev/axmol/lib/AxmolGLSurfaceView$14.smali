.class Ldev/axmol/lib/AxmolGLSurfaceView$14;
.super Ljava/lang/Object;
.source "AxmolGLSurfaceView.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolGLSurfaceView;->handleOnPause()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

.field final synthetic val$complete:Ljava/util/concurrent/CountDownLatch;


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolGLSurfaceView;Ljava/util/concurrent/CountDownLatch;)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolGLSurfaceView;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010
        }
        names = {
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 417
    iput-object p2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$14;->val$complete:Ljava/util/concurrent/CountDownLatch;

    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$14;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 420
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$14;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmRenderer(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolRenderer;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolRenderer;->handleOnPause()V

    .line 421
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$14;->val$complete:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    .line 422
    return-void
.end method
