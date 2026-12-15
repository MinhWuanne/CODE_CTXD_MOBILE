.class final Ldev/axmol/lib/MediaCodecVideoRenderer$Api26;
.super Ljava/lang/Object;
.source "MediaCodecVideoRenderer.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ldev/axmol/lib/MediaCodecVideoRenderer;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Api26"
.end annotation


# direct methods
.method private constructor <init>()V
    .locals 0

    .line 562
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static doesDisplaySupportDolbyVision(Landroid/content/Context;)Z
    .locals 8
    .param p0, "context"    # Landroid/content/Context;

    .line 565
    const/4 v0, 0x0

    .line 566
    .local v0, "supportsDolbyVision":Z
    nop

    .line 567
    const-string v1, "display"

    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/hardware/display/DisplayManager;

    .line 569
    .local v1, "displayManager":Landroid/hardware/display/DisplayManager;
    const/4 v2, 0x0

    if-eqz v1, :cond_0

    invoke-virtual {v1, v2}, Landroid/hardware/display/DisplayManager;->getDisplay(I)Landroid/view/Display;

    move-result-object v3

    goto :goto_0

    :cond_0
    const/4 v3, 0x0

    .line 570
    .local v3, "display":Landroid/view/Display;
    :goto_0
    if-eqz v3, :cond_3

    invoke-virtual {v3}, Landroid/view/Display;->isHdr()Z

    move-result v4

    if-eqz v4, :cond_3

    .line 572
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v5, 0x22

    if-lt v4, v5, :cond_1

    .line 573
    invoke-virtual {v3}, Landroid/view/Display;->getMode()Landroid/view/Display$Mode;

    move-result-object v4

    invoke-virtual {v4}, Landroid/view/Display$Mode;->getSupportedHdrTypes()[I

    move-result-object v4

    .local v4, "supportedHdrTypes":[I
    goto :goto_1

    .line 576
    .end local v4    # "supportedHdrTypes":[I
    :cond_1
    invoke-virtual {v3}, Landroid/view/Display;->getHdrCapabilities()Landroid/view/Display$HdrCapabilities;

    move-result-object v4

    invoke-virtual {v4}, Landroid/view/Display$HdrCapabilities;->getSupportedHdrTypes()[I

    move-result-object v4

    .line 579
    .restart local v4    # "supportedHdrTypes":[I
    :goto_1
    array-length v5, v4

    :goto_2
    if-ge v2, v5, :cond_3

    aget v6, v4, v2

    .line 580
    .local v6, "hdrType":I
    const/4 v7, 0x1

    if-ne v6, v7, :cond_2

    .line 581
    const/4 v0, 0x1

    .line 582
    goto :goto_3

    .line 579
    .end local v6    # "hdrType":I
    :cond_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 586
    .end local v4    # "supportedHdrTypes":[I
    :cond_3
    :goto_3
    return v0
.end method
