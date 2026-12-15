--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getCostInfo = {sign = "divinate@getCostInfo",params = nil}
requestInfos.divinateOnce = {sign = "divinate@divinateOnce",params = {type = "FREE",prayType = 1}}
requestInfos.divinateFive = {sign = "divinate@divinateFive",params = {prayType = 1}}

local DIVINATETYEPS = {FREE = "FREE",PROPS = "PROPS",DIAMOND = "DIAMOND"}

local checkRequestParams = function ( request )
	Utils.DebugLog("Chain","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("Chain",k)
			Utils.DebugLog("Chain",v)
		end
	end

end

local function TimeOut( )
	ChainMgr.NetWorkDidOver()
	MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local GossipData = class("GossipData")


function GossipData:ctor()
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil

end

function GossipData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function GossipData:GetPrayTypeByIdx( idx )
	pray_idx = idx

	return types[pray_idx]
end

function GossipData:LoadListDatas()

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		GossipMgr.NetWorkDidOver()
	end
	checkRequestParams(requestInfos.getCostInfo)
	local ret = Network.Send_A_2(requestInfos.getCostInfo.sign,requestInfos.getCostInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function GossipData:SetListDatas( datas )
	self.ListDatas = datas[1]

end

function GossipData:GetListDatas(  )
	return self.ListDatas
end

function GossipData:GetHerosDatasByIdx( idx )
	local data = nil

	if self.ListDatas then
		Utils.DebugLog("Chain","GetHerosDatasByIdx")
		Utils.DebugLog("Chain",idx)
		Utils.DebugLog("Chain",self.ListDatas.heros[idx])
		data = self.ListDatas.heros[idx]
	end
	return data
end

function GossipData:CheckCost( times )
	if not times then
		return false
	end

	local cost = nil
	local left = ValueModify.GetValue(ValueModify.type.diamond)
	if times > 1 then
		cost = self.ListDatas.nextFiveCost
	else
		cost = self.ListDatas.nextCost
	end

	if self.ListDatas.maxFreeTimes - self.ListDatas.useFreeTimes - times >= 0 then
		cost = 0
	end

	print("GossipData:CheckCos")
	print(cost)
	print(left)
	left = left - cost

	return left >= 0,cost
end

function GossipData:GetDivinateType( )
	local type = nil
	local viewDatas = self.ListDatas
	local freeNum = viewDatas.maxFreeTimes - viewDatas.useFreeTimes
    local token = viewDatas.propsInfo
    local cost_time = viewDatas.maxBuyTimes - viewDatas.useBuyTimes

    if freeNum > 0 then
    	type = DIVINATETYEPS.FREE
    elseif token.num > 0 then
    	type = DIVINATETYEPS.PROPS
    else
    	type = DIVINATETYEPS.DIAMOND
    end

    return type
end

function GossipData:DivinateOnce( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetGossipResults(recv_data.data)
		else
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		GossipMgr.NetWorkDidOver()
	end
	self.resluts = nil
	checkRequestParams(requestInfos.divinateOnce)
	local ret = Network.Send_A_2(requestInfos.divinateOnce.sign,requestInfos.divinateOnce.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function GossipData:DivinateFive( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetGossipResults(recv_data.data)
		else
			self.ListDatas = nil
			Utils.DebugLog("Chain",recv_data.data.msg)
		end
		GossipMgr.NetWorkDidOver()
	end
	self.resluts = nil
	checkRequestParams(requestInfos.divinateFive)
	local ret = Network.Send_A_2(requestInfos.divinateFive.sign,requestInfos.divinateFive.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function GossipData:SetGossipResults( data )
	if data.reward then
		self.resluts = {data}
	else
		self.resluts = data
	end
end

function GossipData:GetGossipResults( )
	return self.resluts
end

return GossipData
