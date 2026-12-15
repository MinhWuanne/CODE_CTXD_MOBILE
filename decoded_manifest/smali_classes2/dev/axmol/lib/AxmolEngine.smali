.class public Ldev/axmol/lib/AxmolEngine;
.super Ljava/lang/Object;
.source "AxmolEngine.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ldev/axmol/lib/AxmolEngine$AxmolEngineListener;,
        Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;
    }
.end annotation


# static fields
.field public static final ORIENTATION_FULL_SENSOR:I = 0x8

.field public static final ORIENTATION_LANDSCAPE:I = 0x4

.field public static final ORIENTATION_MASK_ALL:I = 0xf

.field public static final ORIENTATION_MASK_LANDSCAPE:I = 0x4

.field public static final ORIENTATION_MASK_PORTRAIT:I = 0x1

.field public static final ORIENTATION_MASK_REVERSE_LANDSCAPE:I = 0x8

.field public static final ORIENTATION_MASK_REVERSE_PORTRAIT:I = 0x2

.field public static final ORIENTATION_PORTRAIT:I = 0x1

.field public static final ORIENTATION_REVERSE_LANDSCAPE:I = 0x5

.field public static final ORIENTATION_REVERSE_PORTRAIT:I = 0x2

.field public static final ORIENTATION_SENSOR:I = 0x7

.field public static final ORIENTATION_SENSOR_LANDSCAPE:I = 0x6

.field public static final ORIENTATION_SENSOR_PORTRAIT:I = 0x3

.field public static final ORIENTATION_UNKNOWN:I = 0x0

.field private static final PREFS_NAME:Ljava/lang/String; = "AXPrefsFile"

.field private static final RUNNABLES_PER_FRAME:I = 0x5

.field private static final TAG:Ljava/lang/String;

.field private static final onActivityResultListeners:Ljava/util/Set;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Set<",
            "Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;",
            ">;"
        }
    .end annotation
.end field

.field private static sAccelerometer:Ldev/axmol/lib/AxmolAccelerometer;

.field private static sAccelerometerEnabled:Z

.field private static sActivity:Landroid/app/Activity;

.field private static sActivityVisible:Z

.field private static sAssetManager:Landroid/content/res/AssetManager;

.field private static sAssetsPath:Ljava/lang/String;

.field private static sAxmolEngineListener:Ldev/axmol/lib/AxmolEngine$AxmolEngineListener;

.field private static sCompassEnabled:Z

.field private static sInited:Z

.field private static sOBBFile:Lcom/android/vending/expansion/zipfile/ZipResourceFile;

.field private static sPackageName:Ljava/lang/String;

.field private static sSupportedOrientationMask:I

.field private static sVibrateService:Landroid/os/Vibrator;


# direct methods
.method static bridge synthetic -$$Nest$sfgetsActivity()Landroid/app/Activity;
    .locals 1

    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    return-object v0
.end method

