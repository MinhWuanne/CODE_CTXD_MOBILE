local GeneralsConversionRule = class("GeneralsConversionRule",require("src.app.common.view.UIDialogNew"))

GeneralsConversionRule.Constant = 
{
    MaxRule = 20, --规则的条数
    RuleContentPageWidth = 600,
    RuleContentSize = 24,
}

--rule
function GeneralsConversionRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function GeneralsConversionRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    local titile = "activity_cost_rank_title"

    self:SetTitle(titile)

    self:ShowRule()
end

function GeneralsConversionRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function GeneralsConversionRule:ShowRule()
    self.rule_page:ClearPage()
    local sign_str = "red"
    if GeneralsConversionMgr.type == GeneralsEnterMgr.EnterType.Gold then
        sign_str = "god"
    elseif GeneralsConversionMgr.type == GeneralsEnterMgr.EnterType.Platinum then
        sign_str = "platinum"
    end
    for i = 1, GeneralsConversionRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("activity_cost_rank_rule" .. i)
        local index = Utils.GenerateHtmlStr({i .. ".", "new_common", GeneralsConversionRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", GeneralsConversionRule.Constant.RuleContentSize})
        str = index .. str
        if content == "activity_cost_rank_rule" .. i then
            break
        end
        local richText = UIHelper.CreateRichText(str, GeneralsConversionRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return GeneralsConversionRule