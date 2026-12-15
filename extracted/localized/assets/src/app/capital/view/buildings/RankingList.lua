local RankingList = class("RankingList", require "src.app.capital.view.buildings.CapEntranceBuildingItem")

function RankingList:OnClick()
   PageMgr.OpenMgr("PlayerRankMgr")
end

return RankingList