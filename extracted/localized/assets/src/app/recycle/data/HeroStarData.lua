local HeroStarData = class("HeroStarData")

function HeroStarData:SetData(data)
	self.canSum		  = data.canSum
	self.activated	  = data.activated
	self.bagVid		  = data.bagVid
	self.hasItem 	  = data.hasItem
	self.returnedItem = data.returnedItem
end

return HeroStarData