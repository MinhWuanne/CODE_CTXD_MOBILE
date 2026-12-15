.class Ldev/axmol/lib/ShouldStartLoadingWorker;
.super Ljava/lang/Object;
.source "AxmolWebView.java"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field private final mLatch:Ljava/util/concurrent/CountDownLatch;

.field private final mResult:[Z

.field private final mUrlString:Ljava/lang/String;

.field private final mViewTag:I


# direct methods
.method constructor <init>(Ljava/util/concurrent/CountDownLatch;[ZILjava/lang/String;)V
    .locals 0
    .param p1, "latch"    # Ljava/util/concurrent/CountDownLatch;
    .param p2, "result"    # [Z
    .param p3, "viewTag"    # I
    .param p4, "urlString"    # Ljava/lang/String;

    .line 48
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 49
    iput-object p1, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mLatch:Ljava/util/concurrent/CountDownLatch;

    .line 50
    iput-object p2, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mResult:[Z

    .line 51
    iput p3, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mViewTag:I

    .line 52
    iput-object p4, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mUrlString:Ljava/lang/String;

    .line 53
    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 57
    iget-object v0, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mResult:[Z

    iget v1, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mViewTag:I

    iget-object v2, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mUrlString:Ljava/lang/String;

    invoke-static {v1, v2}, Ldev/axmol/lib/WebViewHelper;->_shouldStartLoading(ILjava/lang/String;)Z

    move-result v1

    const/4 v2, 0x0

    aput-boolean v1, v0, v2

    .line 58
    iget-object v0, p0, Ldev/axmol/lib/ShouldStartLoadingWorker;->mLatch:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    .line 59
    return-void
.end method
