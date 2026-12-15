.class Ldev/axmol/lib/AxmolActivity$1;
.super Ljava/lang/Object;
.source "AxmolActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolActivity;->setKeepScreenOn(Z)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolActivity;

.field final synthetic val$newValue:Z


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolActivity;Z)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolActivity;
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

    .line 86
    iput-boolean p2, p0, Ldev/axmol/lib/AxmolActivity$1;->val$newValue:Z

    iput-object p1, p0, Ldev/axmol/lib/AxmolActivity$1;->this$0:Ldev/axmol/lib/AxmolActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 89
    iget-object v0, p0, Ldev/axmol/lib/AxmolActivity$1;->this$0:Ldev/axmol/lib/AxmolActivity;

    invoke-static {v0}, Ldev/axmol/lib/AxmolActivity;->-$$Nest$fgetmGLSurfaceView(Ldev/axmol/lib/AxmolActivity;)Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v0

    iget-boolean v1, p0, Ldev/axmol/lib/AxmolActivity$1;->val$newValue:Z

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->setKeepScreenOn(Z)V

    .line 90
    return-void
.end method
