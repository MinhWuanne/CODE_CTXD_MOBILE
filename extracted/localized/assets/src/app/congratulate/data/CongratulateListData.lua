local CongratulateListData = class("CongratulateListData")

function CongratulateListData:SetData(data)
    self.vid        = data.vid
    self.uniqueId   = data.uniqueId
    self.champId    = data.champId
    self.playerName = data.playerName
    self.heroPic    = data.heroPic
    self.heroId     = data.heroId
    self.isReceived = data.isReceived
    self.isDoBless  = data.isDoBless
end

return CongratulateListData