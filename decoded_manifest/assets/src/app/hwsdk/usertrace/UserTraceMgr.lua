require "src.app.hwsdk.usertrace.UserTraceData"
UserTraceMgr = UserTraceMgr or {}

function UserTraceMgr.Init()
    UserTraceMgr.timer = nil
    UserTraceData.Init()
end

function UserTraceMgr.InitTraceSdk()
    UserTraceMgr.appId      = HwUtils.GetSixWavesAppId()
    UserTraceMgr.appVersion = ConstantConfig.buildVersion
    UserTraceMgr.osname     = HwUtils.GetOsName()
    UserTraceMgr.unixtime   = os.time() 
    UserTraceMgr.udid       = HwUtils.udid
    UserTraceMgr.snid       = HwUtils.GetSnId()
    
    HwUtils.GetVid()
    UserTraceMgr.vid        = HwUtils.vid
    
    local parm = string.format("appId=%s,appVersion=%s,osname=%s,unixtime=%s,gudid=%s,udid=%s,vid=%s",
        UserTraceMgr.appId,UserTraceMgr.appVersion,UserTraceMgr.osname,UserTraceMgr.unixtime,HwSdkMgr.GetUserId(),UserTraceMgr.udid,UserTraceMgr.vid)
    print("trace:InitTraceSdk:"..parm)
end

function UserTraceMgr.Start()
end

function UserTraceMgr.Over()
end

function UserTraceMgr.Free()
    UserTraceMgr.FreeHeartbeat()
    UserTraceData.Free()
end

--当用户开始玩游戏或从后台恢复游戏时，触发请求。
function UserTraceMgr.UserAccess()
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:UserAccess"..Tab2String(recvdata))
    end

    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&t=".. UserTraceMgr.osname..
                "&event=access"..
                "&ts="..UserTraceMgr.unixtime..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid

    print("trace:UserAccess parm:"..url)
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end

--当用户完成交易时，触发请求。
function UserTraceMgr.ItemPurchase(productId,price,currency,receipt)
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:ItemPurchase"..Tab2String(recvdata))
        if ConstantConfig.isDebug then
            PageMgr.CloseView()
            PageMgr.OpenView("src.app.login.view.LoginAnnouncement", Common.Pack(Tab2String(recvdata), "SixItemPurchaseRecv", PageMgr.CloseView))
        end
    end

    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&t=".. UserTraceMgr.osname..
                "&ts="..UserTraceMgr.unixtime..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid..
                "&item="..productId..
                "&event=purchase"..
                "&val="..price..
                "&currency="..currency..
                "&receipt="..string.urlencode(receipt)..
                "&fbuid="..HwUtils.Get6WFaceBookId()
    print("trace:ItemPurchase parm:"..url)
    if ConstantConfig.isDebug then
        local debug_url = "https://api-rest.6waves.com/trk/rest.php?v=1\n"..
                "&appid="..UserTraceMgr.appId.."\n"..
                "&app_version="..UserTraceMgr.appVersion.."\n"..
                "&t=".. UserTraceMgr.osname.."\n"..
                "&ts="..UserTraceMgr.unixtime.."\n"..
                "&gudid="..HwSdkMgr.GetUserId().."\n"..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid.."\n"..
                "&vid="..UserTraceMgr.vid.."\n"..
                "&item="..productId.."\n"..
                "&event=purchase".."\n"..
                "&val="..price.."\n"..
                "&currency="..currency.."\n"..
                "&receipt="..string.urlencode(receipt).."\n"..
                "&fbuid="..HwUtils.Get6WFaceBookId()
        PageMgr.OpenView("src.app.login.view.LoginAnnouncement", Common.Pack(debug_url, "SixItemPurchase", PageMgr.CloseView))
    end
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end

-- 在ftue（首次用户体验）会议，消防的要求当用户完成每一步。触发值必须是一个数字，没有“0”作为开始数字（例如，1, 2, 3……10, 11, 12…）。请伸出时跟踪步骤所需ftue。
-- 当用户完成教程时，消除请求。
function UserTraceMgr.TutorialFTUE(step)
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:TutorialFTUE"..step.." "..Tab2String(recvdata))
    end
    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&event=ftue"..
                "&step="..step..
                "&t=".. UserTraceMgr.osname..
                "&ts="..UserTraceMgr.unixtime..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid..
                "&fbuid="..HwUtils.Get6WFaceBookId()
    print("trace:TutorialFTUE parm:"..url)
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end


-- 当用户完成教程时，消除请求。
function UserTraceMgr.TutorialComplete()
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:TutorialComplete"..Tab2String(recvdata))
    end
    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&t=".. UserTraceMgr.osname..
                "&ts="..UserTraceMgr.unixtime..
                "&event=tutorial"..
                "&tc=c"..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid..
                "&fbuid="..HwUtils.Get6WFaceBookId()
    print("trace:TutorialComplete parm:"..url)
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end

