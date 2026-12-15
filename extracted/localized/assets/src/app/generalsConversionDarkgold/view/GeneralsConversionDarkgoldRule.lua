local GeneralsConversionDarkgoldRule = class("GeneralsConversionDarkgoldRule",require("src.app.common.view.UIDialogNew"))

GeneralsConversionDarkgoldRule.Constant = 
{
    MaxRule = 5, --规则的条数
    RuleContentPageWidth = 800,
    RuleContentSize = 24,
}

--rule
function GeneralsConversionDarkgoldRule:ctor(root)
    self.super.ctor(self, DialogType.tishi)

    self.rule = root
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function GeneralsConversionDarkgoldRule:Start()
    self.super.Start(self, self.rule, true, true, nil, false, false)
    local titile = "red_generals"
    if type == GeneralsEnterMgr.EnterType.Gold then
        titile = "god_generals"
    elseif type == GeneralsEnterMgr.EnterType.Platinum then
        titile = "platinum_generals"
    elseif type == GeneralsEnterMgr.EnterType.Platinum1 then
         titile = "newgod_generals"
    end

    self:SetTitle(titile)

    self:ShowRule()
end

function GeneralsConversionDarkgoldRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function GeneralsConversionDarkgoldRule:ShowRule()
    self.rule_page:ClearPage()
    local sign_str = "red"
    if GeneralsConversionDarkgoldMgr.type == GeneralsEnterMgr.EnterType.Gold then
        sign_str = "god"
    elseif GeneralsConversionDarkgoldMgr.type == GeneralsEnterMgr.EnterType.Platinum then
        sign_str = "platinum"
    elseif GeneralsConversionDarkgoldMgr.type == GeneralsEnterMgr.EnterType.Platinum1 then
        sign_str = "god"
    end
    for i = 1, GeneralsConversionDarkgoldRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText( "new" .. sign_str.."_generals_exchange_tip" .. i)
        local index = Utils.GenerateHtmlStr({i .. "、", "new_common", GeneralsConversionDarkgoldRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common", GeneralsConversionDarkgoldRule.Constant.RuleContentSize})

        str = index .. str

        if content == "new" .. sign_str .."_generals_exchange_tip" .. i then
            break
        end
        local richText = UIHelper.CreateRichText(str, GeneralsConversionDarkgoldRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end



return GeneralsConversionDarkgoldRule