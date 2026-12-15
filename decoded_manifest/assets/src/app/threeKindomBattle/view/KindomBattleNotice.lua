local KindomBattleNotice = class("KindomBattleNotice", require("src.app.common.view.UIDialogNew"))

function KindomBattleNotice:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui
    self.ui:Hide()

    self.panel_down = wolf.UnitUIMgr:GetUINode(self.ui, "panel_down")
end

function KindomBattleNotice:Start(change, level, rank)
    self.super.Start(self, self.ui, "message_box_title", true, true, true)

    self:Show(change, level, rank)
end

function KindomBattleNotice:Over()
    self.super.Over(self)
end

--是否晋级 =0不变 >0降级 <0晋级 level段位 rank排名
function KindomBattleNotice:Show(change, level, rank)
    self.ui:Show()
    if change > 0 then
        -- self.panel_unchange:Hide()
        -- self.panel_up:Hide()
        self.panel_down:Show()
        self:SetTitle("kindom_battle_dialogbox_info_19")
        wolf.UnitUIMgr:GetUINode(self.panel_down, "duanwei"):SetTextStr("kindom_battle_duanwei_" .. level)
        wolf.UnitUIMgr:GetUINode(self.panel_down, "rank"):SetTextStr(rank)
    end
end

return KindomBattleNotice