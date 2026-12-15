require"src.app.func.trackers.TrackerBase"
local TrackerSixWaves = class("TrackerSixWaves",TrackerBase)

TrackerSixWaves.MapCfgOther = {
    [1100] = true,
    [1130] = true,
    [1150] = true,
    [1160] = true,
    [1170] = true,
    [1200] = true,
    [1210] = true,
    [1230] = true,  --    首次進入「活動」
    [1240] = true,  --    首次挑戰「逆轉三國」關卡
    [1250] = true,  --    首次挑戰「皇城爭霸」關卡
    [1260] = true,  --    首次挑戰「兵器塚」關卡
    [1100] = true,  --    使用技能
}

function TrackerSixWaves:ctor(  )
    self.super.ctor(self)
end

function TrackerSixWaves:CallSDKInit()
end

--记录玩家账号信息
function TrackerSixWaves:SendUserAccount(user_info)
end

--记录玩家服务器
function TrackerSixWaves:SendUserSever( sever_info )
end

--记录玩家姓名
function TrackerSixWaves:SendUserName( user_name )
end

--记录玩家等级
function TrackerSixWaves:SendUserLevel( level )
end

--记录任务关卡信息
function TrackerSixWaves:Recor1100dingTask( task_info,filter )
end

--记录下单成功
function TrackerSixWaves:SendChargeSuccessed( order_info )
end

--记录虚拟货币变化
function TrackerSixWaves:VirtualCurrencyChange( change_info )
end

--记录充值下单
function TrackerSixWaves:SendChargeOrderRequest( order_info )
end

--记录自定义事件
function TrackerSixWaves:SendUserEvent(key, args, _key)
    if ProductLine.UseSixWaves == false and ProductLine.UseJPSixWaves == false then return end

    print("trace:TutorialFTUE parm:"..key)
    if args ~= nil then
        if type(args) == "table" then
            print("trace:args"..Tab2String(args))
        else
            print("trace:args"..args)
        end
    end

    if key == TrackerMgr.UserEventKey.FTUE then
        if args == 1100 then
            if UserTraceData.GetGone(args) == "0" then
                HwSdkMgr.TutorialFTUE(args)
                UserTraceData.SetGone(args)
            else
                print("trace:"..args.." gone")
            end
        else
            HwSdkMgr.TutorialFTUE(args)
        end
        return
    end

    if key == TrackerMgr.UserEventKey.GuideOver then
        -- HwSdkMgr.TutorialComplete()
        return
    end

    if key == TrackerMgr.UserEventKey.SdkLoginSuccess or key == TrackerMgr.UserEventKey.CreateRole then
        HwSdkMgr.InitTraceSdk()
        HwSdkMgr.UserAccess()
        HwSdkMgr.GameLife()
        HwSdkMgr.HeartBeat()
        return
    end

    if key == TrackerMgr.UserEventKey.GetRoleInfo then
        HwSdkMgr.UserLevel(ValueModify.GetValue(ValueModify.type.player_lv))
        HwSdkMgr.GameDiamond(ValueModify.GetValue(ValueModify.type.diamond))
        return
    end

    if key == TrackerMgr.UserEventKey.GameResume then
        if Network.IsLogin() == false then print("trace: no login") return end

        HwSdkMgr.UserAccess()
        HwSdkMgr.UserLevel(ValueModify.GetValue(ValueModify.type.player_lv))
        HwSdkMgr.GameLife()
        HwSdkMgr.GameDiamond(ValueModify.GetValue(ValueModify.type.diamond))
        return
    end

    if key == TrackerMgr.UserEventKey.BuyComplete then
        HwSdkMgr.ItemPurchase(args.item,args.val,args.currency,args.receipt)
        return
    end

    if key == TrackerMgr.UserEventKey.FirstTimeUseExperice then
        if TrackerSixWaves.MapCfgOther[args] == true then
            if UserTraceData.GetGone(args) == "0" then
                HwSdkMgr.TutorialFTUE(args)
                UserTraceData.SetGone(args)
            else
                print("traceLost:"..args.." gone")
            end
        else
             HwSdkMgr.TutorialFTUE(args)
        end
        return
    end

end

return TrackerSixWaves