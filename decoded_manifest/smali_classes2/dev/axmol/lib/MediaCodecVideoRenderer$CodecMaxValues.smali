.class public final Ldev/axmol/lib/MediaCodecVideoRenderer$CodecMaxValues;
.super Ljava/lang/Object;
.source "MediaCodecVideoRenderer.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ldev/axmol/lib/MediaCodecVideoRenderer;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1c
    name = "CodecMaxValues"
.end annotation


# instance fields
.field public final height:I

.field public final inputSize:I

.field public final width:I


# direct methods
.method public constructor <init>(III)V
    .locals 0
    .param p1, "width"    # I
    .param p2, "height"    # I
    .param p3, "inputSize"    # I

    .line 1717
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 1718
    iput p1, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$CodecMaxValues;->width:I

    .line 1719
    iput p2, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$CodecMaxValues;->height:I

    .line 1720
    iput p3, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$CodecMaxValues;->inputSize:I

    .line 1721
    return-void
.end method
