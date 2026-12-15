TrackerMgr = TrackerMgr or {}

function TrackerMgr.Init()
    --
    TrackerMgr._InitTrackers()
    --
    TrackerMgr.helper   = require"src.app.func.TrackerHelper"
    TrackerMgr.click    = 0
    --
    TrackerMgr.const    = require "src.app.func.TrackerMgrConstant"
    TrackerMgr.UserEventKey        = TrackerMgr.const.GetUserEventKeys()
    TrackerMgr.TrackerMissionState = TrackerMgr.const.GetTrackerMissionStates()
    TrackerMgr.UserEventId         = TrackerMgr.const.GetUserEventIds()

    TrackerMgr.moboMaps = {
        [TrackerMgr.UserEventKey.AppLaunch]          = TrackerMgr.UserEventKey.MoboOneInit,
        [TrackerMgr.UserEventKey.BeginUpdate]        = TrackerMgr.UserEventKey.MoboOneBegin,
        [TrackerMgr.UserEventKey.LoadingResEnd]      = TrackerMgr.UserEventKey.MoboOneUnZip,
        [TrackerMgr.UserEventKey.EnterCountrySelect] = TrackerMgr.UserEventKey.MoboOneFinish
    }
end

function TrackerMgr.Free()
    local tracker = nil
    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:Free()
        tracker = nil
    end
    TrackerMgr.trackers = nil

    TrackerMgr.helper   = nil
    TrackerMgr.click    = 0
end

--设置统计sdk成员
function TrackerMgr._InitTrackers()
    TrackerMgr.trackers = {}
    --TD
    if ProductLine.UseMainland then
        local tracker1 = require("src.app.func.trackers.TrackerTalking").new()
        TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker1
        --Gio
        local tracker4 = require("src.app.func.trackers.TrackerGio").new()
        TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker4
        --TouTiao
        local tracker5 = require("src.app.func.trackers.TrackerToutiao").new()
        TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker4
    else
        --adjust
        local tracker1 = require("src.app.func.trackers.TrackerAdjust").new()
        TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker1
    end

    if "621" == ConstantConfig.buildChannel then
        local tracker = require("src.app.func.trackers.TrackerAppsflyer").new()
        TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker
    end

    --Tap
    local tracker2 = require("src.app.func.trackers.TrackerTap").new()
    TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker2
    --moFang
    local tracker3 = require("src.app.func.trackers.TrackerMofang").new()
    TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker3
    
    --sixwaves
    local tracker4 = require("src.app.func.trackers.TrackerSixWaves")
    TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker4

    if ProductLine.useMobo then
        local tracker = require("src.app.func.trackers.TrackerVGP").new()
        TrackerMgr.trackers[#TrackerMgr.trackers + 1] = tracker
    end

    -- sdk init
    if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
        TrackerMgr.enable = false
    else
        TrackerMgr.enable = true
        --
        for i=1,#TrackerMgr.trackers do
            tracker = TrackerMgr.trackers[i]
            tracker:CallSDKInit()
        end
    end
end

-----------------------------------------------------------------------------------------------------------------
--记录玩家注册信息
function TrackerMgr.SendRegisterUserAccount(user_info)
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendRegisterUserAccount(user_info)
    end
    TrackerMgr.SendBTTrackEvent("trackRegisterUserAccount",user_info)
end

--记录玩家账号信息
function TrackerMgr.SendUserAccount(user_info)
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendUserAccount(user_info)
    end

    local function RefreshPlayerName()
        Utils.DebugLog("TrackerMgr", "刷新名字")
        TrackerMgr.SendUserName(PlayerData.name)
        
    end
    local function RefreshPlayerLv()
        Utils.DebugLog("TrackerMgr", "刷新等级")
        TrackerMgr.SendUserLevel(PlayerData.player_lv)
    end

    ValueModify.AddEventListenQue(ValueModify.type.player_lv, RefreshPlayerLv)
    ValueModify.AddEventListenQue(ValueModify.type.player_name, RefreshPlayerName)
    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboRoleInfo,false,"")
    TrackerMgr.SendBTTrackEvent("trackUserAccount",user_info)
end

--记录玩家服务器
function TrackerMgr.SendUserSever(sever_info)
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendUserSever(sever_info)
    end
    TrackerMgr.SendBTTrackEvent("trackUserSever",sever_info)
end

--记录玩家姓名
function TrackerMgr.SendUserName(user_name)
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendUserName(user_name)
    end
    TrackerMgr.SendBTTrackEvent("trackUserName",{["name"] = user_name})
end

--记录玩家等级
function TrackerMgr.SendUserLevel(level)
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendUserLevel(level)
    end
    --
    HwSdkMgr.SendUserLevel(PlayerData.player_lv)
    TrackerMgr.SendMoboTrace(TrackerMgr.UserEventKey.MoboRoleInfo,false,"")
    TrackerMgr.SendBTTrackEvent("trackUserLevel",{["lv"] = level})
