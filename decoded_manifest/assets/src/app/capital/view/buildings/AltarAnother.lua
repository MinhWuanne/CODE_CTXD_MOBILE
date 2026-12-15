local AltarAnother = class("AltarAnother", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function AltarAnother:OnClick()
    PageMgr.OpenMgr("SacrificeMgr",{nil,"heaven"})
end

return AltarAnother