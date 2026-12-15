local GodHerosTower = class("GodHerosTower", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function GodHerosTower:OnClick()
   GeneralsEnterMgr.Enter(3)
   -- PageMgr.OpenMgr("GeneralsEnterMgr",{2})
end

return GodHerosTower