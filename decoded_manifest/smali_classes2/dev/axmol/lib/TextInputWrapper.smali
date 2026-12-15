.class public Ldev/axmol/lib/TextInputWrapper;
.super Ljava/lang/Object;
.source "TextInputWrapper.java"

# interfaces
.implements Landroid/text/TextWatcher;
.implements Landroid/widget/TextView$OnEditorActionListener;


# static fields
.field private static final TAG:Ljava/lang/String;


# instance fields
.field private final mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

.field private mOriginText:Ljava/lang/String;

.field private mText:Ljava/lang/String;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 42
    const-class v0, Ldev/axmol/lib/TextInputWrapper;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/TextInputWrapper;->TAG:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>(Ldev/axmol/lib/AxmolGLSurfaceView;)V
    .locals 0
    .param p1, "pAxmolGLSurfaceView"    # Ldev/axmol/lib/AxmolGLSurfaceView;

    .line 56
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 57
    iput-object p1, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    .line 58
    return-void
.end method

.method private isFullScreenEdit()Z
    .locals 3

    .line 65
    iget-object v0, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->getEditText()Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    .line 66
    .local v0, "textField":Landroid/widget/TextView;
    invoke-virtual {v0}, Landroid/widget/TextView;->getContext()Landroid/content/Context;

    move-result-object v1

    const-string v2, "input_method"

    invoke-virtual {v1, v2}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/view/inputmethod/InputMethodManager;

    .line 67
    .local v1, "imm":Landroid/view/inputmethod/InputMethodManager;
    invoke-virtual {v1}, Landroid/view/inputmethod/InputMethodManager;->isFullscreenMode()Z

    move-result v2

    return v2
.end method


