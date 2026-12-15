local EquipGemInfo = class("EquipGemInfo")

function EquipGemInfo:SetData(data)
	self.equipPos = data.equipPos
	self.pic 	  = data.pic
	self.equipVid = data.equipVid
	self.type	  = 100

	self.gemstones = {}
	if data.gemstones then
		for _, info in ipairs(data.gemstones) do
			local gemInfo = require("src.app.gem.data.GemInfo").new()
			gemInfo:SetData(info)
			table.insert(self.gemstones, gemInfo)
		end
	end
end

return EquipGemInfo