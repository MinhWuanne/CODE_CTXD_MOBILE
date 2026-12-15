local TownHall = class("TownHall", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function TownHall:OnClick()
    PageMgr.OpenMgr("TownHallMgr")
end

return TownHall
