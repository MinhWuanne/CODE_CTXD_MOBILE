require"src.app.func.trackers.TrackerBase"
local TrackerAdjust = class("TrackerAdjust",TrackerBase)

function TrackerAdjust:ctor( )
    Utils.SetLogTagEnable("TrackerAdjust",true)
    self.super.ctor(self)
    local constant = require"src.app.func.trackers.TrackerAdjustConstant"
    self:SetTracekerConstant(constant)
end

-- function TrackerAdjust:SetEnable( enable )
--  if self.enable ~= nil and self.enable == enable then
--      return
--  end

--  self.enable = enable

--  if self.enable then
--      self:CallSDKInit()
--  end

-- end

--记录玩家账号信息
function TrackerAdjust:SendUserAccount( user_info )
    Utils.DebugLog("TrackerAdjust","TrackerAdjust:SendUserAccount")
    self:SendUserLevel(user_info.player_lv)
end

--记录玩家服务器
function TrackerAdjust:SendUserSever( sever_info )
    
end

--记录玩家姓名
function TrackerAdjust:SendUserName( user_name )
    
end

--记录玩家等级
function TrackerAdjust:SendUserLevel( level )
    local token = self.constant.GetLevelToken(level)
    if not token or string.len(token) < 2 then
        return
    end
    self:CallTrack(token)
end

--记录任务关卡信息
function TrackerAdjust:RecordingTask( task_info,filter )
    if not task_info then
        return
    end

    local id = 1000000 * task_info.taskType + task_info.taskId
    id = tostring(id)
    print(id)
    local token = self.constant.GetMissionToken(id)
    print(token)
    if not token or string.len(token) < 2 then
        return
    end
    self:CallTrack(token)
end

--记录自定义事件
function TrackerAdjust:SendUserEvent( key, args )
    
    if key == TrackerMgr.UserEventKey.BuyComplete then
        self:SendPurchaseEvent(args)
        self:SendUserEvent("ChargeEvent")
        return
    end

    local click_tag = ClientLocalData.UserInfo["frist_clicklg"]
    local frist_click = click_tag == nil
     
    local process_tag = ClientLocalData.UserInfo["frist_process"]
    local frist_process = process_tag == nil

    if key == TrackerMgr.UserEventKey.LoginButtonClick and frist_click then
        ClientLocalData.UserInfo["frist_clicklg"] = 1
        ClientLocalData.SaveUserInfo()
        self:SendUserEvent(key.."1st")
    elseif key == TrackerMgr.UserEventKey.LoginProcess and frist_process then
        ClientLocalData.UserInfo["frist_process"] = 1
        ClientLocalData.SaveUserInfo()
        self:SendUserEvent(key.."1st")
    end


    local token = self.constant.GetEventToken(key)
    if not token or string.len(token) < 2 then
        return
    end
    self:CallTrack(token)
end


--记录充值下单
function TrackerAdjust:SendChargeOrderRequest( order_info )
end

--记录下单成功
function TrackerAdjust:SendChargeSuccessed( order_info )
end

function TrackerAdjust:SendPurchaseEvent( order_info )
    print("SendPurchaseEvent-------------->")    
    print(order_info)
    local pid = order_info.item
    local _args = {}
    _args.revenue = order_info.adjust_val
    _args.currency = order_info.adjust_currency
    local strs = string.split(pid,".")
    pid = strs[#strs]
    local token = self.constant.GetChargeToken(pid)
    self:CallTrack(token,_args)
end

--记录下单失败
function TrackerAdjust:SendChargeFailure( order_info )
    
end

--记录主城升级
function TrackerAdjust:SendMainCityUpLevel( level )
    local token = self.constant.GetCityLevelToken(level)
    if not token or string.len(token) < 2 then
        return
    end
    self:CallTrack(token)
end

--记录连续登陆天数
function TrackerAdjust:SendLoginDay( day )
    local token = self.constant.GetLoginDayToken(day)
    if not token or string.len(token) < 2 then
        return
    end
    self:CallTrack(token)
end

--调用一些特定的统计方法
function TrackerAdjust:CalCustomTrackFunc( func_name,args )
    local func = TrackerAdjust[func_name]
    if func then
        func(self,args)
    end
end

--记录虚拟货币变化
function TrackerAdjust:CallTrack( token,_args )
    local args = {event_name = token}
    if _args then
        for k,v in pairs(_args) do
            args[k] = v
        end
    end
    HwSdkMgr.CallFunc("trackEvent",args)
end

function TrackerAdjust:Free(  )
    -- body
end

return TrackerAdjust