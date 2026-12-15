local EquipRefineDetail = class("EquipRefineDetail", require "src.app.common.view.UIDialogNew")

function EquipRefineDetail:ctor(ui)
	self.ui = ui

	self.curr_lv = -1
	self.disX = 10 -- 技能名字与介绍直接的间距
	self.disY = 8  -- 技能间间距

	self.page = wolf.UnitUIMgr:GetUINode(self.ui, "page")

	self.ui:Show()
    
    self.super.ctor(self, DialogType.tishi)
end

function EquipRefineDetail:Start(bagVid, curr_lv)
	self.curr_lv = curr_lv
	local weapon_list = EquipmentMgr.equipStrengthCtrl:GetRefineWeapon(bagVid)

	self.page:ClearPage()
	for _, v in ipairs(weapon_list) do
		local node = self:CreateDetailTemplate(v.name, v.intro, v.jlLv)
		self.page:AddPage(node)
	end

    self.super.Start(self, self.ui, "equip_refine_skill")
    self.super.SetBtn(self, nil, function()
    	PageMgr.CloseView()
    end)
end

function EquipRefineDetail:Over()
    self.super.Over(self)
end

function EquipRefineDetail:CreateDetailTemplate(name, intro, lv)
	local node = wolf.UnitUIMgr:CreateUITemplate("ui_panel_template")

	local name_str = string.format(Utils.GetString("chat_name"), name)
	local name_html = ""
	local intro_html = ""
	if self.curr_lv >= lv then
		name_html = Utils.GenerateHtmlStr({name_str, "new_zhanli", 24})
		intro_html = Utils.GenerateHtmlStr({intro, "new_common_24", 24})
	else
		local open_str = string.format(Utils.GetString("equip_refine_opened_lv"), lv)
		name_html = Utils.GenerateHtmlStr({name_str, "new_common2_24"})
		intro_html = Utils.GenerateHtmlStr({intro, "new_common2_24"}, {open_str, "new_ts2", 24})
	end
	local n_size 	 = UIHelper.CalcSizeRichText(name_html, 600)
	local intro_size = UIHelper.CalcSizeRichText(intro_html, 670-n_size.x-self.disX-50)
	local rich_name = UIHelper.CreateRichText(name_html, n_size.x)
	local rich_intro = UIHelper.CreateRichText(intro_html, intro_size.x)
	UIHelper.SetUISize(node, intro_size.x+n_size.x+self.disX, math.max(intro_size.y, n_size.y)+self.disY)
	node:AddChild(rich_name)
	node:AddChild(rich_intro)
	rich_name:SetLocalPos(cc.p(0, math.max(intro_size.y, n_size.y)+self.disY-n_size.y))
	rich_intro:SetLocalPos(cc.p(n_size.x+self.disX, self.disY))

	return node
end

return EquipRefineDetail