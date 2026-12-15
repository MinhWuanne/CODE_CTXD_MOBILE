--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "uplvActivity@getRewardList",params = nil}
requestInfos.receiveReward = {sign = "uplvActivity@receiveReward",params = {rewardVid = 0}}

local UpgradeActData = class("UpgradeActData")

function UpgradeActData:ctor( owner )
	self.owner = owner
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil
end

function UpgradeActData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function UpgradeActData:LoadViewInfo( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Activity",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
			Utils.DebugLog("Activity",recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getList.sign,requestInfos.getList.params,recv)
end

function UpgradeActData:SetListDatas( datas )
	self.ListDatas = datas
end

function UpgradeActData:GetListDatas( )
	return self.ListDatas
end

function UpgradeActData:ReceiveReward( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Activity",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then

		else
			self.rewardDatas = nil
			Utils.DebugLog("Activity",recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.receiveReward.sign,requestInfos.receiveReward.params,recv)
end

function UpgradeActData:SetRewardDatas( datas )
	self.rewardDatas = datas
end

function UpgradeActData:GetRewardDatas( )
	return self.rewardDatas
end

return UpgradeActData