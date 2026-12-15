local EmperorCity = class("EmperorCity", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function EmperorCity:OnClick()
	Utils.TryEnterSceneOrMgr("EmperorCityScene", "EmperorCityMgr")
end

return EmperorCity
