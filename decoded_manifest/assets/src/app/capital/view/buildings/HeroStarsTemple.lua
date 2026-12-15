local HeroStarsTemple = class("HeroStarsTemple", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function HeroStarsTemple:OnClick()
   PageMgr.OpenMgr("HeroStarMgr", Common.Pack(nil))
end

return HeroStarsTemple