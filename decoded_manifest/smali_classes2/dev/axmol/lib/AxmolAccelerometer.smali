.class public Ldev/axmol/lib/AxmolAccelerometer;
.super Ljava/lang/Object;
.source "AxmolAccelerometer.java"

# interfaces
.implements Landroid/hardware/SensorEventListener;


# static fields
.field static final ALPHA:F = 0.25f

.field private static final TAG:Ljava/lang/String;


# instance fields
.field final accelerometerValues:[F

.field final compassFieldValues:[F

.field private final mAccelerometer:Landroid/hardware/Sensor;

.field private final mCompass:Landroid/hardware/Sensor;

.field private final mContext:Landroid/content/Context;

.field private final mNaturalOrientation:I

.field private final mSensorManager:Landroid/hardware/SensorManager;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 42
    const-class v0, Ldev/axmol/lib/AxmolAccelerometer;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/AxmolAccelerometer;->TAG:Ljava/lang/String;

    return-void
.end method

.method public constructor <init>(Landroid/content/Context;)V
    .locals 2
    .param p1, "context"    # Landroid/content/Context;

    .line 61
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 53
    const/4 v0, 0x3

    new-array v1, v0, [F

    iput-object v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->accelerometerValues:[F

    .line 54
    new-array v0, v0, [F

    iput-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->compassFieldValues:[F

    .line 62
    iput-object p1, p0, Ldev/axmol/lib/AxmolAccelerometer;->mContext:Landroid/content/Context;

    .line 64
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mContext:Landroid/content/Context;

    const-string v1, "sensor"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/hardware/SensorManager;

    iput-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mSensorManager:Landroid/hardware/SensorManager;

    .line 65
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mSensorManager:Landroid/hardware/SensorManager;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Landroid/hardware/SensorManager;->getDefaultSensor(I)Landroid/hardware/Sensor;

    move-result-object v0

    iput-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mAccelerometer:Landroid/hardware/Sensor;

    .line 66
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mSensorManager:Landroid/hardware/SensorManager;

    const/4 v1, 0x2

    invoke-virtual {v0, v1}, Landroid/hardware/SensorManager;->getDefaultSensor(I)Landroid/hardware/Sensor;

    move-result-object v0

    iput-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mCompass:Landroid/hardware/Sensor;

    .line 68
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mContext:Landroid/content/Context;

    const-string v1, "window"

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/view/WindowManager;

    invoke-interface {v0}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;

    move-result-object v0

    .line 69
    .local v0, "display":Landroid/view/Display;
    invoke-virtual {v0}, Landroid/view/Display;->getOrientation()I

    move-result v1

    iput v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->mNaturalOrientation:I

    .line 70
    return-void
.end method

.method public static native onSensorChanged(FFFJ)V
.end method


# virtual methods
.method public disable()V
    .locals 1

    .line 90
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mSensorManager:Landroid/hardware/SensorManager;

    invoke-virtual {v0, p0}, Landroid/hardware/SensorManager;->unregisterListener(Landroid/hardware/SensorEventListener;)V

    .line 91
    return-void
.end method

.method public enableAccel()V
    .locals 3

    .line 81
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mSensorManager:Landroid/hardware/SensorManager;

    iget-object v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->mAccelerometer:Landroid/hardware/Sensor;

    const/4 v2, 0x1

    invoke-virtual {v0, p0, v1, v2}, Landroid/hardware/SensorManager;->registerListener(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;I)Z

    .line 82
    return-void
.end method

.method public enableCompass()V
    .locals 3

    .line 77
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mSensorManager:Landroid/hardware/SensorManager;

    iget-object v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->mCompass:Landroid/hardware/Sensor;

    const/4 v2, 0x1

    invoke-virtual {v0, p0, v1, v2}, Landroid/hardware/SensorManager;->registerListener(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;I)Z

    .line 78
    return-void
.end method

.method public onAccuracyChanged(Landroid/hardware/Sensor;I)V
    .locals 0
    .param p1, "sensor"    # Landroid/hardware/Sensor;
    .param p2, "accuracy"    # I

    .line 151
    return-void
.end method

.method public onSensorChanged(Landroid/hardware/SensorEvent;)V
    .locals 8
    .param p1, "sensorEvent"    # Landroid/hardware/SensorEvent;

    .line 98
    iget-object v0, p1, Landroid/hardware/SensorEvent;->sensor:Landroid/hardware/Sensor;

    invoke-virtual {v0}, Landroid/hardware/Sensor;->getType()I

    move-result v0

    const/4 v1, 0x0

    const/4 v2, 0x2

    const/4 v3, 0x1

    if-ne v0, v3, :cond_4

    .line 100
    iget-object v0, p1, Landroid/hardware/SensorEvent;->values:[F

    aget v0, v0, v1

    .line 101
    .local v0, "x":F
    iget-object v4, p1, Landroid/hardware/SensorEvent;->values:[F

    aget v4, v4, v3

    .line 102
    .local v4, "y":F
    iget-object v5, p1, Landroid/hardware/SensorEvent;->values:[F

    aget v5, v5, v2

    .line 105
    .local v5, "z":F
    iget-object v6, p0, Ldev/axmol/lib/AxmolAccelerometer;->accelerometerValues:[F

    aput v0, v6, v1

    .line 106
    iget-object v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->accelerometerValues:[F

    aput v4, v1, v3

    .line 107
    iget-object v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->accelerometerValues:[F

    aput v5, v1, v2

    .line 114
    iget-object v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->mContext:Landroid/content/Context;

    invoke-virtual {v1}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    move-result-object v1

    iget v1, v1, Landroid/content/res/Configuration;->orientation:I

    .line 116
    .local v1, "orientation":I
    if-ne v1, v2, :cond_1

    iget v6, p0, Ldev/axmol/lib/AxmolAccelerometer;->mNaturalOrientation:I

    if-eqz v6, :cond_1

    .line 117
    move v3, v0

    .line 118
    .local v3, "tmp":F
    neg-float v0, v4

    .line 119
    move v4, v3

    .line 120
    .end local v3    # "tmp":F
    :cond_0
    goto :goto_0

    :cond_1
    if-ne v1, v3, :cond_0

    iget v3, p0, Ldev/axmol/lib/AxmolAccelerometer;->mNaturalOrientation:I

    if-eqz v3, :cond_0

    .line 121
    move v3, v0

    .line 122
    .restart local v3    # "tmp":F
    move v0, v4

    .line 123
    neg-float v4, v3

    .line 127
    .end local v3    # "tmp":F
    :goto_0
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getActivity()Landroid/app/Activity;

    move-result-object v3

    invoke-virtual {v3}, Landroid/app/Activity;->getWindowManager()Landroid/view/WindowManager;

    move-result-object v3

    invoke-interface {v3}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;

    move-result-object v3

    invoke-virtual {v3}, Landroid/view/Display;->getRotation()I

    move-result v3

    .line 128
    .local v3, "rotation":I
    if-eq v3, v2, :cond_2

    const/4 v2, 0x3

    if-ne v3, v2, :cond_3

    .line 129
    :cond_2
    neg-float v0, v0

    .line 130
    neg-float v4, v4

    .line 133
    :cond_3
    iget-wide v6, p1, Landroid/hardware/SensorEvent;->timestamp:J

    invoke-static {v0, v4, v5, v6, v7}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueAccelerometer(FFFJ)V

    .line 140
    .end local v0    # "x":F
    .end local v1    # "orientation":I
    .end local v3    # "rotation":I
    .end local v4    # "y":F
    .end local v5    # "z":F
    goto :goto_1

    .line 141
    :cond_4
    iget-object v0, p1, Landroid/hardware/SensorEvent;->sensor:Landroid/hardware/Sensor;

    invoke-virtual {v0}, Landroid/hardware/Sensor;->getType()I

    move-result v0

    if-ne v0, v2, :cond_5

    .line 143
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->compassFieldValues:[F

    iget-object v4, p1, Landroid/hardware/SensorEvent;->values:[F

    aget v4, v4, v1

    aput v4, v0, v1

    .line 144
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->compassFieldValues:[F

    iget-object v1, p1, Landroid/hardware/SensorEvent;->values:[F

    aget v1, v1, v3

    aput v1, v0, v3

    .line 145
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->compassFieldValues:[F

    iget-object v1, p1, Landroid/hardware/SensorEvent;->values:[F

    aget v1, v1, v2

    aput v1, v0, v2

    .line 147
    :cond_5
    :goto_1
    return-void
.end method

.method public setInterval(F)V
    .locals 3
    .param p1, "interval"    # F

    .line 86
    iget-object v0, p0, Ldev/axmol/lib/AxmolAccelerometer;->mSensorManager:Landroid/hardware/SensorManager;

    iget-object v1, p0, Ldev/axmol/lib/AxmolAccelerometer;->mAccelerometer:Landroid/hardware/Sensor;

    const v2, 0x49742400    # 1000000.0f

    mul-float v2, v2, p1

    float-to-int v2, v2

    invoke-virtual {v0, p0, v1, v2}, Landroid/hardware/SensorManager;->registerListener(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;I)Z

    .line 87
    return-void
.end method
