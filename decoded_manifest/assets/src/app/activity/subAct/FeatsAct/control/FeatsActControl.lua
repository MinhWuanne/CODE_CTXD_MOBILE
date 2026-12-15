local FeatsActControl = class("FeatsActControl")

function FeatsActControl:ctor(idx)
	self.idx = idx
	self.operationQueue = {}
	self:Start()
end

function FeatsActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.FeatsAct.data.FeatsActData").new(self)
	self.view = require("src.app.activity.subAct.FeatsAct.view.FeatsActView").new(self)
	self:ShowView()
end

function FeatsActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function FeatsActControl:NetWorkDidOver(state)
	if self.operationQueue[1] then
		local cal = self.operationQueue[1]
		cal(state)
		table.remove(self.operationQueue,1)
	end 
end

function FeatsActControl:ShowView()
	self.view:Start()
	ActivityMgr.view:ShowActivityView()	
end

function FeatsActControl:LoadActivityDatas(callback)
	self.dataMgr:LoadActivityDatas(callback)
end

function FeatsActControl:BuyLevel(level, callback)
	self.dataMgr:BuyLevel(level, callback)
end

function FeatsActControl:BuyMedal(callback)
	self.dataMgr:BuyMedal(callback)
end

function FeatsActControl:ReceiveReward(rewardId, callback)
	self.dataMgr:ReceiveReward(rewardId, callback)
end

return FeatsActControl