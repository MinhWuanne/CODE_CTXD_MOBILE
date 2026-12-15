local ConfrontationBattleRuleView = class("ConfrontationBattleRuleView",require("src.app.common.view.UIDialogNew"))

ConfrontationBattleRuleView.Constant = 
{
    MaxRule = 999, --规则的条数
    RuleContentPageWidth = 800,
    RuleContentSize = 24,
}

--rule
function ConfrontationBattleRuleView:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function ConfrontationBattleRuleView:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("cross_nation_confrontation_rule")

    self:ShowRule()
end

function ConfrontationBattleRuleView:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function ConfrontationBattleRuleView:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, ConfrontationBattleRuleView.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("cross_nation_confrontation_buttle_rule" .. i)
        if content == "cross_nation_confrontation_buttle_rule" .. i then
            break
        end
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", ConfrontationBattleRuleView.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", ConfrontationBattleRuleView.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, ConfrontationBattleRuleView.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return ConfrontationBattleRuleView