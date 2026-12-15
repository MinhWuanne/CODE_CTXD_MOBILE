local SuitsDecoInfo = class("SuitsDecoInfo")

function SuitsDecoInfo:SetData(data)
    self.mainAttr  = data.mainAttr
    self.extraAttr = data.extraAttr
    self.setAdd    = data.setAdd
    self.upLv      = data.upLv
    self.upStar    = data.upStar
    self.pic       = data.pic
    self.bagVid    = data.bagVid
    self.pos       = data.pos
    self.name      = data.name
    self.lv        = data.upLv.currLv
    self.star      = data.upStar.currStar
    self.quality   = data.quality
    self.itemId    = data.itemId
    self.setType   = data.setType
    --
    self.mainAttrEx = self:FormateAttr(self.mainAttr.currMainStr)
    self.extraAttrEx = {}
    for _, attr in ipairs(self.extraAttr.attrs) do
        local attrDef = self:FormateAttr(attr.delta)
        table.insert(self.extraAttrEx, attrDef)
    end
    --
    -- self.mergeSameAttr = {}
    -- self:MergeAttribute()
end

function SuitsDecoInfo:FormateAttr(attr)
    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
    attrDef:SetData(attr)
    return attrDef
end

function SuitsDecoInfo:MergeAttribute()
    local list = {}
    for i, attr in ipairs(self.extraAttr.attrs) do
        local _t = string.split(attr, ",")
        local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
        attrDef:SetData(attr)
        if not list[_t[1]] then
            list[_t[1]] = {firstIdx = i}
            self.mergeSameAttr[i] = {}
            table.insert(self.mergeSameAttr[i], attrDef)
        else
            table.insert(self.mergeSameAttr[list[_t[1]].firstIdx], attrDef)
        end
    end
end

function SuitsDecoInfo:GetDecoAttrString(idx)
    local attrStr = self.mergeSameAttr[idx][1]:GetNameString() .. self.mergeSameAttr[idx][1]:GetValueString()

    if #self.mergeSameAttr[idx] == 2 then
        return attrStr .. '(' .. self.mergeSameAttr[idx][2]:GetValueString() .. ')'
    else
        return attrStr
    end
end

function SuitsDecoInfo:IsAllDecoActivate()
    for _, attr in ipairs(self.extraAttr.attrs) do
        if not attr.isActivated then
            return false
        end
    end
    return true
end

function SuitsDecoInfo:GetActivityCnt()
    local cnt = 0
    for _, attr in ipairs(self.extraAttr.attrs) do
        if attr.isActivated then
            cnt = cnt + 1
        end
    end
    return cnt
end

function SuitsDecoInfo:GetNextActivateIdx(vid)
    local nextIdx = self.extraAttr.nextIndex
    for idx, attr in ipairs(self.extraAttr.attrs) do
        -- if nextIdx == attr.index then
        --     return idx
        -- end
        local idx = self:GetActivityCnt()
        return idx+1
    end
end

function SuitsDecoInfo:SetDecoSetNum(addnum)
    -- self.setAdd.hasSetNum = self.setAdd.hasSetNum + addnum
end

return SuitsDecoInfo