require"src.app.func.trackers.TrackerBase"
local TrackerAppsflyer = class("TrackerAppsflyer",TrackerBase)

function TrackerAppsflyer:ctor( )
    Utils.SetLogTagEnable("TrackerAppsflyer",true)
    self.super.ctor(self)
    local constant = require"src.app.func.trackers.TrackerAppsflyerConstant"
    self:SetTracekerConstant(constant)
    self.order_infos = {}
end

-- function TrackerAppsflyer:SetEnable( enable )
--  if self.enable ~= nil and self.enable == enable then
--      return
--  end

--  self.enable = enable

--  if self.enable then
--      self:CallSDKInit()
--  end

-- end

--记录玩家账号信息
function TrackerAppsflyer:SendUserAccount( user_info )


end

--记录玩家服务器
function TrackerAppsflyer:SendUserSever( sever_info )
    
end

--记录玩家姓名
function TrackerAppsflyer:SendUserName( user_name )
    
end

--记录玩家等级
function TrackerAppsflyer:SendUserLevel( level )


end

--记录任务关卡信息
function TrackerAppsflyer:RecordingTask( task_info,filter )

end

--记录自定义事件
function TrackerAppsflyer:SendUserEvent( key, args )
    
    -- if key == TrackerMgr.UserEventKey.BuyComplete then
    --     self:SendPurchaseEvent(args)
    --     self:SendUserEvent("ChargeEvent")
    --     return
    -- end

    -- local click_tag = ClientLocalData.UserInfo["frist_clicklg"]
    -- local frist_click = click_tag == nil
     
    -- local process_tag = ClientLocalData.UserInfo["frist_process"]
    -- local frist_process = process_tag == nil

    -- if key == TrackerMgr.UserEventKey.LoginButtonClick and frist_click then
    --     ClientLocalData.UserInfo["frist_clicklg"] = 1
    --     ClientLocalData.SaveUserInfo()
    --     self:SendUserEvent(key.."1st")
    -- elseif key == TrackerMgr.UserEventKey.LoginProcess and frist_process then
    --     ClientLocalData.UserInfo["frist_process"] = 1
    --     ClientLocalData.SaveUserInfo()
    --     self:SendUserEvent(key.."1st")
    -- end


    -- local token = self.constant.GetEventToken(key)
    -- if not token or string.len(token) < 2 then
    --     return
    -- end
    -- self:CallTrack(token)
    -- if TrackerMgr.UserEventKey.CreateRole == key or TrackerMgr.UserEventKey.LoginGameSuccess == key then
    --     self:CallTrack("appsflyer_trackEvent",{["eventName"] = key })
    -- end
    self:CallTrack("appsflyer_trackEvent",{ SdkMgr.cjson.encode({["eventName"] = key }) })
end


--记录充值下单
function TrackerAppsflyer:SendChargeOrderRequest( order_info )
    local orderId           = tostring(order_info.order_id)     
    self.order_infos[tostring(orderId)] = order_info
end

--记录下单成功
function TrackerAppsflyer:SendChargeSuccessed( order_info )
    local orderId           = tostring(order_info.orderId)                             -- 支付订单
    local _order_info       = self.order_infos[tostring(orderId)]
    order_info              = _order_info or order_info
    local productId         = order_info.product_id .. ":" .. order_info.product_name   -- 商品id
    local currencyAmount    = order_info.product_price                                  -- 金额
    local currencyType      = "CNY"                                                     -- 货币类型 这里是人民币
    local virtualAmount     = order_info.product_count                                  -- 虚拟币金额
    local payType           = "anysdk"                                                  -- 支付途径 最多16个字符
    
    local args = {currencyAmount,"charge",orderId,currencyType}
    self:CallTrack("appsflyer_revenueTrackEvent",args)
end

function TrackerAppsflyer:SendPurchaseEvent( order_info )
    -- print("TrackerAppsflyerSendPurchaseEvent-------------->")    
    -- print(order_info)
    -- local pid = order_info.item
    -- local _args = {}
    -- _args.revenue = order_info.adjust_val
    -- _args.currency = order_info.adjust_currency
    -- local strs = string.split(pid,".")
    -- pid = strs[#strs]
    -- local token = self.constant.GetChargeToken(pid)
    -- self:CallTrack(token,_args)
end

--记录下单失败
function TrackerAppsflyer:SendChargeFailure( order_info )
    
end

--记录主城升级
function TrackerAppsflyer:SendMainCityUpLevel( level )


end

--记录连续登陆天数
function TrackerAppsflyer:SendLoginDay( day )


end

--调用一些特定的统计方法
function TrackerAppsflyer:CalCustomTrackFunc( func_name,args )


end

--记录虚拟货币变化
function TrackerAppsflyer:CallTrack( func_name,_args )
    -- local args = {event_name = token}
    -- if _args then
    --     for k,v in pairs(_args) do
    --         args[k] = v
    --     end
    -- end
    -- HwSdkMgr.CallFunc("trackEvent",args)
    SdkMgr.CallFunction(func_name,SdkMgr.cjson.encode(_args))
end

function TrackerAppsflyer:Free(  )
    self.order_infos = {}
end

return TrackerAppsflyer