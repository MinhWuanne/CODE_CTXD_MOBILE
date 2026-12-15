local Altar = class("Altar", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function Altar:OnClick()
    PageMgr.OpenMgr("SacrificeMgr")
end

return Altar