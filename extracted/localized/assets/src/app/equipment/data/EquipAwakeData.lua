local EquipAwakeData = class("EquipAwakeData")

function EquipAwakeData:ctor()
end

function EquipAwakeData:SetData(data)
	self.heroVid    = data.heroVid
	self.heroName	= data.heroName or ""
	self.pos		= data.pos or 5
	self.canUpgrade = data.canUpgrade or false
	self.strType	= data.strType or 1
	self.strLv		= data.strLv or 0
	self.current    = data.current
	self.next		= data.next or data.current
	self.costs		= data.costs or {}
end

return EquipAwakeData