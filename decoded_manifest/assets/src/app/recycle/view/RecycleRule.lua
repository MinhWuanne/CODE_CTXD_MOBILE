local RecycleRule = class("RecycleRule", require("src.app.common.view.UIDialogNew"))

function RecycleRule:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui
end

function RecycleRule:Start(idx)
    self.super.Start(self, self.ui, "recycle_recycle_rule", true, true, false)

    self:ShowRule(idx)
end

function RecycleRule:Over()
    self.super.Over(self)
end

--规则
function RecycleRule:ShowRule(idx)
    if nil == self.ui then return end

    local page = wolf.UnitUIMgr:GetUINode(self.ui, "panel/page_rule")
    page:ClearPage()
    local maxRule = 0
    local prefix_rule = ""
    if RecycleMgr.SHOW_TAB.SOLIDER == idx then
        maxRule = 7
        prefix_rule = "recycle_soldier_rules_"
    elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
        maxRule = 2
        prefix_rule = "recycle_treasure_rules_"
    elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
        maxRule = 3
        prefix_rule = "recycle_chariot_rules_"
    end
    for i = 1, maxRule do
        local content = wolf.TranslateMgr:GetInstance():GetText(prefix_rule .. i)
        local str = Utils.GenerateHtmlStr({content,"new_common2_24", 30})
        local richText = UIHelper.CreateRichText(str, 1010)
        richText:SetHorAligment(HorAligment.left)
        page:AddPage(richText)
    end
end

return RecycleRule