local Institute = class("Institute", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function Institute:OnClick()
   PageMgr.OpenMgr("TechnologyMgr")
end

return Institute