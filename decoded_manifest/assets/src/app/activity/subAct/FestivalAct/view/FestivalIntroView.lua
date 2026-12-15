local FestivalIntroView = class("FestivalIntroView", require "src.app.common.view.UIDialogNew")

function FestivalIntroView:ctor(ui)
	self.ui = ui

	self.panel_prop = wolf.UnitUIMgr:GetUINode(self.ui, "panel_prop")
	self.page_role  = wolf.UnitUIMgr:GetUINode(self.ui, "page")

    self.super.ctor(self, DialogType.tishi)
end

function FestivalIntroView:Start(owner)
	self.owner = owner
    self.baseInfo = self.owner:GetBaseInfo()
    self.propRes  = self.owner:GetCostPropInfo()
    self.intro = self.baseInfo.activityIntro

    self.page_role:ClearPage()
    self:UpdateUI()

    self.super.Start(self, self.ui, "activity_festival_activity_intro")
end

function FestivalIntroView:Over()
    self.super.Over(self)
end

function FestivalIntroView:UpdateUI()
	for k, v in ipairs(self.propRes) do
		local item_prop = wolf.UnitUIMgr:GetUINode(self.panel_prop, "item_prop"..k)
		UIicon.SetItem(item_prop, UIicon.BagItemData(v))
	end
	local title = UIHelper.CreateRichText(Utils.GenerateHtmlStr({"activity_festival_activity_tips_5", "new_common_24"}), 1086, 70)
	self.page_role:AddPage(title)
	local _tRule = {}
	local _t = string.split(self.intro, "\\n")
	for _, rule in ipairs(_t) do
		local html_str = Utils.GenerateHtmlStr({rule, "new_common2_24"})
		table.insert(_tRule, html_str)
	end
	local ruleIntro = require("src.app.hero.view.CommonRuleIntro").new()
	ruleIntro:Start(856, _tRule)
	self.page_role:AddPage(ruleIntro:GetNode())
	ruleIntro:GetNode():SetLocalDeltaPos(cc.p(115, 0))
end

return FestivalIntroView