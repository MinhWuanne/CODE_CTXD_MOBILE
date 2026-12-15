.class public final synthetic Lcom/google/common/util/concurrent/AbstractScheduledService$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/concurrent/ThreadFactory;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lcom/google/common/util/concurrent/AbstractScheduledService;"
    method = "lambda$executor$0"
    proto = "(Ljava/lang/Runnable;)Ljava/lang/Thread;"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Lcom/google/common/util/concurrent/AbstractScheduledService;


# direct methods
.method public synthetic constructor <init>(Lcom/google/common/util/concurrent/AbstractScheduledService;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/google/common/util/concurrent/AbstractScheduledService$$ExternalSyntheticLambda0;->f$0:Lcom/google/common/util/concurrent/AbstractScheduledService;

    return-void
.end method


# virtual methods
.method public final newThread(Ljava/lang/Runnable;)Ljava/lang/Thread;
    .locals 1

    .line 0
    iget-object v0, p0, Lcom/google/common/util/concurrent/AbstractScheduledService$$ExternalSyntheticLambda0;->f$0:Lcom/google/common/util/concurrent/AbstractScheduledService;

    invoke-virtual {v0, p1}, Lcom/google/common/util/concurrent/AbstractScheduledService;->lambda$executor$0$com-google-common-util-concurrent-AbstractScheduledService(Ljava/lang/Runnable;)Ljava/lang/Thread;

    move-result-object p1

    return-object p1
.end method
