local UnchartedRuleView = class("UnchartedRuleView",require("src.app.common.view.UIDialogNew"))

UnchartedRuleView.Constant = 
{
    MaxRule = 7, --规则的条数
    RuleContentPageWidth = 960,
    RuleContentSize = 24,
}

--rule
function UnchartedRuleView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = wolf.UnitUIMgr:GetUINode(root, "Layout/panel_rule")
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function UnchartedRuleView:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("uncharted_rule_title")

    self:ShowRule()
end

function UnchartedRuleView:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function UnchartedRuleView:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, UnchartedRuleView.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("uncharted_rule_tip" .. i)
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", UnchartedRuleView.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", UnchartedRuleView.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, UnchartedRuleView.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return UnchartedRuleView