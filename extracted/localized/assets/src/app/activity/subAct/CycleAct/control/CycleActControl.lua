local CycleActControl = class("CycleActControl")

function CycleActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function CycleActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.CycleAct.data.CycleActData").new(self)
	self.view = require("src.app.activity.subAct.CycleAct.view.CycleActView").new(self)
	self:LoadViewDatas()
end

function CycleActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function CycleActControl:LoadViewDatas()
	local data = ActivityMgr.dataMgr:GetDataByIdx(self.idx)
	local params = {}
	params.name = "getList"
	params.activityId = data.activityId
	self.dataMgr:SetRequestParams(params)
	self.operationQueue[#self.operationQueue + 1] = function()
		self:ShowView()
	end
	self.dataMgr:LoadViewInfo()
end

function CycleActControl:ShowView()
	local datas = self.dataMgr:GetTaskDatas()
	if datas then
		self.view:Start(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function CycleActControl:GetDataByIdx(idx)
	local datas = self.dataMgr:GetTaskDatas()
	return datas.taskList[idx]
end

function CycleActControl:GetBaseInfo()
	return self.dataMgr:GetBaseInfo()
end

function CycleActControl:GetTaskList()
	return self.dataMgr:GetTaskList()
end

function CycleActControl:GetTaskByIdx(idx)
	return self.dataMgr:GetTaskByIdx(idx)
end

function CycleActControl:GetRewardsByIdx(idx)
	return self.dataMgr:GetRewardsByIdx(idx)
end

---------------------------------------------------

function CycleActControl:TryToGetRewards(idx)
	local data = self:GetDataByIdx(idx)
	self.dataMgr:SetRewardDatas(data.rewardList)

	local params = {}
	params.name = "receiveReward"
	params.activityId = ActivityMgr.dataMgr:GetDataByIdx(self.idx).activityId
	params.taskId = data.taskId
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function ( ... )
		self:GetRewards()
	end
	self.dataMgr:ReceiveReward()
end

function CycleActControl:GetRewards()
	local rewards = self.dataMgr:GetRewardDatas()
	if rewards then
		Utils.ShowRewards(rewards)
		self:LoadViewDatas()
		if rewards.heroInfo then
			PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(rewards.heroInfo.champId))
		end
	end
end

function CycleActControl:NetWorkDidOver()
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal()
		table.remove(self.operationQueue,1)
	end 
end

return CycleActControl