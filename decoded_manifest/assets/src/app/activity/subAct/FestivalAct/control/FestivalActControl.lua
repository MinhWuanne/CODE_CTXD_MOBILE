local FestivalActControl = class("FestivalActControl")

function FestivalActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function FestivalActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.FestivalAct.data.FestivalActData").new(self)
	self.view = require("src.app.activity.subAct.FestivalAct.view.FestivalActView").new(self)
	self:LoadViewDatas()
end

function FestivalActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function FestivalActControl:LoadViewDatas()
	local data = ActivityMgr.dataMgr:GetDataByIdx(self.idx)
	local params = {}
	params.name = "getList"
	params.params = {}
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function()
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function FestivalActControl:ShowView()
	local datas = self.dataMgr:GetTaskDatas()
	if datas then
		self.view:Start()
		ActivityMgr.view:ShowActivityView()
	end
end
function FestivalActControl:GetActivityName()
	return ActivityMgr.dataMgr:GetDataByIdx(self.idx).activityTitle
end
-- 获取任务标题栏的信息
function FestivalActControl:GetBaseInfo()
	return self.dataMgr:GetBaseInfo()
end
-- 获取消耗道具
function FestivalActControl:GetCostPropInfo()
	return self.dataMgr:GetCostPropInfo()
end
-- 获取某一类型任务
function FestivalActControl:GetTaskInfoByType(task_type)
	return self.dataMgr:GetTaskInfoByType(task_type)
end
-- 获取某一类型任务中每条的奖励
function FestivalActControl:GetTaskReward(task_type, idx)
	return self.dataMgr:GetTaskReward(task_type, idx)
end
-- 获取某一类型任务中每条的消耗
function FestivalActControl:GetTaskCosts(task_type, idx)
	return self.dataMgr:GetTaskCosts(task_type, idx)
end

----------------------------------------------

function FestivalActControl:TryToGetRewards(task_type, task_id, num, callback)
	local params = {}
	params.name = "receiveReward"
	params.type = "task"..task_type
	params.id = task_id
	params.num = num
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#ChainMgr.operationQueue + 1] = function()
		if callback then
			callback()
		end
		self:GetRewards(task_type, task_id, num)
	end
	self.dataMgr:ReceiveReward()
end

function FestivalActControl:GetRewards(task_type, task_id, num)
	local rewards = self.dataMgr:GetTaskRewardById(task_type, task_id)
	if rewards then
		rewards[1].num = rewards[1].num * num
		Utils.ShowRewards(rewards)
		self:LoadViewDatas()
		if rewards.heroInfo then
			PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
		end
	end
end

function FestivalActControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

return FestivalActControl