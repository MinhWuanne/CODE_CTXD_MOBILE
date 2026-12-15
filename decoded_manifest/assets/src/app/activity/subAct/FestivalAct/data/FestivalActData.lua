--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getList = {sign = "festival@getTaskInfo", params = {}}
requestInfos.receiveReward = {sign = "festival@receiveRewards", params = {type = 0, id = 0, num = 0}}

local FestivalActData = class("FestivalActData")

function FestivalActData:ctor(owner)
	self.owner = owner
	self.TaskDatas = nil
	self.rewardDatas = nil
end

function FestivalActData:SetRequestParams(params)
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k, v in pairs(params) do
			param[k] = v
		end
	end
end

function FestivalActData:LoadViewInfo()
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

function FestivalActData:SetTaskDatas(datas)
	-- 数据结构
	self.baseInfo = {}
	self.baseInfo.beginTime = datas.beginTime
	self.baseInfo.endTime 	= datas.endTime
	self.baseInfo.leftTime 	= datas.leftTime
	self.baseInfo.title 	= datas.title
	self.baseInfo.leftPic 	= datas.leftPic
	self.baseInfo.rightPic 	= datas.rightPic
	self.baseInfo.tabPic 	= datas.tabPic
	self.baseInfo.background = datas.background
	self.baseInfo.smallIcon = datas.smallIcon
	self.baseInfo.activityIntro = datas.activityIntro
	-- 消耗的道具
	self.propRes = {}
	table.insert(self.propRes, datas.item1)
	table.insert(self.propRes, datas.item2)
	--
	self.taskType = {}
	self:SetTaskType(datas)
	--
	self.TaskDatas = datas
end

function FestivalActData:SetTaskType(datas)
	for i = 1, 3 do
		local tasks = datas["task"..i]
		if not tasks then return end
		local task = {}
		for _, info in ipairs(tasks) do
			local _t = clone(info)
			_t.leftTryCount = _t.canTryCount - _t.hasTryCount
			_t.cost = {}
			if _t.num1 then
				local _tRes = clone(self.propRes[1])
				_tRes.needNum = _t.num1
				table.insert(_t.cost, _tRes)
			end
			if _t.num2 then
				local _tRes = clone(self.propRes[2])
				_tRes.needNum = _t.num2
				table.insert(_t.cost, _tRes)
			end
			table.insert(task, _t)
		end
		table.insert(self.taskType, task)
	end
end

------------------------------------------------
function FestivalActData:GetTaskDatas()
	return self.TaskDatas
end
-- 获取任务标题栏的信息
function FestivalActData:GetBaseInfo()
	return self.baseInfo
end
-- 获取消耗道具
function FestivalActData:GetCostPropInfo()
	return self.propRes
end
-- 获取某一类型任务
function FestivalActData:GetTaskInfoByType(task_type)
	return self.taskType[task_type]
end
-- 获取某一类型任务中每条的奖励
function FestivalActData:GetTaskReward(task_type, idx)
	local task = self:GetTaskInfoByType(task_type)
	return task[idx].rewards
end
-- 获取某一类型任务中每条的奖励
function FestivalActData:GetTaskRewardById(task_type, id)
	local task = self:GetTaskInfoByType(task_type)
	for _, v in ipairs(task) do
		if id == v.taskId then
			return v.rewards
		end
	end
end
-- 获取某一类型任务中每条的消耗
function FestivalActData:GetTaskCosts(task_type, idx)
	local task = self:GetTaskInfoByType(task_type)
	return task[idx].cost
end

------------------------------------------------
function FestivalActData:ReceiveReward()
	local recv = function (evt_data)
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
		else
			self.rewardDatas = nil
		end
		self.owner:NetWorkDidOver()
	end
	Network.Send_A(requestInfos.receiveReward.sign, requestInfos.receiveReward.params, recv)
end

function FestivalActData:SetRewardDatas(datas)
	self.rewardDatas = datas
end

function FestivalActData:GetRewardDatas()
	return self.rewardDatas
end

return FestivalActData