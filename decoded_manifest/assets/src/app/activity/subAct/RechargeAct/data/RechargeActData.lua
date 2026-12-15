--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "keepCharge@getTaskInfo", params = {activityId = 0}}
requestInfos.receiveReward = {sign = "keepCharge@receiveReward", params = {taskId = 0,activityId = 0}}

local RechargeActData = class("RechargeActData")

function RechargeActData:ctor(owner)
	self.owner = owner
	self.TaskDatas = nil
	self.rewardDatas = nil
end

function RechargeActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function RechargeActData:LoadViewInfo()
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

function RechargeActData:SetTaskDatas(datas)
	-- 数据结构
	self.baseInfo = {}
	self.baseInfo.isReceived = datas.isReceived
	self.baseInfo.extra = datas.extra
	self.baseInfo.rewardDec = datas.rewardDec
	self.baseInfo.beginTime = datas.beginTime
	self.baseInfo.endTime = datas.endTime
	self.baseInfo.leftTime = datas.leftTime
	self.baseInfo.background = datas.background
	self.baseInfo.title = datas.title
	self.baseInfo.keepReward = datas.keepReward
	self.baseInfo.hasDays = datas.hasDays
	self.baseInfo.keepDays = datas.keepDays
	self.baseInfo.keepTaskId = datas.keepTaskId

	self.taskList = datas.taskList
	-- local function Sort(a, b)
	-- 	if (3 == a.state or 4 == a.state) and (3 == b.state or 4 == b.state) then
	-- 		return false
	-- 	elseif 3 == a.state and (3 ~= b.state or 4 == b.state) then
	-- 		return false
	-- 	elseif (3 ~= a.state or 4 == a.state) and 3 == b.state then
	-- 		return true
	-- 	else
	-- 		if a.complate and b.complate then
	-- 			return false
	-- 		elseif a.complate and not b.complate then
	-- 			return true
	-- 		elseif not a.complate and b.complate then
	-- 			return false
	-- 		elseif not a.complate and not b.complate then
	-- 			return false
	-- 		end
	-- 	end
	-- end
	-- table.sort(self.taskList, Sort)
	local _tInvalid = {}
	local _tValid = {}
	for _, info in ipairs(self.taskList) do
		if info.state == 4 or (info.complate and info.state == 3) then
			table.insert(_tInvalid, info)
		else
			table.insert(_tValid, info)
		end
	end
	table.mergeArray(_tValid, _tInvalid)
	datas.taskList = _tValid
	self.taskList = _tValid
	--
	self.TaskDatas = datas
end

function RechargeActData:GetTaskDatas()
	return self.TaskDatas
end

function RechargeActData:GetBaseInfo()
	return self.baseInfo
end

function RechargeActData:GetTaskList()
	return self.taskList
end

function RechargeActData:GetTaskByIdx(idx)
	return self.taskList[idx]
end

function RechargeActData:GetRewardsByIdx(idx)
	local task = self:GetTaskByIdx(idx)
	return task.rewardList
end

--
function RechargeActData:ReceiveReward()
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

function RechargeActData:SetRewardDatas(datas)
	self.rewardDatas = datas
end

function RechargeActData:GetRewardDatas()
	return self.rewardDatas
end

return RechargeActData