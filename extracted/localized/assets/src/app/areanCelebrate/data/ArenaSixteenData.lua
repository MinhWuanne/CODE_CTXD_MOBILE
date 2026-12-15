local ArenaSixteenData = class("ArenaSixteenData")

function ArenaSixteenData:SetData(data)
    self.uniqueId     = data.uniqueId
    self.rank         = data.rank
    self.name         = data.name
    self.pic          = data.pic
    self.heroPic      = data.heroPic
    self.rank         = data.rank
    self.popularValue = data.popularValue
    self.popularRank  = data.popularRank
    self.wine         = data.wine
end

return ArenaSixteenData