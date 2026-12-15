require"src.app.func.trackers.TrackerBase"
local TrackerToutiao = class("TrackerToutiao",TrackerBase)

function TrackerToutiao:ctor( )
    Utils.SetLogTagEnable("TrackerToutiao",true)
    self.super.ctor(self)
    local constant = require"src.app.func.trackers.TrackerToutiaoConstant"
    self:SetTracekerConstant(constant)
end

-- function TrackerToutiao:SetEnable( enable )
--  if self.enable ~= nil and self.enable == enable then
--      return
--  end

--  self.enable = enable

--  if self.enable then
--      self:CallSDKInit()
--  end

-- end

--记录玩家账号信息
function TrackerToutiao:SendUserAccount( user_info )
    Utils.DebugLog("TrackerToutiao","TrackerToutiao:SendUserAccount")
    -- self:SendUserLevel(user_info.player_lv)
end

--记录玩家服务器
function TrackerToutiao:SendUserSever( sever_info )
    
end

--记录玩家姓名
function TrackerToutiao:SendUserName( user_name )
    
end

--记录玩家等级
function TrackerToutiao:SendUserLevel( level )
    local token = self.constant.GetLevelToken(level)
    if not token or string.len(token) < 2 then
        return
    end
    self:CallTrack(token)
end

function TrackerToutiao:GetUserMethod(  )
    local method = "None Uid Error"
    if SdkMgr.uid then
        if string.find(SdkMgr.uid,"weixin") then
            method = "weixin"
        elseif string.find(SdkMgr.uid,"qq") then
            method = "qq"
        else
            method = "mobile"
        end
    end
    return method
end

--记录玩家注册账号信息
function TrackerToutiao:SendRegisterUserAccount(user_info)
    local method = self:GetUserMethod()
    local is_success = true
    local args = {}
    args.method = method
    args.is_success = is_success
    args = SdkMgr.cjson.encode(args)
    YmnSdkMgr.CallYmnCallFunction("toutiaoapplog_set_register",args)
end

--记录自定义事件
function TrackerToutiao:SendUserEvent( key, args )

end


--记录充值下单
function TrackerToutiao:SendChargeOrderRequest( order_info )
end

--记录下单成功
function TrackerToutiao:SendChargeSuccessed( order_info )
    print("SendChargeSuccessed-------------->")    
    print(order_info)
    local pid = order_info.item
    local _args = {}
    local strs = string.split(pid,".")
    pid = strs[#strs]
    _args.content_type = "gameCharge"
    _args.content_name = order_info.product_name
    _args.content_id = pid
    _args.content_num = order_info.product_count
    _args.payment_channel = "Unknown"
    _args.currency = order_info.adjust_currency
    _args.is_success = true
    _args.currency_amount = order_info.product_price
    _args = SdkMgr.cjson.encode(_args)
    YmnSdkMgr.CallYmnCallFunction("toutiaoapplog_set_purchase",args)
end

function TrackerToutiao:SendPurchaseEvent( order_info )
    print("SendPurchaseEvent-------------->")    
    print(order_info)
end

--记录下单失败
function TrackerToutiao:SendChargeFailure( order_info )
    print("SendChargeFailure-------------->")    
    print(order_info)
    local pid = order_info.item
    local _args = {}
    local strs = string.split(pid,".")
    pid = strs[#strs]
    _args.content_type = "gameCharge"
    _args.content_name = order_info.product_name
    _args.content_id = pid
    _args.content_num = order_info.product_count
    _args.payment_channel = "Unknown"
    _args.currency = order_info.adjust_currency
    _args.is_success = false
    _args.currency_amount = order_info.product_price
    _args = SdkMgr.cjson.encode(_args)
    YmnSdkMgr.CallYmnCallFunction("toutiaoapplog_set_purchase",args)
end

--记录连续登陆天数
function TrackerToutiao:SendLoginDay( day )

end

--调用一些特定的统计方法
function TrackerToutiao:CalCustomTrackFunc( func_name,args )

end

--记录虚拟货币变化
function TrackerToutiao:CallTrack( token,_args )

end

function TrackerToutiao:Free(  )

end

return TrackerToutiao