# virtual methods
.method public afterTextChanged(Landroid/text/Editable;)V
    .locals 5
    .param p1, "s"    # Landroid/text/Editable;

    .line 80
    invoke-direct {p0}, Ldev/axmol/lib/TextInputWrapper;->isFullScreenEdit()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 81
    return-void

    .line 83
    :cond_0
    const/4 v0, 0x0

    .line 84
    .local v0, "old_i":I
    const/4 v1, 0x0

    .line 85
    .local v1, "new_i":I
    :goto_0
    iget-object v2, p0, Ldev/axmol/lib/TextInputWrapper;->mText:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v2

    if-ge v0, v2, :cond_2

    invoke-interface {p1}, Landroid/text/Editable;->length()I

    move-result v2

    if-ge v1, v2, :cond_2

    .line 86
    iget-object v2, p0, Ldev/axmol/lib/TextInputWrapper;->mText:Ljava/lang/String;

    invoke-virtual {v2, v0}, Ljava/lang/String;->charAt(I)C

    move-result v2

    invoke-interface {p1, v1}, Landroid/text/Editable;->charAt(I)C

    move-result v3

    if-eq v2, v3, :cond_1

    .line 87
    goto :goto_1

    .line 89
    :cond_1
    add-int/lit8 v0, v0, 0x1

    .line 90
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 93
    :cond_2
    :goto_1
    iget-object v2, p0, Ldev/axmol/lib/TextInputWrapper;->mText:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v2

    if-ge v0, v2, :cond_3

    .line 94
    iget-object v2, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    iget-object v3, p0, Ldev/axmol/lib/TextInputWrapper;->mText:Ljava/lang/String;

    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v3

    sub-int/2addr v3, v0

    invoke-virtual {v2, v3}, Ldev/axmol/lib/AxmolGLSurfaceView;->deleteBackward(I)V

    .line 97
    :cond_3
    invoke-interface {p1}, Landroid/text/Editable;->length()I

    move-result v2

    sub-int/2addr v2, v1

    .line 98
    .local v2, "nModified":I
    if-lez v2, :cond_4

    .line 99
    invoke-interface {p1}, Landroid/text/Editable;->length()I

    move-result v3

    invoke-interface {p1, v1, v3}, Landroid/text/Editable;->subSequence(II)Ljava/lang/CharSequence;

    move-result-object v3

    invoke-interface {v3}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v3

    .line 100
    .local v3, "insertText":Ljava/lang/String;
    iget-object v4, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v4, v3}, Ldev/axmol/lib/AxmolGLSurfaceView;->insertText(Ljava/lang/String;)V

    .line 103
    .end local v3    # "insertText":Ljava/lang/String;
    :cond_4
    invoke-virtual {p1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v3

    iput-object v3, p0, Ldev/axmol/lib/TextInputWrapper;->mText:Ljava/lang/String;

    .line 104
    return-void
.end method

.method public beforeTextChanged(Ljava/lang/CharSequence;III)V
    .locals 1
    .param p1, "pCharSequence"    # Ljava/lang/CharSequence;
    .param p2, "start"    # I
    .param p3, "count"    # I
    .param p4, "after"    # I

    .line 108
    invoke-interface {p1}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Ldev/axmol/lib/TextInputWrapper;->mText:Ljava/lang/String;

    .line 109
    return-void
.end method

.method public onEditorAction(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z
    .locals 3
    .param p1, "pTextView"    # Landroid/widget/TextView;
    .param p2, "pActionID"    # I
    .param p3, "pKeyEvent"    # Landroid/view/KeyEvent;

    .line 118
    iget-object v0, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->getEditText()Ldev/axmol/lib/AxmolEditBox;

    move-result-object v0

    if-ne v0, p1, :cond_3

    invoke-direct {p0}, Ldev/axmol/lib/TextInputWrapper;->isFullScreenEdit()Z

    move-result v0

    if-eqz v0, :cond_3

    .line 120
    iget-object v0, p0, Ldev/axmol/lib/TextInputWrapper;->mOriginText:Ljava/lang/String;

    if-eqz v0, :cond_0

    .line 121
    iget-object v0, p0, Ldev/axmol/lib/TextInputWrapper;->mOriginText:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    .line 122
    iget-object v0, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    iget-object v1, p0, Ldev/axmol/lib/TextInputWrapper;->mOriginText:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->deleteBackward(I)V

    .line 126
    :cond_0
    invoke-virtual {p1}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object v0

    invoke-interface {v0}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v0

    .line 128
    .local v0, "text":Ljava/lang/String;
    if-eqz v0, :cond_2

    .line 130
    const-string v1, ""

    invoke-virtual {v0, v1}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result v1

    if-nez v1, :cond_1

    .line 131
    const-string v0, "\n"

    .line 134
    :cond_1
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    add-int/lit8 v1, v1, -0x1

    invoke-virtual {v0, v1}, Ljava/lang/String;->charAt(I)C

    move-result v1

    const/16 v2, 0xa

    if-eq v2, v1, :cond_2

    .line 135
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 139
    :cond_2
    move-object v1, v0

    .line 140
    .local v1, "insertText":Ljava/lang/String;
    iget-object v2, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v2, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->insertText(Ljava/lang/String;)V

    .line 144
    .end local v0    # "text":Ljava/lang/String;
    .end local v1    # "insertText":Ljava/lang/String;
    :cond_3
    const/4 v0, 0x6

    if-ne p2, v0, :cond_4

    .line 145
    iget-object v0, p0, Ldev/axmol/lib/TextInputWrapper;->mGLSurfaceView:Ldev/axmol/lib/AxmolGLSurfaceView;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolGLSurfaceView;->requestFocus()Z

    .line 147
    :cond_4
    const/4 v0, 0x0

    return v0
.end method

.method public onTextChanged(Ljava/lang/CharSequence;III)V
    .locals 0
    .param p1, "pCharSequence"    # Ljava/lang/CharSequence;
    .param p2, "start"    # I
    .param p3, "before"    # I
    .param p4, "count"    # I

    .line 114
    return-void
.end method

.method public setOriginText(Ljava/lang/String;)V
    .locals 0
    .param p1, "pOriginText"    # Ljava/lang/String;

    .line 71
    iput-object p1, p0, Ldev/axmol/lib/TextInputWrapper;->mOriginText:Ljava/lang/String;

    .line 72
    return-void
.end method
