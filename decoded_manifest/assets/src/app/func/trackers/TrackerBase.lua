TrackerBase = class("TrackerBase")

function TrackerBase:ctor( )
	self.constant = {}
	-- self.enable = false
	-- if enable == nil then
	-- 	enable = true
	-- end
end

-- function TrackerBase:SetEnable( enable )
-- 	if self.enable ~= nil and self.enable == enable then
-- 		return
-- 	end

-- 	self.enable = enable

-- 	if self.enable then
-- 		self:CallSDKInit()
-- 	end

-- end

function TrackerBase:CallSDKInit( )
	-- body
end

function TrackerBase:SetTracekerConstant( constant )
	self.constant = constant
end

--记录玩家注册账号信息
function TrackerBase:SendRegisterUserAccount(user_info)

end

--记录玩家账号信息
function TrackerBase:SendUserAccount( user_info )
	
end

--记录玩家服务器
function TrackerBase:SendUserSever( sever_info )
	-- body
end

--记录玩家姓名
function TrackerBase:SendUserName( user_name )
	-- body
end

--记录玩家等级
function TrackerBase:SendUserLevel( level )
	-- body
end

--记录任务关卡信息
function TrackerBase:RecordingTask( task_info,filter )
	-- body
end

--记录自定义事件
function TrackerBase:SendUserEvent( key, args )
	-- body
end


--记录充值下单
function TrackerBase:SendChargeOrderRequest( order_info )
	-- body
end

--记录下单成功
function TrackerBase:SendChargeSuccessed( order_info )
	-- body
end

--记录下单失败
function TrackerBase:SendChargeFailure( order_info )
	-- body
end

--记录虚拟货币变化
function TrackerBase:VirtualCurrencyChange( change_info )
	-- body
end

--调用一些特定的统计方法
function TrackerBase:CalCustomTrackFunc( func_name,args )
	-- body
end

function TrackerBase:Free(  )
	-- body
end

-- return TrackerBase
