.class Ldev/axmol/lib/EditBoxHelper$1;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper;->createEditBox(IIIIF)I
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$height:I

.field final synthetic val$index:I

.field final synthetic val$left:I

.field final synthetic val$scaleX:F

.field final synthetic val$top:I

.field final synthetic val$width:I


# direct methods
.method constructor <init>(FIIIII)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 87
    iput p1, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$scaleX:F

    iput p2, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$left:I

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$top:I

    iput p4, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$width:I

    iput p5, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$height:I

    iput p6, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$index:I

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 90
    new-instance v0, Ldev/axmol/lib/AxmolEditBox;

    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmActivity()Ldev/axmol/lib/AxmolActivity;

    move-result-object v1

    invoke-direct {v0, v1}, Ldev/axmol/lib/AxmolEditBox;-><init>(Landroid/content/Context;)V

    .line 91
    .local v0, "editBox":Ldev/axmol/lib/AxmolEditBox;
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setFocusable(Z)V

    .line 92
    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setFocusableInTouchMode(Z)V

    .line 93
    const/4 v1, 0x5

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setInputFlag(I)V

    .line 94
    const/4 v1, 0x6

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setInputMode(I)V

    .line 95
    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setReturnType(I)V

    .line 96
    const v2, -0x777778

    invoke-virtual {v0, v2}, Ldev/axmol/lib/AxmolEditBox;->setHintTextColor(I)V

    .line 98
    const/16 v2, 0x8

    invoke-virtual {v0, v2}, Ldev/axmol/lib/AxmolEditBox;->setVisibility(I)V

    .line 99
    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setBackgroundColor(I)V

    .line 100
    const/4 v2, -0x1

    invoke-virtual {v0, v2}, Ldev/axmol/lib/AxmolEditBox;->setTextColor(I)V

    .line 101
    invoke-virtual {v0}, Ldev/axmol/lib/AxmolEditBox;->setSingleLine()V

    .line 102
    iget v2, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$scaleX:F

    invoke-virtual {v0, v2}, Ldev/axmol/lib/AxmolEditBox;->setRenderViewScaleX(F)V

    .line 103
    iget v2, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$scaleX:F

    invoke-static {v2}, Ldev/axmol/lib/EditBoxHelper;->getPadding(F)I

    move-result v2

    invoke-virtual {v0, v2, v1, v1, v1}, Ldev/axmol/lib/AxmolEditBox;->setPadding(IIII)V

    .line 106
    new-instance v2, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v3, -0x2

    invoke-direct {v2, v3, v3}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    .line 110
    .local v2, "lParams":Landroid/widget/FrameLayout$LayoutParams;
    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$left:I

    iput v3, v2, Landroid/widget/FrameLayout$LayoutParams;->leftMargin:I

    .line 111
    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$top:I

    iput v3, v2, Landroid/widget/FrameLayout$LayoutParams;->topMargin:I

    .line 112
    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$width:I

    iput v3, v2, Landroid/widget/FrameLayout$LayoutParams;->width:I

    .line 113
    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$height:I

    iput v3, v2, Landroid/widget/FrameLayout$LayoutParams;->height:I

    .line 114
    const/16 v3, 0x33

    iput v3, v2, Landroid/widget/FrameLayout$LayoutParams;->gravity:I

    .line 116
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmFrameLayout()Ldev/axmol/lib/ResizeLayout;

    move-result-object v3

    invoke-virtual {v3, v0, v2}, Ldev/axmol/lib/ResizeLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 117
    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setTag(Ljava/lang/Object;)V

    .line 118
    new-instance v1, Ldev/axmol/lib/EditBoxHelper$1$1;

    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$index:I

    invoke-direct {v1, p0, v0, v3}, Ldev/axmol/lib/EditBoxHelper$1$1;-><init>(Ldev/axmol/lib/EditBoxHelper$1;Ldev/axmol/lib/AxmolEditBox;I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->addTextChangedListener(Landroid/text/TextWatcher;)V

    .line 149
    new-instance v1, Ldev/axmol/lib/EditBoxHelper$1$2;

    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$index:I

    invoke-direct {v1, p0, v0, v3}, Ldev/axmol/lib/EditBoxHelper$1$2;-><init>(Ldev/axmol/lib/EditBoxHelper$1;Ldev/axmol/lib/AxmolEditBox;I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setOnFocusChangeListener(Landroid/view/View$OnFocusChangeListener;)V

    .line 186
    new-instance v1, Ldev/axmol/lib/EditBoxHelper$1$3;

    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$index:I

    invoke-direct {v1, p0, v0, v3}, Ldev/axmol/lib/EditBoxHelper$1$3;-><init>(Ldev/axmol/lib/EditBoxHelper$1;Ldev/axmol/lib/AxmolEditBox;I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setOnKeyListener(Landroid/view/View$OnKeyListener;)V

    .line 202
    new-instance v1, Ldev/axmol/lib/EditBoxHelper$1$4;

    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$index:I

    invoke-direct {v1, p0, v0, v3}, Ldev/axmol/lib/EditBoxHelper$1$4;-><init>(Ldev/axmol/lib/EditBoxHelper$1;Ldev/axmol/lib/AxmolEditBox;I)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setOnEditorActionListener(Landroid/widget/TextView$OnEditorActionListener;)V

    .line 217
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmEditBoxArray()Landroid/util/SparseArray;

    move-result-object v1

    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$1;->val$index:I

    invoke-virtual {v1, v3, v0}, Landroid/util/SparseArray;->put(ILjava/lang/Object;)V

    .line 218
    return-void
.end method
