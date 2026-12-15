--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "turntable@GetInfo", params = {}}
requestInfos.gamblingReward = {sign = "turntable@Gambling", params = {}}
requestInfos.receiveReward = {sign = "turntable@GetReward", params = {rewardId = 0}}

local TurnActData = class("TurnActData")

function TurnActData:ctor(owner)
	self.owner = owner
	self.TaskDatas = nil
	self.rewardDatas = nil
end

function TurnActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function TurnActData:LoadViewInfo()
	local recv = function(evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetTaskDatas(recv_data.data)
		else
			self.TaskDatas = nil
		end
		self.owner:NetWorkDidOver()
	end
	Network.Send_A(requestInfos.getList.sign, requestInfos.getList.params, recv)
end

function TurnActData:SetTaskDatas(datas)
	-- 数据结构
	self.baseInfo = {}
	self.baseInfo.dayMax = datas.dayMax
	self.baseInfo.totalTimes = datas.totalTimes
	self.baseInfo.needDiamonds = datas.needDiamonds
	self.baseInfo.totalMax = datas.totalMax
	self.baseInfo.dayTimes = datas.dayTimes
	self.baseInfo.hasTimes = datas.hasTimes
	self.baseInfo.paidDiamonds = datas.paidDiamonds
	self.baseInfo.prompt = datas.prompt

	self.baseInfo.startTime = datas.startTime
	self.baseInfo.endTime = datas.endTime
	self.baseInfo.leftTime = datas.leftTime

	self.prizeList = datas.prizeList 	-- 转盘上的奖励
	self.rewardList = datas.rewardList	-- 抽奖次数奖励
	self.baseInfo.achiveCnt = 0
	for i, reward in ipairs(self.rewardList) do
		reward.state = datas["reward"..i]
		if reward.acquiredTimes <= self.baseInfo.totalTimes then
			self.baseInfo.achiveCnt = self.baseInfo.achiveCnt + 1
		end
	end
	--
	self.TaskDatas = datas
end

function TurnActData:GetTaskDatas()
	return self.TaskDatas
end

function TurnActData:GetBaseInfo()
	return self.baseInfo
end

function TurnActData:GetTaskList()
	return self.taskList
end

function TurnActData:GetRewardList()
	return self.rewardList
end

function TurnActData:GetPrizeList()
	return self.prizeList
end

--
function TurnActData:ReceiveGambling()
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
		else
			self.rewardDatas = nil
		end
		self.owner:NetWorkDidOver(UserDefine.MsgRecvOK == recv_data.state)
	end
	Network.Send_A(requestInfos.gamblingReward.sign, requestInfos.gamblingReward.params, recv)
end

function TurnActData:ReceiveReward()
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
		else
			self.rewardDatas = nil
		end
		self.owner:NetWorkDidOver(UserDefine.MsgRecvOK == recv_data.state)
	end
	Network.Send_A(requestInfos.receiveReward.sign, requestInfos.receiveReward.params, recv)
end

function TurnActData:SetRewardDatas(datas)
	self.rewardDatas = datas
end

function TurnActData:GetRewardDatas()
	return self.rewardDatas
end

return TurnActData