end

--记录充值下单
function TrackerMgr.SendChargeOrderRequest(order_info)
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendChargeOrderRequest(order_info)
    end
    TrackerMgr.SendBTTrackEvent("trackChargeOrderRequest",order_info)
end

--记录下单成功
function TrackerMgr.SendChargeSuccessed(order_info)
    if not TrackerMgr.enable then return end
    
    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendChargeSuccessed(order_info)
    end
    --
    SdkMgr.CallSubmitData("recharge")
    TrackerMgr.SendBTTrackEvent("trackChargeSuccessed",order_info)
end

--记录下单失败
function TrackerMgr.SendChargeFailure(order_info)
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendChargeFailure(order_info)
    end
    TrackerMgr.SendBTTrackEvent("trackChargeFailure",order_info)
end

--记录虚拟货币变化
function TrackerMgr.VirtualCurrencyChange( change_info )
    if not TrackerMgr.enable then return end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:VirtualCurrencyChange(change_info)
    end
    TrackerMgr.SendBTTrackEvent("trackVirtualCurrencyChange",change_info)
end

--记录自定义事件
function TrackerMgr.SendUserEvent(key, args)
    if not TrackerMgr.enable then return end

    local _key = key
    if key == TrackerMgr.UserEventKey.Guide then
        key = "Guide_" .. args[1]
    end

    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:SendUserEvent(key,args,_key)
    end

    TrackerMgr.helper.SendTrackInfo(_key, args)
    TrackerMgr.SendEfunTrace(key)
    TrackerMgr.SendRPinTrace(key,args)
    TrackerMgr.SendXMTrace(key,args)
    TrackerMgr.SendMoboTrace(key,true,"")
    if type(args) ~= "table" then
        local temp = args
        args = {}
        args.value = temp
    else
        local count = 0
        for i,v in ipairs(args) do
            count = count + 1
        end
        if count == #args then
            local temp = {}
            for k,v in pairs(args) do
                temp[tostring(k)] = v
            end
            args = temp
        end
    end
    args.name = key
    TrackerMgr.SendBTTrackEvent("trackCustomEvent",args)
end

--BT服ios专用统计逻辑，用于给外部接入其他统计sdk嵌入代码
function TrackerMgr.SendBTTrackEvent( func_name, args )
    if not ProductLine.UseBT or not (cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform) then
        return
    end
    local luaoc = require "src.cocos.cocos2d.luaoc"
    local ok, ret = luaoc.callStaticMethod(
        "RootViewController", 
        func_name, 
        args)
    if not ok then
        Utils.DebugLog("TrackerMgr","lua bt track event failure...........")
    else
        Utils.DebugLog("TrackerMgr","lua bt track event ok")
    end
end
-----------------------------------------------------------------------------------------------------------------

--记录任务关卡信息
function TrackerMgr.RecordingTask(task_info, filter)
	if not TrackerMgr.enable then return end

    -- local key = task_info.id .. "_" .. task_info.name

    -- for i=1,#TrackerMgr.trackers do
    --     tracker = TrackerMgr.trackers[i]
    --     task_info.des = task_info.des .. task_info.name
    --     -- 设置任务状态
    --     if task_info.state == TrackerMgr.TrackerMissionState.Begin then
    --         if filter and nil ~= TrackerMgr.MissionData[key] then return end
    --         tracker:RecordingTask(task_info,filter)
    --         TrackerMgr.MissionData[key] = "begin"
    --     elseif task_info.state == TrackerMgr.TrackerMissionState.Success then
    --         if filter and nil == TrackerMgr.MissionData[key] then return end
    --         tracker:RecordingTask(task_info,filter)
    --         TrackerMgr.MissionData[key] = nil
    --     elseif task_info.state == TrackerMgr.TrackerMissionState.Failure then
    --         if filter and nil == TrackerMgr.MissionData[key] then return end
    --         tracker:RecordingTask(task_info,filter)
    --         TrackerMgr.MissionData[key] = nil
    --     else
            
    --     end
    -- end

    -- local count = 0
    -- for k,v in pairs(TrackerMgr.MissionData) do
    --    -- Utils.DebugLog("TrackerMgr",k,v)
    --    if k ~= "ZERO" and v ~= nil then
    --        count = count + 1
    --    end
    -- end

    -- for i=1,#TrackerMgr.trackers do
    --     tracker = TrackerMgr.trackers[i]
    --     local task_info = TrackerMgr.GetTaskTemplateData()
    --     if count == 0 then
    --         TrackerMgr.MissionData["ZERO"] = "begin"
    --         task_info.state = TrackerMgr.TrackerMissionState.Begin
    --         task_info.des = wolf.TranslateMgr:GetInstance():GetText("TD_Unknow")
    --         TrackerMgr.MissionStateChange(task_info)
    --     elseif TrackerMgr.MissionData["ZERO"] then
    --         TrackerMgr.MissionData["ZERO"] = nil
    --         task_info.state = TrackerMgr.TrackerMissionState.Success
    --         task_info.des = wolf.TranslateMgr:GetInstance():GetText("TD_Unknow")
    --         TrackerMgr.MissionStateChange(task_info)
    --     end
    --     tracker:RecordingTask(task_info,filter)
    -- end
