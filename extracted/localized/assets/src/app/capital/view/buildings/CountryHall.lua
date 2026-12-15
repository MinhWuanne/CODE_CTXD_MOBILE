local CountryHall = class("CountryHall", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function CountryHall:OnClick()
	GeneralsEnterMgr.Enter(1)
    -- PageMgr.OpenMgr("GeneralsEnterMgr",{1})
end

return CountryHall