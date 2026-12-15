.class Ldev/axmol/lib/EditBoxHelper$3;
.super Ljava/lang/Object;
.source "EditBoxHelper.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/EditBoxHelper;->setFont(ILjava/lang/String;F)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$fontName:Ljava/lang/String;

.field final synthetic val$fontSize:F

.field final synthetic val$index:I


# direct methods
.method constructor <init>(ILjava/lang/String;F)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 238
    iput p1, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$index:I

    iput-object p2, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontName:Ljava/lang/String;

    iput p3, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontSize:F

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 241
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmEditBoxArray()Landroid/util/SparseArray;

    move-result-object v0

    iget v1, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$index:I

    invoke-virtual {v0, v1}, Landroid/util/SparseArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ldev/axmol/lib/AxmolEditBox;

    .line 242
    .local v0, "editBox":Ldev/axmol/lib/AxmolEditBox;
    if-eqz v0, :cond_3

    .line 244
    iget-object v1, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontName:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    const/4 v2, 0x0

    if-nez v1, :cond_1

    .line 245
    iget-object v1, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontName:Ljava/lang/String;

    const-string v3, ".ttf"

    invoke-virtual {v1, v3}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    .line 247
    :try_start_0
    invoke-static {}, Ldev/axmol/lib/EditBoxHelper;->-$$Nest$sfgetmActivity()Ldev/axmol/lib/AxmolActivity;

    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v1

    iget-object v3, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontName:Ljava/lang/String;

    invoke-static {v1, v3}, Ldev/axmol/lib/TypefaceHelper;->get(Landroid/content/Context;Ljava/lang/String;)Landroid/graphics/Typeface;

    move-result-object v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .local v1, "tf":Landroid/graphics/Typeface;
    goto :goto_0

    .line 248
    .end local v1    # "tf":Landroid/graphics/Typeface;
    :catch_0
    move-exception v1

    .line 249
    .local v1, "e":Ljava/lang/Exception;
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "error to create ttf type face: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontName:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "EditBoxHelper"

    invoke-static {v4, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 252
    iget-object v3, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontName:Ljava/lang/String;

    invoke-static {v3, v2}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v1

    .line 253
    .local v1, "tf":Landroid/graphics/Typeface;
    :goto_0
    goto :goto_1

    .line 255
    .end local v1    # "tf":Landroid/graphics/Typeface;
    :cond_0
    iget-object v1, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontName:Ljava/lang/String;

    invoke-static {v1, v2}, Landroid/graphics/Typeface;->create(Ljava/lang/String;I)Landroid/graphics/Typeface;

    move-result-object v1

    .restart local v1    # "tf":Landroid/graphics/Typeface;
    goto :goto_1

    .line 259
    .end local v1    # "tf":Landroid/graphics/Typeface;
    :cond_1
    sget-object v1, Landroid/graphics/Typeface;->DEFAULT:Landroid/graphics/Typeface;

    .line 262
    .restart local v1    # "tf":Landroid/graphics/Typeface;
    :goto_1
    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontSize:F

    const/4 v4, 0x0

    cmpl-float v3, v3, v4

    if-ltz v3, :cond_2

    .line 263
    iget v3, p0, Ldev/axmol/lib/EditBoxHelper$3;->val$fontSize:F

    invoke-virtual {v0, v2, v3}, Ldev/axmol/lib/AxmolEditBox;->setTextSize(IF)V

    .line 266
    :cond_2
    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolEditBox;->setTypeface(Landroid/graphics/Typeface;)V

    .line 268
    .end local v1    # "tf":Landroid/graphics/Typeface;
    :cond_3
    return-void
.end method
