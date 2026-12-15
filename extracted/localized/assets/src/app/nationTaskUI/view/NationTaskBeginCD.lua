local NationTaskBeginCD = class("NationTaskBeginCD")

function NationTaskBeginCD:ctor()
	self.cd = 0
	self.timer = nil

    self.ntCD = wolf.UnitUIMgr:CreateUITemplate("nation_task_cd")
    self.lbl_cd = wolf.UnitUIMgr:GetUINode(self.ntCD, "lbl_cd")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(self.ntCD, "bg_title/lbl_title")
end

function NationTaskBeginCD:Start(cd, title, callback)
	self.cd = cd
	self.callback = callback
	if not self.timer and self.cd > 0 then
		self:UpdateUI()
		self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
			self:UpdateUI()
		end, 1, false)
	end
	--
	if title and "" ~= title then
		self.lbl_title:SetTextStr(title)
	end
end

function NationTaskBeginCD:Over()
	if self.timer then
		wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
		self.timer = nil
	end
	if self.callback then
		self.callback()
	end
	if self.ntCD then
		self.ntCD:UnActive()
		self.ntCD = nil
	end
	self.cd = 0
end

function NationTaskBeginCD:UpdateUI()
	if self.cd <= 0 then
		if self.timer then
			self:Over()
		end
	else
		self.lbl_cd:SetTextStr(self.cd)
		self.cd = self.cd - 1
	end
end

function NationTaskBeginCD:SetCdVisible( visible )
	if visible then
		self.lbl_cd:Show()
	else
		self.lbl_cd:Hide()
	end
end

function NationTaskBeginCD:ClearNode()
	self:Over()
end

function NationTaskBeginCD:SetVisible(visible)
	if self.ntCD then
		self.ntCD:SetVisible(visible)
	end
end

function NationTaskBeginCD:GetNode()
	return self.ntCD
end

function NationTaskBeginCD:ShowOnlyCD()
	wolf.UnitUIMgr:GetUINode(self.ntCD, "bg_title"):UnActive()
end

return NationTaskBeginCD