end

--调用一些特定的统计方法
function TrackerMgr.CalCustomTrackFunc( func_name,args )
    if not TrackerMgr.enable then return end
    for i=1,#TrackerMgr.trackers do
        tracker = TrackerMgr.trackers[i]
        tracker:CalCustomTrackFunc(func_name,args)
    end
end

--任务统计信息数据模板
function TrackerMgr.GetTaskTemplateData( )
    local data = TrackerMgr.const.GetTaskTemplateData()
    return data
end

--统计剧情步骤
function TrackerMgr.SendClickStoryEvent(idx)
	if not TrackerMgr.enable then return end
end

--统计首次体验步骤
function TrackerMgr.SendFtueEvent(index)
    if not TrackerMgr.enable then return end
    TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.FirstTimeUseExperice, index)
end

--Efun的统计
function TrackerMgr.SendEfunTrace(key,value)
    if ProductLine.useEfun == false then return end

    print("SendEfunTrace".."  "..key.."  "..tostring(value))
    local function GetParm(eventname)
        return {
                event       = eventname, 
                level       = tostring(PlayerData.player_lv), 
                roleId      = PlayerData.uniqueId, 
                userId      = SdkMgr.uid,
                svCode      = PlayerData.serverId, 
                roleName    = PlayerData.name
            }
    end

    if key == TrackerMgr.UserEventKey.ChangeRoleName then
        HwSdkMgr.efunTrace(GetParm("CreateRole"))
        return
    end

    if key == TrackerMgr.UserEventKey.SdkLoginSuccess and cc.PLATFORM_OS_ANDROID == TargetPlatform then
        HwSdkMgr.efunTrace(GetParm("LoginRole")) --IOS 未提供该接口
        return
    end

    if key == TrackerMgr.UserEventKey.RoleUpGrade then
        HwSdkMgr.efunTrace(GetParm("Upgrade"))
        return
    end
    if key == TrackerMgr.UserEventKey.GuideOver then
        HwSdkMgr.efunTrace(GetParm("FinishGuide"))
        return
    end

    if key == TrackerMgr.UserEventKey.LoginDay then
        local daylimit = {[3] = "thirdday_login",[5] = "fifthday_login",[7] = "seventhday_login",[14] = "fourteenthday_login",[30] = "thirtythday_login"  }
        if daylimit[value] ~= nil then
            local msg = GetParm("LoginDay")
            msg.args = daylimit[value]
            HwSdkMgr.efunTrace(msg)
        end
        return
    end
end

--Mobo的统计
function TrackerMgr.SendMoboTrace(key,conver,exception)
    -- if ProductLine.useMobo == false then return end
    -- if conver == false then
    --     if TrackerMgr.UserEventKey.MoboRoleInfo == key then
    --         local args           = {}
    --         args.role_id         = PlayerData.uniqueId
    --         args.server_id       = PlayerData.serverId
    --         args.role_name       = PlayerData.name
    --         args.level           = PlayerData.player_lv
    --         args.mobo_service_id = PlayerData.userId
    --         args.event           = key
    --         args.ept             = ""

    --         print("SendMoboTrace0 "..key.."  "..Tab2String(args))
    --         HwSdkMgr.efunTrace(args) 
    --     else
    --         print("SendMoboTrace1 "..key.."  "..tostring(exception))
    --         HwSdkMgr.efunTrace({event = key,ept = exception}) 
    --     end
    -- else
    --     if TrackerMgr.moboMaps[key] ~= nil then
    --         print("SendMoboTrace2 "..TrackerMgr.moboMaps[key])
    --         HwSdkMgr.efunTrace({event = TrackerMgr.moboMaps[key],ept = ""})
    --     end
    -- end
end

