--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "honorActivity@getInfo", params = {}}
requestInfos.buyLevel = {sign = "honorActivity@buyHonorReward", params = {level = 0}}
requestInfos.buyMedal = {sign = "honorActivity@buyExtraReward", params = {}}
requestInfos.receiveReward = {sign = "honorActivity@receiveReward", params = {rewardId = 0}}

local FeatsActData = class("FeatsActData")

function FeatsActData:ctor(owner)
end

function FeatsActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function FeatsActData:LoadActivityDatas(callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			if callback then
				callback(recv_data.data)
			end
		end
	end
	Network.Send_A(requestInfos.getList.sign, requestInfos.getList.params, Recv)
end

function FeatsActData:BuyLevel(lv, callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			if callback then
				callback(recv_data.data)
			end
		end
	end

	self:SetRequestParams({name = "buyLevel", level = lv})
	Network.Send_A(requestInfos.buyLevel.sign, requestInfos.buyLevel.params, Recv)
end

function FeatsActData:BuyMedal(callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			if callback then
				callback(recv_data.data)
			end
		end
	end
	Network.Send_A(requestInfos.buyMedal.sign, requestInfos.buyMedal.params, Recv)
end

function FeatsActData:ReceiveReward(rId, callback)
	local function Recv(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			if callback then
				callback(recv_data.data)
			end
		end
	end
		self:SetRequestParams({name = "receiveReward", rewardId = rId})
	Network.Send_A(requestInfos.receiveReward.sign, requestInfos.receiveReward.params, Recv)
end

return FeatsActData