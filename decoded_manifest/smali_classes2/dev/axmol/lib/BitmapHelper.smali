.class public final Ldev/axmol/lib/BitmapHelper;
.super Ljava/lang/Object;
.source "BitmapHelper.java"


# static fields
.field private static final HORIZONTAL_ALIGN_CENTER:I = 0x3

.field private static final HORIZONTAL_ALIGN_LEFT:I = 0x1

.field private static final HORIZONTAL_ALIGN_RIGHT:I = 0x2

.field private static final VERTICAL_ALIGN_BOTTOM:I = 0x2

.field private static final VERTICAL_ALIGN_CENTER:I = 0x3

.field private static final VERTICAL_ALIGN_TOP:I = 0x1

.field private static sContext:Landroid/content/Context;


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 45
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static calculateShrinkTypeFace(Ljava/lang/String;IILandroid/text/Layout$Alignment;FLandroid/text/TextPaint;Z)Landroid/graphics/Typeface;
    .locals 15
    .param p0, "text"    # Ljava/lang/String;
    .param p1, "width"    # I
    .param p2, "height"    # I
    .param p3, "hAlignment"    # Landroid/text/Layout$Alignment;
    .param p4, "textSize"    # F
    .param p5, "paint"    # Landroid/text/TextPaint;
    .param p6, "enableWrap"    # Z

    .line 112
    move/from16 v3, p1

    move/from16 v8, p2

    move/from16 v9, p4

    move-object/from16 v2, p5

    if-eqz v3, :cond_8

    if-nez v8, :cond_0

    goto/16 :goto_3

    .line 115
    :cond_0
    add-int/lit8 v0, v3, 0x1

    int-to-float v0, v0

    .line 116
    .local v0, "actualWidth":F
    add-int/lit8 v1, v8, 0x1

    int-to-float v1, v1

    .line 117
    .local v1, "actualHeight":F
    const/high16 v10, 0x3f800000    # 1.0f

    add-float v4, v9, v10

    .line 119
    .local v4, "fontSize":F
    const/4 v11, 0x0

    if-nez p6, :cond_3

    .line 120
    :cond_1
    int-to-float v5, v3

    cmpl-float v5, v0, v5

    if-gtz v5, :cond_2

    int-to-float v5, v8

    cmpl-float v5, v1, v5

    if-lez v5, :cond_6

    .line 121
    :cond_2
    sub-float/2addr v4, v10

    .line 123
    invoke-static {p0, v2}, Landroid/text/StaticLayout;->getDesiredWidth(Ljava/lang/CharSequence;Landroid/text/TextPaint;)F

    move-result v5

    float-to-double v5, v5

    invoke-static {v5, v6}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v5

    double-to-int v5, v5

    int-to-float v0, v5

    .line 124
    float-to-int v5, v0

    invoke-virtual {v2}, Landroid/text/TextPaint;->getTypeface()Landroid/graphics/Typeface;

    move-result-object v6

    invoke-static {p0, v5, v4, v6}, Ldev/axmol/lib/BitmapHelper;->getTextHeight(Ljava/lang/String;IFLandroid/graphics/Typeface;)I

    move-result v5

    int-to-float v1, v5

    .line 126
    invoke-virtual {v2, v4}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 127
    cmpg-float v5, v4, v11

    if-gtz v5, :cond_1

    .line 128
    invoke-virtual {v2, v9}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 129
    goto :goto_2

    .line 119
    :cond_3
    move v12, v0

    move v13, v1

    .line 133
    .end local v0    # "actualWidth":F
    .end local v1    # "actualHeight":F
    .local v12, "actualWidth":F
    .local v13, "actualHeight":F
    :goto_0
    int-to-float v0, v8

    cmpl-float v0, v13, v0

    if-gtz v0, :cond_5

    int-to-float v0, v3

    cmpl-float v0, v12, v0

    if-lez v0, :cond_4

    goto :goto_1

    :cond_4
    move v0, v12

    move v1, v13

    goto :goto_2

    .line 134
    :cond_5
    :goto_1
    sub-float v14, v4, v10

    .line 136
    .end local v4    # "fontSize":F
    .local v14, "fontSize":F
    new-instance v0, Landroid/text/StaticLayout;

    const/4 v6, 0x0

    const/4 v7, 0x0

    const/high16 v5, 0x3f800000    # 1.0f

    move-object v1, p0

    move-object/from16 v4, p3

    invoke-direct/range {v0 .. v7}, Landroid/text/StaticLayout;-><init>(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZ)V

    .line 137
    .local v0, "layout":Landroid/text/Layout;
    invoke-virtual {v0}, Landroid/text/Layout;->getWidth()I

    move-result v1

    int-to-float v12, v1

    .line 138
    invoke-virtual {v0}, Landroid/text/Layout;->getLineCount()I

    move-result v1

    invoke-virtual {v0, v1}, Landroid/text/Layout;->getLineTop(I)I

    move-result v1

    int-to-float v13, v1

    .line 140
    invoke-virtual {v2, v14}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 142
    cmpg-float v1, v14, v11

    if-gtz v1, :cond_7

    .line 143
    invoke-virtual {v2, v9}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 144
    move v0, v12

    move v1, v13

    move v4, v14

    .line 149
    .end local v12    # "actualWidth":F
    .end local v13    # "actualHeight":F
    .end local v14    # "fontSize":F
    .local v0, "actualWidth":F
    .restart local v1    # "actualHeight":F
    .restart local v4    # "fontSize":F
    :cond_6
    :goto_2
    invoke-virtual {v2}, Landroid/text/TextPaint;->getTypeface()Landroid/graphics/Typeface;

    move-result-object v3

    return-object v3

    .line 146
    .end local v0    # "actualWidth":F
    .end local v1    # "actualHeight":F
    .end local v4    # "fontSize":F
    .restart local v12    # "actualWidth":F
    .restart local v13    # "actualHeight":F
    .restart local v14    # "fontSize":F
    :cond_7
    move/from16 v3, p1

    move v4, v14

    goto :goto_0

    .line 113
    .end local v12    # "actualWidth":F
    .end local v13    # "actualHeight":F
    .end local v14    # "fontSize":F
    :cond_8
    :goto_3
    invoke-virtual {v2}, Landroid/text/TextPaint;->getTypeface()Landroid/graphics/Typeface;

    move-result-object v0

    return-object v0
