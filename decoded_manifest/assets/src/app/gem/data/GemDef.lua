local GemDef = class("GemDef")

function GemDef:SetData(data)
	self.lv 	= data.lv
	self.intro 	= data.intro
	self.bagVid = data.bagVid
	self.pic	= data.pic
	self.name	= data.name
	self.quality= data.quality
	self.itemId	= data.itemId
	--
	if data.pos then
		self.pos 	= data.pos
	end
	if data.gemstoneId then
		self.gemstoneId = data.gemstoneId
	end
end

return GemDef