.class final Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;
.super Ljava/lang/Object;
.source "MediaCodecVideoRenderer.java"

# interfaces
.implements Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter$OnFrameRenderedListener;
.implements Landroid/os/Handler$Callback;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ldev/axmol/lib/MediaCodecVideoRenderer;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x12
    name = "OnFrameRenderedListenerV23"
.end annotation


# static fields
.field private static final HANDLE_FRAME_RENDERED:I


# instance fields
.field private final handler:Landroid/os/Handler;

.field final synthetic this$0:Ldev/axmol/lib/MediaCodecVideoRenderer;


# direct methods
.method public constructor <init>(Ldev/axmol/lib/MediaCodecVideoRenderer;Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;)V
    .locals 0
    .param p2, "codec"    # Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x1010,
            0x0
        }
        names = {
            null,
            null
        }
    .end annotation

    .line 1960
    iput-object p1, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->this$0:Ldev/axmol/lib/MediaCodecVideoRenderer;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 1961
    invoke-static {p0}, Landroidx/media3/common/util/Util;->createHandlerForCurrentLooper(Landroid/os/Handler$Callback;)Landroid/os/Handler;

    move-result-object p1

    iput-object p1, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->handler:Landroid/os/Handler;

    .line 1962
    iget-object p1, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->handler:Landroid/os/Handler;

    invoke-interface {p2, p0, p1}, Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;->setOnFrameRenderedListener(Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter$OnFrameRenderedListener;Landroid/os/Handler;)V

    .line 1963
    return-void
.end method

.method private handleFrameRendered(J)V
    .locals 3
    .param p1, "presentationTimeUs"    # J

    .line 1999
    iget-object v0, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->this$0:Ldev/axmol/lib/MediaCodecVideoRenderer;

    iget-object v0, v0, Ldev/axmol/lib/MediaCodecVideoRenderer;->tunnelingOnFrameRenderedListener:Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;

    if-ne p0, v0, :cond_2

    iget-object v0, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->this$0:Ldev/axmol/lib/MediaCodecVideoRenderer;

    invoke-static {v0}, Ldev/axmol/lib/MediaCodecVideoRenderer;->access$000(Ldev/axmol/lib/MediaCodecVideoRenderer;)Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;

    move-result-object v0

    if-nez v0, :cond_0

    goto :goto_1

    .line 2003
    :cond_0
    const-wide v0, 0x7fffffffffffffffL

    cmp-long v2, p1, v0

    .line 2007
    iget-object v0, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->this$0:Ldev/axmol/lib/MediaCodecVideoRenderer;

    .line 2003
    if-nez v2, :cond_1

    .line 2004
    invoke-static {v0}, Ldev/axmol/lib/MediaCodecVideoRenderer;->-$$Nest$monProcessedTunneledEndOfStream(Ldev/axmol/lib/MediaCodecVideoRenderer;)V

    goto :goto_0

    .line 2007
    :cond_1
    :try_start_0
    invoke-virtual {v0, p1, p2}, Ldev/axmol/lib/MediaCodecVideoRenderer;->onProcessedTunneledBuffer(J)V
    :try_end_0
    .catch Landroidx/media3/exoplayer/ExoPlaybackException; {:try_start_0 .. :try_end_0} :catch_0

    .line 2010
    goto :goto_0

    .line 2008
    :catch_0
    move-exception v0

    .line 2009
    .local v0, "e":Landroidx/media3/exoplayer/ExoPlaybackException;
    iget-object v1, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->this$0:Ldev/axmol/lib/MediaCodecVideoRenderer;

    invoke-static {v1, v0}, Ldev/axmol/lib/MediaCodecVideoRenderer;->access$100(Ldev/axmol/lib/MediaCodecVideoRenderer;Landroidx/media3/exoplayer/ExoPlaybackException;)V

    .line 2012
    .end local v0    # "e":Landroidx/media3/exoplayer/ExoPlaybackException;
    :goto_0
    return-void

    .line 2001
    :cond_2
    :goto_1
    return-void
.end method


# virtual methods
.method public handleMessage(Landroid/os/Message;)Z
    .locals 2
    .param p1, "message"    # Landroid/os/Message;

    .line 1989
    iget v0, p1, Landroid/os/Message;->what:I

    packed-switch v0, :pswitch_data_0

    .line 1994
    const/4 v0, 0x0

    return v0

    .line 1991
    :pswitch_0
    iget v0, p1, Landroid/os/Message;->arg1:I

    iget v1, p1, Landroid/os/Message;->arg2:I

    invoke-static {v0, v1}, Landroidx/media3/common/util/Util;->toLong(II)J

    move-result-wide v0

    invoke-direct {p0, v0, v1}, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->handleFrameRendered(J)V

    .line 1992
    const/4 v0, 0x1

    return v0

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_0
    .end packed-switch
.end method

.method public onFrameRendered(Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;JJ)V
    .locals 4
    .param p1, "codec"    # Landroidx/media3/exoplayer/mediacodec/MediaCodecAdapter;
    .param p2, "presentationTimeUs"    # J
    .param p4, "nanoTime"    # J

    .line 1974
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    if-ge v0, v1, :cond_0

    .line 1975
    iget-object v0, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->handler:Landroid/os/Handler;

    const/16 v1, 0x20

    shr-long v1, p2, v1

    long-to-int v2, v1

    long-to-int v1, p2

    .line 1976
    const/4 v3, 0x0

    invoke-static {v0, v3, v2, v1}, Landroid/os/Message;->obtain(Landroid/os/Handler;III)Landroid/os/Message;

    move-result-object v0

    .line 1981
    .local v0, "message":Landroid/os/Message;
    iget-object v1, p0, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->handler:Landroid/os/Handler;

    invoke-virtual {v1, v0}, Landroid/os/Handler;->sendMessageAtFrontOfQueue(Landroid/os/Message;)Z

    .line 1982
    .end local v0    # "message":Landroid/os/Message;
    goto :goto_0

    .line 1983
    :cond_0
    invoke-direct {p0, p2, p3}, Ldev/axmol/lib/MediaCodecVideoRenderer$OnFrameRenderedListenerV23;->handleFrameRendered(J)V

    .line 1985
    :goto_0
    return-void
.end method