.end method

.method public static createTextBitmapShadowStroke([BLjava/lang/String;IIIIIIIIZFFFFZIIIIFZI)Z
    .locals 22
    .param p0, "bytes"    # [B
    .param p1, "fontName"    # Ljava/lang/String;
    .param p2, "fontSize"    # I
    .param p3, "fontTintR"    # I
    .param p4, "fontTintG"    # I
    .param p5, "fontTintB"    # I
    .param p6, "fontTintA"    # I
    .param p7, "alignment"    # I
    .param p8, "width"    # I
    .param p9, "height"    # I
    .param p10, "shadow"    # Z
    .param p11, "shadowDX"    # F
    .param p12, "shadowDY"    # F
    .param p13, "shadowBlur"    # F
    .param p14, "shadowOpacity"    # F
    .param p15, "stroke"    # Z
    .param p16, "strokeR"    # I
    .param p17, "strokeG"    # I
    .param p18, "strokeB"    # I
    .param p19, "strokeA"    # I
    .param p20, "strokeSize"    # F
    .param p21, "enableWrap"    # Z
    .param p22, "overflow"    # I

    .line 158
    move-object/from16 v0, p0

    move/from16 v8, p22

    const/4 v9, 0x0

    if-eqz v0, :cond_c

    array-length v1, v0

    if-nez v1, :cond_0

    move/from16 v1, p3

    move/from16 v2, p4

    move/from16 v3, p5

    move/from16 v4, p6

    goto/16 :goto_a

    .line 161
    :cond_0
    new-instance v1, Ljava/lang/String;

    invoke-direct {v1, v0}, Ljava/lang/String;-><init>([B)V

    move-object v11, v1

    .line 164
    .local v11, "string":Ljava/lang/String;
    sget-object v1, Landroid/text/Layout$Alignment;->ALIGN_NORMAL:Landroid/text/Layout$Alignment;

    .line 165
    .local v1, "hAlignment":Landroid/text/Layout$Alignment;
    and-int/lit8 v2, p7, 0xf

    .line 166
    .local v2, "horizontalAlignment":I
    packed-switch v2, :pswitch_data_0

    goto :goto_0

    .line 168
    :pswitch_0
    sget-object v1, Landroid/text/Layout$Alignment;->ALIGN_CENTER:Landroid/text/Layout$Alignment;

    .line 169
    move-object v14, v1

    goto :goto_1

    .line 171
    :pswitch_1
    sget-object v1, Landroid/text/Layout$Alignment;->ALIGN_OPPOSITE:Landroid/text/Layout$Alignment;

    .line 172
    move-object v14, v1

    goto :goto_1

    .line 174
    :pswitch_2
    nop

    .line 179
    :goto_0
    move-object v14, v1

    .end local v1    # "hAlignment":Landroid/text/Layout$Alignment;
    .local v14, "hAlignment":Landroid/text/Layout$Alignment;
    :goto_1
    invoke-static/range {p1 .. p2}, Ldev/axmol/lib/BitmapHelper;->newPaint(Ljava/lang/String;I)Landroid/text/TextPaint;

    move-result-object v12

    .line 181
    .local v12, "paint":Landroid/text/TextPaint;
    if-eqz p15, :cond_1

    .line 182
    sget-object v1, Landroid/graphics/Paint$Style;->STROKE:Landroid/graphics/Paint$Style;

    invoke-virtual {v12, v1}, Landroid/text/TextPaint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 183
    move/from16 v1, p20

    invoke-virtual {v12, v1}, Landroid/text/TextPaint;->setStrokeWidth(F)V

    goto :goto_2

    .line 181
    :cond_1
    move/from16 v1, p20

    .line 186
    :goto_2
    move/from16 v3, p8

    .line 188
    .local v3, "maxWidth":I
    if-gtz v3, :cond_2

    .line 189
    invoke-static {v11, v12}, Landroid/text/StaticLayout;->getDesiredWidth(Ljava/lang/CharSequence;Landroid/text/TextPaint;)F

    move-result v4

    float-to-double v4, v4

    invoke-static {v4, v5}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v4

    double-to-int v3, v4

    move/from16 v18, v3

    goto :goto_3

    .line 188
    :cond_2
    move/from16 v18, v3

    .line 192
    .end local v3    # "maxWidth":I
    .local v18, "maxWidth":I
    :goto_3
    const/16 v19, 0x0

    .line 193
    .local v19, "layout":Landroid/text/Layout;
    const/16 v20, 0x0

    .line 194
    .local v20, "layoutWidth":I
    const/16 v21, 0x0

    .line 197
    .local v21, "layoutHeight":I
    const/4 v3, 0x1

    const/4 v4, 0x2

    if-ne v8, v3, :cond_3

    if-nez p21, :cond_3

    .line 198
    invoke-static {v11, v12}, Landroid/text/StaticLayout;->getDesiredWidth(Ljava/lang/CharSequence;Landroid/text/TextPaint;)F

    move-result v5

    float-to-double v5, v5

    invoke-static {v5, v6}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v5

    double-to-int v13, v5

    .line 199
    .local v13, "widthBoundary":I
    new-instance v10, Landroid/text/StaticLayout;

    const/16 v16, 0x0

    const/16 v17, 0x0

    const/high16 v15, 0x3f800000    # 1.0f

    invoke-direct/range {v10 .. v17}, Landroid/text/StaticLayout;-><init>(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZ)V

    .line 200
    .end local v13    # "widthBoundary":I
    .end local v19    # "layout":Landroid/text/Layout;
    .local v10, "layout":Landroid/text/Layout;
    move v1, v2

    move/from16 v13, v18

    move/from16 v2, p8

    goto :goto_5

    .line 201
    .end local v10    # "layout":Landroid/text/Layout;
    .restart local v19    # "layout":Landroid/text/Layout;
    :cond_3
    if-ne v8, v4, :cond_4

    .line 202
    move/from16 v10, p2

    int-to-float v5, v10

    move/from16 v3, p9

    move/from16 v7, p21

    move-object v1, v11

    move-object v6, v12

    move-object v4, v14

    const/4 v12, 0x1

    const/4 v13, 0x2

    move v11, v2

    move/from16 v2, p8

    .end local v2    # "horizontalAlignment":I
    .end local v12    # "paint":Landroid/text/TextPaint;
    .end local v14    # "hAlignment":Landroid/text/Layout$Alignment;
    .local v1, "string":Ljava/lang/String;
    .local v4, "hAlignment":Landroid/text/Layout$Alignment;
    .local v6, "paint":Landroid/text/TextPaint;
    .local v11, "horizontalAlignment":I
    invoke-static/range {v1 .. v7}, Ldev/axmol/lib/BitmapHelper;->calculateShrinkTypeFace(Ljava/lang/String;IILandroid/text/Layout$Alignment;FLandroid/text/TextPaint;Z)Landroid/graphics/Typeface;

    .end local v4    # "hAlignment":Landroid/text/Layout$Alignment;
    .restart local v14    # "hAlignment":Landroid/text/Layout$Alignment;
    goto :goto_4

    .line 201
    .end local v1    # "string":Ljava/lang/String;
    .end local v6    # "paint":Landroid/text/TextPaint;
    .restart local v2    # "horizontalAlignment":I
    .local v11, "string":Ljava/lang/String;
    .restart local v12    # "paint":Landroid/text/TextPaint;
    :cond_4
    move/from16 v10, p2

    move-object v1, v11

    move-object v6, v12

    const/4 v12, 0x1

    const/4 v13, 0x2

    move v11, v2

    move/from16 v2, p8

    .line 204
    .end local v2    # "horizontalAlignment":I
    .end local v12    # "paint":Landroid/text/TextPaint;
    .restart local v1    # "string":Ljava/lang/String;
    .restart local v6    # "paint":Landroid/text/TextPaint;
    .local v11, "horizontalAlignment":I
    :goto_4
    new-instance v10, Landroid/text/StaticLayout;

    const/16 v16, 0x0

    const/16 v17, 0x0

    const/high16 v15, 0x3f800000    # 1.0f

    move v3, v11

    move-object v11, v1

    move v1, v3

    move-object v12, v6

    move/from16 v13, v18

    const/4 v3, 0x1

    const/4 v4, 0x2

    .end local v6    # "paint":Landroid/text/TextPaint;
    .end local v18    # "maxWidth":I
    .local v1, "horizontalAlignment":I
    .local v11, "string":Ljava/lang/String;
    .restart local v12    # "paint":Landroid/text/TextPaint;
    .local v13, "maxWidth":I
    invoke-direct/range {v10 .. v17}, Landroid/text/StaticLayout;-><init>(Ljava/lang/CharSequence;Landroid/text/TextPaint;ILandroid/text/Layout$Alignment;FFZ)V

    .line 207
    .end local v19    # "layout":Landroid/text/Layout;
    .restart local v10    # "layout":Landroid/text/Layout;
    :goto_5
    invoke-virtual {v10}, Landroid/text/Layout;->getWidth()I

    move-result v5

    .line 208
    .end local v20    # "layoutWidth":I
    .local v5, "layoutWidth":I
    invoke-virtual {v10}, Landroid/text/Layout;->getLineCount()I

    move-result v6

    invoke-virtual {v10, v6}, Landroid/text/Layout;->getLineTop(I)I

    move-result v6

    .line 210
    .end local v21    # "layoutHeight":I
    .local v6, "layoutHeight":I
    invoke-static {v5, v2}, Ljava/lang/Math;->max(II)I

    move-result v7

    .line 211
    .local v7, "bitmapWidth":I
    move v15, v6

    .line 212
    .local v15, "bitmapHeight":I
    if-lez p9, :cond_5

    .line 213
    move/from16 v15, p9

    .line 216
    :cond_5
    if-ne v8, v3, :cond_6

    if-nez p21, :cond_6

    .line 217
    if-lez v2, :cond_6

    .line 218
    move/from16 v7, p8

    .line 222
    :cond_6
    if-eqz v7, :cond_b

    if-nez v15, :cond_7

    move/from16 v2, p4

    move/from16 v3, p5

    move/from16 v4, p6

    move/from16 v18, v1

    move/from16 v1, p3

    goto/16 :goto_9

    .line 226
    :cond_7
    const/4 v9, 0x0

    .line 227
    .local v9, "offsetX":I
    const/16 v16, 0x1

    const/4 v3, 0x3

    if-ne v1, v3, :cond_8

    .line 228
    sub-int v3, v7, v5

    div-int/lit8 v9, v3, 0x2

    goto :goto_6

    .line 230
    :cond_8
    if-ne v1, v4, :cond_9

    .line 231
    sub-int v9, v7, v5

    .line 234
    :cond_9
    :goto_6
    const/4 v3, 0x0

    .line 235
    .local v3, "offsetY":I
    shr-int/lit8 v17, p7, 0x4

    and-int/lit8 v17, v17, 0xf

    .line 236
    .local v17, "verticalAlignment":I
    packed-switch v17, :pswitch_data_1

    goto :goto_7

    .line 239
    :pswitch_3
    sub-int v18, v15, v6

    div-int/lit8 v3, v18, 0x2

    .line 240
    goto :goto_7

    .line 242
    :pswitch_4
    sub-int v3, v15, v6

    .line 248
    :goto_7
    sget-object v4, Landroid/graphics/Bitmap$Config;->ARGB_8888:Landroid/graphics/Bitmap$Config;

    invoke-static {v7, v15, v4}, Landroid/graphics/Bitmap;->createBitmap(IILandroid/graphics/Bitmap$Config;)Landroid/graphics/Bitmap;

    move-result-object v4

    .line 249
    .local v4, "bitmap":Landroid/graphics/Bitmap;
    new-instance v0, Landroid/graphics/Canvas;

    invoke-direct {v0, v4}, Landroid/graphics/Canvas;-><init>(Landroid/graphics/Bitmap;)V

    .line 250
    .local v0, "canvas":Landroid/graphics/Canvas;
    move/from16 v18, v1

    .end local v1    # "horizontalAlignment":I
    .local v18, "horizontalAlignment":I
    int-to-float v1, v9

    int-to-float v2, v3

    invoke-virtual {v0, v1, v2}, Landroid/graphics/Canvas;->translate(FF)V

    .line 251
    if-eqz p15, :cond_a

    .line 253
    move/from16 v1, p16

    move/from16 v2, p17

    move/from16 v19, v3

    move-object/from16 v20, v4

    move/from16 v3, p18

    move/from16 v4, p19

    .end local v3    # "offsetY":I
    .end local v4    # "bitmap":Landroid/graphics/Bitmap;
    .local v19, "offsetY":I
    .local v20, "bitmap":Landroid/graphics/Bitmap;
    invoke-virtual {v12, v4, v1, v2, v3}, Landroid/text/TextPaint;->setARGB(IIII)V

    .line 254
    invoke-virtual {v10, v0}, Landroid/text/Layout;->draw(Landroid/graphics/Canvas;)V

    goto :goto_8

    .line 251
    .end local v19    # "offsetY":I
    .end local v20    # "bitmap":Landroid/graphics/Bitmap;
    .restart local v3    # "offsetY":I
    .restart local v4    # "bitmap":Landroid/graphics/Bitmap;
    :cond_a
    move/from16 v1, p16

    move/from16 v2, p17

    move/from16 v19, v3

    move-object/from16 v20, v4

    move/from16 v3, p18

    move/from16 v4, p19

    .line 256
    .end local v3    # "offsetY":I
    .end local v4    # "bitmap":Landroid/graphics/Bitmap;
    .restart local v19    # "offsetY":I
    .restart local v20    # "bitmap":Landroid/graphics/Bitmap;
    :goto_8
    sget-object v1, Landroid/graphics/Paint$Style;->FILL:Landroid/graphics/Paint$Style;

    invoke-virtual {v12, v1}, Landroid/text/TextPaint;->setStyle(Landroid/graphics/Paint$Style;)V

    .line 257
    move/from16 v1, p3

    move/from16 v2, p4

    move/from16 v3, p5

    move/from16 v4, p6

    invoke-virtual {v12, v4, v1, v2, v3}, Landroid/text/TextPaint;->setARGB(IIII)V

    .line 258
    invoke-virtual {v10, v0}, Landroid/text/Layout;->draw(Landroid/graphics/Canvas;)V

    .line 260
    invoke-static/range {v20 .. v20}, Ldev/axmol/lib/BitmapHelper;->initNativeObject(Landroid/graphics/Bitmap;)V

    .line 261
    return v16

    .line 222
    .end local v0    # "canvas":Landroid/graphics/Canvas;
    .end local v9    # "offsetX":I
    .end local v17    # "verticalAlignment":I
    .end local v18    # "horizontalAlignment":I
    .end local v19    # "offsetY":I
    .end local v20    # "bitmap":Landroid/graphics/Bitmap;
    .restart local v1    # "horizontalAlignment":I
    :cond_b
    move/from16 v2, p4

    move/from16 v3, p5

    move/from16 v4, p6

    move/from16 v18, v1

    move/from16 v1, p3

    .line 223
    .end local v1    # "horizontalAlignment":I
    .restart local v18    # "horizontalAlignment":I
    :goto_9
    return v9

    .line 158
    .end local v5    # "layoutWidth":I
    .end local v6    # "layoutHeight":I
    .end local v7    # "bitmapWidth":I
    .end local v10    # "layout":Landroid/text/Layout;
    .end local v11    # "string":Ljava/lang/String;
    .end local v12    # "paint":Landroid/text/TextPaint;
    .end local v13    # "maxWidth":I
    .end local v14    # "hAlignment":Landroid/text/Layout$Alignment;
    .end local v15    # "bitmapHeight":I
    .end local v18    # "horizontalAlignment":I
    :cond_c
    move/from16 v1, p3

    move/from16 v2, p4

    move/from16 v3, p5

    move/from16 v4, p6

    .line 159
    :goto_a
    return v9

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch

    :pswitch_data_1
    .packed-switch 0x2
        :pswitch_4
        :pswitch_3
    .end packed-switch
.end method

.method public static getFontSizeAccordingHeight(I)I
    .locals 7
    .param p0, "height"    # I

    .line 313
    new-instance v0, Landroid/text/TextPaint;

    invoke-direct {v0}, Landroid/text/TextPaint;-><init>()V

    .line 314
    .local v0, "paint":Landroid/text/TextPaint;
    new-instance v1, Landroid/graphics/Rect;

    invoke-direct {v1}, Landroid/graphics/Rect;-><init>()V

    .line 316
    .local v1, "bounds":Landroid/graphics/Rect;
    sget-object v2, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    invoke-virtual {v0, v2}, Landroid/text/TextPaint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 317
    const/4 v2, 0x1

    .line 318
    .local v2, "text_size":I
    const/4 v3, 0x0

    .line 320
    .local v3, "found_desired_size":Z
    :goto_0
    if-nez v3, :cond_1

    .line 321
    int-to-float v4, v2

    invoke-virtual {v0, v4}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 322
    const-string v4, "SghMNy"

    .line 323
    .local v4, "text":Ljava/lang/String;
    const/4 v5, 0x0

    invoke-virtual {v4}, Ljava/lang/String;->length()I

    move-result v6

    invoke-virtual {v0, v4, v5, v6, v1}, Landroid/text/TextPaint;->getTextBounds(Ljava/lang/String;IILandroid/graphics/Rect;)V

    .line 325
    add-int/lit8 v2, v2, 0x1

    .line 327
    invoke-virtual {v1}, Landroid/graphics/Rect;->height()I

    move-result v5

    sub-int v5, p0, v5

    const/4 v6, 0x2

    if-gt v5, v6, :cond_0

    .line 328
    const/4 v3, 0x1

    .line 330
    .end local v4    # "text":Ljava/lang/String;
    :cond_0
    goto :goto_0

    .line 331
    :cond_1
    return v2
.end method

.method private static getPixels(Landroid/graphics/Bitmap;)[B
    .locals 3
    .param p0, "bitmap"    # Landroid/graphics/Bitmap;

    .line 300
    if-eqz p0, :cond_0

    .line 301
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v0

    .line 302
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v1

    mul-int v0, v0, v1

    mul-int/lit8 v0, v0, 0x4

    new-array v0, v0, [B

    .line 303
    .local v0, "pixels":[B
    invoke-static {v0}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object v1

    .line 304
    .local v1, "buf":Ljava/nio/ByteBuffer;
    invoke-static {}, Ljava/nio/ByteOrder;->nativeOrder()Ljava/nio/ByteOrder;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    .line 305
    invoke-virtual {p0, v1}, Landroid/graphics/Bitmap;->copyPixelsToBuffer(Ljava/nio/Buffer;)V

    .line 306
    return-object v0

    .line 309
    .end local v0    # "pixels":[B
    .end local v1    # "buf":Ljava/nio/ByteBuffer;
    :cond_0
    const/4 v0, 0x0

    return-object v0
.end method

.method private static getStringWithEllipsis(Ljava/lang/String;FF)Ljava/lang/String;
    .locals 2
    .param p0, "string"    # Ljava/lang/String;
    .param p1, "width"    # F
    .param p2, "fontSize"    # F

    .line 336
    invoke-static {p0}, Landroid/text/TextUtils;->isEmpty(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 337
    const-string v0, ""

    return-object v0

    .line 340
    :cond_0
    new-instance v0, Landroid/text/TextPaint;

    invoke-direct {v0}, Landroid/text/TextPaint;-><init>()V

    .line 341
    .local v0, "paint":Landroid/text/TextPaint;
    sget-object v1, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    invoke-virtual {v0, v1}, Landroid/text/TextPaint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 342
    invoke-virtual {v0, p2}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 344
    sget-object v1, Landroid/text/TextUtils$TruncateAt;->END:Landroid/text/TextUtils$TruncateAt;

    invoke-static {p0, v0, p1, v1}, Landroid/text/TextUtils;->ellipsize(Ljava/lang/CharSequence;Landroid/text/TextPaint;FLandroid/text/TextUtils$TruncateAt;)Ljava/lang/CharSequence;

    move-result-object v1

    .line 345
    invoke-interface {v1}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object v1

    .line 344
    return-object v1
.end method

.method public static getTextHeight(Ljava/lang/String;IFLandroid/graphics/Typeface;)I
    .locals 9
    .param p0, "text"    # Ljava/lang/String;
    .param p1, "maxWidth"    # I
    .param p2, "textSize"    # F
    .param p3, "typeface"    # Landroid/graphics/Typeface;

    .line 85
    new-instance v0, Landroid/text/TextPaint;

    const/16 v1, 0x81

    invoke-direct {v0, v1}, Landroid/text/TextPaint;-><init>(I)V

    move-object v2, v0

    .line 86
    .local v2, "paint":Landroid/text/TextPaint;
    invoke-virtual {v2, p2}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 87
    invoke-virtual {v2, p3}, Landroid/text/TextPaint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 89
    const/4 v0, 0x0

    .line 91
    .local v0, "lineCount":I
    const/4 v1, 0x0

    .line 92
    .local v1, "index":I
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v5

    move v4, v1

    .line 94
    .end local v1    # "index":I
    .local v4, "index":I
    .local v5, "length":I
    :goto_0
    if-ge v4, v5, :cond_1

    .line 95
    int-to-float v7, p1

    const/4 v8, 0x0

    const/4 v6, 0x1

    move-object v3, p0

    .end local p0    # "text":Ljava/lang/String;
    .local v3, "text":Ljava/lang/String;
    invoke-virtual/range {v2 .. v8}, Landroid/text/TextPaint;->breakText(Ljava/lang/CharSequence;IIZF[F)I

    move-result p0

    .line 96
    .local p0, "charsToAdvance":I
    if-nez p0, :cond_0

    .line 97
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 100
    :cond_0
    add-int/2addr v4, p0

    .line 101
    add-int/lit8 v0, v0, 0x1

    .line 103
    .end local p0    # "charsToAdvance":I
    :goto_1
    move-object p0, v3

    goto :goto_0

    .line 105
    .end local v3    # "text":Ljava/lang/String;
    .local p0, "text":Ljava/lang/String;
    :cond_1
    move-object v3, p0

    .end local p0    # "text":Ljava/lang/String;
    .restart local v3    # "text":Ljava/lang/String;
    invoke-virtual {v2}, Landroid/text/TextPaint;->ascent()F

    move-result p0

    invoke-static {p0}, Ljava/lang/Math;->abs(F)F

    move-result p0

    invoke-virtual {v2}, Landroid/text/TextPaint;->descent()F

    move-result v1

    invoke-static {v1}, Ljava/lang/Math;->abs(F)F

    move-result v1

    add-float/2addr p0, v1

    .line 107
    .local p0, "actualHeight":F
    int-to-float v1, v0

    mul-float v1, v1, p0

    float-to-double v6, v1

    invoke-static {v6, v7}, Ljava/lang/Math;->floor(D)D

    move-result-wide v6

    double-to-int v1, v6

    return v1
.end method

.method private static initNativeObject(Landroid/graphics/Bitmap;)V
    .locals 3
    .param p0, "bitmap"    # Landroid/graphics/Bitmap;

    .line 290
    invoke-static {p0}, Ldev/axmol/lib/BitmapHelper;->getPixels(Landroid/graphics/Bitmap;)[B

    move-result-object v0

    .line 291
    .local v0, "pixels":[B
    if-nez v0, :cond_0

    .line 292
    return-void

    .line 295
    :cond_0
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getWidth()I

    move-result v1

    .line 296
    invoke-virtual {p0}, Landroid/graphics/Bitmap;->getHeight()I

    move-result v2

    .line 295
    invoke-static {v1, v2, v0}, Ldev/axmol/lib/BitmapHelper;->nativeInitBitmapDC(II[B)V

    .line 297
    return-void
.end method

.method private static native nativeInitBitmapDC(II[B)V
.end method

.method private static newPaint(Ljava/lang/String;I)Landroid/text/TextPaint;
    .locals 5
    .param p0, "fontName"    # Ljava/lang/String;
    .param p1, "fontSize"    # I

    .line 265
    new-instance v0, Landroid/text/TextPaint;

    invoke-direct {v0}, Landroid/text/TextPaint;-><init>()V

    .line 266
    .local v0, "paint":Landroid/text/TextPaint;
    int-to-float v1, p1

    invoke-virtual {v0, v1}, Landroid/text/TextPaint;->setTextSize(F)V

    .line 267
    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/text/TextPaint;->setAntiAlias(Z)V

    .line 270
    const-string v1, ".ttf"

    invoke-virtual {p0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    const/4 v2, 0x0

    if-eqz v1, :cond_0

    .line 272
    :try_start_0
    sget-object v1, Ldev/axmol/lib/BitmapHelper;->sContext:Landroid/content/Context;

    invoke-static {v1, p0}, Ldev/axmol/lib/TypefaceHelper;->get(Landroid/content/Context;Ljava/lang/String;)Landroid/graphics/Typeface;

    move-result-object v1

    .line 274
    .local v1, "typeFace":Landroid/graphics/Typeface;
    invoke-virtual {v0, v1}, Landroid/text/TextPaint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 281
    nop

    .end local v1    # "typeFace":Landroid/graphics/Typeface;
    goto :goto_0

    .line 275
    :catch_0
    move-exception v1

    .line 276
    .local v1, "e":Ljava/lang/Exception;
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "error to create ttf type face: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "BitmapHelper"

    invoke-static {v4, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 280
    invoke-static {p0, v2}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/text/TextPaint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 281
    .end local v1    # "e":Ljava/lang/Exception;
    goto :goto_0

    .line 283
    :cond_0
    invoke-static {p0, v2}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/text/TextPaint;->setTypeface(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;

    .line 286
    :goto_0
    return-object v0
.end method

.method public static setContext(Landroid/content/Context;)V
    .locals 0
    .param p0, "context"    # Landroid/content/Context;

    .line 69
    sput-object p0, Ldev/axmol/lib/BitmapHelper;->sContext:Landroid/content/Context;

    .line 70
    return-void
.end method
