local HeroStarData = class("HeroStarData")

function HeroStarData:SetData(data)
	self.lvs 		= data.lvs
	self.pic 		= data.pic
	self.section 	= data.section
	self.sum 		= data.sum
	self.curr 		= data.curr
	self.name 		= data.name
	self.opened 	= data.opened
	self.notOpenedReason = data.notOpenedReason
end

return HeroStarData