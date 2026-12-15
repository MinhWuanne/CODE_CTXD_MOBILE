--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "month@getMonthCardList", params = {}}
requestInfos.receiveReward = {sign = "month@receiveDailyRewards", params = {cardId = 0}}

local MonthCardData = class("MonthCardData")

function MonthCardData:ctor( owner )
	self.owner = owner
	self.ListDatas = nil

	self.rewardDatas = nil
end

function MonthCardData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function MonthCardData:LoadViewInfo( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getList.sign,requestInfos.getList.params,recv)
end

function MonthCardData:SetListDatas( datas )
	self.ListDatas = datas
end

function MonthCardData:GetListDatas( )
	return self.ListDatas
end

function MonthCardData:ReceiveReward( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.rewardDatas = recv_data.data
		else
			self.rewardDatas = nil
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.receiveReward.sign,requestInfos.receiveReward.params,recv)
end

function MonthCardData:SetRewardDatas( datas )
	self.rewardDatas = datas
end

function MonthCardData:GetRewardDatas( )
	return self.rewardDatas
end

return MonthCardData