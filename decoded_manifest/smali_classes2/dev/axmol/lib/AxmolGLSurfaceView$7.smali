.class Ldev/axmol/lib/AxmolGLSurfaceView$7;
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

.field final synthetic val$idPointerUp:I

.field final synthetic val$xPointerUp:F

.field final synthetic val$yPointerUp:F


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolGLSurfaceView;IFF)V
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

    .line 283
    iput p2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->val$idPointerUp:I

    iput p3, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->val$xPointerUp:F

    iput p4, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->val$yPointerUp:F

    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 286
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmRenderer(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolRenderer;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->val$idPointerUp:I

    iget v2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->val$xPointerUp:F

    iget v3, p0, Ldev/axmol/lib/AxmolGLSurfaceView$7;->val$yPointerUp:F

    invoke-virtual {v0, v1, v2, v3}, Ldev/axmol/lib/AxmolRenderer;->handleActionUp(IFF)V

    .line 287
    return-void
.end method