.method static bridge synthetic -$$Nest$smnativeSetEditTextDialogResult([B)V
    .locals 0

    invoke-static {p0}, Ldev/axmol/lib/AxmolEngine;->nativeSetEditTextDialogResult([B)V

    return-void
.end method

.method static constructor <clinit>()V
    .locals 2

    .line 96
    const-class v0, Ldev/axmol/lib/AxmolEngine;

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    sput-object v0, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    .line 102
    const/4 v0, 0x0

    sput-object v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometer:Ldev/axmol/lib/AxmolAccelerometer;

    .line 107
    sput-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    .line 114
    new-instance v1, Ljava/util/LinkedHashSet;

    invoke-direct {v1}, Ljava/util/LinkedHashSet;-><init>()V

    sput-object v1, Ldev/axmol/lib/AxmolEngine;->onActivityResultListeners:Ljava/util/Set;

    .line 115
    sput-object v0, Ldev/axmol/lib/AxmolEngine;->sVibrateService:Landroid/os/Vibrator;

    .line 118
    const-string v1, ""

    sput-object v1, Ldev/axmol/lib/AxmolEngine;->sAssetsPath:Ljava/lang/String;

    .line 121
    sput-object v0, Ldev/axmol/lib/AxmolEngine;->sOBBFile:Lcom/android/vending/expansion/zipfile/ZipResourceFile;

    .line 144
    const/4 v0, 0x0

    sput-boolean v0, Ldev/axmol/lib/AxmolEngine;->sInited:Z

    .line 846
    const/4 v0, -0x1

    sput v0, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    return-void
.end method

.method public constructor <init>()V
    .locals 0

    .line 90
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static addOnActivityResultListener(Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;)V
    .locals 1
    .param p0, "listener"    # Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;

    .line 241
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->onActivityResultListeners:Ljava/util/Set;

    invoke-interface {v0, p0}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 242
    return-void
.end method

.method public static conversionEncoding([BLjava/lang/String;Ljava/lang/String;)[B
    .locals 3
    .param p0, "text"    # [B
    .param p1, "fromCharset"    # Ljava/lang/String;
    .param p2, "newCharset"    # Ljava/lang/String;

    .line 612
    :try_start_0
    new-instance v0, Ljava/lang/String;

    invoke-direct {v0, p0, p1}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    .line 613
    .local v0, "str":Ljava/lang/String;
    invoke-virtual {v0, p2}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v1
    :try_end_0
    .catch Ljava/io/UnsupportedEncodingException; {:try_start_0 .. :try_end_0} :catch_0

    return-object v1

    .line 614
    .end local v0    # "str":Ljava/lang/String;
    :catch_0
    move-exception v0

    .line 615
    .local v0, "e":Ljava/io/UnsupportedEncodingException;
    sget-object v1, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/UnsupportedEncodingException;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 618
    .end local v0    # "e":Ljava/io/UnsupportedEncodingException;
    const/4 v0, 0x0

    return-object v0
.end method

.method public static deleteValueForKey(Ljava/lang/String;)V
    .locals 3
    .param p0, "key"    # Ljava/lang/String;

    .line 603
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 604
    .local v0, "settings":Landroid/content/SharedPreferences;
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 605
    .local v1, "editor":Landroid/content/SharedPreferences$Editor;
    invoke-interface {v1, p0}, Landroid/content/SharedPreferences$Editor;->remove(Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 606
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 607
    return-void
.end method

.method public static disableAccelerometer()V
    .locals 1

    .line 316
    const/4 v0, 0x0

    sput-boolean v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometerEnabled:Z

    .line 317
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolAccelerometer;->disable()V

    .line 318
    return-void
.end method

.method private static displayMetricsToDPI(Landroid/util/DisplayMetrics;)I
    .locals 1
    .param p0, "metrics"    # Landroid/util/DisplayMetrics;

    .line 426
    iget v0, p0, Landroid/util/DisplayMetrics;->densityDpi:I

    return v0
.end method

.method public static enableAccelerometer()V
    .locals 1

    .line 302
    const/4 v0, 0x1

    sput-boolean v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometerEnabled:Z

    .line 303
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolAccelerometer;->enableAccel()V

    .line 304
    return-void
.end method

.method public static enableCompass()V
    .locals 1

    .line 307
    const/4 v0, 0x1

    sput-boolean v0, Ldev/axmol/lib/AxmolEngine;->sCompassEnabled:Z

    .line 308
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolAccelerometer;->enableCompass()V

    .line 309
    return-void
.end method

.method public static getAccelValue()[F
    .locals 1

    .line 773
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    iget-object v0, v0, Ldev/axmol/lib/AxmolAccelerometer;->accelerometerValues:[F

    return-object v0
.end method

.method private static getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;
    .locals 2

    .line 789
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometer:Ldev/axmol/lib/AxmolAccelerometer;

    if-nez v0, :cond_0

    .line 790
    new-instance v0, Ldev/axmol/lib/AxmolAccelerometer;

    sget-object v1, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-direct {v0, v1}, Ldev/axmol/lib/AxmolAccelerometer;-><init>(Landroid/content/Context;)V

    sput-object v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometer:Ldev/axmol/lib/AxmolAccelerometer;

    .line 792
    :cond_0
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometer:Ldev/axmol/lib/AxmolAccelerometer;

    return-object v0
.end method

.method public static getActivity()Landroid/app/Activity;
    .locals 1

    .line 237
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    return-object v0
.end method

.method public static getAssetManager()Landroid/content/res/AssetManager;
    .locals 1

    .line 298
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sAssetManager:Landroid/content/res/AssetManager;

    return-object v0
.end method

.method public static getAssetsList(Ljava/lang/String;)[Ljava/lang/String;
    .locals 8
    .param p0, "path"    # Ljava/lang/String;

    .line 798
    :try_start_0
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v0
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1

    const-string v1, "/"

    if-nez v0, :cond_0

    .line 799
    :try_start_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .local v0, "basePath":Ljava/lang/String;
    goto :goto_0

    .line 801
    .end local v0    # "basePath":Ljava/lang/String;
    :cond_0
    move-object v0, p0

    .line 804
    .restart local v0    # "basePath":Ljava/lang/String;
    :goto_0
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAssetManager()Landroid/content/res/AssetManager;

    move-result-object v2

    .line 805
    .local v2, "assetManager":Landroid/content/res/AssetManager;
    invoke-virtual {v2, p0}, Landroid/content/res/AssetManager;->list(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    .line 806
    .local v3, "list":[Ljava/lang/String;
    const/4 v4, 0x0

    .local v4, "i":I
    :goto_1
    invoke-static {v3}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, [Ljava/lang/String;

    array-length v5, v5
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1

    if-ge v4, v5, :cond_1

    .line 808
    :try_start_2
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    aget-object v6, v3, v4

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    aput-object v5, v3, v4

    .line 809
    aget-object v5, v3, v4

    invoke-virtual {v2, v5}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v5

    .line 810
    .local v5, "stream":Ljava/io/InputStream;
    invoke-virtual {v5}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_0

    .line 813
    .end local v5    # "stream":Ljava/io/InputStream;
    goto :goto_2

    .line 811
    :catch_0
    move-exception v5

    .line 812
    .local v5, "e":Ljava/io/IOException;
    :try_start_3
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    aget-object v7, v3, v4

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    aput-object v6, v3, v4
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_1

    .line 806
    .end local v5    # "e":Ljava/io/IOException;
    :goto_2
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 815
    .end local v4    # "i":I
    :cond_1
    return-object v3

    .line 816
    .end local v0    # "basePath":Ljava/lang/String;
    .end local v2    # "assetManager":Landroid/content/res/AssetManager;
    .end local v3    # "list":[Ljava/lang/String;
    :catch_1
    move-exception v0

    .line 817
    .local v0, "e":Ljava/io/IOException;
    sget-object v1, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/IOException;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v1, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 819
    .end local v0    # "e":Ljava/io/IOException;
    const/4 v0, 0x0

    return-object v0
.end method

.method public static getAssetsPath()Ljava/lang/String;
    .locals 4

    .line 181
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sAssetsPath:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 183
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-static {}, Landroid/os/Environment;->getExternalStorageDirectory()Ljava/io/File;

    move-result-object v1

    invoke-virtual {v1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "/Android/obb/"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    sget-object v1, Ldev/axmol/lib/AxmolEngine;->sPackageName:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 186
    .local v0, "pathToOBB":Ljava/lang/String;
    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->getPathToOBB(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 188
    .local v1, "fullPathToOBB":Ljava/lang/String;
    new-instance v2, Ljava/io/File;

    invoke-direct {v2, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 189
    .local v2, "obbFile":Ljava/io/File;
    invoke-virtual {v2}, Ljava/io/File;->exists()Z

    move-result v3

    if-eqz v3, :cond_0

    .line 190
    sput-object v1, Ldev/axmol/lib/AxmolEngine;->sAssetsPath:Ljava/lang/String;

    goto :goto_0

    .line 192
    :cond_0
    sget-object v3, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v3}, Landroid/app/Activity;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;

    move-result-object v3

    iget-object v3, v3, Landroid/content/pm/ApplicationInfo;->sourceDir:Ljava/lang/String;

    sput-object v3, Ldev/axmol/lib/AxmolEngine;->sAssetsPath:Ljava/lang/String;

    .line 195
    .end local v0    # "pathToOBB":Ljava/lang/String;
    .end local v1    # "fullPathToOBB":Ljava/lang/String;
    .end local v2    # "obbFile":Ljava/io/File;
    :cond_1
    :goto_0
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sAssetsPath:Ljava/lang/String;

    return-object v0
.end method

.method public static getBoolForKey(Ljava/lang/String;Z)Z
    .locals 8
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "defaultValue"    # Z

    .line 465
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 467
    .local v0, "settings":Landroid/content/SharedPreferences;
    :try_start_0
    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return v1

    .line 469
    :catch_0
    move-exception v1

    .line 470
    .local v1, "ex":Ljava/lang/Exception;
    sget-object v3, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v3, v4}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 472
    invoke-interface {v0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v3

    .line 473
    .local v3, "allValues":Ljava/util/Map;, "Ljava/util/Map<Ljava/lang/String;*>;"
    invoke-interface {v3, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v4

    .line 474
    .local v4, "value":Ljava/lang/Object;
    instance-of v5, v4, Ljava/lang/String;

    if-eqz v5, :cond_0

    .line 476
    invoke-virtual {v4}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Ljava/lang/Boolean;->parseBoolean(Ljava/lang/String;)Z

    move-result v2

    return v2

    .line 478
    :cond_0
    instance-of v5, v4, Ljava/lang/Integer;

    const/4 v6, 0x1

    if-eqz v5, :cond_2

    .line 480
    move-object v5, v4

    check-cast v5, Ljava/lang/Integer;

    invoke-virtual {v5}, Ljava/lang/Integer;->intValue()I

    move-result v5

    .line 481
    .local v5, "intValue":I
    if-eqz v5, :cond_1

    const/4 v2, 0x1

    :cond_1
    return v2

    .line 483
    .end local v5    # "intValue":I
    :cond_2
    instance-of v5, v4, Ljava/lang/Float;

    if-eqz v5, :cond_4

    .line 485
    move-object v5, v4

    check-cast v5, Ljava/lang/Float;

    invoke-virtual {v5}, Ljava/lang/Float;->floatValue()F

    move-result v5

    .line 486
    .local v5, "floatValue":F
    const/4 v7, 0x0

    cmpl-float v7, v5, v7

    if-eqz v7, :cond_3

    const/4 v2, 0x1

    :cond_3
    return v2

    .line 490
    .end local v1    # "ex":Ljava/lang/Exception;
    .end local v3    # "allValues":Ljava/util/Map;, "Ljava/util/Map<Ljava/lang/String;*>;"
    .end local v4    # "value":Ljava/lang/Object;
    .end local v5    # "floatValue":F
    :cond_4
    return p1
.end method

.method public static getCompassValue()[F
    .locals 1

    .line 777
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    iget-object v0, v0, Ldev/axmol/lib/AxmolAccelerometer;->compassFieldValues:[F

    return-object v0
.end method

.method public static getCurrentLanguage()Ljava/lang/String;
    .locals 1

    .line 290
    invoke-static {}, Ljava/util/Locale;->getDefault()Ljava/util/Locale;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/Locale;->getLanguage()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public static getCurrentOrientation()I
    .locals 2

    .line 959
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    if-lt v0, v1, :cond_0

    .line 960
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getDisplay()Landroid/view/Display;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/view/Display;

    invoke-virtual {v0}, Landroid/view/Display;->getRotation()I

    move-result v0

    goto :goto_0

    .line 961
    :cond_0
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getWindowManager()Landroid/view/WindowManager;

    move-result-object v0

    invoke-interface {v0}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/Display;->getRotation()I

    move-result v0

    :goto_0
    nop

    .line 962
    .local v0, "rotation":I
    packed-switch v0, :pswitch_data_0

    .line 972
    const/4 v1, 0x0

    return v1

    .line 970
    :pswitch_0
    const/4 v1, 0x5

    return v1

    .line 968
    :pswitch_1
    const/4 v1, 0x2

    return v1

    .line 966
    :pswitch_2
    const/4 v1, 0x4

    return v1

    .line 964
    :pswitch_3
    const/4 v1, 0x1

    return v1

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method public static getDPI()I
    .locals 9

    .line 432
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    if-eqz v0, :cond_1

    .line 434
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    if-lt v0, v1, :cond_0

    .line 435
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    move-result-object v0

    iget v0, v0, Landroid/content/res/Configuration;->densityDpi:I

    return v0

    .line 438
    :cond_0
    new-instance v0, Landroid/util/DisplayMetrics;

    invoke-direct {v0}, Landroid/util/DisplayMetrics;-><init>()V

    .line 439
    .local v0, "metrics":Landroid/util/DisplayMetrics;
    sget-object v1, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v1}, Landroid/app/Activity;->getWindowManager()Landroid/view/WindowManager;

    move-result-object v1

    .line 440
    .local v1, "wm":Landroid/view/WindowManager;
    if-eqz v1, :cond_1

    .line 442
    invoke-interface {v1}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;

    move-result-object v2

    .line 443
    .local v2, "d":Landroid/view/Display;
    if-eqz v2, :cond_1

    .line 446
    :try_start_0
    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    const-string v4, "getRealMetrics"

    const/4 v5, 0x1

    new-array v6, v5, [Ljava/lang/Class;

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v7

    const/4 v8, 0x0

    aput-object v7, v6, v8

    invoke-virtual {v3, v4, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v3

    .line 447
    .local v3, "getRealMetrics":Ljava/lang/reflect/Method;
    new-array v4, v5, [Ljava/lang/Object;

    aput-object v0, v4, v8

    invoke-virtual {v3, v2, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 448
    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->displayMetricsToDPI(Landroid/util/DisplayMetrics;)I

    move-result v4
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return v4

    .line 449
    .end local v3    # "getRealMetrics":Ljava/lang/reflect/Method;
    :catch_0
    move-exception v3

    .line 450
    .local v3, "e":Ljava/lang/Exception;
    sget-object v4, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v3}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v4, v5}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 452
    .end local v3    # "e":Ljava/lang/Exception;
    invoke-virtual {v2, v0}, Landroid/view/Display;->getMetrics(Landroid/util/DisplayMetrics;)V

    .line 453
    invoke-static {v0}, Ldev/axmol/lib/AxmolEngine;->displayMetricsToDPI(Landroid/util/DisplayMetrics;)I

    move-result v3

    return v3

    .line 457
    .end local v0    # "metrics":Landroid/util/DisplayMetrics;
    .end local v1    # "wm":Landroid/view/WindowManager;
    .end local v2    # "d":Landroid/view/Display;
    :cond_1
    const/4 v0, -0x1

    return v0
.end method

.method public static getDeviceCornerRadii()[I
    .locals 20

    .line 694
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1f

    if-lt v0, v1, :cond_4

    .line 695
    const/4 v0, 0x0

    filled-new-array {v0, v0, v0, v0}, [I

    move-result-object v1

    .line 696
    .local v1, "radii":[I
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v2}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v2

    .line 697
    .local v2, "cocosWindow":Landroid/view/Window;
    invoke-virtual {v2}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v3

    .line 698
    .local v3, "view":Landroid/view/View;
    invoke-virtual {v3}, Landroid/view/View;->getRootWindowInsets()Landroid/view/WindowInsets;

    move-result-object v4

    .line 699
    .local v4, "insets":Landroid/view/WindowInsets;
    invoke-virtual {v4, v0}, Landroid/view/WindowInsets;->getRoundedCorner(I)Landroid/view/RoundedCorner;

    move-result-object v5

    .line 700
    .local v5, "topLeft":Landroid/view/RoundedCorner;
    const/4 v6, 0x1

    invoke-virtual {v4, v6}, Landroid/view/WindowInsets;->getRoundedCorner(I)Landroid/view/RoundedCorner;

    move-result-object v7

    .line 701
    .local v7, "topRight":Landroid/view/RoundedCorner;
    const/4 v8, 0x3

    invoke-virtual {v4, v8}, Landroid/view/WindowInsets;->getRoundedCorner(I)Landroid/view/RoundedCorner;

    move-result-object v9

    .line 702
    .local v9, "bottomLeft":Landroid/view/RoundedCorner;
    const/4 v10, 0x2

    invoke-virtual {v4, v10}, Landroid/view/WindowInsets;->getRoundedCorner(I)Landroid/view/RoundedCorner;

    move-result-object v11

    .line 703
    .local v11, "bottomRight":Landroid/view/RoundedCorner;
    const/4 v12, 0x0

    .line 704
    .local v12, "radiusTopLeft":I
    const/4 v13, 0x0

    .line 705
    .local v13, "radiusTopRight":I
    const/4 v14, 0x0

    .line 706
    .local v14, "radiusBottomLeft":I
    const/4 v15, 0x0

    .line 707
    .local v15, "radiusBottomRight":I
    if-eqz v5, :cond_0

    invoke-virtual {v5}, Landroid/view/RoundedCorner;->getRadius()I

    move-result v12

    .line 708
    :cond_0
    if-eqz v7, :cond_1

    invoke-virtual {v7}, Landroid/view/RoundedCorner;->getRadius()I

    move-result v13

    .line 709
    :cond_1
    if-eqz v9, :cond_2

    invoke-virtual {v9}, Landroid/view/RoundedCorner;->getRadius()I

    move-result v14

    .line 710
    :cond_2
    if-eqz v11, :cond_3

    invoke-virtual {v11}, Landroid/view/RoundedCorner;->getRadius()I

    move-result v15

    .line 712
    :cond_3
    invoke-static {v12, v14}, Ljava/lang/Math;->max(II)I

    move-result v16

    .line 713
    .local v16, "leftRadius":I
    invoke-static {v12, v13}, Ljava/lang/Math;->max(II)I

    move-result v17

    .line 714
    .local v17, "topRadius":I
    invoke-static {v13, v15}, Ljava/lang/Math;->max(II)I

    move-result v18

    .line 715
    .local v18, "rightRadius":I
    invoke-static {v14, v15}, Ljava/lang/Math;->max(II)I

    move-result v19

    .line 717
    .local v19, "bottomRadius":I
    aput v19, v1, v0

    .line 718
    aput v16, v1, v6

    .line 719
    aput v18, v1, v10

    .line 720
    aput v17, v1, v8

    .line 721
    return-object v1

    .line 724
    .end local v1    # "radii":[I
    .end local v2    # "cocosWindow":Landroid/view/Window;
    .end local v3    # "view":Landroid/view/View;
    .end local v4    # "insets":Landroid/view/WindowInsets;
    .end local v5    # "topLeft":Landroid/view/RoundedCorner;
    .end local v7    # "topRight":Landroid/view/RoundedCorner;
    .end local v9    # "bottomLeft":Landroid/view/RoundedCorner;
    .end local v11    # "bottomRight":Landroid/view/RoundedCorner;
    .end local v12    # "radiusTopLeft":I
    .end local v13    # "radiusTopRight":I
    .end local v14    # "radiusBottomLeft":I
    .end local v15    # "radiusBottomRight":I
    .end local v16    # "leftRadius":I
    .end local v17    # "topRadius":I
    .end local v18    # "rightRadius":I
    .end local v19    # "bottomRadius":I
    :cond_4
    const/4 v0, 0x0

    return-object v0
.end method

.method public static getDeviceModel()Ljava/lang/String;
    .locals 1

    .line 294
    sget-object v0, Landroid/os/Build;->MODEL:Ljava/lang/String;

    return-object v0
.end method

.method public static getDoubleForKey(Ljava/lang/String;D)D
    .locals 2
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "defaultValue"    # D

    .line 551
    double-to-float v0, p1

    invoke-static {p0, v0}, Ldev/axmol/lib/AxmolEngine;->getFloatForKey(Ljava/lang/String;F)F

    move-result v0

    float-to-double v0, v0

    return-wide v0
.end method

.method public static getExternalFilesDir()Ljava/lang/String;
    .locals 2

    .line 286
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Landroid/app/Activity;->getExternalFilesDir(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public static getFloatForKey(Ljava/lang/String;F)F
    .locals 6
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "defaultValue"    # F

    .line 522
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 524
    .local v0, "settings":Landroid/content/SharedPreferences;
    :try_start_0
    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences;->getFloat(Ljava/lang/String;F)F

    move-result v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return v1

    .line 526
    :catch_0
    move-exception v1

    .line 527
    .local v1, "ex":Ljava/lang/Exception;
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 529
    invoke-interface {v0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v2

    .line 530
    .local v2, "allValues":Ljava/util/Map;, "Ljava/util/Map<Ljava/lang/String;*>;"
    invoke-interface {v2, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    .line 531
    .local v3, "value":Ljava/lang/Object;
    instance-of v4, v3, Ljava/lang/String;

    if-eqz v4, :cond_0

    .line 532
    invoke-virtual {v3}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Ljava/lang/Float;->parseFloat(Ljava/lang/String;)F

    move-result v4

    return v4

    .line 534
    :cond_0
    instance-of v4, v3, Ljava/lang/Integer;

    if-eqz v4, :cond_1

    .line 536
    move-object v4, v3

    check-cast v4, Ljava/lang/Integer;

    invoke-virtual {v4}, Ljava/lang/Integer;->floatValue()F

    move-result v4

    return v4

    .line 538
    :cond_1
    instance-of v4, v3, Ljava/lang/Boolean;

    if-eqz v4, :cond_2

    .line 540
    move-object v4, v3

    check-cast v4, Ljava/lang/Boolean;

    invoke-virtual {v4}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v4

    .line 541
    .local v4, "booleanValue":Z
    if-eqz v4, :cond_2

    .line 542
    const/high16 v5, 0x3f800000    # 1.0f

    return v5

    .line 546
    .end local v1    # "ex":Ljava/lang/Exception;
    .end local v2    # "allValues":Ljava/util/Map;, "Ljava/util/Map<Ljava/lang/String;*>;"
    .end local v3    # "value":Ljava/lang/Object;
    .end local v4    # "booleanValue":Z
    :cond_2
    return p1
.end method

.method public static getIntegerForKey(Ljava/lang/String;I)I
    .locals 6
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "defaultValue"    # I

    .line 494
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 496
    .local v0, "settings":Landroid/content/SharedPreferences;
    :try_start_0
    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return v1

    .line 498
    :catch_0
    move-exception v1

    .line 499
    .local v1, "ex":Ljava/lang/Exception;
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 501
    invoke-interface {v0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v2

    .line 502
    .local v2, "allValues":Ljava/util/Map;, "Ljava/util/Map<Ljava/lang/String;*>;"
    invoke-interface {v2, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    .line 503
    .local v3, "value":Ljava/lang/Object;
    instance-of v4, v3, Ljava/lang/String;

    if-eqz v4, :cond_0

    .line 504
    invoke-virtual {v3}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v4

    return v4

    .line 506
    :cond_0
    instance-of v4, v3, Ljava/lang/Float;

    if-eqz v4, :cond_1

    .line 508
    move-object v4, v3

    check-cast v4, Ljava/lang/Float;

    invoke-virtual {v4}, Ljava/lang/Float;->intValue()I

    move-result v4

    return v4

    .line 510
    :cond_1
    instance-of v4, v3, Ljava/lang/Boolean;

    if-eqz v4, :cond_2

    .line 512
    move-object v4, v3

    check-cast v4, Ljava/lang/Boolean;

    invoke-virtual {v4}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v4

    .line 513
    .local v4, "booleanValue":Z
    if-eqz v4, :cond_2

    .line 514
    const/4 v5, 0x1

    return v5

    .line 518
    .end local v1    # "ex":Ljava/lang/Exception;
    .end local v2    # "allValues":Ljava/util/Map;, "Ljava/util/Map<Ljava/lang/String;*>;"
    .end local v3    # "value":Ljava/lang/Object;
    .end local v4    # "booleanValue":Z
    :cond_2
    return p1
.end method

.method public static getInternalFilesDir()Ljava/lang/String;
    .locals 1

    .line 282
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public static getObbAssetFileDescriptor(Ljava/lang/String;)[J
    .locals 8
    .param p0, "path"    # Ljava/lang/String;

    .line 367
    const/4 v0, 0x3

    new-array v0, v0, [J

    .line 368
    .local v0, "array":[J
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getObbFile()Lcom/android/vending/expansion/zipfile/ZipResourceFile;

    move-result-object v1

    if-eqz v1, :cond_0

    .line 369
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getObbFile()Lcom/android/vending/expansion/zipfile/ZipResourceFile;

    move-result-object v1

    invoke-virtual {v1, p0}, Lcom/android/vending/expansion/zipfile/ZipResourceFile;->getAssetFileDescriptor(Ljava/lang/String;)Landroid/content/res/AssetFileDescriptor;

    move-result-object v1

    .line 370
    .local v1, "descriptor":Landroid/content/res/AssetFileDescriptor;
    if-eqz v1, :cond_0

    .line 372
    :try_start_0
    invoke-virtual {v1}, Landroid/content/res/AssetFileDescriptor;->getParcelFileDescriptor()Landroid/os/ParcelFileDescriptor;

    move-result-object v2

    .line 373
    .local v2, "parcel":Landroid/os/ParcelFileDescriptor;
    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    const-string v4, "getFd"

    const/4 v5, 0x0

    new-array v6, v5, [Ljava/lang/Class;

    invoke-virtual {v3, v4, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v3

    .line 374
    .local v3, "method":Ljava/lang/reflect/Method;
    new-array v4, v5, [Ljava/lang/Object;

    invoke-virtual {v3, v2, v4}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/Integer;

    invoke-virtual {v4}, Ljava/lang/Integer;->intValue()I

    move-result v4

    int-to-long v6, v4

    aput-wide v6, v0, v5

    .line 375
    invoke-virtual {v1}, Landroid/content/res/AssetFileDescriptor;->getStartOffset()J

    move-result-wide v4

    const/4 v6, 0x1

    aput-wide v4, v0, v6

    .line 376
    invoke-virtual {v1}, Landroid/content/res/AssetFileDescriptor;->getLength()J

    move-result-wide v4

    const/4 v6, 0x2

    aput-wide v4, v0, v6
    :try_end_0
    .catch Ljava/lang/NoSuchMethodException; {:try_start_0 .. :try_end_0} :catch_2
    .catch Ljava/lang/IllegalAccessException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/reflect/InvocationTargetException; {:try_start_0 .. :try_end_0} :catch_0

    .end local v2    # "parcel":Landroid/os/ParcelFileDescriptor;
    .end local v3    # "method":Ljava/lang/reflect/Method;
    goto :goto_1

    .line 379
    :catch_0
    move-exception v2

    goto :goto_0

    :catch_1
    move-exception v2

    .line 380
    .local v2, "e":Ljava/lang/ReflectiveOperationException;
    :goto_0
    sget-object v3, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/ReflectiveOperationException;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v3, v4}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_2

    .line 377
    .end local v2    # "e":Ljava/lang/ReflectiveOperationException;
    :catch_2
    move-exception v2

    .line 378
    .local v2, "e":Ljava/lang/NoSuchMethodException;
    sget-object v3, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    const-string v4, "Accessing file descriptor directly from the OBB is only supported from Android 3.1 (API level 12) and above."

    invoke-static {v3, v4}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 381
    .end local v2    # "e":Ljava/lang/NoSuchMethodException;
    :goto_1
    nop

    .line 384
    .end local v1    # "descriptor":Landroid/content/res/AssetFileDescriptor;
    :cond_0
    :goto_2
    return-object v0
.end method

.method public static getObbFile()Lcom/android/vending/expansion/zipfile/ZipResourceFile;
    .locals 5

    .line 214
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sOBBFile:Lcom/android/vending/expansion/zipfile/ZipResourceFile;

    if-nez v0, :cond_1

    .line 215
    const/4 v0, 0x1

    .line 217
    .local v0, "versionCode":I
    const/4 v1, 0x0

    :try_start_0
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v3, 0x1c

    if-lt v2, v3, :cond_0

    .line 218
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v2

    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getPackageName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3, v1}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/pm/PackageInfo;->getLongVersionCode()J

    move-result-wide v2

    long-to-int v0, v2

    goto :goto_0

    .line 220
    :cond_0
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-virtual {v2}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v2

    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getPackageName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3, v1}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v2

    iget v2, v2, Landroid/content/pm/PackageInfo;->versionCode:I
    :try_end_0
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_0 .. :try_end_0} :catch_0

    move v0, v2

    .line 224
    :goto_0
    goto :goto_1

    .line 222
    :catch_0
    move-exception v2

    .line 223
    .local v2, "e":Landroid/content/pm/PackageManager$NameNotFoundException;
    sget-object v3, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v2}, Landroid/content/pm/PackageManager$NameNotFoundException;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v3, v4}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 227
    .end local v2    # "e":Landroid/content/pm/PackageManager$NameNotFoundException;
    :goto_1
    :try_start_1
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v2

    invoke-static {v2, v0, v1}, Lcom/android/vending/expansion/zipfile/APKExpansionSupport;->getAPKExpansionZipFile(Landroid/content/Context;II)Lcom/android/vending/expansion/zipfile/ZipResourceFile;

    move-result-object v1

    sput-object v1, Ldev/axmol/lib/AxmolEngine;->sOBBFile:Lcom/android/vending/expansion/zipfile/ZipResourceFile;
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1

    .line 230
    goto :goto_2

    .line 228
    :catch_1
    move-exception v1

    .line 229
    .local v1, "e":Ljava/io/IOException;
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/io/IOException;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 233
    .end local v0    # "versionCode":I
    .end local v1    # "e":Ljava/io/IOException;
    :cond_1
    :goto_2
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sOBBFile:Lcom/android/vending/expansion/zipfile/ZipResourceFile;

    return-object v0
.end method

.method public static getOnActivityResultListeners()Ljava/util/Set;
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()",
            "Ljava/util/Set<",
            "Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;",
            ">;"
        }
    .end annotation

    .line 249
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->onActivityResultListeners:Ljava/util/Set;

    return-object v0
.end method

.method public static getPackageName()Ljava/lang/String;
    .locals 1

    .line 279
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sPackageName:Ljava/lang/String;

    return-object v0
.end method

.method private static getPathToOBB(Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .param p0, "pathToOBB"    # Ljava/lang/String;

    .line 200
    new-instance v0, Ljava/io/File;

    invoke-direct {v0, p0}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    new-instance v1, Ldev/axmol/lib/AxmolEngine$2;

    invoke-direct {v1}, Ldev/axmol/lib/AxmolEngine$2;-><init>()V

    invoke-virtual {v0, v1}, Ljava/io/File;->list(Ljava/io/FilenameFilter;)[Ljava/lang/String;

    move-result-object v0

    .line 206
    .local v0, "fileNames":[Ljava/lang/String;
    const-string v1, ""

    .line 207
    .local v1, "fullPathToOBB":Ljava/lang/String;
    if-eqz v0, :cond_0

    array-length v2, v0

    if-lez v2, :cond_0

    .line 208
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "/"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const/4 v3, 0x0

    aget-object v3, v0, v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 209
    :cond_0
    return-object v1
.end method

.method public static getPhysicalOrientation()I
    .locals 9

    .line 978
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "sensor"

    invoke-virtual {v0, v1}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/hardware/SensorManager;

    .line 979
    .local v0, "sm":Landroid/hardware/SensorManager;
    const/16 v1, 0xb

    invoke-virtual {v0, v1}, Landroid/hardware/SensorManager;->getDefaultSensor(I)Landroid/hardware/Sensor;

    move-result-object v1

    .line 980
    .local v1, "rotationVector":Landroid/hardware/Sensor;
    const/4 v2, 0x0

    if-nez v1, :cond_0

    .line 981
    return v2

    .line 984
    :cond_0
    new-instance v3, Ljava/util/concurrent/CountDownLatch;

    const/4 v4, 0x1

    invoke-direct {v3, v4}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    .line 985
    .local v3, "latch":Ljava/util/concurrent/CountDownLatch;
    new-array v4, v4, [I

    .line 986
    .local v4, "result":[I
    new-instance v5, Ldev/axmol/lib/AxmolEngine$5;

    invoke-direct {v5, v4, v0, v3}, Ldev/axmol/lib/AxmolEngine$5;-><init>([ILandroid/hardware/SensorManager;Ljava/util/concurrent/CountDownLatch;)V

    .line 1021
    .local v5, "listener":Landroid/hardware/SensorEventListener;
    const/4 v6, 0x2

    invoke-virtual {v0, v5, v1, v6}, Landroid/hardware/SensorManager;->registerListener(Landroid/hardware/SensorEventListener;Landroid/hardware/Sensor;I)Z

    .line 1024
    :try_start_0
    sget-object v6, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v7, 0x1f4

    invoke-virtual {v3, v7, v8, v6}, Ljava/util/concurrent/CountDownLatch;->await(JLjava/util/concurrent/TimeUnit;)Z
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    .line 1027
    goto :goto_0

    .line 1025
    :catch_0
    move-exception v6

    .line 1026
    .local v6, "e":Ljava/lang/InterruptedException;
    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/Thread;->interrupt()V

    .line 1029
    .end local v6    # "e":Ljava/lang/InterruptedException;
    :goto_0
    aget v2, v4, v2

    return v2
.end method

.method public static getSDKVersion()I
    .locals 1

    .line 781
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    return v0
.end method

.method public static getSafeInsets()[I
    .locals 6

    .line 667
    const/4 v0, 0x0

    filled-new-array {v0, v0, v0, v0}, [I

    move-result-object v1

    .line 668
    .local v1, "safeInsets":[I
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v3, 0x1c

    if-lt v2, v3, :cond_0

    .line 669
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v2}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v2

    .line 670
    .local v2, "cocosWindow":Landroid/view/Window;
    invoke-virtual {v2}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v3

    invoke-virtual {v3}, Landroid/view/View;->getRootWindowInsets()Landroid/view/WindowInsets;

    move-result-object v3

    invoke-virtual {v3}, Landroid/view/WindowInsets;->getDisplayCutout()Landroid/view/DisplayCutout;

    move-result-object v3

    .line 672
    .local v3, "displayCutout":Landroid/view/DisplayCutout;
    if-eqz v3, :cond_0

    .line 673
    invoke-virtual {v3}, Landroid/view/DisplayCutout;->getBoundingRects()Ljava/util/List;

    move-result-object v4

    .line 675
    .local v4, "rects":Ljava/util/List;, "Ljava/util/List<Landroid/graphics/Rect;>;"
    if-eqz v4, :cond_0

    invoke-interface {v4}, Ljava/util/List;->isEmpty()Z

    move-result v5

    if-nez v5, :cond_0

    .line 676
    invoke-virtual {v3}, Landroid/view/DisplayCutout;->getSafeInsetBottom()I

    move-result v5

    aput v5, v1, v0

    .line 677
    const/4 v0, 0x1

    invoke-virtual {v3}, Landroid/view/DisplayCutout;->getSafeInsetLeft()I

    move-result v5

    aput v5, v1, v0

    .line 678
    const/4 v0, 0x2

    invoke-virtual {v3}, Landroid/view/DisplayCutout;->getSafeInsetRight()I

    move-result v5

    aput v5, v1, v0

    .line 679
    const/4 v0, 0x3

    invoke-virtual {v3}, Landroid/view/DisplayCutout;->getSafeInsetTop()I

    move-result v5

    aput v5, v1, v0

    .line 684
    .end local v2    # "cocosWindow":Landroid/view/Window;
    .end local v3    # "displayCutout":Landroid/view/DisplayCutout;
    .end local v4    # "rects":Ljava/util/List;, "Ljava/util/List<Landroid/graphics/Rect;>;"
    :cond_0
    return-object v1
.end method

.method public static getStringForKey(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "defaultValue"    # Ljava/lang/String;

    .line 555
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 557
    .local v0, "settings":Landroid/content/SharedPreferences;
    :try_start_0
    invoke-interface {v0, p0, p1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object v1

    .line 559
    :catch_0
    move-exception v1

    .line 560
    .local v1, "ex":Ljava/lang/Exception;
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/Exception;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 562
    invoke-interface {v0}, Landroid/content/SharedPreferences;->getAll()Ljava/util/Map;

    move-result-object v2

    invoke-interface {v2, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    invoke-static {v2}, Ljava/util/Objects;->requireNonNull(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object v2

    return-object v2
.end method

.method public static getSupportedOrientations()I
    .locals 4

    .line 903
    sget v0, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    const/4 v1, -0x1

    if-eq v0, v1, :cond_0

    .line 904
    sget v0, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    return v0

    .line 907
    :cond_0
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const/16 v1, 0xf

    if-nez v0, :cond_1

    .line 908
    sput v1, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 909
    sget v0, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    return v0

    .line 913
    :cond_1
    :try_start_0
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    .line 914
    .local v0, "pm":Landroid/content/pm/PackageManager;
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    .line 915
    invoke-virtual {v2}, Landroid/app/Activity;->getComponentName()Landroid/content/ComponentName;

    move-result-object v2

    .line 914
    const/16 v3, 0x80

    invoke-virtual {v0, v2, v3}, Landroid/content/pm/PackageManager;->getActivityInfo(Landroid/content/ComponentName;I)Landroid/content/pm/ActivityInfo;

    move-result-object v2

    .line 919
    .local v2, "info":Landroid/content/pm/ActivityInfo;
    iget v3, v2, Landroid/content/pm/ActivityInfo;->screenOrientation:I

    packed-switch v3, :pswitch_data_0

    .line 942
    :pswitch_0
    sput v1, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    goto :goto_0

    .line 924
    :pswitch_1
    const/4 v3, 0x2

    sput v3, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 925
    goto :goto_0

    .line 933
    :pswitch_2
    const/16 v3, 0x8

    sput v3, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 934
    goto :goto_0

    .line 927
    :pswitch_3
    const/4 v3, 0x3

    sput v3, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 928
    goto :goto_0

    .line 936
    :pswitch_4
    const/16 v3, 0xc

    sput v3, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 937
    goto :goto_0

    .line 939
    :pswitch_5
    const/4 v3, 0x5

    sput v3, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 940
    goto :goto_0

    .line 921
    :pswitch_6
    const/4 v3, 0x1

    sput v3, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 922
    goto :goto_0

    .line 930
    :pswitch_7
    const/4 v3, 0x4

    sput v3, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I
    :try_end_0
    .catch Landroid/content/pm/PackageManager$NameNotFoundException; {:try_start_0 .. :try_end_0} :catch_0

    .line 931
    nop

    .line 948
    .end local v0    # "pm":Landroid/content/pm/PackageManager;
    .end local v2    # "info":Landroid/content/pm/ActivityInfo;
    :goto_0
    goto :goto_1

    .line 945
    :catch_0
    move-exception v0

    .line 946
    .local v0, "e":Landroid/content/pm/PackageManager$NameNotFoundException;
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    invoke-virtual {v0}, Landroid/content/pm/PackageManager$NameNotFoundException;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;)I

    .line 947
    sput v1, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    .line 950
    .end local v0    # "e":Landroid/content/pm/PackageManager$NameNotFoundException;
    :goto_1
    sget v0, Ldev/axmol/lib/AxmolEngine;->sSupportedOrientationMask:I

    return v0

    nop

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_7
        :pswitch_6
        :pswitch_0
        :pswitch_0
        :pswitch_5
        :pswitch_0
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
    .end packed-switch
.end method

.method public static getVersion()Ljava/lang/String;
    .locals 3

    .line 348
    :try_start_0
    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    invoke-static {}, Ldev/axmol/lib/AxmolActivity;->getContext()Landroid/content/Context;

    move-result-object v1

    invoke-virtual {v1}, Landroid/content/Context;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/content/pm/PackageManager;->getPackageInfo(Ljava/lang/String;I)Landroid/content/pm/PackageInfo;

    move-result-object v0

    iget-object v0, v0, Landroid/content/pm/PackageInfo;->versionName:Ljava/lang/String;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object v0

    .line 349
    :catch_0
    move-exception v0

    .line 350
    .local v0, "e":Ljava/lang/Exception;
    const-string v1, ""

    return-object v1
.end method

.method public static hasSoftKeys()Z
    .locals 10

    .line 738
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    const/4 v2, 0x0

    const/4 v3, 0x1

    if-lt v0, v1, :cond_2

    .line 739
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-class v1, Landroid/view/WindowManager;

    invoke-virtual {v0, v1}, Landroid/app/Activity;->getSystemService(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/view/WindowManager;

    .line 740
    .local v0, "windowManager":Landroid/view/WindowManager;
    invoke-interface {v0}, Landroid/view/WindowManager;->getCurrentWindowMetrics()Landroid/view/WindowMetrics;

    move-result-object v1

    .line 742
    .local v1, "windowMetrics":Landroid/view/WindowMetrics;
    invoke-virtual {v1}, Landroid/view/WindowMetrics;->getWindowInsets()Landroid/view/WindowInsets;

    move-result-object v4

    .line 743
    invoke-static {}, Landroid/view/WindowInsets$Type;->navigationBars()I

    move-result v5

    invoke-virtual {v4, v5}, Landroid/view/WindowInsets;->getInsetsIgnoringVisibility(I)Landroid/graphics/Insets;

    move-result-object v4

    .line 745
    .local v4, "insets":Landroid/graphics/Insets;
    iget v5, v4, Landroid/graphics/Insets;->top:I

    if-gtz v5, :cond_0

    iget v5, v4, Landroid/graphics/Insets;->bottom:I

    if-gtz v5, :cond_0

    iget v5, v4, Landroid/graphics/Insets;->left:I

    if-gtz v5, :cond_0

    iget v5, v4, Landroid/graphics/Insets;->right:I

    if-lez v5, :cond_1

    :cond_0
    const/4 v2, 0x1

    .line 747
    .end local v0    # "windowManager":Landroid/view/WindowManager;
    .end local v1    # "windowMetrics":Landroid/view/WindowMetrics;
    .end local v4    # "insets":Landroid/graphics/Insets;
    .local v2, "hasSoftwareKeys":Z
    :cond_1
    goto :goto_0

    .end local v2    # "hasSoftwareKeys":Z
    :cond_2
    nop

    .line 748
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getWindowManager()Landroid/view/WindowManager;

    move-result-object v0

    invoke-interface {v0}, Landroid/view/WindowManager;->getDefaultDisplay()Landroid/view/Display;

    move-result-object v0

    .line 750
    .local v0, "display":Landroid/view/Display;
    new-instance v1, Landroid/util/DisplayMetrics;

    invoke-direct {v1}, Landroid/util/DisplayMetrics;-><init>()V

    .line 751
    .local v1, "realDisplayMetrics":Landroid/util/DisplayMetrics;
    invoke-virtual {v0, v1}, Landroid/view/Display;->getRealMetrics(Landroid/util/DisplayMetrics;)V

    .line 753
    iget v4, v1, Landroid/util/DisplayMetrics;->heightPixels:I

    .line 754
    .local v4, "realHeight":I
    iget v5, v1, Landroid/util/DisplayMetrics;->widthPixels:I

    .line 756
    .local v5, "realWidth":I
    new-instance v6, Landroid/util/DisplayMetrics;

    invoke-direct {v6}, Landroid/util/DisplayMetrics;-><init>()V

    .line 757
    .local v6, "displayMetrics":Landroid/util/DisplayMetrics;
    invoke-virtual {v0, v6}, Landroid/view/Display;->getMetrics(Landroid/util/DisplayMetrics;)V

    .line 759
    iget v7, v6, Landroid/util/DisplayMetrics;->heightPixels:I

    .line 760
    .local v7, "displayHeight":I
    iget v8, v6, Landroid/util/DisplayMetrics;->widthPixels:I

    .line 762
    .local v8, "displayWidth":I
    sub-int v9, v5, v8

    if-gtz v9, :cond_3

    sub-int v9, v4, v7

    if-lez v9, :cond_4

    :cond_3
    const/4 v2, 0x1

    .line 764
    .end local v0    # "display":Landroid/view/Display;
    .end local v1    # "realDisplayMetrics":Landroid/util/DisplayMetrics;
    .end local v4    # "realHeight":I
    .end local v5    # "realWidth":I
    .end local v6    # "displayMetrics":Landroid/util/DisplayMetrics;
    .end local v7    # "displayHeight":I
    .end local v8    # "displayWidth":I
    .restart local v2    # "hasSoftwareKeys":Z
    :cond_4
    nop

    .line 769
    :goto_0
    return v2
.end method

.method public static impactOccurred(I)V
    .locals 1
    .param p0, "style"    # I

    .line 335
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v0, p0}, Ldev/axmol/lib/AxmolActivity;->impactOccurred(I)V

    .line 336
    return-void
.end method

.method public static init(Landroid/app/Activity;)V
    .locals 7
    .param p0, "activity"    # Landroid/app/Activity;

    .line 148
    sput-object p0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    .line 149
    move-object v0, p0

    check-cast v0, Ldev/axmol/lib/AxmolEngine$AxmolEngineListener;

    sput-object v0, Ldev/axmol/lib/AxmolEngine;->sAxmolEngineListener:Ldev/axmol/lib/AxmolEngine$AxmolEngineListener;

    .line 150
    sget-boolean v0, Ldev/axmol/lib/AxmolEngine;->sInited:Z

    if-nez v0, :cond_2

    .line 152
    invoke-virtual {p0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    .line 153
    .local v0, "pm":Landroid/content/pm/PackageManager;
    const-string v1, "android.hardware.audio.low_latency"

    invoke-virtual {v0, v1}, Landroid/content/pm/PackageManager;->hasSystemFeature(Ljava/lang/String;)Z

    move-result v1

    .line 154
    .local v1, "isSupportLowLatency":Z
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->TAG:Ljava/lang/String;

    sget v3, Landroid/os/Build$VERSION;->SDK_INT:I

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    if-eqz v1, :cond_0

    const-string v4, "true"

    goto :goto_0

    :cond_0
    const-string v4, "false"

    :goto_0
    const/4 v5, 0x2

    new-array v5, v5, [Ljava/lang/Object;

    const/4 v6, 0x0

    aput-object v3, v5, v6

    const/4 v3, 0x1

    aput-object v4, v5, v3

    const-string v4, "android version is %d, isSupportLowLatency: %s"

    invoke-static {v4, v5}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v4

    invoke-static {v2, v4}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 156
    invoke-virtual {p0}, Landroid/app/Activity;->getApplicationInfo()Landroid/content/pm/ApplicationInfo;

    move-result-object v2

    .line 158
    .local v2, "applicationInfo":Landroid/content/pm/ApplicationInfo;
    iget-object v4, v2, Landroid/content/pm/ApplicationInfo;->packageName:Ljava/lang/String;

    sput-object v4, Ldev/axmol/lib/AxmolEngine;->sPackageName:Ljava/lang/String;

    .line 160
    invoke-virtual {p0}, Landroid/app/Activity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v4

    sput-object v4, Ldev/axmol/lib/AxmolEngine;->sAssetManager:Landroid/content/res/AssetManager;

    .line 161
    sget-object v4, Ldev/axmol/lib/AxmolEngine;->sAssetManager:Landroid/content/res/AssetManager;

    invoke-static {p0, v4}, Ldev/axmol/lib/AxmolEngine;->nativeSetContext(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 163
    invoke-static {p0}, Ldev/axmol/lib/AxmolMediaEngine;->setContext(Landroid/app/Activity;)V

    .line 165
    invoke-static {p0}, Ldev/axmol/lib/BitmapHelper;->setContext(Landroid/content/Context;)V

    .line 167
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v5, 0x1f

    if-lt v4, v5, :cond_1

    .line 168
    const-string v4, "vibrator_manager"

    invoke-virtual {p0, v4}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Landroid/os/VibratorManager;

    .line 169
    .local v4, "vibratorManager":Landroid/os/VibratorManager;
    invoke-virtual {v4}, Landroid/os/VibratorManager;->getDefaultVibrator()Landroid/os/Vibrator;

    move-result-object v5

    sput-object v5, Ldev/axmol/lib/AxmolEngine;->sVibrateService:Landroid/os/Vibrator;

    .line 170
    .end local v4    # "vibratorManager":Landroid/os/VibratorManager;
    goto :goto_1

    .line 171
    :cond_1
    const-string v4, "vibrator"

    invoke-virtual {p0, v4}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Landroid/os/Vibrator;

    sput-object v4, Ldev/axmol/lib/AxmolEngine;->sVibrateService:Landroid/os/Vibrator;

    .line 173
    :goto_1
    sput-boolean v3, Ldev/axmol/lib/AxmolEngine;->sInited:Z

    .line 175
    .end local v0    # "pm":Landroid/content/pm/PackageManager;
    .end local v1    # "isSupportLowLatency":Z
    .end local v2    # "applicationInfo":Landroid/content/pm/ApplicationInfo;
    :cond_2
    return-void
.end method

.method public static isActivityVisible()Z
    .locals 1

    .line 253
    sget-boolean v0, Ldev/axmol/lib/AxmolEngine;->sActivityVisible:Z

    return v0
.end method

.method public static isCutoutEnabled()Z
    .locals 4

    .line 652
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1c

    const/4 v2, 0x0

    if-lt v0, v1, :cond_1

    .line 653
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/Window;->getAttributes()Landroid/view/WindowManager$LayoutParams;

    move-result-object v0

    .line 654
    .local v0, "lp":Landroid/view/WindowManager$LayoutParams;
    iget v1, v0, Landroid/view/WindowManager$LayoutParams;->layoutInDisplayCutoutMode:I

    const/4 v3, 0x1

    if-ne v1, v3, :cond_0

    const/4 v2, 0x1

    :cond_0
    return v2

    .line 657
    .end local v0    # "lp":Landroid/view/WindowManager$LayoutParams;
    :cond_1
    return v2
.end method

.method public static isScreenRound()Z
    .locals 2

    .line 636
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    .line 637
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getResources()Landroid/content/res/Resources;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/res/Configuration;->isScreenRound()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 638
    const/4 v0, 0x1

    return v0

    .line 642
    :cond_0
    const/4 v0, 0x0

    return v0
.end method

.method public static native nativeCall0(JJ)V
.end method

.method private static native nativeRunOnGLThread(Ljava/lang/Object;)V
.end method

.method private static native nativeSetContext(Ljava/lang/Object;Ljava/lang/Object;)V
.end method

.method private static native nativeSetEditTextDialogResult([B)V
.end method

.method public static notificationOccurred(I)V
    .locals 1
    .param p0, "type"    # I

    .line 339
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v0, p0}, Ldev/axmol/lib/AxmolActivity;->notificationOccurred(I)V

    .line 340
    return-void
.end method

.method public static onExit()V
    .locals 1

    .line 405
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->finishAndRemoveTask()V

    .line 406
    return-void
.end method

.method public static onPause()V
    .locals 1

    .line 398
    const/4 v0, 0x0

    sput-boolean v0, Ldev/axmol/lib/AxmolEngine;->sActivityVisible:Z

    .line 399
    sget-boolean v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometerEnabled:Z

    if-eqz v0, :cond_0

    .line 400
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolAccelerometer;->disable()V

    .line 402
    :cond_0
    return-void
.end method

.method public static onResume()V
    .locals 1

    .line 388
    const/4 v0, 0x1

    sput-boolean v0, Ldev/axmol/lib/AxmolEngine;->sActivityVisible:Z

    .line 389
    sget-boolean v0, Ldev/axmol/lib/AxmolEngine;->sAccelerometerEnabled:Z

    if-eqz v0, :cond_0

    .line 390
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolAccelerometer;->enableAccel()V

    .line 392
    :cond_0
    sget-boolean v0, Ldev/axmol/lib/AxmolEngine;->sCompassEnabled:Z

    if-eqz v0, :cond_1

    .line 393
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolAccelerometer;->enableCompass()V

    .line 395
    :cond_1
    return-void
.end method

.method public static openURL(Ljava/lang/String;)Z
    .locals 3
    .param p0, "url"    # Ljava/lang/String;

    .line 355
    const/4 v0, 0x0

    .line 357
    .local v0, "ret":Z
    :try_start_0
    new-instance v1, Landroid/content/Intent;

    const-string v2, "android.intent.action.VIEW"

    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    .line 358
    .local v1, "i":Landroid/content/Intent;
    invoke-static {p0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/content/Intent;->setData(Landroid/net/Uri;)Landroid/content/Intent;

    .line 359
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v2, v1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 360
    const/4 v0, 0x1

    .line 362
    .end local v1    # "i":Landroid/content/Intent;
    goto :goto_0

    .line 361
    :catch_0
    move-exception v1

    .line 363
    :goto_0
    return v0
.end method

.method public static queueOperation(JJ)V
    .locals 2
    .param p0, "op"    # J
    .param p2, "param"    # J

    .line 136
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolActivity;->getGLSurfaceView()Ldev/axmol/lib/AxmolGLSurfaceView;

    move-result-object v0

    new-instance v1, Ldev/axmol/lib/AxmolEngine$1;

    invoke-direct {v1, p0, p1, p2, p3}, Ldev/axmol/lib/AxmolEngine$1;-><init>(JJ)V

    invoke-virtual {v0, v1}, Ldev/axmol/lib/AxmolGLSurfaceView;->queueEvent(Ljava/lang/Runnable;)V

    .line 142
    return-void
.end method

.method public static removeOnActivityResultListener(Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;)V
    .locals 1
    .param p0, "listener"    # Ldev/axmol/lib/AxmolEngine$OnActivityResultListener;

    .line 245
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->onActivityResultListeners:Ljava/util/Set;

    invoke-interface {v0, p0}, Ljava/util/Set;->remove(Ljava/lang/Object;)Z

    .line 246
    return-void
.end method

.method public static restartProcess()V
    .locals 1

    .line 785
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-static {v0}, Lcom/jakewharton/processphoenix/ProcessPhoenix;->triggerRebirth(Landroid/content/Context;)V

    .line 786
    return-void
.end method

.method public static runOnGLThread(Ljava/lang/Runnable;)V
    .locals 0
    .param p0, "r"    # Ljava/lang/Runnable;

    .line 128
    invoke-static {p0}, Ldev/axmol/lib/AxmolEngine;->nativeRunOnGLThread(Ljava/lang/Object;)V

    .line 129
    return-void
.end method

.method public static runOnUiThread(Ljava/lang/Runnable;)V
    .locals 1
    .param p0, "r"    # Ljava/lang/Runnable;

    .line 132
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    invoke-virtual {v0, p0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 133
    return-void
.end method

.method public static selectionChanged()V
    .locals 1

    .line 343
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v0}, Ldev/axmol/lib/AxmolActivity;->selectionChanged()V

    .line 344
    return-void
.end method

.method public static setAccelerometerInterval(F)V
    .locals 1
    .param p0, "interval"    # F

    .line 312
    invoke-static {}, Ldev/axmol/lib/AxmolEngine;->getAccelerometer()Ldev/axmol/lib/AxmolAccelerometer;

    move-result-object v0

    invoke-virtual {v0, p0}, Ldev/axmol/lib/AxmolAccelerometer;->setInterval(F)V

    .line 313
    return-void
.end method

.method public static setBoolForKey(Ljava/lang/String;Z)V
    .locals 3
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "value"    # Z

    .line 567
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 568
    .local v0, "settings":Landroid/content/SharedPreferences;
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 569
    .local v1, "editor":Landroid/content/SharedPreferences$Editor;
    invoke-interface {v1, p0, p1}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    .line 570
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 571
    return-void
.end method

.method public static setDoubleForKey(Ljava/lang/String;D)V
    .locals 3
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "value"    # D

    .line 589
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 590
    .local v0, "settings":Landroid/content/SharedPreferences;
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 591
    .local v1, "editor":Landroid/content/SharedPreferences$Editor;
    double-to-float v2, p1

    invoke-interface {v1, p0, v2}, Landroid/content/SharedPreferences$Editor;->putFloat(Ljava/lang/String;F)Landroid/content/SharedPreferences$Editor;

    .line 592
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 593
    return-void
.end method

.method public static setEditTextDialogResult(Ljava/lang/String;)V
    .locals 2
    .param p0, "pResult"    # Ljava/lang/String;

    .line 414
    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v0

    .line 416
    .local v0, "bytesUTF8":[B
    new-instance v1, Ldev/axmol/lib/AxmolEngine$3;

    invoke-direct {v1, v0}, Ldev/axmol/lib/AxmolEngine$3;-><init>([B)V

    invoke-static {v1}, Ldev/axmol/lib/AxmolEngine;->runOnGLThread(Ljava/lang/Runnable;)V

    .line 422
    return-void
.end method

.method public static setFloatForKey(Ljava/lang/String;F)V
    .locals 3
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "value"    # F

    .line 581
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 582
    .local v0, "settings":Landroid/content/SharedPreferences;
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 583
    .local v1, "editor":Landroid/content/SharedPreferences$Editor;
    invoke-interface {v1, p0, p1}, Landroid/content/SharedPreferences$Editor;->putFloat(Ljava/lang/String;F)Landroid/content/SharedPreferences$Editor;

    .line 584
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 585
    return-void
.end method

.method public static setIntegerForKey(Ljava/lang/String;I)V
    .locals 3
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "value"    # I

    .line 574
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 575
    .local v0, "settings":Landroid/content/SharedPreferences;
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 576
    .local v1, "editor":Landroid/content/SharedPreferences$Editor;
    invoke-interface {v1, p0, p1}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;

    .line 577
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 578
    return-void
.end method

.method public static setKeepScreenOn(Z)V
    .locals 1
    .param p0, "value"    # Z

    .line 321
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    check-cast v0, Ldev/axmol/lib/AxmolActivity;

    invoke-virtual {v0, p0}, Ldev/axmol/lib/AxmolActivity;->setKeepScreenOn(Z)V

    .line 322
    return-void
.end method

.method public static setPreferredOrientation(I)V
    .locals 2
    .param p0, "orientation"    # I

    .line 854
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    if-nez v0, :cond_0

    return-void

    .line 857
    :cond_0
    packed-switch p0, :pswitch_data_0

    .line 883
    const/4 v0, -0x1

    .local v0, "androidOrientation":I
    goto :goto_0

    .line 880
    .end local v0    # "androidOrientation":I
    :pswitch_0
    const/16 v0, 0xa

    .line 881
    .restart local v0    # "androidOrientation":I
    goto :goto_0

    .line 877
    .end local v0    # "androidOrientation":I
    :pswitch_1
    const/4 v0, 0x4

    .line 878
    .restart local v0    # "androidOrientation":I
    goto :goto_0

    .line 874
    .end local v0    # "androidOrientation":I
    :pswitch_2
    const/4 v0, 0x6

    .line 875
    .restart local v0    # "androidOrientation":I
    goto :goto_0

    .line 871
    .end local v0    # "androidOrientation":I
    :pswitch_3
    const/16 v0, 0x8

    .line 872
    .restart local v0    # "androidOrientation":I
    goto :goto_0

    .line 868
    .end local v0    # "androidOrientation":I
    :pswitch_4
    const/4 v0, 0x0

    .line 869
    .restart local v0    # "androidOrientation":I
    goto :goto_0

    .line 865
    .end local v0    # "androidOrientation":I
    :pswitch_5
    const/4 v0, 0x7

    .line 866
    .restart local v0    # "androidOrientation":I
    goto :goto_0

    .line 862
    .end local v0    # "androidOrientation":I
    :pswitch_6
    const/16 v0, 0x9

    .line 863
    .restart local v0    # "androidOrientation":I
    goto :goto_0

    .line 859
    .end local v0    # "androidOrientation":I
    :pswitch_7
    const/4 v0, 0x1

    .line 860
    .restart local v0    # "androidOrientation":I
    nop

    .line 887
    :goto_0
    new-instance v1, Ldev/axmol/lib/AxmolEngine$4;

    invoke-direct {v1, v0}, Ldev/axmol/lib/AxmolEngine$4;-><init>(I)V

    invoke-static {v1}, Ldev/axmol/lib/AxmolEngine;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 893
    return-void

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method public static setStringForKey(Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    .param p0, "key"    # Ljava/lang/String;
    .param p1, "value"    # Ljava/lang/String;

    .line 596
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sActivity:Landroid/app/Activity;

    const-string v1, "AXPrefsFile"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    .line 597
    .local v0, "settings":Landroid/content/SharedPreferences;
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    .line 598
    .local v1, "editor":Landroid/content/SharedPreferences$Editor;
    invoke-interface {v1, p0, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    .line 599
    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 600
    return-void
.end method

.method private static showDialog(Ljava/lang/String;Ljava/lang/String;)V
    .locals 1
    .param p0, "pTitle"    # Ljava/lang/String;
    .param p1, "pMessage"    # Ljava/lang/String;

    .line 409
    sget-object v0, Ldev/axmol/lib/AxmolEngine;->sAxmolEngineListener:Ldev/axmol/lib/AxmolEngine$AxmolEngineListener;

    invoke-interface {v0, p0, p1}, Ldev/axmol/lib/AxmolEngine$AxmolEngineListener;->showDialog(Ljava/lang/String;Ljava/lang/String;)V

    .line 410
    return-void
.end method

.method public static vibrate(F)V
    .locals 4
    .param p0, "duration"    # F

    .line 326
    const/high16 v0, 0x447a0000    # 1000.0f

    mul-float v0, v0, p0

    float-to-long v0, v0

    .line 327
    .local v0, "milliseconds":J
    sget v2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v3, 0x1a

    if-lt v2, v3, :cond_0

    .line 328
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->sVibrateService:Landroid/os/Vibrator;

    const/4 v3, -0x1

    invoke-static {v0, v1, v3}, Landroid/os/VibrationEffect;->createOneShot(JI)Landroid/os/VibrationEffect;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/os/Vibrator;->vibrate(Landroid/os/VibrationEffect;)V

    goto :goto_0

    .line 330
    :cond_0
    sget-object v2, Ldev/axmol/lib/AxmolEngine;->sVibrateService:Landroid/os/Vibrator;

    invoke-virtual {v2, v0, v1}, Landroid/os/Vibrator;->vibrate(J)V

    .line 332
    :goto_0
    return-void
.end method
