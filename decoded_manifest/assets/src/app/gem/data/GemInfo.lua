local GemInfo = class("GemInfo")

function GemInfo:SetData(data)
	self.stoneId 	= data.stoneId
	self.lv 		= data.lv
	self.stonePic	= data.stonePic
	self.stoneName	= data.stoneName
	self.itemInfo 	= data.itemInfo
	self.attrs 		= data.attrs
	--
	self.needExp 	= data.needExp
	self.exp 		= data.exp
	self.maxLv 		= data.maxLv
	self.pos 		= data.pos
	--
	self:FormatAttrs()
end

function GemInfo:FormatAttrs()
	for _, attr in ipairs(self.attrs) do
		if attr.delta then
			if not attr.attrDef then
				local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
				attr.attrDef = attrDef
			end
			attr.attrDef:SetData(attr.delta)
		end
	end
end

return GemInfo