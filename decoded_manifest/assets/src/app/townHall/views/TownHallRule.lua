local TownHallRule = class("TownHallRule", require("src.app.common.view.UIDialogNew"))

function TownHallRule:ctor()
    self.super.ctor(self, DialogType.tishi)

    self.rule = wolf.UnitUIMgr:GetUINode(TownHallMgr.ui_root, "layout_rule/panel_rule")
end

function TownHallRule:Start(taskInfo)
    self.super.Start(self, self.rule, "town_hall_hero_info_0", true, true, false)

    self:ShowRule(taskInfo)
end

function TownHallRule:Over()
    self.rule:Hide()

    self.super.Over(self)
end

--规则
function TownHallRule:ShowRule(taskInfo)
    if nil == self.rule then return end
    self.rule:Show()

    -- wolf.UnitUIMgr:GetUINode(self.rule, "panel/grade"):SetTextStr(taskInfo.ngaLv)
    -- wolf.UnitUIMgr:GetUINode(self.rule, "panel/pb"):SetMaxNum(taskInfo.expCeil)
    -- wolf.UnitUIMgr:GetUINode(self.rule, "panel/pb"):SetCurNum(taskInfo.exp)
    -- wolf.UnitUIMgr:GetUINode(self.rule, "panel/exp"):SetTextStr(taskInfo.exp .. "/" .. taskInfo.expCeil)

    local page = wolf.UnitUIMgr:GetUINode(self.rule, "panel_text/page_rule")
    page:ClearPage()
    local maxRule = 5
    for i = 1, maxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText("town_hall_rule_" .. i)
        local str = Utils.GenerateHtmlStr({content,"new_common2_24", 30})
        local richText = UIHelper.CreateRichText(str, 1010)
        richText:SetHorAligment(HorAligment.left)
        page:AddPage(richText)
    end
end

return TownHallRule