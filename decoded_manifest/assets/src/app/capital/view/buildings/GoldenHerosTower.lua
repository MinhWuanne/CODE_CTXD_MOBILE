local GoldenHerosTower = class("GoldenHerosTower", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function GoldenHerosTower:OnClick()
   GeneralsEnterMgr.Enter(2)
   -- PageMgr.OpenMgr("GeneralsEnterMgr",{2})
end

return GoldenHerosTower