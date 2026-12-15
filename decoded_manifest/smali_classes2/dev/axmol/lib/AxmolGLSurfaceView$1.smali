.class Ldev/axmol/lib/AxmolGLSurfaceView$1;
.super Landroid/os/Handler;
.source "AxmolGLSurfaceView.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolGLSurfaceView;->initView()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ldev/axmol/lib/AxmolGLSurfaceView;


# direct methods
.method constructor <init>(Ldev/axmol/lib/AxmolGLSurfaceView;)V
    .locals 0
    .param p1, "this$0"    # Ldev/axmol/lib/AxmolGLSurfaceView;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 109
    iput-object p1, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-direct {p0}, Landroid/os/Handler;-><init>()V

    return-void
.end method


# virtual methods
.method public handleMessage(Landroid/os/Message;)V
    .locals 6
    .param p1, "msg"    # Landroid/os/Message;

    .line 112
    iget v0, p1, Landroid/os/Message;->what:I

    const-string v1, "GLSurfaceView"

    const-string v2, "input_method"

    const/4 v3, 0x0

    packed-switch v0, :pswitch_data_0

    goto/16 :goto_0

    .line 131
    :pswitch_0
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 132
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    invoke-static {}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$sfgetsTextInputWraper()Ldev/axmol/lib/TextInputWrapper;

    move-result-object v4

    invoke-virtual {v0, v4}, Ldev/axmol/lib/AxmolEditBox;->removeTextChangedListener(Landroid/text/TextWatcher;)V

    .line 133
    invoke-static {}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$sfgetmGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-virtual {v0, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/view/inputmethod/InputMethodManager;

    .line 134
    .local v0, "imm":Landroid/view/inputmethod/InputMethodManager;
    iget-object v2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v2}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v2

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolEditBox;->getWindowToken()Landroid/os/IBinder;

    move-result-object v2

    invoke-virtual {v0, v2, v3}, Landroid/view/inputmethod/InputMethodManager;->hideSoftInputFromWindow(Landroid/os/IBinder;I)Z

    .line 135
    iget-object v2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolGLSurfaceView;->requestFocus()Z

    .line 137
    iget-object v2, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v2}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v2

    const/16 v3, 0x8

    invoke-virtual {v2, v3}, Ldev/axmol/lib/AxmolEditBox;->setVisibility(I)V

    .line 138
    invoke-static {}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$sfgetmGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v2

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolGLSurfaceView;->getContext()Landroid/content/Context;

    move-result-object v2

    check-cast v2, Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v2}, Ldev/axmol/lib/AxmolActivity;->hideVirtualButton()V

    .line 139
    const-string v2, "HideSoftInput"

    invoke-static {v1, v2}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_0

    .line 114
    .end local v0    # "imm":Landroid/view/inputmethod/InputMethodManager;
    :pswitch_1
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    if-eqz v0, :cond_0

    .line 115
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    invoke-virtual {v0, v3}, Ldev/axmol/lib/AxmolEditBox;->setVisibility(I)V

    .line 116
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolEditBox;->requestFocus()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 117
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    invoke-static {}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$sfgetsTextInputWraper()Ldev/axmol/lib/TextInputWrapper;

    move-result-object v4

    invoke-virtual {v0, v4}, Ldev/axmol/lib/AxmolEditBox;->removeTextChangedListener(Landroid/text/TextWatcher;)V

    .line 118
    iget-object v0, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    const-string v4, ""

    invoke-virtual {v0, v4}, Ldev/axmol/lib/AxmolEditBox;->setText(Ljava/lang/CharSequence;)V

    .line 119
    iget-object v0, p1, Landroid/os/Message;->obj:Ljava/lang/Object;

    check-cast v0, Ljava/lang/String;

    .line 120
    .local v0, "text":Ljava/lang/String;
    iget-object v4, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v4

    invoke-virtual {v4, v0}, Ldev/axmol/lib/AxmolEditBox;->append(Ljava/lang/CharSequence;)V

    .line 121
    invoke-static {}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$sfgetsTextInputWraper()Ldev/axmol/lib/TextInputWrapper;

    move-result-object v4

    invoke-virtual {v4, v0}, Ldev/axmol/lib/TextInputWrapper;->setOriginText(Ljava/lang/String;)V

    .line 122
    iget-object v4, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v4

    invoke-static {}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$sfgetsTextInputWraper()Ldev/axmol/lib/TextInputWrapper;

    move-result-object v5

    invoke-virtual {v4, v5}, Ldev/axmol/lib/AxmolEditBox;->addTextChangedListener(Landroid/text/TextWatcher;)V

    .line 123
    invoke-static {}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$sfgetmGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v4

    invoke-virtual {v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->getContext()Landroid/content/Context;

    move-result-object v4

    invoke-virtual {v4, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/view/inputmethod/InputMethodManager;

    .line 124
    .local v2, "imm":Landroid/view/inputmethod/InputMethodManager;
    iget-object v4, p0, Ldev/axmol/lib/AxmolGLSurfaceView$1;->this$0:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-static {v4}, Ldev/axmol/lib/AxmolGLSurfaceView;->-$$Nest$fgetmEditText(Ldev/axmol/lib/AxmolGLSurfaceView;)Ldev/axmol/lib/AxmolEditBox;

    move-result-object v4

    invoke-virtual {v2, v4, v3}, Landroid/view/inputmethod/InputMethodManager;->showSoftInput(Landroid/view/View;I)Z

    .line 125
    const-string v3, "showSoftInput"

    invoke-static {v1, v3}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 126
    .end local v0    # "text":Ljava/lang/String;
    .end local v2    # "imm":Landroid/view/inputmethod/InputMethodManager;
    nop

    .line 143
    :cond_0
    :goto_0
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method
