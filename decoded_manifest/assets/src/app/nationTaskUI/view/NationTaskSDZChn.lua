local NationTaskSDZChn = class("NationTaskSDZChn")

function NationTaskSDZChn:ctor()
    self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_sdz_turn_chn")
	WUIMgr.UICT:AddChild(self.ui)
    -- self.ui:SetLocalPos(cc.p(WViewMgr.Width/WViewMgr.Scale/2, WViewMgr.Height/WViewMgr.Scale/2))

	self.lbl_title  = wolf.UnitUIMgr:GetUINode(self.ui, "title/lbl_title")
	self.lbl_intro  = wolf.UnitUIMgr:GetUINode(self.ui, "sub_title/lbl_intro")
	self.lbl_nation = wolf.UnitUIMgr:GetUINode(self.ui, "sub_title/lbl_nation")
end

function NationTaskSDZChn:Start(data, callback)
	local forceId   = data.forceId
	local quickType = data.quickType

	self.lbl_title:SetTextStr(string.format(Utils.GetString("nation_task_sdz_turn_chn_tips_1"), 2))
	self.lbl_nation:SetTextStr(Utils.GetAreaName2(forceId))
	self.lbl_nation:SetTextTemplate("new_"..Utils.GetForceName(forceId.."4"))
	self.lbl_intro:SetTextStr("nation_task_sdz_turn_chn_"..quickType)

	self.ui:Show()
	self.ui:SetLocalAlpha(0)
	--
    local fadein = wolf.DoFadeIn:Create(0.5)
    local delay = wolf.DoDelayTime:Create(1)
	local fadeout = wolf.DoFadeOut:Create(0.5)
	local callback = wolf.DoCallFunc:Create(function()
		if callback then callback() end
	end)
	self.action = self.ui:RunAction(wolf.DoSequence:Create(fadein, delay, fadeout, callback))
end

function NationTaskSDZChn:Over()
	self.ui:UnActive()
	self.ui = nil
end

return NationTaskSDZChn