local KFDivisionView = class("KFDivisionView", require "src.app.common.view.UIDialogNew")

function KFDivisionView:ctor(ui)
    self.ui = ui

    self.forceDivList = {}

    self.super.ctor(self, DialogType.tishi)
end

function KFDivisionView:Start(forceDivList)
    self.forceDivList = forceDivList
    self:UpdateUI()
    self.super.Start(self, self.ui, "world_kfgz_own_server_div_title")
end

function KFDivisionView:Over()
    self.super.Over(self)
end

function KFDivisionView:UpdateUI()
    for _, info in ipairs(self.forceDivList) do
        local panel_nation = wolf.UnitUIMgr:GetUINode(self.ui, tostring(info.forceId))
        local lbl_pt     = wolf.UnitUIMgr:GetUINode(panel_nation, "lbl_pt")
        local lbl_div    = wolf.UnitUIMgr:GetUINode(panel_nation, "lbl_div")
        local icon_div   = wolf.UnitUIMgr:GetUINode(panel_nation, "icon_div")
        local icon_force = wolf.UnitUIMgr:GetUINode(panel_nation, "icon_force")
        --
        Utils.GetNationAlias(icon_force, info.forceId)
        lbl_pt:SetTextStr(string.format(Utils.GetString("world_kfgz_season_point"), info.score))
        lbl_div:SetTextStr(info.divName)
        icon_div:SetImageInfo(KFGZEntranceMgr.GetImageByLevel(info.div))
    end
end

return KFDivisionView