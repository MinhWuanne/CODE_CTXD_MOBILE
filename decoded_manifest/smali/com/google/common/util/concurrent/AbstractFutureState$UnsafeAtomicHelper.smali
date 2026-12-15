.class final Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;
.super Lcom/google/common/util/concurrent/AbstractFutureState$AtomicHelper;
.source "AbstractFutureState.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/google/common/util/concurrent/AbstractFutureState;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "UnsafeAtomicHelper"
.end annotation


# static fields
.field static final LISTENERS_OFFSET:J

.field static final UNSAFE:Lsun/misc/Unsafe;

.field static final VALUE_OFFSET:J

.field static final WAITERS_OFFSET:J

.field static final WAITER_NEXT_OFFSET:J

.field static final WAITER_THREAD_OFFSET:J


# direct methods
.method static constructor <clinit>()V
    .locals 9

    .line 542
    const/4 v0, 0x0

    .line 544
    .local v0, "unsafe":Lsun/misc/Unsafe;
    :try_start_0
    invoke-static {}, Lsun/misc/Unsafe;->getUnsafe()Lsun/misc/Unsafe;

    move-result-object v1
    :try_end_0
    .catch Ljava/lang/SecurityException; {:try_start_0 .. :try_end_0} :catch_0

    .line 571
    .end local v0    # "unsafe":Lsun/misc/Unsafe;
    .local v1, "unsafe":Lsun/misc/Unsafe;
    goto :goto_1

    .line 545
    .end local v1    # "unsafe":Lsun/misc/Unsafe;
    .restart local v0    # "unsafe":Lsun/misc/Unsafe;
    :catch_0
    move-exception v1

    .line 547
    .local v1, "tryReflectionInstead":Ljava/lang/SecurityException;
    :try_start_1
    new-instance v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper$$ExternalSyntheticLambda1;

    invoke-direct {v2}, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper$$ExternalSyntheticLambda1;-><init>()V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_3

    .line 560
    .local v2, "action":Ljava/security/PrivilegedExceptionAction;, "Ljava/security/PrivilegedExceptionAction<Lsun/misc/Unsafe;>;"
    :try_start_2
    const-string v3, "java.security.AccessController"

    .line 562
    invoke-static {v3}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v3

    const-string v4, "doPrivileged"

    const/4 v5, 0x1

    new-array v6, v5, [Ljava/lang/Class;

    const-class v7, Ljava/security/PrivilegedExceptionAction;

    const/4 v8, 0x0

    aput-object v7, v6, v8

    .line 563
    invoke-virtual {v3, v4, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v3

    new-array v4, v5, [Ljava/lang/Object;

    aput-object v2, v4, v8

    .line 564
    const/4 v5, 0x0

    invoke-virtual {v3, v5, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lsun/misc/Unsafe;
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_1

    .line 567
    .end local v0    # "unsafe":Lsun/misc/Unsafe;
    .local v3, "unsafe":Lsun/misc/Unsafe;
    goto :goto_0

    .line 565
    .end local v3    # "unsafe":Lsun/misc/Unsafe;
    .restart local v0    # "unsafe":Lsun/misc/Unsafe;
    :catch_1
    move-exception v3

    .line 566
    .local v3, "e":Ljava/lang/Exception;
    :try_start_3
    invoke-interface {v2}, Ljava/security/PrivilegedExceptionAction;->run()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Lsun/misc/Unsafe;
    :try_end_3
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_3} :catch_3

    move-object v3, v4

    .line 570
    .end local v0    # "unsafe":Lsun/misc/Unsafe;
    .end local v2    # "action":Ljava/security/PrivilegedExceptionAction;, "Ljava/security/PrivilegedExceptionAction<Lsun/misc/Unsafe;>;"
    .local v3, "unsafe":Lsun/misc/Unsafe;
    :goto_0
    move-object v1, v3

    .line 573
    .end local v3    # "unsafe":Lsun/misc/Unsafe;
    .local v1, "unsafe":Lsun/misc/Unsafe;
    :goto_1
    :try_start_4
    const-class v0, Lcom/google/common/util/concurrent/AbstractFutureState;

    .line 574
    .local v0, "abstractFutureState":Ljava/lang/Class;, "Ljava/lang/Class<*>;"
    const-string/jumbo v2, "waitersField"

    .line 575
    invoke-virtual {v0, v2}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v2

    invoke-virtual {v1, v2}, Lsun/misc/Unsafe;->objectFieldOffset(Ljava/lang/reflect/Field;)J

    move-result-wide v2

    sput-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->WAITERS_OFFSET:J

    .line 576
    const-string v2, "listenersField"

    .line 577
    invoke-virtual {v0, v2}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v2

    invoke-virtual {v1, v2}, Lsun/misc/Unsafe;->objectFieldOffset(Ljava/lang/reflect/Field;)J

    move-result-wide v2

    sput-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->LISTENERS_OFFSET:J

    .line 578
    const-string/jumbo v2, "valueField"

    invoke-virtual {v0, v2}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v2

    invoke-virtual {v1, v2}, Lsun/misc/Unsafe;->objectFieldOffset(Ljava/lang/reflect/Field;)J

    move-result-wide v2

    sput-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->VALUE_OFFSET:J

    .line 579
    const-class v2, Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;

    const-string/jumbo v3, "thread"

    invoke-virtual {v2, v3}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v2

    invoke-virtual {v1, v2}, Lsun/misc/Unsafe;->objectFieldOffset(Ljava/lang/reflect/Field;)J

    move-result-wide v2

    sput-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->WAITER_THREAD_OFFSET:J

    .line 580
    const-class v2, Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;

    const-string v3, "next"

    invoke-virtual {v2, v3}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v2

    invoke-virtual {v1, v2}, Lsun/misc/Unsafe;->objectFieldOffset(Ljava/lang/reflect/Field;)J

    move-result-wide v2

    sput-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->WAITER_NEXT_OFFSET:J

    .line 581
    sput-object v1, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->UNSAFE:Lsun/misc/Unsafe;
    :try_end_4
    .catch Ljava/lang/NoSuchFieldException; {:try_start_4 .. :try_end_4} :catch_2

    .line 584
    .end local v0    # "abstractFutureState":Ljava/lang/Class;, "Ljava/lang/Class<*>;"
    nop

    .line 585
    .end local v1    # "unsafe":Lsun/misc/Unsafe;
    return-void

    .line 582
    .restart local v1    # "unsafe":Lsun/misc/Unsafe;
    :catch_2
    move-exception v0

    .line 583
    .local v0, "e":Ljava/lang/NoSuchFieldException;
    new-instance v2, Ljava/lang/RuntimeException;

    invoke-direct {v2, v0}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/Throwable;)V

    throw v2

    .line 568
    .local v0, "unsafe":Lsun/misc/Unsafe;
    .local v1, "tryReflectionInstead":Ljava/lang/SecurityException;
    :catch_3
    move-exception v2

    .line 569
    .local v2, "e":Ljava/lang/Exception;
    new-instance v3, Ljava/lang/RuntimeException;

    const-string v4, "Could not initialize intrinsics"

    invoke-direct {v3, v4, v2}, Ljava/lang/RuntimeException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v3
.end method

.method private constructor <init>()V
    .locals 1

    .line 533
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Lcom/google/common/util/concurrent/AbstractFutureState$AtomicHelper;-><init>(Lcom/google/common/util/concurrent/AbstractFutureState$1;)V

    return-void
.end method

.method synthetic constructor <init>(Lcom/google/common/util/concurrent/AbstractFutureState$1;)V
    .locals 0
    .param p1, "x0"    # Lcom/google/common/util/concurrent/AbstractFutureState$1;

    .line 533
    invoke-direct {p0}, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;-><init>()V

    return-void
.end method

.method static synthetic lambda$static$0()Lsun/misc/Unsafe;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 549
    const-class v0, Lsun/misc/Unsafe;

    .line 550
    .local v0, "k":Ljava/lang/Class;, "Ljava/lang/Class<Lsun/misc/Unsafe;>;"
    invoke-virtual {v0}, Ljava/lang/Class;->getDeclaredFields()[Ljava/lang/reflect/Field;

    move-result-object v1

    .local v1, "arr$":[Ljava/lang/reflect/Field;
    array-length v2, v1

    .local v2, "len$":I
    const/4 v3, 0x0

    .local v3, "i$":I
    :goto_0
    if-ge v3, v2, :cond_1

    aget-object v4, v1, v3

    .line 551
    .local v4, "f":Ljava/lang/reflect/Field;
    const/4 v5, 0x1

    invoke-virtual {v4, v5}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 552
    const/4 v5, 0x0

    invoke-virtual {v4, v5}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    .line 553
    .local v5, "x":Ljava/lang/Object;
    invoke-virtual {v0, v5}, Ljava/lang/Class;->isInstance(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_0

    .line 554
    invoke-virtual {v0, v5}, Ljava/lang/Class;->cast(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Lsun/misc/Unsafe;

    return-object v6

    .line 550
    .end local v4    # "f":Ljava/lang/reflect/Field;
    .end local v5    # "x":Ljava/lang/Object;
    :cond_0
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 557
    .end local v1    # "arr$":[Ljava/lang/reflect/Field;
    .end local v2    # "len$":I
    .end local v3    # "i$":I
    :cond_1
    new-instance v1, Ljava/lang/NoSuchFieldError;

    const-string/jumbo v2, "the Unsafe"

    invoke-direct {v1, v2}, Ljava/lang/NoSuchFieldError;-><init>(Ljava/lang/String;)V

    throw v1
.end method


# virtual methods
.method atomicHelperTypeForTest()Ljava/lang/String;
    .locals 1

    .line 642
    const-string v0, "UnsafeAtomicHelper"

    return-object v0
.end method

.method casListeners(Lcom/google/common/util/concurrent/AbstractFutureState;Lcom/google/common/util/concurrent/AbstractFuture$Listener;Lcom/google/common/util/concurrent/AbstractFuture$Listener;)Z
    .locals 6
    .param p2, "expect"    # Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    .param p3, "update"    # Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0,
            0x0
        }
        names = {
            "future",
            "expect",
            "update"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/AbstractFutureState<",
            "*>;",
            "Lcom/google/common/util/concurrent/AbstractFuture$Listener;",
            "Lcom/google/common/util/concurrent/AbstractFuture$Listener;",
            ")Z"
        }
    .end annotation

    .line 606
    .local p1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    sget-object v0, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->UNSAFE:Lsun/misc/Unsafe;

    sget-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->LISTENERS_OFFSET:J

    move-object v1, p1

    move-object v4, p2

    move-object v5, p3

    .end local p1    # "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    .end local p2    # "expect":Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    .end local p3    # "update":Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    .local v1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    .local v4, "expect":Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    .local v5, "update":Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    invoke-static/range {v0 .. v5}, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0;->m(Lsun/misc/Unsafe;Ljava/lang/Object;JLjava/lang/Object;Ljava/lang/Object;)Z

    move-result p1

    return p1
.end method

.method casValue(Lcom/google/common/util/concurrent/AbstractFutureState;Ljava/lang/Object;Ljava/lang/Object;)Z
    .locals 6
    .param p2, "expect"    # Ljava/lang/Object;
    .param p3, "update"    # Ljava/lang/Object;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0,
            0x0
        }
        names = {
            "future",
            "expect",
            "update"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/AbstractFutureState<",
            "*>;",
            "Ljava/lang/Object;",
            "Ljava/lang/Object;",
            ")Z"
        }
    .end annotation

    .line 637
    .local p1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    sget-object v0, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->UNSAFE:Lsun/misc/Unsafe;

    sget-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->VALUE_OFFSET:J

    move-object v1, p1

    move-object v4, p2

    move-object v5, p3

    .end local p1    # "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    .end local p2    # "expect":Ljava/lang/Object;
    .end local p3    # "update":Ljava/lang/Object;
    .local v1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    .local v4, "expect":Ljava/lang/Object;
    .local v5, "update":Ljava/lang/Object;
    invoke-static/range {v0 .. v5}, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0;->m(Lsun/misc/Unsafe;Ljava/lang/Object;JLjava/lang/Object;Ljava/lang/Object;)Z

    move-result p1

    return p1
.end method

.method casWaiters(Lcom/google/common/util/concurrent/AbstractFutureState;Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;)Z
    .locals 6
    .param p2, "expect"    # Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .param p3, "update"    # Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0,
            0x0
        }
        names = {
            "future",
            "expect",
            "update"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/AbstractFutureState<",
            "*>;",
            "Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;",
            "Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;",
            ")Z"
        }
    .end annotation

    .line 600
    .local p1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    sget-object v0, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->UNSAFE:Lsun/misc/Unsafe;

    sget-wide v2, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->WAITERS_OFFSET:J

    move-object v1, p1

    move-object v4, p2

    move-object v5, p3

    .end local p1    # "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    .end local p2    # "expect":Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .end local p3    # "update":Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .local v1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    .local v4, "expect":Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .local v5, "update":Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    invoke-static/range {v0 .. v5}, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper$$ExternalSyntheticBackportWithForwarding0;->m(Lsun/misc/Unsafe;Ljava/lang/Object;JLjava/lang/Object;Ljava/lang/Object;)Z

    move-result p1

    return p1
.end method

.method gasListeners(Lcom/google/common/util/concurrent/AbstractFutureState;Lcom/google/common/util/concurrent/AbstractFuture$Listener;)Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    .locals 2
    .param p2, "update"    # Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "future",
            "update"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/AbstractFutureState<",
            "*>;",
            "Lcom/google/common/util/concurrent/AbstractFuture$Listener;",
            ")",
            "Lcom/google/common/util/concurrent/AbstractFuture$Listener;"
        }
    .end annotation

    .line 612
    .local p1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    nop

    :goto_0
    iget-object v0, p1, Lcom/google/common/util/concurrent/AbstractFutureState;->listenersField:Lcom/google/common/util/concurrent/AbstractFuture$Listener;

    .line 613
    .local v0, "listener":Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    if-ne p2, v0, :cond_0

    .line 614
    return-object v0

    .line 616
    :cond_0
    invoke-virtual {p0, p1, v0, p2}, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->casListeners(Lcom/google/common/util/concurrent/AbstractFutureState;Lcom/google/common/util/concurrent/AbstractFuture$Listener;Lcom/google/common/util/concurrent/AbstractFuture$Listener;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 617
    return-object v0

    .line 619
    .end local v0    # "listener":Lcom/google/common/util/concurrent/AbstractFuture$Listener;
    :cond_1
    goto :goto_0
.end method

.method gasWaiters(Lcom/google/common/util/concurrent/AbstractFutureState;Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;)Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .locals 2
    .param p2, "update"    # Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "future",
            "update"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/google/common/util/concurrent/AbstractFutureState<",
            "*>;",
            "Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;",
            ")",
            "Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;"
        }
    .end annotation

    .line 625
    .local p1, "future":Lcom/google/common/util/concurrent/AbstractFutureState;, "Lcom/google/common/util/concurrent/AbstractFutureState<*>;"
    nop

    :goto_0
    iget-object v0, p1, Lcom/google/common/util/concurrent/AbstractFutureState;->waitersField:Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;

    .line 626
    .local v0, "waiter":Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    if-ne p2, v0, :cond_0

    .line 627
    return-object v0

    .line 629
    :cond_0
    invoke-virtual {p0, p1, v0, p2}, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->casWaiters(Lcom/google/common/util/concurrent/AbstractFutureState;Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 630
    return-object v0

    .line 632
    .end local v0    # "waiter":Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    :cond_1
    goto :goto_0
.end method

.method putNext(Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;)V
    .locals 3
    .param p1, "waiter"    # Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .param p2, "newValue"    # Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "waiter",
            "newValue"
        }
    .end annotation

    .line 594
    sget-object v0, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->UNSAFE:Lsun/misc/Unsafe;

    sget-wide v1, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->WAITER_NEXT_OFFSET:J

    invoke-virtual {v0, p1, v1, v2, p2}, Lsun/misc/Unsafe;->putObject(Ljava/lang/Object;JLjava/lang/Object;)V

    .line 595
    return-void
.end method

.method putThread(Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;Ljava/lang/Thread;)V
    .locals 3
    .param p1, "waiter"    # Lcom/google/common/util/concurrent/AbstractFutureState$Waiter;
    .param p2, "newValue"    # Ljava/lang/Thread;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0,
            0x0
        }
        names = {
            "waiter",
            "newValue"
        }
    .end annotation

    .line 589
    sget-object v0, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->UNSAFE:Lsun/misc/Unsafe;

    sget-wide v1, Lcom/google/common/util/concurrent/AbstractFutureState$UnsafeAtomicHelper;->WAITER_THREAD_OFFSET:J

    invoke-virtual {v0, p1, v1, v2, p2}, Lsun/misc/Unsafe;->putObject(Ljava/lang/Object;JLjava/lang/Object;)V

    .line 590
    return-void
.end method
