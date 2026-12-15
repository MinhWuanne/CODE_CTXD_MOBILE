require"src.app.func.trackers.TrackerBase"
local TrackerGio = class("TrackerGio",TrackerBase)

function TrackerGio:ctor( )
	self.constant = {}
	self.order_infos = {}
	-- self.enable = false
	-- if enable == nil then
	-- 	enable = true
	-- end
end


function TrackerGio:CallSDKInit( )
	-- body
end

function TrackerGio:SendLogSuc( sign )
	print("TrackerGio:SendLogSuc: "..sign)
end

function TrackerGio:SendLogFali( sign )
	print("TrackerGio:SendLogFali: "..sign)
end

function TrackerGio:SetTracekerConstant( constant )
	self.constant = constant
end

--记录玩家注册账号信息
function TrackerGio:SendRegisterUserAccount(user_info)
	local args = {accountId = SdkMgr.uid}
	args = {SdkMgr.cjson.encode(args)}
	SdkMgr.CallFunction("trackingio_set_registerwithaccountid", SdkMgr.cjson.encode(args), function ( ... )
		self:SendLogSuc("trackingio_set_registerwithaccountid")
	end, function ( ... )
		self:SendLogFali("trackingio_set_registerwithaccountid")
	end)
end

--记录玩家账号信息
function TrackerGio:SendUserAccount( user_info )
	local args = {accountId = SdkMgr.uid}
	args = {SdkMgr.cjson.encode(args)}
	SdkMgr.CallFunction("trackingio_set_loginsuccessbusiness", SdkMgr.cjson.encode(args), function ( ... )
		self:SendLogSuc("trackingio_set_loginsuccessbusiness")
	end, function ( ... )
		self:SendLogFali("trackingio_set_loginsuccessbusiness")
	end)
end

--记录玩家服务器
function TrackerGio:SendUserSever( sever_info )
	-- body
end

--记录玩家姓名
function TrackerGio:SendUserName( user_name )
	-- body
end

--记录玩家等级
function TrackerGio:SendUserLevel( level )
	-- body
end

--记录任务关卡信息
function TrackerGio:RecordingTask( task_info,filter )
	-- body
end

--记录自定义事件
function TrackerGio:SendUserEvent( key, args )
	-- body
end


--记录充值下单
function TrackerGio:SendChargeOrderRequest( order_info )
	local orderId           = tostring(order_info.order_id)                             -- 支付订单
    local productId         = order_info.product_id .. ":" .. order_info.product_name   -- 商品id
    local currencyAmount    = order_info.product_price  	                            -- 金额
    local currencyType      = "CNY"                                                     -- 货币类型 这里是人民币
    local virtualAmount     = order_info.product_count                                  -- 虚拟币金额
    local payType           = "anysdk"                                                  -- 支付途径 最多16个字符
    self.order_infos[tostring(orderId)] = order_info
	local args = {transactionId = orderId, paymentType = payType, ["currencyType"] = currencyType , ["currencyAmount"] = currencyAmount }
	args = {SdkMgr.cjson.encode(args)}
	SdkMgr.CallFunction("trackingio_set_paymentstart", SdkMgr.cjson.encode(args), nil, nil)
end

--记录下单成功
function TrackerGio:SendChargeSuccessed( order_info )
	local orderId           = tostring(order_info.orderId)                             -- 支付订单
	local _order_info 		= self.order_infos[tostring(orderId)]
	order_info 				= _order_info or order_info
    local productId         = order_info.product_id .. ":" .. order_info.product_name   -- 商品id
    local currencyAmount    = order_info.product_price  	                            -- 金额
    local currencyType      = "CNY"                                                     -- 货币类型 这里是人民币
    local virtualAmount     = order_info.product_count                                  -- 虚拟币金额
    local payType           = "anysdk"                                                  -- 支付途径 最多16个字符

    local args = {transactionId = orderId, paymentType = payType, ["currencyType"] = currencyType , ["currencyAmount"] = currencyAmount }
    args = {SdkMgr.cjson.encode(args)}
	SdkMgr.CallFunction("trackingio_set_payment",SdkMgr.cjson.encode(args), nil, nil)
end

--记录下单失败
function TrackerGio:SendChargeFailure( order_info )
	-- body
end

--记录虚拟货币变化
function TrackerGio:VirtualCurrencyChange( change_info )
	-- body
end

function TrackerGio:Free(  )
	self.order_infos = {}
end

return TrackerGio
