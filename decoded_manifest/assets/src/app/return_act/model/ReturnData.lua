--[[
	相关的请求的协议信息
]]
local requestInfos = {}

local function ResetRequest(  )
	requestInfos.getInfo = {sign = "returnActivity@getInfo",params = {type = -1}}
	requestInfos.getRewards = {sign = "returnActivity@getRewards",params = {taskId = 0,type = -1,args = ""}}
	requestInfos.buyDiscount = {sign = "returnActivity@buyDiscount",params = {taskId = 0,type = -1}}
	requestInfos.getBattleInfo = {sign = "returnActivity@getNeverLeftInfo",params = {taskId = 0,type = -1}}
	requestInfos.getBattleReward = {sign = "getNeverLeftReward",params = {taskId = 0,type = -1}}
end



local function TimeOut( )
	ReturnMgr.NetWorkDidFinish()
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local checkRequestParams = function ( request )
	Utils.DebugLog("Seven","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("Seven",k)
			Utils.DebugLog("Seven",v)
		end
	end

end

local ReturnData = class("ReturnData")


function ReturnData:ctor(dynamic,is_new)
	self.ListDatas = nil
	ResetRequest()
end

function ReturnData:SetRequestParams( params )
	local name = params.name
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
	print(requestInfos[name])
end


function ReturnData:LoadBattleInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","ReturnData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetActInfo(recv_data.data)
		else
			self.act_info = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end
		ReturnMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getBattleInfo.sign,requestInfos.getBattleInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end


function ReturnData:TryToRecvBattleRwd(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","ReturnData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.is_get = true
		else
			self.is_get = false
			Utils.DebugLog("Seven",recv_data.data.msg)
		end
		ReturnMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getBattleReward.sign,requestInfos.getBattleReward.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
	Utils.DebugLog("Seven","ReturnData:LoadListDatas")
end

function ReturnData:LoadActInfo()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","ReturnData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetActInfo(recv_data.data)
		else
			self.act_info = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end
		ReturnMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
	Utils.DebugLog("Seven","ReturnData:LoadListDatas")
end

function ReturnData:SetActInfo( datas )
	self.act_info = datas
end

function ReturnData:GetInfo(  )
	return self.act_info
end

function ReturnData:TryToGetRewards()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetActInfo(recv_data.data)
			self.is_get = true
		else
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		ReturnMgr.NetWorkDidFinish()
	end
	self.is_get = false
	local ret = nil
	ret = Network.Send_A_2(requestInfos.getRewards.sign,requestInfos.getRewards.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function ReturnData:SetRewards( rewards )
	self.rewards = rewards
end

function ReturnData:GetRewards( )
	return self.rewards
end

function ReturnData:IsGet( )
	return self.is_get
end

function ReturnData:TryToBuyItem(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetBuyInfo(recv_data.data)
		else
			self.buy_info = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		ReturnMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.buyDiscount.sign,requestInfos.buyDiscount.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ReturnData:SetBuyInfo( info )
	self.buy_info = info
end

function ReturnData:GetBuyInfo(  )
	return self.buy_info
end

return ReturnData
