local KFGZDivReward = class("KFGZDivReward")

function KFGZDivReward:SetData(data)
    self.div     = data.div
    self.divName = data.divName
    self.divList = data.divList
end

return KFGZDivReward