--RPIN的统计
function TrackerMgr.SendRPinTrace(key,value)
    if ProductLine.efunRPIN == false then return end
    print("rpin:SendEfunTrace".."  "..key.."  "..tostring(value))
    local function GetParm(eventname,args)
        args = args or {}
        return {
                event       = eventname, 
                level       = tostring(PlayerData.player_lv), 
                vip         = tostring(PlayerData.player_vip), 
                roleId      = PlayerData.uniqueId, 
                svCode      = PlayerData.serverId, 
                roleName    = PlayerData.name,
                userId      = SdkMgr.uid,
                price       = args.price or "",
                pid         = args.pid or ""
            }
    end
    --facebook:进入充值流程
    if key == TrackerMgr.UserEventKey.BuyPrepare then
        print("rpin:BuyPrepare")
        HwSdkMgr.efunTrace(GetParm("fb_mobile_initiated_checkout",value))
        return
    end
    --facebook:玩家升级等级 11,,40级上报
    if key == TrackerMgr.UserEventKey.RoleUpGrade then
        print("rpin:RoleUpGrade"..PlayerData.player_lv)
        local playerLv  = tonumber(PlayerData.player_lv)
        local lv_limit = {[3] = true,[8] = true,[11] = true,[13] = true,[21] = true,[40] = true}
        if lv_limit[playerLv] == true then
            HwSdkMgr.efunTrace(GetParm("fb_mobile_level_achieved",value))
        end
    end

    --Adjust & Facebook & Firebase & Efun
    if key == TrackerMgr.UserEventKey.ChangeRoleName then
        print("rpin:CreateRole")
        HwSdkMgr.efunTrace(GetParm("createdRole",value))
        return
    end

    --Adjust & Facebook & Firebase 
    --完成充值
    if key == TrackerMgr.UserEventKey.PaySuccess then
        print("rpin:PaySuccess")
        HwSdkMgr.efunTrace(GetParm("finish_purchase",value))
        return
    end

     --首次充值
    if key == TrackerMgr.UserEventKey.FirstPay then
        print("rpin:FirstPay")
        HwSdkMgr.efunTrace(GetParm("firstpurchase",value))
        return
    end

    if key == TrackerMgr.UserEventKey.GuideOver then
        HwSdkMgr.efunTrace(GetParm("finishguide"))
        return
    end

    --玩家VIP
    if key == TrackerMgr.UserEventKey.RoleUpVIP then
        print("rpin:RoleUpVIP")
        local playervip = tonumber(PlayerData.player_vip)
        local viplimit  = {[2] = true,[3] = true,[6] = true}
        if viplimit[playervip] == true then
            HwSdkMgr.efunTrace(GetParm("vipUpgrade"))
        end
        return
    end
end

--XM的统计(考虑后续新马的统计点改动,尽量不和印尼方法合并)
function TrackerMgr.SendXMTrace(key,value)
    if ProductLine.efunXM == false then return end
    print("xm:SendEfunTrace".."  "..key.."  "..tostring(value))
    local function GetParm(eventname,args)
        args = args or {}
        return {
                event       = eventname, 
                level       = tostring(PlayerData.player_lv), 
                vip         = tostring(PlayerData.player_vip), 
                roleId      = PlayerData.uniqueId, 
                svCode      = PlayerData.serverId, 
                roleName    = PlayerData.name,
                userId      = SdkMgr.uid,
                price       = args.price or "",
                pid         = args.pid or ""
            }
    end
    --facebook:进入充值流程
    if key == TrackerMgr.UserEventKey.BuyPrepare then
        print("xm:BuyPrepare")
        HwSdkMgr.efunTrace(GetParm("fb_mobile_initiated_checkout",value))
        return
    end
    --facebook:玩家升级等级 11,,40级上报
    if key == TrackerMgr.UserEventKey.RoleUpGrade then
        print("xm:RoleUpGrade"..PlayerData.player_lv)
        local playerLv  = tonumber(PlayerData.player_lv)
        local lv_limit = {[3] = true,[6] = true,[8] = true,[11] = true,[13] = true,[21] = true,[40] = true}
        if lv_limit[playerLv] == true then
            HwSdkMgr.efunTrace(GetParm("fb_mobile_level_achieved",value))
        end
    end

    --Adjust & Facebook & Firebase & Efun
    if key == TrackerMgr.UserEventKey.ChangeRoleName then
        print("xm:CreateRole")
        HwSdkMgr.efunTrace(GetParm("createdRole",value))
        return
    end

    --Adjust & Facebook & Firebase 
    --完成充值
    if key == TrackerMgr.UserEventKey.PaySuccess then
        print("xm:PaySuccess")
        HwSdkMgr.efunTrace(GetParm("finish_purchase",value))
        return
    end

     --首次充值
    if key == TrackerMgr.UserEventKey.FirstPay then
        print("xm:FirstPay")
        HwSdkMgr.efunTrace(GetParm("firstpurchase",value))
        return
    end

    --玩家VIP
    if key == TrackerMgr.UserEventKey.RoleUpVIP then
        print("xm:RoleUpVIP")
        local playervip = tonumber(PlayerData.player_vip)
        local viplimit  = {[2] = true,[3] = true,[6] = true}
        if viplimit[playervip] == true then
            HwSdkMgr.efunTrace(GetParm("vipUpgrade"))
        end
        return
    end
end