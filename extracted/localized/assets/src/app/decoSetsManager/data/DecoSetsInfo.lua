local DecoSetsInfo = class("DecoSetsInfo")

function DecoSetsInfo:SetData(data)
	self.type 		= SanItemType.TYPE_SUIT
	self.quality 	= data.quality
	self.pic 	 	= data.pic
	self.name	 	= data.name
	self.setType 	= data.setType
	self.itemId 	= data.itemId
	self.lv 	 	= data.lv
	self.bagVid 	= data.bagVid
	self.star 		= data.star
	self.pos 		= data.pos
	self.champId 	= data.champId
	self.heroName	= data.heroName
	self.heroVid    = data.heroVid
	self.mainAttr 	= data.mainAttr
	self.extraAttr  = data.extraAttr
	self.setDesc 	= data.setDesc
	--
	self.mainAttrStr = nil
	self.extraAttrStr = {}
	self.mainAttrStr = self:FormatAttrStr(self.mainAttr.currMainStr)
	for _, extraReward in ipairs(self.extraAttr.attrs) do
		local attrDef = self:FormatAttrStr(extraReward.delta)
		table.insert(self.extraAttrStr, attrDef)
	end
end

function DecoSetsInfo:FormatAttrStr(reward)
	local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
	attrDef:SetData(reward)
	return attrDef
end

return DecoSetsInfo