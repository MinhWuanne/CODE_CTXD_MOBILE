local Tavern = class("Tavern", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function Tavern:OnClick()
    PageMgr.OpenMgr("DrawCardMgr")
end

return Tavern
