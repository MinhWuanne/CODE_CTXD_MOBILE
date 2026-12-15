local EscortActControl = class("EscortActControl")

function EscortActControl:ctor()
	self.operationQueue = {}
	self:Start()
end

function EscortActControl:Start()
	self.dataMgr = require("src.app.activity.subAct.EscortAct.data.EscortActData").new(self)
	self.view = require("src.app.activity.subAct.EscortAct.view.EscortActView").new(self)
	self:ShowView()
end

function EscortActControl:Over()
	if self.view then
		self.view:Over()
	end
	self.view = nil
end

function EscortActControl:LoadViewDatas(callback)
	self.dataMgr:LoadActivityDatas(callback)
end

function EscortActControl:ShowView()
	self.view:Start()
	ActivityMgr.view:ShowActivityView()
end

return EscortActControl
