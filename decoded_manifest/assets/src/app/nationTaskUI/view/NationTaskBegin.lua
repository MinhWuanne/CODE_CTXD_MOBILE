local NationTaskBegin = class("NationTaskBegin")

function NationTaskBegin:ctor(parent)
    self.ui = wolf.UnitUIMgr:CreateUITemplate("panel_nt_begin")
    parent = parent or WUIMgr.UICT
	parent:AddChild(self.ui)
    -- self.ui:SetLocalPos(cc.p(WViewMgr.Width/WViewMgr.Scale/2, WViewMgr.Height/WViewMgr.Scale/2))
	--
	self.lbl_title = wolf.UnitUIMgr:GetUINode(self.ui, "bg_title/lbl_title")
	self.lbl_turn  = wolf.UnitUIMgr:GetUINode(self.ui, "bg_title/lbl_turn")

	self.callback = nil
end

function NationTaskBegin:Start(task_id, turn, text, callback, render_order)
	if nil ~= render_order then
		self.ui:SetCreateRenderLayer(true)
		self.ui:SetRenderLayer(render_order)
	end
	self.callback = callback
	--
	local task_name = {
		[WTag.TASK_GSCC] 		= "world_task_gscc_title",
		[WTag.TASK_KJKT] 		= "world_task_kjkt_title",
		[WTag.TASK_MZRQ] 		= "world_task_mzrq_title",
		[WTag.TASK_TJXR] 		= "nation_task_occupy_city",
		[WTag.TASK_CROSS_TJXR]  = "nation_task_occupy_city",
		[WTag.TASK_CROSS_QMX]   = "nation_task_occupy_city",
	}
	if not turn or 1 == turn then
		self.lbl_turn:Hide()
	else
		self.lbl_turn:Show()
		self.lbl_turn:SetTextStr(string.format(Utils.GetString("nation_task_turn_tip"), Utils.GetString("san_slg_num_".. turn)))
	end
	if not task_id or 1 == turn then
		self.lbl_title:SetTextStr(text or "nation_task_begin")
	else
		self.lbl_title:SetTextStr(task_name[task_id])
	end
	self.ui:Show()
	self.ui:SetLocalAlpha(0)
	--
    local fadein = wolf.DoFadeIn:Create(0.5)
    local delay = wolf.DoDelayTime:Create(1)
	local fadeout = wolf.DoFadeOut:Create(0.5)
	local callback = wolf.DoCallFunc:Create(function()
		self.ui:Hide()
		if callback then callback() end
	end)
	self.action = self.ui:RunAction(wolf.DoSequence:Create(fadein, delay, fadeout, callback))
	AudioMgr.PlaySound("task-begin")
end

function NationTaskBegin:Over()
	self.ui:UnActive()
	self.ui = nil
end

return NationTaskBegin