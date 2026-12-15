local DressDecoInfo = class("DressDecoInfo")

function DressDecoInfo:SetData(data)
    self.star       = data.star
    self.extraAttr  = data.extraAttr
    self.setType    = data.setType
    self.pic        = data.pic
    self.bagVid     = data.bagVid
    self.setDesc    = data.setDesc
    self.quality    = data.quality
    self.lv         = data.lv
    self.name       = data.name
    self.pos        = data.pos
    self.mainAttr   = data.mainAttr
end

return DressDecoInfo