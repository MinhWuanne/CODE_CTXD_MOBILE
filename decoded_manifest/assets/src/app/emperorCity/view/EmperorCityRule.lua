local EmperorCityRule = class("EmperorCityRule", require("src.app.common.view.UIDialogNew"))

--rule
function EmperorCityRule:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.rule = wolf.UnitUIMgr:GetUINode(EmperorCityMgr.shop_ui_root, "Layout_rule/Panel_rule")
    self.rule:Show()

    self.rule_page = nil

    self.rule_page = wolf.UnitUIMgr:GetUINode(self.rule, "Page")
end

function EmperorCityRule:Start()
    self.super.Start(self, self.rule, "emperor_rule", true, true, false)

    self:ShowRule()
end

function EmperorCityRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--rule
function EmperorCityRule:ShowRule()
    local selfInfo = EmperorCityMgr.self_info

    local histroyOfficialLevel = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. selfInfo.bestLevel)
    local officialLevel = wolf.TranslateMgr:GetInstance():GetText("emperor_bt_grade_" .. selfInfo.officialLevel)

    local temLabel1 = Utils.GenerateHtmlStr({wolf.TranslateMgr:GetInstance():GetText("emperor_rule_history_officialLevel"), "new_common_24", 24})
    local temLabel2 = Utils.GenerateHtmlStr({histroyOfficialLevel, "new_ts1", 24})
    local temLabel3 = Utils.GenerateHtmlStr({wolf.TranslateMgr:GetInstance():GetText("emperor_rule_info_1"), "new_common2_24", 24})
    local temLabel4 = Utils.GenerateHtmlStr({officialLevel, "new_ts1", 24})
    local temLabel5 = Utils.GenerateHtmlStr({wolf.TranslateMgr:GetInstance():GetText("emperor_rule_info_2"), "new_common2_24", 24})
    wolf.UnitUIMgr:GetUINode(self.rule, "lbl_top"):SetTextStr(temLabel1 .. temLabel2)
    wolf.UnitUIMgr:GetUINode(self.rule, "label"):SetTextStr(temLabel3 .. temLabel4 .. temLabel5)

    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.rule, "icon_" .. i):Hide()
    end
    for index, data in ipairs(selfInfo.pay) do
        local icon = wolf.UnitUIMgr:GetUINode(self.rule, "icon_" .. index)
        icon:Show()
        UIicon.SetItem(icon, UIicon.Emperor_Rule(data))
    end

    self.rule_page:ClearPage()
    for i = 1, EmperorCityData.MaxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("emperor_rule" .. i)
        content = string.gsub(content, "#", tostring(selfInfo.maxTimes))
        local str = Utils.GenerateHtmlStr({content,"new_common2_24", EmperorCityData.RuleContentSize})
        local richText = UIHelper.CreateRichText(str, EmperorCityData.RuleContentPageWidth)
        richText:SetHorAligment(HorAligment.left)
        self.rule_page:AddPage(richText)
    end
end

return EmperorCityRule
