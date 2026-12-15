.class public final synthetic Landroidx/media3/datasource/PlaceholderDataSource$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroidx/media3/datasource/DataSource$Factory;


# annotations
.annotation runtime Lcom/android/tools/r8/annotations/LambdaMethod;
    holder = "Landroidx/media3/datasource/PlaceholderDataSource;"
    method = "<init>"
    proto = "()V"
.end annotation

.annotation build Lcom/android/tools/r8/annotations/SynthesizedClassV2;
    apiLevel = -0x2
    kind = 0x1c
    versionHash = "3b119036505a817327d30bbe4a430e8676906c2ab0a3363856806bcd3b289007"
.end annotation


# direct methods
.method public synthetic constructor <init>()V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public final createDataSource()Landroidx/media3/datasource/DataSource;
    .locals 1

    .line 0
    invoke-static {}, Landroidx/media3/datasource/PlaceholderDataSource;->$r8$lambda$HDM3559DY8vWpsat317RpDbLVt0()Landroidx/media3/datasource/PlaceholderDataSource;

    move-result-object v0

    check-cast v0, Landroidx/media3/datasource/DataSource;

    return-object v0
.end method
