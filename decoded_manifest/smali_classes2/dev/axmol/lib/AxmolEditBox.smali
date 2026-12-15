.class public Ldev/axmol/lib/AxmolEditBox;
.super Landroidx/appcompat/widget/AppCompatEditText;
.source "AxmolEditBox.java"


# static fields
.field public static final kEndActionNext:I = 0x1

.field public static final kEndActionReturn:I = 0x3

.field public static final kEndActionUnknown:I = 0x0

.field private static final kTextHorizontalAlignmentCenter:I = 0x1

.field private static final kTextHorizontalAlignmentLeft:I = 0x0

.field private static final kTextHorizontalAlignmentRight:I = 0x2

.field private static final kTextVerticalAlignmentBottom:I = 0x2

.field private static final kTextVerticalAlignmentCenter:I = 0x1

.field private static final kTextVerticalAlignmentTop:I


# instance fields
.field private changedTextProgrammatically:Ljava/lang/Boolean;

.field endAction:I

.field private final kEditBoxInputFlagInitialCapsAllCharacters:I

.field private final kEditBoxInputFlagInitialCapsSentence:I

.field private final kEditBoxInputFlagInitialCapsWord:I

.field private final kEditBoxInputFlagLowercaseAllCharacters:I

.field private final kEditBoxInputFlagPassword:I

.field private final kEditBoxInputFlagSensitive:I

.field private final kEditBoxInputModeAny:I

.field private final kEditBoxInputModeDecimal:I

.field private final kEditBoxInputModeEmailAddr:I

.field private final kEditBoxInputModeNumeric:I

.field private final kEditBoxInputModePhoneNumber:I

.field private final kEditBoxInputModeSingleLine:I

.field private final kEditBoxInputModeUrl:I

.field private final kKeyboardReturnTypeDefault:I

.field private final kKeyboardReturnTypeDone:I

.field private final kKeyboardReturnTypeGo:I

.field private final kKeyboardReturnTypeNext:I

.field private final kKeyboardReturnTypeSearch:I

.field private final kKeyboardReturnTypeSend:I

.field private mInputFlagConstraints:I

.field private mInputModeConstraints:I

.field private mLastRectHeight:I

.field private mLastRectLeft:I

.field private mLastRectTop:I

.field private mLastRectWidth:I

.field private mMaxLength:I

.field private mScaleX:F


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 7
    .param p1, "context"    # Landroid/content/Context;

    .line 147
    invoke-direct {p0, p1}, Landroidx/appcompat/widget/AppCompatEditText;-><init>(Landroid/content/Context;)V

    .line 44
    const/4 v0, 0x0

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputModeAny:I

    .line 49
    const/4 v1, 0x1

    iput v1, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputModeEmailAddr:I

    .line 54
    const/4 v2, 0x2

    iput v2, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputModeNumeric:I

    .line 59
    const/4 v3, 0x3

    iput v3, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputModePhoneNumber:I

    .line 64
    const/4 v4, 0x4

    iput v4, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputModeUrl:I

    .line 69
    const/4 v5, 0x5

    iput v5, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputModeDecimal:I

    .line 74
    const/4 v6, 0x6

    iput v6, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputModeSingleLine:I

    .line 79
    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputFlagPassword:I

    .line 84
    iput v1, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputFlagSensitive:I

    .line 89
    iput v2, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputFlagInitialCapsWord:I

    .line 94
    iput v3, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputFlagInitialCapsSentence:I

    .line 99
    iput v4, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputFlagInitialCapsAllCharacters:I

    .line 104
    iput v5, p0, Ldev/axmol/lib/AxmolEditBox;->kEditBoxInputFlagLowercaseAllCharacters:I

    .line 106
    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->kKeyboardReturnTypeDefault:I

    .line 107
    iput v1, p0, Ldev/axmol/lib/AxmolEditBox;->kKeyboardReturnTypeDone:I

    .line 108
    iput v2, p0, Ldev/axmol/lib/AxmolEditBox;->kKeyboardReturnTypeSend:I

    .line 109
    iput v3, p0, Ldev/axmol/lib/AxmolEditBox;->kKeyboardReturnTypeSearch:I

    .line 110
    iput v4, p0, Ldev/axmol/lib/AxmolEditBox;->kKeyboardReturnTypeGo:I

    .line 111
    iput v5, p0, Ldev/axmol/lib/AxmolEditBox;->kKeyboardReturnTypeNext:I

    .line 137
    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v2

    iput-object v2, p0, Ldev/axmol/lib/AxmolEditBox;->changedTextProgrammatically:Ljava/lang/Boolean;

    .line 143
    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->endAction:I

    .line 152
    const/high16 v2, -0x80000000

    iput v2, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectLeft:I

    .line 153
    iput v2, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectTop:I

    .line 154
    iput v2, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectWidth:I

    .line 155
    iput v2, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectHeight:I

    .line 148
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setTextHorizontalAlignment(I)V

    .line 149
    invoke-virtual {p0, v1}, Ldev/axmol/lib/AxmolEditBox;->setTextVerticalAlignment(I)V

    .line 150
    return-void
