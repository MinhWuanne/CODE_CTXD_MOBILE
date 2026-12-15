.class Ldev/axmol/lib/AxmolGLSurfaceView$8;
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

.field final synthetic val$idUp:I

.field final synthetic val$xUp:F

.field final synthetic val$yUp:F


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

    .line 297
    iput p2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->val$idUp:I

    iput p3, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->val$xUp:F

    iput p4, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->val$yUp:F

    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 300
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmRenderer(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolRenderer;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->val$idUp:I

    iget v2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->val$xUp:F

    iget v3, p0, Ldev/axmol/lib/AxmolGLSurfaceView$8;->val$yUp:F

    invoke-virtual {v0, v1, v2, v3}, Ldev/axmol/lib/AxmolRenderer;->handleActionUp(IFF)V

    .line 301
    return-void
.end method
