local EquipStrengthData = class("EquipStrengthData")

function EquipStrengthData:ctor()
end

function EquipStrengthData:SetData(data)
	self.heroVid    = data.heroVid
	self.heroName	= data.heroName or ""
	self.canEquip	= data.canEquip or false
	self.canUpgrade = data.canUpgrade or false
	self.pos		= data.pos or 5
	self.strType	= data.strType or 1
	self.strLv		= data.strLv or 0
	self.current    = data.current
	self.next		= data.next or data.current
	self.hasNum		= data.hasNum
	self.costs		= data.costs or {}
	self.fiveCost	= data.fiveCost or {}
	self.nextUpLvNum= data.nextUpLvNum or 0
	self.nextUpLvCost= data.nextUpLvCost or {}
end

return EquipStrengthData