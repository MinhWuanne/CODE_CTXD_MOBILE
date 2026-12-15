local TreasureDef = class("TreasureDef")

function TreasureDef:ctor()
end

function TreasureDef:SetData(equip_info)
    self.introAdditional = equip_info.introAdditional or ""
    self.intro 			 = equip_info.intro or ""
    self.num			 = equip_info.num or 0
    self.quality		 = equip_info.quality or 1
    self.itemId 		 = equip_info.itemId
    self.heroName		 = equip_info.heroName or ""
    self.pos			 = equip_info.pos or -1
    self.pic			 = equip_info.pic or ""
    self.canUpgrade		 = equip_info.canUpgrade or false
    self.current		 = equip_info.current
    self.type			 = equip_info.type
    self.heroVid		 = equip_info.heroVid
    self.name 			 = equip_info.name or ""
    self.bagVid			 = equip_info.bagVid
    self.randomAttr		 = equip_info.randomAttr
    self.next			 = (equip_info.next and equip_info.next.attr) and equip_info.next or equip_info.current
    self.needNum		 = equip_info.needNum or 0
    self.hasNum			 = equip_info.hasNum or 0
    self.expMax			 = equip_info.expMax or 0
    self.transExp		 = equip_info.transExp or 0
    self.exp 			 = equip_info.exp or 0
    self.strLv           = equip_info.strLv or 0
    self.strAwakeLv      = equip_info.strAwakeLv or 0
    self.restraint       = equip_info.restraint or 0
    self.starNeedNum     = equip_info.starNeedNum or 0

    self.canForge        = equip_info.canForge or false
    self.canAwaken       = equip_info.canAwaken or false
    -- self.forgeNeedItems  = equip_info.forgeNeedItems or {}
    self.awakenHasItems  = equip_info.awakenHasItems or {}
    self.forgeNeedNum    = equip_info.forgeNeedNum or 0
    self.awakenSkillIntro= equip_info.awakenSkillIntro or ""
    self.forgeLevel      = equip_info.forgeLevel or 0
    self.awakenItemIcon  = equip_info.awakenItemIcon or self.current.pic

    self.hasItems        = equip_info.hasItems or {}
    self.needItems       = {}
    if equip_info.needItems and type(equip_info.needItems) == "table" then
        for _, data in ipairs(equip_info.needItems) do
            local data = self:SetNeedItem(data, self.hasItems)
            table.insert(self.needItems, data)
        end
    end
    --
    if equip_info.awakenNeedItems and type(equip_info.awakenNeedItems) == "table" then
        for _, data in ipairs(equip_info.awakenNeedItems) do
            local data = self:SetNeedItem(data, self.awakenHasItems)
            table.insert(self.needItems, data)
        end
    end
end

function TreasureDef:SetNeedItem(item_data, hasItems)
    local data = {}
    data.type    = item_data.type or 0
    data.itemId  = item_data.itemId or 0
    data.quality = item_data.quality or 0
    data.pic     = item_data.pic or ""
    data.name    = item_data.name or ""
    data.num     = item_data.num or 0
    data.hasNum  = 0
    for _, hasitem in ipairs(hasItems) do
        if data.type == hasitem.type then
            data.hasNum = hasitem.num
            break
        end
    end
    return data
end

function TreasureDef:SetHasItemCnt(type, cnt)
    for _, needitem in ipairs(self.needItems) do
        if needitem.type == type then
            needitem.hasNum = cnt
            break
        end
    end
end

return TreasureDef