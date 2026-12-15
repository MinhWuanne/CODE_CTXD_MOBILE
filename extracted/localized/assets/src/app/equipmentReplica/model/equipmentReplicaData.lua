--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getInfo = {sign = "tumulus@getInfo",params = nil}
requestInfos.previewFight = {sign = "tumulus@previewFight",params = {id = 0}}
requestInfos.fight = {sign = "tumulus@fight",params = {id = 0}}
requestInfos.mopUp = {sign = "tumulus@mopUp",params = {id = 0}}

local function TimeOut(  )
	EquipmentReplicaMgr.NetWorkDidOver()
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local EquipmentReplicaData = class("EquipmentReplicaData")

function EquipmentReplicaData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		params.name = nil
		local param = target.params
		for k,v in pairs(params) do
			param[k] = v
		end

	end

end

function EquipmentReplicaData:ctor()
	self.infoDatas 			= nil
	self.previewFightDatas 	= nil
	self.fightDatas 		= nil	
	self.rewardDatas 		= nil

end

--界面信息
function EquipmentReplicaData:LoadInfoDatas()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetInfoDatas(data)
		else
			self.infoDatas = nil
			Utils.DebugLog("EquipmentReplica",recv_data.data.msg)
		end
		EquipmentReplicaMgr.NetWorkDidOver()
	end

	-- checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function EquipmentReplicaData:SetInfoDatas(data)
	self.infoDatas = data
end

function EquipmentReplicaData:GetInfoDatas()
	return self.infoDatas
end

function EquipmentReplicaData:GetItemDataByIdx( idx )
	local itemDatas = self.infoDatas.tumulusList
	return itemDatas[idx]
end

--战斗数据

--战斗前
function EquipmentReplicaData:LoadPreviewDatas( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetPreviewDatas(data)
		else
			self.previewFightDatas = nil
			Utils.DebugLog("EquipmentReplica",recv_data.data.msg)
		end
		EquipmentReplicaMgr.NetWorkDidOver()
	end

	-- checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.previewFight.sign,requestInfos.previewFight.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function EquipmentReplicaData:SetPreviewDatas( data )
	self.previewFightDatas = data
end

function EquipmentReplicaData:GetPreviewDatas( )
	return self.previewFightDatas
end

--战斗中
function EquipmentReplicaData:LoadFightDatas()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			-- local data = recv_data.data
			self:SetFightDatas(recv_data)
		else
			self.fightDatas = nil
			Utils.DebugLog("EquipmentReplica",recv_data.data.msg)
		end
		EquipmentReplicaMgr.NetWorkDidOver()
	end

	-- checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.fight.sign,requestInfos.fight.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function EquipmentReplicaData:SetFightDatas(datas)
	self.infoDatas.tumulusNum = self.infoDatas.tumulusNum - 1
	self.fightDatas = datas
end

function EquipmentReplicaData:GetFightDatas()
	return self.fightDatas
end

--扫荡数据
function EquipmentReplicaData:LoadMopDatas()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)

		if UserDefine.MsgRecvOK == recv_data.state then
			local data = recv_data.data
			self:SetMopDatas(data.rewards)
		else
			self.rewardDatas = nil
			Utils.DebugLog("EquipmentReplica",recv_data.data.msg)
		end
		EquipmentReplicaMgr.NetWorkDidOver()
	end

	-- checkRequestParams(requestInfos.getList)
	local ret = Network.Send_A_2(requestInfos.mopUp.sign,requestInfos.mopUp.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function EquipmentReplicaData:SetMopDatas(datas)
	self.infoDatas.tumulusNum = self.infoDatas.tumulusNum - 1
	self.rewardDatas = datas
end

function EquipmentReplicaData:GetMopDatas()
	return self.rewardDatas
end


--数据操作和检查
function EquipmentReplicaData:CheckPlayLockByIdx( idx )
	if idx < 1 then
		return true
	end

	local data = self.infoDatas.tumulusList[idx]

	local lock = data.isLock

	return lock
end

function EquipmentReplicaData:GetLeftChallengeTimes( )
	return self.infoDatas.tumulusNum
end

function EquipmentReplicaData:CheckChallengeSuc(  )
	
end

function EquipmentReplicaData:GetPlayIdByIdx( idx )

	if idx < 1 then
		return 0
	end

	local data = self.infoDatas.tumulusList[idx]

	self.curId = data.id

	return self.curId
end

function EquipmentReplicaData:GetTheLastestPlayIndex(  )
	
	local playDatas = self.infoDatas.tumulusList
	local unLockIdx = 0
	local data = nil

	for i=1,#playDatas do
		data = playDatas[i]

		if data.isLock then
			break
		end

		unLockIdx = i
	end
	return unLockIdx
end

return EquipmentReplicaData