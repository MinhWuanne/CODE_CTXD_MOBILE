.class Ldev/axmol/lib/ResizeLayout$1;
.super Ljava/lang/Object;
.source "ResizeLayout.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/ResizeLayout;->onLayout(ZIIII)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/ResizeLayout;


# direct methods
.method constructor <init>(Ldev/axmol/lib/ResizeLayout;)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/ResizeLayout;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 56
    iput-object p1, p0, Ldev/axmol/lib/ResizeLayout$1;->this$0:Ldev/axmol/lib/ResizeLayout;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 60
    iget-object v0, p0, Ldev/axmol/lib/ResizeLayout$1;->this$0:Ldev/axmol/lib/ResizeLayout;

    invoke-virtual {v0}, Ldev/axmol/lib/ResizeLayout;->requestLayout()V

    .line 61
    iget-object v0, p0, Ldev/axmol/lib/ResizeLayout$1;->this$0:Ldev/axmol/lib/ResizeLayout;

    invoke-virtual {v0}, Ldev/axmol/lib/ResizeLayout;->invalidate()V

    .line 62
    return-void
.end method