.end method


# virtual methods
.method public getChangedTextProgrammatically()Ljava/lang/Boolean;
    .locals 1

    .line 130
    iget-object v0, p0, Ldev/axmol/lib/AxmolEditBox;->changedTextProgrammatically:Ljava/lang/Boolean;

    return-object v0
.end method

.method public getRenderViewScaleX()F
    .locals 1

    .line 176
    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mScaleX:F

    return v0
.end method

.method public onKeyDown(ILandroid/view/KeyEvent;)Z
    .locals 2
    .param p1, "pKeyCode"    # I
    .param p2, "pKeyEvent"    # Landroid/view/KeyEvent;

    .line 299
    packed-switch p1, :pswitch_data_0

    .line 306
    invoke-super {p0, p1, p2}, Landroidx/appcompat/widget/AppCompatEditText;->onKeyDown(ILandroid/view/KeyEvent;)Z

    move-result v0

    return v0

    .line 301
    :pswitch_0
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolEditBox;->getContext()Landroid/content/Context;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    .line 303
    .local v0, "activity":Ldev/axmol/lib/AxmolActivity;
    invoke-virtual {v0}, Ldev/axmol/lib/AxmolActivity;->getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v1

    invoke-virtual {v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->requestFocus()Z

    .line 304
    const/4 v1, 0x1

    return v1

    nop

    :pswitch_data_0
    .packed-switch 0x4
        :pswitch_0
    .end packed-switch
.end method

.method public onKeyPreIme(ILandroid/view/KeyEvent;)Z
    .locals 1
    .param p1, "keyCode"    # I
    .param p2, "event"    # Landroid/view/KeyEvent;

    .line 312
    invoke-super {p0, p1, p2}, Landroidx/appcompat/widget/AppCompatEditText;->onKeyPreIme(ILandroid/view/KeyEvent;)Z

    move-result v0

    return v0
.end method

.method public setChangedTextProgrammatically(Ljava/lang/Boolean;)V
    .locals 0
    .param p1, "changedTextProgrammatically"    # Ljava/lang/Boolean;

    .line 134
    iput-object p1, p0, Ldev/axmol/lib/AxmolEditBox;->changedTextProgrammatically:Ljava/lang/Boolean;

    .line 135
    return-void
.end method

.method public setEditBoxViewRect(IIII)V
    .locals 2
    .param p1, "left"    # I
    .param p2, "top"    # I
    .param p3, "maxWidth"    # I
    .param p4, "maxHeight"    # I

    .line 158
    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectLeft:I

    if-ne p1, v0, :cond_0

    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectTop:I

    if-ne p2, v0, :cond_0

    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectWidth:I

    if-ne p3, v0, :cond_0

    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectHeight:I

    if-ne p4, v0, :cond_0

    .line 159
    return-void

    .line 161
    :cond_0
    iput p1, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectLeft:I

    .line 162
    iput p2, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectTop:I

    .line 163
    iput p3, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectWidth:I

    .line 164
    iput p4, p0, Ldev/axmol/lib/AxmolEditBox;->mLastRectHeight:I

    .line 165
    new-instance v0, Landroid/widget/FrameLayout$LayoutParams;

    const/4 v1, -0x2

    invoke-direct {v0, v1, v1}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    .line 167
    .local v0, "layoutParams":Landroid/widget/FrameLayout$LayoutParams;
    iput p1, v0, Landroid/widget/FrameLayout$LayoutParams;->leftMargin:I

    .line 168
    iput p2, v0, Landroid/widget/FrameLayout$LayoutParams;->topMargin:I

    .line 169
    iput p3, v0, Landroid/widget/FrameLayout$LayoutParams;->width:I

    .line 170
    iput p4, v0, Landroid/widget/FrameLayout$LayoutParams;->height:I

    .line 171
    const/16 v1, 0x33

    iput v1, v0, Landroid/widget/FrameLayout$LayoutParams;->gravity:I

    .line 172
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    .line 173
    return-void
.end method

.method public setInputFlag(I)V
    .locals 2
    .param p1, "inputFlag"    # I

    .line 317
    packed-switch p1, :pswitch_data_0

    goto :goto_0

    .line 336
    :pswitch_0
    const/4 v0, 0x1

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    .line 337
    goto :goto_0

    .line 333
    :pswitch_1
    const/16 v0, 0x1000

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    .line 334
    goto :goto_0

    .line 330
    :pswitch_2
    const/16 v0, 0x4000

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    .line 331
    goto :goto_0

    .line 327
    :pswitch_3
    const/16 v0, 0x2000

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    .line 328
    goto :goto_0

    .line 324
    :pswitch_4
    const/high16 v0, 0x80000

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    .line 325
    goto :goto_0

    .line 319
    :pswitch_5
    const/16 v0, 0x81

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    .line 320
    sget-object v0, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setTypeface(Landroid/graphics/Typeface;)V

    .line 321
    new-instance v0, Landroid/text/method/PasswordTransformationMethod;

    invoke-direct {v0}, Landroid/text/method/PasswordTransformationMethod;-><init>()V

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setTransformationMethod(Landroid/text/method/TransformationMethod;)V

    .line 322
    nop

    .line 342
    :goto_0
    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    iget v1, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    or-int/2addr v0, v1

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setInputType(I)V

    .line 343
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method public setInputMode(I)V
    .locals 2
    .param p1, "inputMode"    # I

    .line 266
    packed-switch p1, :pswitch_data_0

    goto :goto_0

    .line 287
    :pswitch_0
    const/4 v0, 0x1

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 288
    goto :goto_0

    .line 284
    :pswitch_1
    const/16 v0, 0x3002

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 285
    goto :goto_0

    .line 281
    :pswitch_2
    const/16 v0, 0x11

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 282
    goto :goto_0

    .line 278
    :pswitch_3
    const/4 v0, 0x3

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 279
    goto :goto_0

    .line 275
    :pswitch_4
    const/16 v0, 0x1002

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 276
    goto :goto_0

    .line 272
    :pswitch_5
    const/16 v0, 0x21

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 273
    goto :goto_0

    .line 268
    :pswitch_6
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setTextVerticalAlignment(I)V

    .line 269
    const v0, 0x20001

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 270
    nop

    .line 294
    :goto_0
    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    iget v1, p0, Ldev/axmol/lib/AxmolEditBox;->mInputFlagConstraints:I

    or-int/2addr v0, v1

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setInputType(I)V

    .line 295
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method public setMaxLength(I)V
    .locals 3
    .param p1, "maxLength"    # I

    .line 185
    iput p1, p0, Ldev/axmol/lib/AxmolEditBox;->mMaxLength:I

    .line 187
    const/4 v0, 0x1

    new-array v0, v0, [Landroid/text/InputFilter;

    new-instance v1, Landroid/text/InputFilter$LengthFilter;

    iget v2, p0, Ldev/axmol/lib/AxmolEditBox;->mMaxLength:I

    invoke-direct {v1, v2}, Landroid/text/InputFilter$LengthFilter;-><init>(I)V

    const/4 v2, 0x0

    aput-object v1, v0, v2

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setFilters([Landroid/text/InputFilter;)V

    .line 188
    return-void
.end method

.method public setMultilineEnabled(Z)V
    .locals 2
    .param p1, "flag"    # Z

    .line 191
    iget v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    const/high16 v1, 0x20000

    or-int/2addr v0, v1

    iput v0, p0, Ldev/axmol/lib/AxmolEditBox;->mInputModeConstraints:I

    .line 192
    return-void
.end method

.method public setRenderViewScaleX(F)V
    .locals 0
    .param p1, "mScaleX"    # F

    .line 180
    iput p1, p0, Ldev/axmol/lib/AxmolEditBox;->mScaleX:F

    .line 181
    return-void
.end method

.method public setReturnType(I)V
    .locals 1
    .param p1, "returnType"    # I

    .line 195
    const v0, 0x10000001

    packed-switch p1, :pswitch_data_0

    .line 215
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setImeOptions(I)V

    goto :goto_0

    .line 212
    :pswitch_0
    const v0, 0x10000005

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setImeOptions(I)V

    .line 213
    goto :goto_0

    .line 209
    :pswitch_1
    const v0, 0x10000002

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setImeOptions(I)V

    .line 210
    goto :goto_0

    .line 206
    :pswitch_2
    const v0, 0x10000003

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setImeOptions(I)V

    .line 207
    goto :goto_0

    .line 203
    :pswitch_3
    const v0, 0x10000004

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setImeOptions(I)V

    .line 204
    goto :goto_0

    .line 200
    :pswitch_4
    const v0, 0x10000006

    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setImeOptions(I)V

    .line 201
    goto :goto_0

    .line 197
    :pswitch_5
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setImeOptions(I)V

    .line 198
    nop

    .line 218
    :goto_0
    return-void

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method public setTextHorizontalAlignment(I)V
    .locals 2
    .param p1, "alignment"    # I

    .line 221
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolEditBox;->getGravity()I

    move-result v0

    .line 222
    .local v0, "gravity":I
    const v1, -0x800008

    and-int/2addr v0, v1

    .line 223
    packed-switch p1, :pswitch_data_0

    .line 234
    or-int/lit8 v0, v0, 0x3

    goto :goto_0

    .line 231
    :pswitch_0
    or-int/lit8 v0, v0, 0x5

    .line 232
    goto :goto_0

    .line 228
    :pswitch_1
    or-int/lit8 v0, v0, 0x1

    .line 229
    goto :goto_0

    .line 225
    :pswitch_2
    or-int/lit8 v0, v0, 0x3

    .line 226
    nop

    .line 237
    :goto_0
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setGravity(I)V

    .line 238
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method public setTextVerticalAlignment(I)V
    .locals 4
    .param p1, "alignment"    # I

    .line 241
    invoke-virtual {p0}, Ldev/axmol/lib/AxmolEditBox;->getGravity()I

    move-result v0

    .line 242
    .local v0, "gravity":I
    iget v1, p0, Ldev/axmol/lib/AxmolEditBox;->mScaleX:F

    invoke-static {v1}, Ldev/axmol/lib/EditBoxHelper;->getPadding(F)I

    move-result v1

    .line 243
    .local v1, "padding":I
    const/4 v2, 0x0

    packed-switch p1, :pswitch_data_0

    .line 257
    div-int/lit8 v3, v1, 0x2

    invoke-virtual {p0, v1, v2, v2, v3}, Ldev/axmol/lib/AxmolEditBox;->setPadding(IIII)V

    .line 258
    and-int/lit8 v2, v0, -0x31

    and-int/lit8 v2, v2, -0x51

    or-int/lit8 v0, v2, 0x10

    goto :goto_0

    .line 254
    :pswitch_0
    and-int/lit8 v2, v0, -0x31

    or-int/lit8 v0, v2, 0x50

    .line 255
    goto :goto_0

    .line 249
    :pswitch_1
    div-int/lit8 v3, v1, 0x2

    invoke-virtual {p0, v1, v2, v2, v3}, Ldev/axmol/lib/AxmolEditBox;->setPadding(IIII)V

    .line 250
    and-int/lit8 v2, v0, -0x31

    and-int/lit8 v2, v2, -0x51

    or-int/lit8 v0, v2, 0x10

    .line 251
    goto :goto_0

    .line 245
    :pswitch_2
    mul-int/lit8 v3, v1, 0x3

    div-int/lit8 v3, v3, 0x4

    invoke-virtual {p0, v1, v3, v2, v2}, Ldev/axmol/lib/AxmolEditBox;->setPadding(IIII)V

    .line 246
    and-int/lit8 v2, v0, -0x51

    or-int/lit8 v0, v2, 0x30

    .line 247
    nop

    .line 262
    :goto_0
    invoke-virtual {p0, v0}, Ldev/axmol/lib/AxmolEditBox;->setGravity(I)V

    .line 263
    return-void

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method
