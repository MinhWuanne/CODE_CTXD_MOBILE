.class public final synthetic Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/reflect/InvocationHandler;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Lcom/google/common/util/concurrent/SimpleTimeLimiter;"
    method = "lambda$newProxy$0"
    proto = "(Ljava/lang/Object;JLjava/util/concurrent/TimeUnit;Ljava/util/Set;Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# instance fields
.field public final synthetic f$0:Lcom/google/common/util/concurrent/SimpleTimeLimiter;

.field public final synthetic f$1:Ljava/lang/Object;

.field public final synthetic f$2:J

.field public final synthetic f$3:Ljava/util/concurrent/TimeUnit;

.field public final synthetic f$4:Ljava/util/Set;


# direct methods
.method public synthetic constructor <init>(Lcom/google/common/util/concurrent/SimpleTimeLimiter;Ljava/lang/Object;JLjava/util/concurrent/TimeUnit;Ljava/util/Set;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$0:Lcom/google/common/util/concurrent/SimpleTimeLimiter;

    iput-object p2, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$1:Ljava/lang/Object;

    iput-wide p3, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$2:J

    iput-object p5, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$3:Ljava/util/concurrent/TimeUnit;

    iput-object p6, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$4:Ljava/util/Set;

    return-void
.end method


# virtual methods
.method public final invoke(Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;
    .locals 9

    .line 0
    iget-object v0, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$0:Lcom/google/common/util/concurrent/SimpleTimeLimiter;

    iget-object v1, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$1:Ljava/lang/Object;

    iget-wide v2, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$2:J

    iget-object v4, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$3:Ljava/util/concurrent/TimeUnit;

    iget-object v5, p0, Lcom/google/common/util/concurrent/SimpleTimeLimiter$$ExternalSyntheticLambda1;->f$4:Ljava/util/Set;

    move-object v6, p1

    move-object v7, p2

    move-object v8, p3

    invoke-virtual/range {v0 .. v8}, Lcom/google/common/util/concurrent/SimpleTimeLimiter;->lambda$newProxy$0$com-google-common-util-concurrent-SimpleTimeLimiter(Ljava/lang/Object;JLjava/util/concurrent/TimeUnit;Ljava/util/Set;Ljava/lang/Object;Ljava/lang/reflect/Method;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    return-object p1
.end method
