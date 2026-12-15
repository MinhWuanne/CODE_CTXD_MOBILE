local EquipRefineData = class("EquipRefineData")

function EquipRefineData:ctor()
    -- 属性名字列表
    self.attr_n = {"att", "def", "maxHp", "crit", "dodge", "antiCrit", "hit"}
    -- 百分比属性
    self.attr_p = {"crit", "dodge", "antiCrit", "hit"}
end

function EquipRefineData:SetData(data)
	self.heroVid    = data.heroVid
	self.heroName	= data.heroName or ""
	self.pos		= data.pos or 5
	self.strLv		= data.strLv or 0
	self.restraint	= data.restraint or 0
	self.current    = data.current
	self.next		= data.next.attr and data.next or clone(data.current)

	self:ResetAttr()
end

function EquipRefineData:ResetAttr()
	for k, v in pairs(self.next.attr) do
		if not self.current.attr[k] then
			self.current.attr[k] = 0
		end
		if table.indexof(self.attr_p, k) then
			self.next.attr[k] = self.next.attr[k]/10 .. "%"
			self.current.attr[k] = self.current.attr[k]/10 .. "%"
		end
	end
end

return EquipRefineData