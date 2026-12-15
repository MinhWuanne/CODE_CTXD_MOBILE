require"src.app.func.trackers.TrackerBase"
local TrackerMofang = class("TrackerMofang",TrackerBase)
function TrackerMofang:ctor( )
	self.constant = {}
	self.events = {}
	self.event_id = 10001
	self.load_id = -1
	--
	self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
		self:PushEventQue()
	end, 10, false)
end

function TrackerMofang:CallSDKInit( )
	-- body
end

function TrackerMofang:SetTracekerConstant( constant )
	self.constant = constant
end


--记录玩家账号信息
function TrackerMofang:SendUserAccount( user_info )
	
end

--记录玩家服务器
function TrackerMofang:SendUserSever( sever_info )
	-- body
end

--记录玩家姓名
function TrackerMofang:SendUserName( user_name )
	-- body
end

--记录玩家等级
function TrackerMofang:SendUserLevel( level )
	-- body
end

--记录任务关卡信息
function TrackerMofang:RecordingTask( task_info,filter )
	-- body
end

--记录自定义事件
function TrackerMofang:SendUserEvent( key, args , _key )
	--不记录进入世界事件
	local id = TrackerMgr.UserEventId[_key]

	--没有id的事件，魔方不记录
	if not id then
		return
	end

	if _key == TrackerMgr.UserEventKey.Guide then
		local pos = key:find("_") + 1
		local step = key:sub(pos)
		id = id .. step
	end

	local event = {["id"] = id, ["key"] = key, count = 1}
	self:AddEventToQue(event)
	self.event_id = self.event_id + 1
end

--加入到延迟队列里面
function TrackerMofang:AddEventToQue( event )
	local ele = nil
	for i=1,#self.events do
		ele = self.events[i]
		if ele.key == event.key then
			ele.count = ele.count + 1
			return
		end
	end

	self.events[#self.events + 1] = event
end

--推送
function TrackerMofang:PushEventQue( )
	local evt = nil

	for i=1,#self.events do
		evt = self.events[i]
		self:CalSender(evt)
	end

	self.events = {}
end

function TrackerMofang:CalSender( event )
	
	if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
		local luaoc = require "src.cocos.cocos2d.luaoc"
		event.count = tostring(event.count)
		local ok, ret = luaoc.callStaticMethod(
			"RootViewController", 
			"moFangOnEvent", 
			event)
		if not ok then
			Utils.DebugLog("TrackerMofang","lua Mofang CalSender failure...........")
		else
			Utils.DebugLog("TrackerMofang","lua Mofang CalSender ok")
		end

	elseif cc.PLATFORM_OS_ANDROID == TargetPlatform then
		local _args = {event.id,event.key,event.count}

		local luaj = require "src.cocos.cocos2d.luaj"
		local clz = "org/cocos2dx/lua/AppActivity"
		local ok, ret = luaj.callStaticMethod(clz, "moFangOnEvent", _args, "(Ljava/lang/String;Ljava/lang/String;I)V")

		if not ok then
			Utils.DebugLog("TrackerMofang","lua Mofang CalSender failure...........")
		else
			Utils.DebugLog("TrackerMofang","lua Mofang CalSender ok")
		end
	end
end

--记录充值下单
function TrackerMofang:SendChargeOrderRequest( order_info )
	-- body
end

--记录下单成功
function TrackerMofang:SendChargeSuccessed( order_info )

end

--记录下单失败
function TrackerMofang:SendChargeFailure( order_info )
	-- body
end

--记录虚拟货币变化
function TrackerMofang:VirtualCurrencyChange( change_info )
	-- body
end

function TrackerMofang:Free( )
	if self.timer then
		self.timer:TimerOver()
		self.timer = nil
	end

	self:PushEventQue()
end

return TrackerMofang
