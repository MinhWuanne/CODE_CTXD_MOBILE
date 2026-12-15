local Smithy = class("Smithy", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function Smithy:OnClick()
   PageMgr.OpenMgr("WorkShopMgr")
end

return Smithy