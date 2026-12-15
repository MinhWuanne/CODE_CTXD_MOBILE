local HeroAwakeAttr = class("HeroAwakeAttr", require "src.app.common.view.UIDialogNew")

function HeroAwakeAttr:ctor(ui)
	self.ui = ui

	self.attr_list = {}
    
	self.super.ctor(self, DialogType.tishi)
end

function HeroAwakeAttr:Start(_tData)
    self:FormatAttr(_tData)
	self:UpdateUI()
	self.ui:Show()
	--
    self.super.Start(self, self.ui, "hero_upgrade_awake_tips_4", nil, nil, true)
end

function HeroAwakeAttr:Over()
	self.super.Over(self)
end

function HeroAwakeAttr:UpdateUI()
	for k, info in ipairs(self.attr_list) do
		local name 	  = wolf.UnitUIMgr:GetUINode(self.ui, string.format("%d/name", k))
		local pre_add = wolf.UnitUIMgr:GetUINode(self.ui, string.format("%d/pre_add", k))
		local aft_add = wolf.UnitUIMgr:GetUINode(self.ui, string.format("%d/aft_add", k))

		name:SetTextStr(info.current:GetNameString())
		pre_add:SetTextStr(info.current:GetValueString())
		aft_add:SetTextStr(info.next:GetValueString())
	end
end

function HeroAwakeAttr:FormatAttr(_tData)
	for k, data in ipairs(_tData) do
		self.attr_list[k] = {}
		if #data.current == 0 then
			local _t = string.split(data.next, ",")
			WLog("FormatAttr-11111111", _t)
			_t[#_t] = 0
			WLog("FormatAttr-22222222", _t)
			data.current = table.concat(_t, ",")
		elseif #data.next == 0 then
			data.next = data.current
		end
		self.attr_list[k].current = require("src.app.hero.model.AttributeRewardDef").new()
		self.attr_list[k].current:SetData(data.current)
		self.attr_list[k].next = require("src.app.hero.model.AttributeRewardDef").new()
		self.attr_list[k].next:SetData(data.next)
	end
end

return HeroAwakeAttr