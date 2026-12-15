local FinalGodGeneralsRule = class("FinalGodGeneralsRule",require("src.app.common.view.UIDialogNew"))

FinalGodGeneralsRule.Constant = 
{
    MaxRule = 5, --规则的条数
    RuleContentPageWidth = 800,
    RuleContentSize = 24,
}

--rule
function FinalGodGeneralsRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function FinalGodGeneralsRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    self:SetTitle("final_god_generals")
    self:ShowRule()
end

function FinalGodGeneralsRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function FinalGodGeneralsRule:ShowRule()
    self.rule_page:ClearPage()
    local sign_str = "exchange"
    if FinalGodGeneralsMgr.view_type == FinalGodGeneralsMgr.EnterViewType.Inherit then
        sign_str = "inherit"
    end
    local rule_str = "final_god_generals_"..sign_str.."_rule"
    for i = 1, FinalGodGeneralsRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText(rule_str .. i)
        local index = Utils.GenerateHtmlStr({i .. "、", "new_common", FinalGodGeneralsRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", FinalGodGeneralsRule.Constant.RuleContentSize})
        str = index .. str
        if content == rule_str .. i then
            break
        end
        local richText = UIHelper.CreateRichText(str, FinalGodGeneralsRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return FinalGodGeneralsRule