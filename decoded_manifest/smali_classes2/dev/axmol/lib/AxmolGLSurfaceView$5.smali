.class Ldev/axmol/lib/AxmolGLSurfaceView$5;
.super Ljava/lang/Object;
.source "AxmolGLSurfaceView.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolGLSurfaceView;->onTouchEvent(Landroid/view/MotionEvent;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

.field final synthetic val$idsMove:[I

.field final synthetic val$xsMove:[F

.field final synthetic val$ysMove:[F


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolGLSurfaceView;[I[F[F)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolGLSurfaceView;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 255
    iput-object p2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->val$idsMove:[I

    iput-object p3, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->val$xsMove:[F

    iput-object p4, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->val$ysMove:[F

    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 258
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmRenderer(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolRenderer;

    move-result-object v0

    iget-object v1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->val$idsMove:[I

    iget-object v2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->val$xsMove:[F

    iget-object v3, p0, Ldev/axmol/lib/AxmolGLSurfaceView$5;->val$ysMove:[F

    invoke-virtual {v0, v1, v2, v3}, Ldev/axmol/lib/AxmolRenderer;->handleActionMove([I[F[F)V

    .line 259
    return-void
.end method
