local RecycleReinSoliderRule = class("RecycleReinSoliderRule",require("src.app.common.view.UIDialogNew"))

RecycleReinSoliderRule.Constant = 
{
    MaxRule = 6, --规则的条数
    RuleContentPageWidth = 900,
    RuleContentSize = 23,
}

--rule
function RecycleReinSoliderRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "page")
end

function RecycleReinSoliderRule:Start()
    self.super.Start(self, self.rule, true, true, true, true)
    self:SetTitle("recycle_btn_rein_rule")

    self:ShowRule()
end

function RecycleReinSoliderRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function RecycleReinSoliderRule:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, RecycleReinSoliderRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("recycle_btn_rein_rule" .. i)
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", RecycleReinSoliderRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", RecycleReinSoliderRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, RecycleReinSoliderRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return RecycleReinSoliderRule