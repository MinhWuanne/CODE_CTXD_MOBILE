local FeatsRule = class("FeatsRule",require("src.app.common.view.UIDialogNew"))

FeatsRule.Constant = 
{
    MaxRule = 6, --规则的条数
    RuleContentPageWidth = 1080,
    RuleContentSize = 30,
}

--rule
function FeatsRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = wolf.UnitUIMgr:GetUINode(root, "Layout_rule/panel_rule")
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function FeatsRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("feat_rule_title")

    self:ShowRule()
end

function FeatsRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function FeatsRule:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, FeatsRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("feat_rule_" .. i)
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", FeatsRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", FeatsRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, FeatsRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return FeatsRule