local TechnologyLine = class("TechnologyLine")

function TechnologyLine:ctor()
	self.s_pos = cc.p(0, 0)
	self.e_pos = cc.p(0, 0)
	self.rotate = 0
	self.size = 0
	self.isActive = false
	self.isCall = false
	self.callback = nil

	self.line   = wolf.UnitUIMgr:CreateUITemplate("panel_connect_line")
	self.bar 	= wolf.UnitUIMgr:GetUINode(self.line, "bar")
	self.bar_bg = wolf.UnitUIMgr:GetUINode(self.line, "bar_bg")
end

function TechnologyLine:Start(s_pos, e_pos, isActive, callback)
	self.s_pos, self.e_pos = s_pos, e_pos
	self.callback = callback
	self:SetLine(s_pos, e_pos, isActive)
end

function TechnologyLine:Over()
end

function TechnologyLine:SetLine(s_pos, e_pos, isActive)
	self.size = cc.pGetDistance(s_pos, e_pos)
	-- self.rotate = Utils.CalRotByVec(cc.pSub(e_pos, s_pos).x, cc.pSub(e_pos, s_pos).y)
	self.rotate = cc.pToAngleSelf(cc.pSub(e_pos, s_pos))*180/math.pi

	UIHelper.SetUISize(self.bar, self.size)
	UIHelper.SetUISize(self.bar_bg, self.size)
	self.bar:SetAnchorPoint(cc.p(0, 0.5))
	self.bar_bg:SetAnchorPoint(cc.p(0, 0.5))
	self.line:SetLocalRotate(-self.rotate)
	if "boolean" == type(isActive) then
		-- self.bar:SetPercentage(isActive and 1 or 0, true)
		self.bar:SetVisible(isActive)
	else
		if isActive == TechnologyMgr.TechbtnStatus.Active or isActive == TechnologyMgr.TechbtnStatus.Study then
			-- self.bar:SetPercentage(1, true)
			self.bar:SetVisible(true)
		else
			-- self.bar:SetPercentage(0, true)
			self.bar:SetVisible(false)
		end
	end
end

function TechnologyLine:SetBarActive(isActive)
	if "boolean" == type(isActive) then
		self.bar:SetVisible(isActive)
	else
		if isActive == TechnologyMgr.TechbtnStatus.Active or isActive == TechnologyMgr.TechbtnStatus.Study then
			self.bar:SetVisible(true)
		else
			self.bar:SetVisible(false)
		end
	end
end

function TechnologyLine:SetPercent(callback)
	self.callback = callback

	-- local function Ended()
	-- 	if self.callback and 0.98 <= self.bar:GetPercentage() and self.isCall then
	-- 		self.isCall = false
	-- 		self.callback()
	-- 	end
	-- end
	-- self.bar:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, Ended)

	-- self.isCall = true
	-- self.bar:SetMaxNum(1)
	-- self.bar:SetCurNum(1, false)
	self.bar:SetVisible(true)
	if self.callback then
		self.callback()
	end
end

function TechnologyLine:SetTechBarImg(bar, bar_bg)
	self.bar:SetImageInfo(bar)
	self.bar_bg:SetImageInfo(bar_bg)
end

function TechnologyLine:SetTechBarTint()
	-- self.bar:SetPercentage(1, true)
	self.bar:SetVisible(true)
end

function TechnologyLine:SetLineLength(len)
	UIHelper.SetUISize(self.bar, len)
	UIHelper.SetUISize(self.bar_bg, len)
end

function TechnologyLine:GetTechBarObj()
	return self.line
end

return TechnologyLine