local UnchartedTipView = class("UnchartedTipView",require("src.app.common.view.UIDialogNew"))

UnchartedTipView.Constant = 
{
    MaxRule = 25, --规则的条数
    RuleContentPageWidth = 960,
    RuleContentSize = 24,
}

--rule
function UnchartedTipView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = wolf.UnitUIMgr:GetUINode(root, "Layout/panel_rule")
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function UnchartedTipView:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("uncharted_tip_title")

    self:ShowRule()
end

function UnchartedTipView:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function UnchartedTipView:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, UnchartedTipView.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("uncharted_tip_tip" .. i)
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", UnchartedTipView.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", UnchartedTipView.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, UnchartedTipView.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return UnchartedTipView