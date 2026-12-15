local Shop = class("Shop", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function Shop:OnClick()
   PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().landMineWarStore}))
end

return Shop