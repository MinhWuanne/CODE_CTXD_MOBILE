local KFGZSeasonReward = class("KFGZSeasonReward")

function KFGZSeasonReward:SetData(data)
    self.div        = data.div
    self.score      = data.score
    self.turnId     = data.turnId
    self.seasonStart= data.seasonStart
    self.seasonEnd  = data.seasonEnd
    self.scoreList  = data.scoreList
end

return KFGZSeasonReward