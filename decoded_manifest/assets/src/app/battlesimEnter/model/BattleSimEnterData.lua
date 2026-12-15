--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getEndlessBattleHeros = {sign = "getEndlessBattleHeros",params = {section = 1, level = 1}}
requestInfos.startSimulatedBattle = {sign = "simulator@startSimulatedBattle",params = {attFormation = "",defTroopsInfo = ""}}

local checkRequestParams = function ( request )
	Utils.DebugLog("Chain","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("Chain",k)
			Utils.DebugLog("Chain",v)
		end
	end
end

local function TimeOut( tag )
	BattleSimEnterMgr.NetWorkDidOver()
	MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local BattleSimEnterData = class("BattleSimEnterData")


function BattleSimEnterData:ctor()
	self.rankListDatas = {}

	self.resultDatas = nil

	self.shotDatas = {}

end

function BattleSimEnterData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

-- function BattleSimEnterData:GetPrayTypeByIdx( idx )
-- 	pray_idx = idx

-- 	return types[pray_idx]
-- end

function BattleSimEnterData:RequestEndlessBattleHeros( tag )

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetBattleHeros(recv_data.data.myHeros)
			tag.datas = self.heros
		else
			self.heros = nil
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		BattleSimEnterMgr.NetWorkDidOver(tag)
	end
	
	local request = requestInfos.getEndlessBattleHeros
	checkRequestParams(request)
	local ret = Network.Send_A_2(request.sign,request.params,recv,TimeOut)
	if ret == -1 then
		TimeOut(tag)
	end
end

function BattleSimEnterData:SetBattleHeros( datas )
	self.heros = datas
end

function BattleSimEnterData:GetBattleHeros( type )
	return self.heros
end

function BattleSimEnterData:SendSimBattleInfo( tag )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetResultDatas(recv_data.data)
			tag.datas = self.resultDatas
		else
			self.resultDatas = nil
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		BattleSimEnterMgr.NetWorkDidOver(tag)
	end

	checkRequestParams(requestInfos.startSimulatedBattle)
	local ret = Network.Send_A_2(requestInfos.startSimulatedBattle.sign,requestInfos.startSimulatedBattle.params,recv,TimeOut)
	if ret == -1 then
		TimeOut(tag)
	end
end

function BattleSimEnterData:SetResultDatas( datas )
	self.resultDatas = datas
end

function BattleSimEnterData:GetResultDatas( datas )
	return self.resultDatas
end

function BattleSimEnterData:FromatTroopInfo( info )
	


end

return BattleSimEnterData
