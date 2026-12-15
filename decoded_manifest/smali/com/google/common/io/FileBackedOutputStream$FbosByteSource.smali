.class final Lcom/google/common/io/FileBackedOutputStream$FbosByteSource;
.super Lcom/google/common/io/ByteSource;
.source "FileBackedOutputStream.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/google/common/io/FileBackedOutputStream;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "FbosByteSource"
.end annotation


# instance fields
.field final state:Lcom/google/common/io/FileBackedOutputStream$State;


# direct methods
.method constructor <init>(Lcom/google/common/io/FileBackedOutputStream$State;)V
    .locals 0
    .param p1, "state"    # Lcom/google/common/io/FileBackedOutputStream$State;
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x0
        }
        names = {
            "state"
        }
    .end annotation

    .line 158
    invoke-direct {p0}, Lcom/google/common/io/ByteSource;-><init>()V

    .line 159
    iput-object p1, p0, Lcom/google/common/io/FileBackedOutputStream$FbosByteSource;->state:Lcom/google/common/io/FileBackedOutputStream$State;

    .line 160
    return-void
.end method


# virtual methods
.method public openStream()Ljava/io/InputStream;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 164
    iget-object v0, p0, Lcom/google/common/io/FileBackedOutputStream$FbosByteSource;->state:Lcom/google/common/io/FileBackedOutputStream$State;

    invoke-virtual {v0}, Lcom/google/common/io/FileBackedOutputStream$State;->openInputStream()Ljava/io/InputStream;

    move-result-object v0

    return-object v0
.end method
