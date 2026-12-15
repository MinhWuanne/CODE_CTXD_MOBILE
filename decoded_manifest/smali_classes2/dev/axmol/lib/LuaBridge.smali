.class public Ldev/axmol/lib/LuaBridge;
.super Ljava/lang/Object;
.source "LuaBridge.java"


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 28
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static native callLuaFunctionWithString(ILjava/lang/String;)I
.end method

.method public static native callLuaGlobalFunctionWithString(Ljava/lang/String;Ljava/lang/String;)I
.end method

.method public static native releaseLuaFunction(I)I
.end method

.method public static native retainLuaFunction(I)I
.end method
