local EquipMergeData = class("EquipMergeData")

function EquipMergeData:ctor()
end

function EquipMergeData:SetData(data)
	self.heroVid    = data.heroVid
	self.heroName	= data.heroName or ""
	self.pos		= data.pos or 5
	self.canEquip   = data.canEquip or false
	self.canUpgrade = data.canUpgrade or false
	self.canUpgrade = data.canSynthesis or false
	self.strType	= data.strType or 1
	self.playerLv	= data.playerLv or 0
	self.current    = data.current
	self.next		= data.next or data.current
	self.costs		= data.costs or {}
	self.hasNum		= data.hasNum
end

return EquipMergeData