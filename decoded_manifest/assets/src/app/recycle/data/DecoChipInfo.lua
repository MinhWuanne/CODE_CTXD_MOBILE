local DecoChipInfo = class("DecoChipInfo")

function DecoChipInfo:SetData(data)
    self.returnedItem = data.returnedItem
    --
    self.info = require("src.app.suits.data.DressDecoInfo").new()
    self.info:SetData(data.info)
end

return DecoChipInfo