-- 当用户开始玩游戏或从后台恢复游戏时，触发该请求。
function UserTraceMgr.UserLevel(level)
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:UserLevel"..Tab2String(recvdata))
    end

    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&t=".. UserTraceMgr.osname..
                "&event=level"..
                "&level_user="..level..
                "&ts="..UserTraceMgr.unixtime..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid..
                "&fbuid="..HwUtils.Get6WFaceBookId()
    print("trace:UserLevel parm:"..url)
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end

-- 当用户开始玩游戏或从后台恢复游戏时，触发请求。 
function UserTraceMgr.GameLife()
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:GameResume"..Tab2String(recvdata))
    end
    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&t=".. UserTraceMgr.osname..
                "&event=life"..
                "&life_balance_1=1"..
                "&ts="..UserTraceMgr.unixtime..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid..
                "&fbuid="..HwUtils.Get6WFaceBookId()
    print("trace:GameLife parm:"..url)
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end

 -- 当用户开始玩游戏或从后台恢复游戏时，请点火。 
function UserTraceMgr.GameDiamond(diamond)
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:GameResume"..Tab2String(recvdata))
    end
    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&t=".. UserTraceMgr.osname..
                "&event=currency"..
                "&currency_balance_1="..diamond..
                "&ts="..UserTraceMgr.unixtime..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid..
                "&fbuid="..HwUtils.Get6WFaceBookId()
    print("trace:GameDiamond parm:"..url)
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end

 -- 当用户开始玩游戏时，触发请求。每60秒设置一次定时器间隔。每次定时器的间隔时间过去，如果应用程序在前台，则触发该请求; 如果应用程序在后台，则不需要执行任何操作。 
function UserTraceMgr.DoHeartBeat()
    local function Response(recv_data)
        local recvdata = Network.RecvEvt(recv_data)
        print("trace:HeartBeat"..Tab2String(recvdata))
    end

    local url = "https://api-rest.6waves.com/trk/rest.php?v=1"..
                "&appid="..UserTraceMgr.appId..
                "&app_version="..UserTraceMgr.appVersion..
                "&t=".. UserTraceMgr.osname..
                "&event=heartbeat"..
                "&int=120"..
                "&hh="..os.date("%H")..
                "&mm="..os.date("%M")..
                "&ss="..os.date("%S")..
                "&ts="..UserTraceMgr.unixtime..
                "&gudid="..HwSdkMgr.GetUserId()..
                "&"..UserTraceMgr.snid.."="..UserTraceMgr.udid..
                "&vid="..UserTraceMgr.vid..
                "&fbuid="..HwUtils.Get6WFaceBookId()
    print("trace:HeartBeat parm:"..url)
    wolf.NetHttp:GetInstance():HttpGet(url,nil,0,Response,false)
end

function UserTraceMgr.PlayHeartBeat()
    UserTraceMgr.timer = wolf.TimerMgr:GetInstance():CreateTimer(UserTraceMgr.DoHeartBeat, 120, false)
end

function UserTraceMgr.FreeHeartbeat()
    if UserTraceMgr.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(timer)
        UserTraceMgr.timer = nil
    end
end

function UserTraceMgr.SendAFPurchaseEvent(sku,orderId)
    local price1,cury1 = "",""
    local data = nil
    if ChargeMgr.dataMgr ~= nil then
        data = ChargeMgr.dataMgr:GetChargeItemInfoBySku(sku)
    end
    if data == nil then
        data = PayMentMgr.GetPayInfoBySku(sku)
    end
    if data ~= nil then
        local args = {
            sku = sku,
            price = data.countAmount,
            currency = data.countCurrency,
            order_id = orderId,
        }
        if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
            SdkMgr.luaoc.callStaticMethod("RootViewController", "SendAFPurchaseEvent", args)
        elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
            SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "SendAFPurchaseEvent", {SdkMgr.cjson.encode(args)}, "(Ljava/lang/String;)V")
        end
    end
end

function UserTraceMgr.SendAFLeveleUpEvent(level)
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        SdkMgr.luaoc.callStaticMethod("RootViewController", "SendAFLeveleUpEvent", {ls = level})
    elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
        print("AF:SendAFLeveleUpEvent")
        local args = {userlevel = level}
        SdkMgr.luaj.callStaticMethod("org/cocos2dx/lua/AppActivity", "SendAFLeveleUpEvent", {SdkMgr.cjson.encode(args)}, "(Ljava/lang/String;)V")
    end
end