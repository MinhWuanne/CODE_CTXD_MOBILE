--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getArmyChain = {sign = "equip@getArmyChain",params = {type = 0}}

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

local ChainData = class("ChainData")


function ChainData:ctor()
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil

end

function ChainData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function ChainData:GetPrayTypeByIdx( idx )
	pray_idx = idx

	return types[pray_idx]
end

function ChainData:LoadListDatas()

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		ChainMgr.NetWorkDidOver()
	end
	checkRequestParams(requestInfos.getArmyChain)
	local ret = Network.Send_A_2(requestInfos.getArmyChain.sign,requestInfos.getArmyChain.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function ChainData:SetListDatas( datas )
	self.ListDatas = datas
	self:SafeRemove(self.ListDatas.heros)

end

function ChainData:SafeRemove( arr )
	local ele = nil

	for i=#arr,1,-1 do
		ele = arr[i]

		local isEmty = true
		for k,v in pairs(ele) do
			isEmty = false
			break
		end
		if isEmty then
			table.remove(arr,i)
		end
	end

end

function ChainData:GetListDatas(  )
	return self.ListDatas
end

function ChainData:GetHerosDatasByIdx( idx )
	local data = nil

	if self.ListDatas then
		Utils.DebugLog("Chain","GetHerosDatasByIdx")
		Utils.DebugLog("Chain",idx)
		Utils.DebugLog("Chain",self.ListDatas.heros[idx])
		data = self.ListDatas.heros[idx]
	end
	return data
end

return ChainData
