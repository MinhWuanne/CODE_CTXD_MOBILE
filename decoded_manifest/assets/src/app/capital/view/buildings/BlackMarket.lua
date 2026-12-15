local BlackMarket = class("BlackMarket", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function BlackMarket:OnClick()
	local view_info = {}
	view_info.path = "src.app.store.view.StoreMysteryView"
	view_info.layout = "mystery_store.layout"
	view_info.title = "store_type_name_12"
    PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().mysteryStore,nil,view_info}))
end

return BlackMarket