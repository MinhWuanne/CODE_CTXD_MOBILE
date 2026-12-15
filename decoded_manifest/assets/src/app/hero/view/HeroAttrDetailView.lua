local HeroAttrDetailView = class("HeroAttrDetailView", require "src.app.common.view.UIDialogNew")

function HeroAttrDetailView:ctor(ui)
	self.ui = ui
	UIHelper.InitLayout(self.ui)
    
	self.super.ctor(self, DialogType.tishi)
end

function HeroAttrDetailView:Start(heroDef)
    self.super.Start(self, self.ui, "soldier_attr_detail", nil, nil, true)

	self.ui:Show()
	self.heroDef = heroDef
	self:UpdateUI()
end

function HeroAttrDetailView:Over()
	self.super.Over(self)
end

function HeroAttrDetailView:UpdateUI()
	self.base_attr = self.ui.base_attr
	self.other_attr = self.ui.other_attr

	self:UpdateBaseAttr()
	self:UpdateOtherAttr()
end

function HeroAttrDetailView:UpdateBaseAttr()
    local attr = {"att", "def", "maxHp"}
    for _, name in ipairs(attr) do
        local child = self.ui.base_attr:GetChildByName("panel_" .. name)
        Utils.CreateHeroAttrNode(child, name, true)
    end
    self.ui.base_attr.lbl_att:SetTextStr(self.heroDef.att)
    self.ui.base_attr.lbl_def:SetTextStr(self.heroDef.def)
    self.ui.base_attr.lbl_hp:SetTextStr(self.heroDef.hp_max)

	-- UIHelper.GenerateRichtextWith(269, self.ui.base_attr.rich_att, {"equip_strength_att", "ui_content_special", 30}, 
	-- 	{" " .. self.heroDef.att, "new_common", 30})
	-- UIHelper.GenerateRichtextWith(269, self.ui.base_attr.rich_def, {"equip_strength_def", "ui_content_special", 30}, 
	-- 	{" " .. self.heroDef.def, "new_common", 30})
	-- UIHelper.GenerateRichtextWith(269, self.ui.base_attr.rich_hp, {"equip_strength_life", "ui_content_special", 30}, 
	-- 	{" " .. self.heroDef.hp_max, "new_common", 30})
end

function HeroAttrDetailView:UpdateOtherAttr()
	--
	local _t = {"crit", "antiCrit", "ctrlHit", "ctrlDoge", "hit", "dodge", "stlSpReduce", "stlSpExtra", "extraDamage", "reduceDamage", "effectReduce", "effectExtra"}
	for i, attr in ipairs(_t) do
		local rich = wolf.UnitUIMgr:GetUINode(self.ui.other_attr, "rich" .. i)
		UIHelper.GenerateRichtextWith(269, rich, {"soldier_odds_"..attr, "new_common2", 24}, 
			{" " .. self.heroDef[attr]/10 .. "%", "new_common", 24})
	end
end

return HeroAttrDetailView