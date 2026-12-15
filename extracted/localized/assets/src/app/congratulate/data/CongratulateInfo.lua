local CongratulateInfo = class("CongratulateInfo")

function CongratulateInfo:SetData(data)
    self.blessedPlayerInfo = data.blessedPlayerInfo
    self.rankReward        = data.rankReward
    self.rankInfo          = data.rankInfo
    self.myRank            = data.myRank
    self.isReceived        = data.isReceived
    self.channelName       = data.channelName
    self.barrageSwitch     = data.barrageSwitch
    self.gainNum           = data.gainNum
    --
    self.myRankReward = nil
    for _, info in ipairs(self.rankReward) do
        if info.rank >= self.myRank then
            self.myRankReward = info.reward
            break
        end
    end
end

return CongratulateInfo