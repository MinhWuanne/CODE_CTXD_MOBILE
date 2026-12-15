local ConvertActControl = class("ConvertActControl")

function ConvertActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function ConvertActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.ConvertAct.data.ConvertActData").new(self)
	self.view = require("src.app.activity.subAct.ConvertAct.view.ConvertActView").new(self)
	self:ShowView()
end

function ConvertActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function ConvertActControl:LoadActivityDatas(callback)
	self.dataMgr:LoadActivityDatas(callback)
end

function ConvertActControl:ShowView()
	self.view:Start()
	ActivityMgr.view:ShowActivityView()	
end

function ConvertActControl:GetTaskDatas()
	return self.dataMgr:GetTaskDatas()
end

function ConvertActControl:ConvertItems(eventId, eid, callback)
	self.dataMgr:ConvertItems(eventId, eid, callback)
end


function ConvertActControl:ConvertMultipleItems(eventId, eid, num, callback)
	self.dataMgr:ConvertMultipleItems(eventId, eid, num, callback)
end


function ConvertActControl:GetDataByIdx(idx)
	local datas = self.dataMgr:GetTaskDatas()
	return datas.taskList[idx]
end

function ConvertActControl:TryToGetRewards(idx,selects,rewards)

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

function ConvertActControl:GetRewards(state)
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

function ConvertActControl:NetWorkDidOver(state)
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal(state)
		table.remove(self.operationQueue,1)
	end 
end

function ConvertActControl:GetCurrPageEventList(pageId, resetData, callback)
	self.dataMgr:GetCurrPageEventList(pageId, resetData, callback)
end

return ConvertActControl