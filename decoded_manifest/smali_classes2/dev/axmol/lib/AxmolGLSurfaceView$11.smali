.class Ldev/axmol/lib/AxmolGLSurfaceView$11;
.super Ljava/lang/Object;
.source "AxmolGLSurfaceView.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolGLSurfaceView;->onKeyDown(ILandroid/view/KeyEvent;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

.field final synthetic val$pKeyCode:I


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolGLSurfaceView;I)V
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

    .line 364
    iput p2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$11;->val$pKeyCode:I

    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$11;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 367
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$11;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmRenderer(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolRenderer;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$11;->val$pKeyCode:I

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolRenderer;->handleKeyDown(I)V

    .line 368
    return-void
.end method
