local ResourceArmyActControl = class("ResourceArmyActControl")

function ResourceArmyActControl:ctor()
	self.operationQueue = {}
	self:Start()
end

function ResourceArmyActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.ResourceArmyAct.data.ResourceArmyActData").new(self)
	self.view = require("src.app.activity.subAct.ResourceArmyAct.view.ResourceArmyActView").new(self)
	self:ShowView()
end

function ResourceArmyActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function ResourceArmyActControl:LoadViewDatas(callback)
	self.dataMgr:LoadActivityDatas(callback)
end

function ResourceArmyActControl:ShowView()
	self.view:Start()
	ActivityMgr.view:ShowActivityView()
end

return ResourceArmyActControl
