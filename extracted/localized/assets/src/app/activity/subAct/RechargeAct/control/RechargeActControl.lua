local RechargeActControl = class("RechargeActControl")

function RechargeActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function RechargeActControl:Start( )
	self.dataMgr = require("src.app.activity.subAct.RechargeAct.data.RechargeActData").new(self)
	self.view = require("src.app.activity.subAct.RechargeAct.view.RechargeActView").new(self)
	self:LoadViewDatas()
end

function RechargeActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function RechargeActControl:LoadViewDatas()
	local data = ActivityMgr.dataMgr:GetDataByIdx(self.idx)
	local params = {}
	params.name = "getList"
	self.activityId = data.activityId
	params.activityId = self.activityId
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function()
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function RechargeActControl:ShowView()
	local datas = self.dataMgr:GetTaskDatas()
	if datas then
		self.view:Start(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function RechargeActControl:GetDataByIdx(idx)
	local datas = self.dataMgr:GetTaskDatas()
	return datas.taskList[idx]
end

function RechargeActControl:GetBaseInfo()
	return self.dataMgr:GetBaseInfo()
end

function RechargeActControl:GetTaskList()
	return self.dataMgr:GetTaskList()
end

function RechargeActControl:GetTaskByIdx(idx)
	return self.dataMgr:GetTaskByIdx(idx)
end

function RechargeActControl:GetRewardsByIdx(idx)
	return self.dataMgr:GetRewardsByIdx(idx)
end

---------------------------------------------------

function RechargeActControl:TryToGetRewards(idx)
	local task_id = nil
	local rewards = nil
	if idx then
		task_id = self:GetTaskByIdx(idx).taskId
		rewards = self:GetRewardsByIdx(idx)
	else
		task_id = self:GetBaseInfo().keepTaskId
		rewards = self:GetBaseInfo().keepReward
	end
	local params = {}
	params.name = "receiveReward"
	params.taskId = task_id
	params.activityId = self.activityId
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function(state)
		self:GetRewards(rewards, state)
	end
	self.dataMgr:ReceiveReward()
end

function RechargeActControl:GetRewards(rewards, state)
	if rewards then
		if state then
			Utils.ShowRewards(rewards)
			if rewards.heroInfo then
				PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
			end
		end
		self:LoadViewDatas()
	end
end

function RechargeActControl:NetWorkDidOver(state)
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal(state)
		table.remove(self.operationQueue,1)
	end 
end

return RechargeActControl