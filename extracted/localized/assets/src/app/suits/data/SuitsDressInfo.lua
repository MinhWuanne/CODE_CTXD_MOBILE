local SuitsDressInfo = class("SuitsDressInfo")

function SuitsDressInfo:SetData(data)
    self.pos = data.pos
    self.info = data.info
    self.hasCanLoad = data.hasCanLoad
end

function SuitsDressInfo:GetDecoLoadStatus()
    if self.info then
        return 3
    else
        if self.hasCanLoad then
            return 2
        else
            return 1
        end
    end
end

function SuitsDressInfo:SetDecoLv(lv)
    self.info.lv = lv
end

function SuitsDressInfo:SetDecoStar(star)
    self.info.star = star
end

function SuitsDressInfo:AddDressDeconInfo(info)
    self.info = {}
    self.info.pic       = info.pic
    self.info.name      = info.name
    self.info.quality   = info.quality
    self.info.lv        = info.lv
    self.info.star      = info.star
    self.info.bagVid    = info.bagVid
    self.info.setType   = info.setType
    --
    self.hasCanLoad = false
end

function SuitsDressInfo:DelDeconInfo()
    self.info = nil
    self.hasCanLoad = true
end

return SuitsDressInfo