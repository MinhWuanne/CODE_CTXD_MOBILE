local ArenaBuzzRewardData = class("ArenaBuzzRewardData")

function ArenaBuzzRewardData:SetData(data)
    self.myPopularity = data.myPopularity
    self.list = data.list
end

function ArenaBuzzRewardData:SetRewardStatus(rewardId)
    for _, info in ipairs(self.list) do
        if rewardId == info.rewardId then
            info.isReceived = false
        end
    end
end

return ArenaBuzzRewardData