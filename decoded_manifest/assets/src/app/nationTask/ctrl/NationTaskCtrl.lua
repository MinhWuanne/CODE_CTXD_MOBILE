local NationTaskCtrl = class("NationTaskCtrl")

function NationTaskCtrl:ctor()
	self.taskId = nil
	self.task = nil
end

function NationTaskCtrl:Start()
end

function NationTaskCtrl:Over()
	if self.task then
		self.task:Over()
	end
	self.task = nil
end

function NationTaskCtrl:ShowSimpleView(data)
	if self.taskId ~= data["taskId"] then
		self:ClearTask()
	end
	self.taskId = data["taskId"]
	if not self.task then
		if data["taskId"] == WTag.TASK_GSCC then
			self.task = require("src.app.nationTask.view.NationGsccTask").new()
		elseif data["taskId"] == WTag.TASK_KJKT then
			self.task = require("src.app.nationTask.view.NationKjktTask").new()
		elseif data["taskId"] == WTag.TASK_MZRQ then
			self.task = require("src.app.nationTask.view.NationMzrqTask").new()
		elseif data["taskId"] == WTag.TASK_TJXR or WTag.TASK_CROSS_TJXR == data["taskId"] or WTag.TASK_CROSS_QMX == data["taskId"] then
			self.task = require("src.app.nationTask.view.NationTjxrTask").new()
		elseif data["taskId"] == WTag.TASK_SDGS then
			self.task = require("src.app.nationTask.view.NationSdzTask").new()
		elseif data["taskId"] == WTag.TASK_CROSS_YZ then
			self.task = require("src.app.nationTask.view.NationKfyzTask").new()
		elseif data["taskId"] == WTag.TASK_CROSS_KJKT then
			self.task = require("src.app.nationTask.view.NationKjktTask").new()
		end
		MainUI.ShowNationTasks()
	end
	-- self.task:ShowSimpleView(data)
	self.task:Start(data)
end

function NationTaskCtrl:ClearTask()
	if self.task then
		self.task:Over()
	end
	self.task = nil
end

function NationTaskCtrl:BindDetailViewRoot(root)
	
	if not self.task then
		return
	end

	self.task:BindDetailViewRoot(root)
end

function NationTaskCtrl:ClearDetailViewRoot()
	if not self.task then
		return
	end

	self.task:ClearDetailViewRoot()
end

function NationTaskCtrl:ShowDetailView(data)
	if not self.task then
		return
	end

	self.task:ShowDetailView(data)
end

function NationTaskCtrl:IsTaskByTag(tag)
	local reslut = false

	if self.task then
		reslut = self.task:GetTaskTag() == tag
	end

	return reslut
end

return NationTaskCtrl