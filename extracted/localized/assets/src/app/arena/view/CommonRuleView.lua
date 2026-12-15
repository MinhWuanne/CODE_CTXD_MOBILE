local CommonRuleView = class("CommonRuleView", require("src.app.common.view.UIDialogNew"))

function CommonRuleView:ctor()
    self.super.ctor(self, DialogType.tishi)

	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/common_rule.layout")

    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout_rule/root")
    self.page = wolf.UnitUIMgr:GetUINode(self.ui, "page")

    self.ui:Hide()
end

function CommonRuleView:Start(firstSection, ...)
    self.super.Start(self, self.ui, "kindom_battle_dialogbox_info_6", true, true, true)
    self._tRule = _tRule

    self:UpdateUI(firstSection, ...)
end

function CommonRuleView:Over()
    self.super.Over(self)
end

function CommonRuleView:UpdateUI(firstSection, ...)
    self.page:ClearPage()
    --
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:Start(865, firstSection, ...)
    local node = rule:GetNode()
    self.page:AddPage(node)
end

return CommonRuleView
