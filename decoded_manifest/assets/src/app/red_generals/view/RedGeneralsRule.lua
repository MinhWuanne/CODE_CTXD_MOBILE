local RedGeneralsRule = class("RedGeneralsRule",require("src.app.common.view.UIDialogNew"))

RedGeneralsRule.Constant = 
{
    MaxRule = 4, --规则的条数
    RuleContentPageWidth = 800,
    RuleContentSize = 24,
}

--rule
function RedGeneralsRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function RedGeneralsRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("red_generals")

    self:ShowRule()
end

function RedGeneralsRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function RedGeneralsRule:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, RedGeneralsRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("red_generals_exchange_tip" .. i)
        local index = Utils.GenerateHtmlStr({i .. "、", "new_common", RedGeneralsRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", RedGeneralsRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, RedGeneralsRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return RedGeneralsRule