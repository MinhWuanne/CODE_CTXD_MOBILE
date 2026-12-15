local Hill = class("Hill", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function Hill:OnClick()
   PageMgr.OpenMgr("GossipMgr")
end

return Hill