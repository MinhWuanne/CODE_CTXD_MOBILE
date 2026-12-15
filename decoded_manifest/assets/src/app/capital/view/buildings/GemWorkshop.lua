local GemWorkshop = class("GemWorkshop", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function GemWorkshop:OnClick()
    PageMgr.OpenMgr("RecycleMgr", Common.Pack(0))
end

return GemWorkshop