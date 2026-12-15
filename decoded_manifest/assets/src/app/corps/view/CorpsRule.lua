local CorpsRule = class("CorpsRule",require("src.app.common.view.UIDialogNew"))

CorpsRule.Constant = 
{
    MaxRule = 999, --规则的条数
    RuleContentPageWidth = 800,
    RuleContentSize = 24,
}

--rule
function CorpsRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function CorpsRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("corps")

    self:ShowRule()
end

function CorpsRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function CorpsRule:ShowRule()
    self.rule_page:ClearPage()
    for i = 1, CorpsRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("corps_rule_tip" .. i)
        if content == "corps_rule_tip" .. i then
            break
        end
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", CorpsRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", CorpsRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, CorpsRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return CorpsRule