HwUtils = HwUtils or {}

function HwUtils.Init()
    HwUtils.udid       = ""
    HwUtils.vid        = ""

    HwUtils.deviceId               = ""
    HwUtils.deviceName             = ""
    HwUtils.deviceOsVersion        = ""

    HwUtils.GetUdid()
    HwUtils.GetVid()
    HwUtils.GetDeviceId()
    HwUtils.GetDeviceName()
    HwUtils.GetDeviceOsVersion()

    print("trace:udid="..HwUtils.udid)
    print("trace:vid="..HwUtils.vid)
    print("trace:deviceId="..HwUtils.deviceId)
    print("trace:deviceName="..HwUtils.deviceName)
    print("trace:deviceOsVersion="..HwUtils.deviceOsVersion)
end

function HwUtils.Start()
end

function HwUtils.Over()
end

function HwUtils.Free()
end

function HwUtils.GetUdid()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local func = function(arg) HwUtils.udid = arg end
        SdkMgr.luaoc.callStaticMethod("RootViewController", "getADUid", { func = func })
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) HwUtils.udid = arg end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "GetUdid", { func }, "(I)V")
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        HwUtils.udid = "000000000000"
    end
end

function HwUtils.GetVid()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local func = function(arg) HwUtils.vid = arg end
        SdkMgr.luaoc.callStaticMethod("RootViewController", "getADVindor", { func = func })
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) HwUtils.vid = arg end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "GetVid", { func }, "(I)V")
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        HwUtils.vid = "000000000000"
    end
end


function HwUtils.GetDeviceId()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local func_name = nil
        if ProductLine.UseSixWaves  == true or ProductLine.UseJPSixWaves then
            func_name = "getDeviceId"--"getDeviceId"
        elseif ProductLine.useEfun  == true or ProductLine.useMobo == true then
            func_name = "getADVindor"
        end
        local func = function(arg) HwUtils.deviceId = arg end
        SdkMgr.luaoc.callStaticMethod("RootViewController", func_name, { func = func })
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) HwUtils.deviceId = arg end
        local func_name = nil
        if not SdkMgr.CheckBuildVersion( 51725 ) and (ProductLine.UseJPSixWaves) then
            func_name = "GetAdvertiserId"
        else
            func_name = "GetDeviceId"
        end

        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", func_name, { func }, "(I)V")
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        HwUtils.deviceId = "000000000000"
    end
end


function HwUtils.GetDeviceName()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local func = function(arg) HwUtils.deviceName = Utils.Trim(arg) end
        SdkMgr.luaoc.callStaticMethod("RootViewController", "getDeviceName", { func = func })
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) HwUtils.deviceName = Utils.Trim(arg) end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "GetDeviceName", { func }, "(I)V")
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        HwUtils.deviceName = "windows7"
    end
end


function HwUtils.GetDeviceOsVersion()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        local func = function(arg) HwUtils.deviceOsVersion = arg end
        SdkMgr.luaoc.callStaticMethod("RootViewController", "getDeviceOsVersion", { func = func })
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        local func = function(arg) HwUtils.deviceOsVersion = arg end
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "GetDeviceOsVersion", { func }, "(I)V")
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        HwUtils.deviceOsVersion = "0.0.0.0"
    end
end

function HwUtils.GetOsName()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        return "iphone"
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        return "android"
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        return "windows"
    end
end

function HwUtils.GetSnId()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        return "adid"
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        return "udid"
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        return "udid"
    end
end

function HwUtils.GetOsPlatForm()
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        return "ios"
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then
        return "android"
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        return "windows"
    end
end

function HwUtils.GetSixWavesAppId()
    local appid = nil
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then

        if ProductLine.UseJPSixWaves then
            appid = AccountConfig.SwJPIosAppId
        elseif ProductLine.UseSixWaves then
            appid = AccountConfig.SwIosAppId
        end
    end
    if cc.PLATFORM_OS_ANDROID == TargetPlatform then

        if ProductLine.UseSwMyCard then
            appid = AccountConfig.SwAndroidCardAppId
        elseif ProductLine.UseSixWaves then
            appid = AccountConfig.SwAndroidAppId
        elseif ProductLine.UseJPSixWaves then
            appid = AccountConfig.SwJPAndroidAppId
        end
    end
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        if ProductLine.UseJPSixWaves then
            appid = AccountConfig.SwJPIosAppId
        elseif ProductLine.UseSixWaves then
            appid = AccountConfig.SwIosAppId
        end
    end
    return appid
end

function HwUtils.Get6WFaceBookId()
    return "nil"
end

-- 获取设备ID(设备号#机型#网络环境,运营商)
function HwUtils.CallGetMoFangDeveiceID()

    local signs = string.split(ConstantConfig.buildVersion,".")
    local version = tonumber(signs[4])
    if version <= 47489 then
        return HwUtils.deviceId
    end

    local deviceId = nil
    if SdkMgr.deviceId ~= nil then
        deviceId = SdkMgr.deviceId
    else
        deviceId = "unknown"
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.luaoc.callStaticMethod("RootViewController", "getMoFangDeviceID", { func = function(args) deviceId = args end })
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            local func = function(arg) deviceId = arg end
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "getMoFangDeveiceID", { func }, "(I)V")
        end
    end
    return deviceId
end
