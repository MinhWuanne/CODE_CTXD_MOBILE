local ConfrontationRuleView = class("ConfrontationRuleView",require("src.app.common.view.UIDialogNew"))

ConfrontationRuleView.Constant = 
{
    MaxRule = 999, --规则的条数
    RuleContentPageWidth = 800,
    RuleContentSize = 24,
}

--rule
function ConfrontationRuleView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.label = wolf.UnitUIMgr:GetUINode(self.rule, "label")
end

function ConfrontationRuleView:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("cross_nation_confrontation_score_rule")
    self.label:SetTextStr("cross_nation_confrontation_score_rule_tip")
end

function ConfrontationRuleView:Over()
    self.rule:Hide()

    self.super.Over(self)
end

return ConfrontationRuleView