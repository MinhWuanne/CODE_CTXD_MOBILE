local HeroStarIconCtrl = class("HeroStarIconCtrl")

function HeroStarIconCtrl:ctor()
    self.bigCnt, self.smallCnt = 1, 17
    self.tBigIcon = {}
    self.tSmallIcon = {}
    --
    self.icon = nil
    self.iconType = nil
    self.tag = nil
end

function HeroStarIconCtrl:Start()
    for i = 1, self.bigCnt, 1 do
        -- self.icon = wolf.UnitUIMgr:CreateUITemplate("panel_jxl_master_hero")
        -- self.icon:NotReleaseByParent()
        -- self.iconType = Config.BIG
        local icon = require("src.app.heroStar.ctrl.HeroStarIconItem").new()
        icon:Start(Config.BIG)
        table.insert(self.tBigIcon, icon)
    end
    --
    for i = 1, self.smallCnt, 1 do
        -- self.icon = wolf.UnitUIMgr:CreateUITemplate("panel_jxl_retinue_hero")
        -- self.icon:NotReleaseByParent()
        -- self.iconType = Config.SMALL
        local icon = require("src.app.heroStar.ctrl.HeroStarIconItem").new()
        icon:Start(Config.SMALL)
        table.insert(self.tSmallIcon, icon)
    end
end

function HeroStarIconCtrl:Over()
    for _, icon in ipairs(self.tBigIcon) do
        icon:Over()
    end
    for _, icon in ipairs(self.tSmallIcon) do
        icon:Over()
    end
    self.tBigIcon = {}
    self.tSmallIcon = {}
end

------------------------

function HeroStarIconCtrl:BorrowIcon(iconType)
    if Config.BIG == iconType then
        return table.remove(self.tBigIcon, 1)
    elseif Config.SMALL == iconType then
        return table.remove(self.tSmallIcon, 1)
    end
end

function HeroStarIconCtrl:ReturnIcon(iconType, node)
    node:LeaveParent()
    if Config.BIG == iconType then
        table.insert(self.tBigIcon, node)
    elseif Config.SMALL == iconType then
        table.insert(self.tSmallIcon, node)
    end    
end

return HeroStarIconCtrl