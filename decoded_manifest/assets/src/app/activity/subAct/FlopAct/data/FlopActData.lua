--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "jewelry@getActivityInfo", params = {}}
requestInfos.storeList = {sign = "jewelry@enterStore", params = {}}

local FlopActData = class("FlopActData")

function FlopActData:ctor(owner)
	self.owner = owner
	self.flopDatas = nil
	self.flopDatas = nil
	self.storeDatas = nil
	self.rewardDatas = nil
end

function FlopActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function FlopActData:LoadActivityDatas(callback)
	if not self.flopDatas then
		local function Recv(evt_data)
			local recv_data = Network.RecvEvt(evt_data)
			if UserDefine.MsgRecvOK == recv_data.state then
				self:SetActivityDatas(recv_data.data)
				if callback then
					callback()
				end
			else
			end
		end
		Network.Send_A("openCard@getActivityInfo", {}, Recv)
	else
		if callback then
			callback()
		end
	end
end

function FlopActData:SetActivityDatas(datas)
	self.baseInfo = {}
	self.baseInfo.beginTime   = datas.beginTime
	self.baseInfo.endTime 	  = datas.endTime
	self.baseInfo.bigIcon 	  = datas.bigIcon
	self.baseInfo.smallIcon   = datas.smallIcon
	self.baseInfo.smallTitle  = datas.smallTitle
	self.baseInfo.smallDesc   = datas.smallDesc
	self.baseInfo.leftTime 	  = datas.leftTime
	self.baseInfo.openTimes   = datas.openTimes
	self.baseInfo.resetTimes  =  datas.resetTimes
	self.baseInfo.coinInfo    =  datas.coinInfo
	self.baseInfo.openCostNum = datas.openCostNum
	self.baseInfo.resetCostNum= datas.resetCostNum
	self.baseInfo.leftFreeOpenTimes = datas.leftFreeOpenTimes
	self.baseInfo.leftFreeResetTimes= datas.leftFreeResetTimes
	self.baseInfo.leftOpenTimes = datas.leftOpenTimes
	self.baseInfo.taskTabIsRed = datas.taskTabIsRed

	self.cardInfos = datas.cardInfos
	self.cardRewards = datas.cardRewards
	self.flopDatas = datas
end

function FlopActData:GetTaskDatas()
	return self.flopDatas
end

function FlopActData:GetBaseInfo()
	return self.baseInfo
end

function FlopActData:GetScoreList()
	return self.scoreList
end

function FlopActData:GetCardsInfo()
	return self.cardInfos
end

function FlopActData:GetCardRewardById(id)
	for _, info in ipairs(self.cardRewards) do
		if id == info.rewardId then
			return info.reward[1]
		end
	end
end

function FlopActData:GetBestCardReward()
	local rewards = clone(self.cardRewards)
	for i, info in ipairs(rewards) do
		if 1 == info.quality then
			local bestReward = table.remove(rewards, i)
			return bestReward, rewards
		end
	end
end

function FlopActData:GetCardRewards()
	local _tReward = clone(self.cardRewards)
	table.sort(_tReward, function(a, b)
		if a.reward[1].quality and b.reward[1].quality then
			return a.reward[1].quality > b.reward[1].quality
		elseif a.reward[1].quality then
			return true
		elseif b.reward[1].quality then
			return false
		else
			return false
		end
	end)
	return _tReward
end

function FlopActData:SetTaskTabRed(taskTabIsRed)
	self.baseInfo.taskTabIsRed = taskTabIsRed
end
--

function FlopActData:LoadTaskDatas(callback)
	if not self.taskDatas then
		local function Recv(evt_data)
			local recv_data = Network.RecvEvt(evt_data)
			if UserDefine.MsgRecvOK == recv_data.state then
				self:SetTaskDatas(recv_data.data)
				if callback then
					callback()
				end
			else
			end
		end
		Network.Send_A("openCard@getTaskInfo", {}, Recv)
	else
		if callback then
			callback()
		end
	end
end

function FlopActData:SetTaskDatas(datas)
	self.taskList = datas.taskList
	self.scoreList = datas.scoreBox
	self.baseInfo.taskTabIsRed = datas.taskTabIsRed
	self.baseInfo.totalOpenTimes = datas.totalOpenTimes
	--
	local _tInvalid = {}
	local _tValid = {}
	for _, info in ipairs(datas.taskList) do
		if info.completed and info.state == 3 then
			table.insert(_tInvalid, info)
		else
			table.insert(_tValid, info)
		end
	end
	table.mergeArray(_tValid, _tInvalid)
	datas.taskList = _tValid
	self.taskList = datas.taskList
	self.taskDatas = datas
end

function FlopActData:GetTaskList()
	return self.taskList
end

function FlopActData:ResetTaskList()
	self.taskDatas = nil
end

return FlopActData