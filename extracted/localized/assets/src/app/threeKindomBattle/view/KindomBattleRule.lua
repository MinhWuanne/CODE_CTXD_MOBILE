local KindomBattleRule = class("KindomBattleRule", require("src.app.common.view.UIDialogNew"))

KindomBattleRule.Constant = 
{
    MaxRule = 9, --规则的条数
    RuleContentPageWidth = 850,
    RuleContentSize = 30,
}

function KindomBattleRule:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.rule = ui
    self.rule:Hide()

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function KindomBattleRule:Start()
    self.super.Start(self, self.rule, "kindom_battle_dialogbox_info_6", true, true, true)

    self:ShowRule()

    self.rule_page:ClearPage()
    for i = 1, KindomBattleRule.Constant.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("kindom_battle_rule_" .. i)
        local index = Utils.GenerateHtmlStr({i .. "", "new_common_24", KindomBattleRule.Constant.RuleContentSize})
        local str = Utils.GenerateHtmlStr({content,"new_common_24", KindomBattleRule.Constant.RuleContentSize})
        str = index .. str
        local richText = UIHelper.CreateRichText(str, KindomBattleRule.Constant.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end

function KindomBattleRule:Over()
    self.super.Over(self)
end

function KindomBattleRule:ShowRule()
    if nil == self.rule then return end
    
    self.rule:Show() 
end

return KindomBattleRule
