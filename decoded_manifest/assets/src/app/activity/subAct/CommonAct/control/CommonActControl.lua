local CommonActControl = class("CommonActControl")

function CommonActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function CommonActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.CommonAct.data.CommonActData").new(self)
	self.view = require("src.app.activity.subAct.CommonAct.view.CommonActView").new(self)
	self:LoadViewDatas()
end

function CommonActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function CommonActControl:LoadViewDatas()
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

function CommonActControl:ShowView()
	local datas = self.dataMgr:GetTaskDatas()
	if datas then
		self.view:Start(datas)
		ActivityMgr.view:ShowActivityView()
	end
end

function CommonActControl:GetDataByIdx(idx)
	local datas = self.dataMgr:GetTaskDatas()
	return datas.taskList[idx]
end

function CommonActControl:TryToGetRewards(idx,selects,rewards)

	selects = table.concat(selects,",")
	Utils.DebugLog("Seven","TryToGetRewards",#selects)
	if string.len(selects) < 1 then
		selects = ""
	end


	local data = self:GetDataByIdx(idx)
	self.dataMgr:SetRewardDatas(rewards)

	local params = {}
	params.name = "receiveReward"
	params.activityId = ActivityMgr.dataMgr:GetDataByIdx(self.idx).activityId
	params.taskId = data.taskId
	params.args = selects
	self.dataMgr:SetRequestParams(params)

	self.operationQueue[#ChainMgr.operationQueue + 1] = function(state)
		self:GetRewards(state)
	end
	self.dataMgr:ReceiveReward()
end

function CommonActControl:GetRewards(state)
	local rewards = self.dataMgr:GetRewardDatas()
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

function CommonActControl:NetWorkDidOver(state)
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal(state)
		table.remove(self.operationQueue,1)
	end 
end

return CommonActControl