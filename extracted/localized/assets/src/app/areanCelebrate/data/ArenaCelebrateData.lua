local ArenaCelebrateData = class("ArenaCelebrateData")

function ArenaCelebrateData:SetData(data)
    self.pic          = data.pic
    self.heroPic      = data.heroPic
    self.name         = data.name
    self.popularValue = data.popularValue
    self.popularRank  = data.popularRank
    self.chapterNum   = data.chapterNum
    self.wine         = data.wine
    self.costItem     = data.costItem
end

function ArenaCelebrateData:GetWineById(id)
    for _, wineInfo in ipairs(self.wine) do
        if id == wineInfo.itemId then
            return wineInfo
        end
    end
end

function ArenaCelebrateData:SetWineNumById(id, num)
    local wineInfo = self:GetWineById(id)
    wineInfo.num = num
end
function ArenaCelebrateData:AddWineNumById(id, num)
    local wineInfo = self:GetWineById(id)
    wineInfo.num = wineInfo.num + num
end
function ArenaCelebrateData:AddQGXZNum(num)
    self.chapterNum = self.chapterNum + num
end
-- 获得当前可用的酒（其他人）
function ArenaCelebrateData:GetValidWine()
    for idx, wineInfo in ipairs(self.wine) do
        if wineInfo.num > 0 then
            return wineInfo, idx
        end
    end
end

function ArenaCelebrateData:GetValidWineList()
    local _t = {}
    for _, wineInfo in ipairs(self.wine) do
        table.insert(_t, wineInfo)
    end
    return _t
end

return ArenaCelebrateData