local EquipDef = class("EquipDef")

function EquipDef:ctor()
end

function EquipDef:SetData(equip_info)
    -- for k, v in pairs(equip_info) do
    --     self[k] = clone(v)
    -- end
    
    self.introAdditional = equip_info.introAdditional or ""
    self.intro 			 = equip_info.intro or ""
    self.num			 = equip_info.num or 0
    self.canEquip		 = equip_info.canEquip or false
    self.quality		 = equip_info.quality or 1
    self.itemId 		 = equip_info.itemId
    self.canSynthesis	 = equip_info.canSynthesis or false
    self.heroName		 = equip_info.heroName or ""
    self.pos			 = equip_info.pos
    self.pic			 = equip_info.pic
    self.canUpgrade		 = equip_info.canUpgrade or false
    self.current		 = equip_info.current
    self.type			 = equip_info.type
    self.heroVid		 = equip_info.heroVid
    self.name 			 = equip_info.name
    self.bagVid			 = equip_info.bagVid
    self.randomAttr		 = equip_info.randomAttr
    self.next			 = equip_info.next

    -- 宝物锻造
    self.forgeLevel      = equip_info.forgeLevel or 0
    self.forgeSerial     = equip_info.forgeSerial or 0
end

return EquipDef