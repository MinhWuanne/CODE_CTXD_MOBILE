require"src.app.func.trackers.TrackerBase"
local TrackerTalking = class("TrackerTalking",TrackerBase)

function TrackerTalking:ctor(  )
    Utils.SetLogTagEnable("TrackerTalking",true)
	self.super.ctor(self)
	-- local constant = require"src.app.func.trackers.TalkingDataTemplate"
	-- self:SetTracekerConstant(constant)
    self.helper = require("src.app.func.trackers.TrackerTalkingHelper").new()
end

function TrackerTalking:CallSDKInit( )
	-- body
end

-- 获得设备id
function TrackerTalking.GetDeviceId()
    return TalkingDataGA:getDeviceId()
end

--记录玩家账号信息
function TrackerTalking:SendUserAccount( user_info )
	-- local data = self.constant.GetUserDataTempObj()
	-- data.account_id         = user_info.userId -- 这里使用userid 是第三方平台传过来的id
 --    data.account_type       = kAccountRegistered
 --    data.account_name       = user_info.name
 --    data.account_level      = user_info.player_lv
 --    data.game_server        = user_info.serverId

 --    TDGAAccount:setAccount(data.account_id)
 --    TDGAAccount:setAccountType(data.account_type)
 --    TDGAAccount:setGameServer(data.game_server)
 --    TDGAAccount:setAccountName(data.account_name)
 --    TDGAAccount:setLevel(data.account_level)
    self.helper:SendUserLogin()
end

--记录玩家服务器
function TrackerTalking:SendUserSever( sever_info )
	-- TDGAAccount:setGameServer(sever_info)
end

--记录玩家姓名
function TrackerTalking:SendUserName( user_name )
	-- TDGAAccount:setAccountName(user_name)
end

--记录玩家等级
function TrackerTalking:SendUserLevel( level )
	-- TDGAAccount:setLevel(level)
    self.helper:SendUserLevel()
end

--记录任务关卡信息
function TrackerTalking:RecordingTask( task_info,filter )
	-- Utils.DebugLog("TrackerTalking","TalkingDataMgr.MissionStatus")
 --    Utils.DebugLog("TrackerTalking",task_info)
 --    if TrackerMgr.TrackerMissionState.Begin == task_info.state then
 --        TDGAMission:onBegin(task_info.des)
 --    elseif TrackerMgr.TrackerMissionState.Success == task_info.state then
 --        TDGAMission:onCompleted(task_info.des)
 --    elseif TrackerMgr.TrackerMissionState.Failure == task_info.state then
 --        TDGAMission:onFailed(task_info.des,task_info.reason)
 --    end
end

--记录自定义事件
function TrackerTalking:SendUserEvent( key, args )
	-- local eventData = args

 --    Utils.DebugLog("TrackerTalking","TD传输自定义事件")
 --    Utils.DebugLog("TrackerTalking",key)
 --    TalkingDataGA:onEvent(key, eventData)
    if key == TrackerMgr.UserEventKey.CreateRole then
        self.helper:SendUserRegister()
    end
end


--记录充值下单
function TrackerTalking:SendChargeOrderRequest( order_info )
	local orderId           = order_info.order_id                                 		-- 支付订单
    local productId         = order_info.product_id .. ":" .. order_info.product_name   -- 商品id
    local currencyAmount    = order_info.product_price                            		-- 金额
    local currencyType      = "CNY"                                         			-- 货币类型 这里是人民币
    local virtualAmount     = order_info.product_count                            		-- 虚拟币金额
    local payType           = "anysdk"                                      			-- 支付途径 最多16个字符
    -- TDGAVirtualCurrency:onChargeRequest(orderId, productId, currencyAmount, currencyType, virtualAmount, payType)
    -- Utils.DebugLog("TrackerTalking","SendChargeOrderRequest",order_info)
    self.helper:SetChargeOrderInfo(order_info)
end

--记录下单成功
function TrackerTalking:SendChargeSuccessed( order_info )
	-- TDGAVirtualCurrency:onChargeSuccess(order_info.orderId)
    self.helper:SendChargeSuccessed()
end

-- --记录下单失败
-- function TrackerTalking:SendChargeFailure( order_info )

-- end

--记录虚拟货币变化
function TrackerTalking:VirtualCurrencyChange( change_info )
	-- -- 获赠
 --    if nil ~= change_info.sign and "+" == change_info.sign then
 --        TDGAVirtualCurrency:onReward(change_info.num, change_info.reason)
 --    -- 消耗
 --    elseif nil ~= change_info.sign and "-" == change_info.sign then
 --        TDGAItem:onPurchase(change_info.reason, 1, change_info.num)
 --    end
end

return TrackerTalking