.class Ldev/axmol/lib/AxmolEngine$5;
.super Ljava/lang/Object;
.source "AxmolEngine.java"

# interfaces
.implements Landroid/hardware/SensorEventListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ldev/axmol/lib/AxmolEngine;->getPhysicalOrientation()I
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$latch:Ljava/util/concurrent/CountDownLatch;

.field final synthetic val$result:[I

.field final synthetic val$sm:Landroid/hardware/SensorManager;


# direct methods
.method constructor <init>([ILandroid/hardware/SensorManager;Ljava/util/concurrent/CountDownLatch;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 986
    iput-object p1, p0, Ldev/axmol/lib/AxmolEngine$5;->val$result:[I

    iput-object p2, p0, Ldev/axmol/lib/AxmolEngine$5;->val$sm:Landroid/hardware/SensorManager;

    iput-object p3, p0, Ldev/axmol/lib/AxmolEngine$5;->val$latch:Ljava/util/concurrent/CountDownLatch;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onAccuracyChanged(Landroid/hardware/Sensor;I)V
    .locals 0
    .param p1, "sensor"    # Landroid/hardware/Sensor;
    .param p2, "accuracy"    # I

    .line 1018
    return-void
.end method

.method public onSensorChanged(Landroid/hardware/SensorEvent;)V
    .locals 13
    .param p1, "event"    # Landroid/hardware/SensorEvent;

    .line 989
    const/16 v0, 0x9

    new-array v0, v0, [F

    .line 990
    .local v0, "rotationMatrix":[F
    const/4 v1, 0x3

    new-array v1, v1, [F

    .line 991
    .local v1, "orientationVals":[F
    iget-object v2, p1, Landroid/hardware/SensorEvent;->values:[F

    invoke-static {v0, v2}, Landroid/hardware/SensorManager;->getRotationMatrixFromVector([F[F)V

    .line 992
    invoke-static {v0, v1}, Landroid/hardware/SensorManager;->getOrientation([F[F)[F

    .line 994
    const/4 v2, 0x1

    aget v3, v1, v2

    .line 995
    .local v3, "pitch":F
    const/4 v4, 0x2

    aget v5, v1, v4

    .line 997
    .local v5, "roll":F
    invoke-static {v5}, Ljava/lang/Math;->abs(F)F

    move-result v6

    float-to-double v6, v6

    const-wide v8, 0x3fe921fb54442d18L    # 0.7853981633974483

    const/4 v10, 0x0

    const/4 v11, 0x0

    cmpl-double v12, v6, v8

    if-lez v12, :cond_1

    .line 999
    cmpl-float v2, v5, v10

    .line 1002
    iget-object v4, p0, Ldev/axmol/lib/AxmolEngine$5;->val$result:[I

    .line 999
    if-lez v2, :cond_0

    .line 1000
    const/4 v2, 0x4

    aput v2, v4, v11

    goto :goto_0

    .line 1002
    :cond_0
    const/4 v2, 0x5

    aput v2, v4, v11

    goto :goto_0

    .line 1006
    :cond_1
    cmpl-float v6, v3, v10

    .line 1009
    iget-object v7, p0, Ldev/axmol/lib/AxmolEngine$5;->val$result:[I

    .line 1006
    if-lez v6, :cond_2

    .line 1007
    aput v4, v7, v11

    goto :goto_0

    .line 1009
    :cond_2
    aput v2, v7, v11

    .line 1013
    :goto_0
    iget-object v2, p0, Ldev/axmol/lib/AxmolEngine$5;->val$sm:Landroid/hardware/SensorManager;

    invoke-virtual {v2, p0}, Landroid/hardware/SensorManager;->unregisterListener(Landroid/hardware/SensorEventListener;)V

    .line 1014
    iget-object v2, p0, Ldev/axmol/lib/AxmolEngine$5;->val$latch:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v2}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    .line 1015
    return-void
.end method
