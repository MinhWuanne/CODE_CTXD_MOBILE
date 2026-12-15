.class public Ldev/axmol/lib/AxmolHandler$DialogMessage;
.super Ljava/lang/Object;
.source "AxmolHandler.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ldev/axmol/lib/AxmolHandler;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x9
    name = "DialogMessage"
.end annotation


# instance fields
.field public message:Ljava/lang/String;

.field public title:Ljava/lang/String;


# direct methods
.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .param p1, "title"    # Ljava/lang/String;
    .param p2, "message"    # Ljava/lang/String;

    .line 99
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 100
    iput-object p1, p0, Ldev/axmol/lib/AxmolHandler$DialogMessage;->title:Ljava/lang/String;

    .line 101
    iput-object p2, p0, Ldev/axmol/lib/AxmolHandler$DialogMessage;->message:Ljava/lang/String;

    .line 102
    return-void
.end method
