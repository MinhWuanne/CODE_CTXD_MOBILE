.class Ldev/axmol/lib/AxmolGLSurfaceView$15;
.super Ljava/lang/Object;
.source "AxmolGLSurfaceView.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolGLSurfaceView;->insertText(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

.field final synthetic val$pText:Ljava/lang/String;


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolGLSurfaceView;Ljava/lang/String;)V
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

    .line 453
    iput-object p2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$15;->val$pText:Ljava/lang/String;

    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$15;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 456
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$15;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmRenderer(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolRenderer;

    move-result-object v0

    iget-object v1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$15;->val$pText:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolRenderer;->handleInsertText(Ljava/lang/String;)V

    .line 457
    return-void
.end method
