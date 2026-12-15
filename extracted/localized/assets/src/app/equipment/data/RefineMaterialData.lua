local RefineMaterialData = class("RefineMaterialData")

function RefineMaterialData:ctor()
end

function RefineMaterialData:SetData(data)
	self.type    		 = data.type
	self.itemId			 = data.itemId or 0
	self.name			 = data.name or ""
	self.quality 		 = data.quality or 0
	self.hasNum			 = data.num or 0
	self.pic			 = data.pic or ""
	self.price			 = data.price or 0
	self.useResult		 = data.useResult or {}
	self.introAdditional = data.introAdditional
	self.intro			 = data.intro or ""
end

return RefineMaterialData