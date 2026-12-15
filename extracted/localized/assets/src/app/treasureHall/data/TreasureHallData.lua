local TreasureHallData = class("TreasureHallData")

function TreasureHallData:SetData(data)
	self.id 			 = data.id
	self.iconType 		 = data.iconType
	self.iconQuality 	 = tonumber(data.iconQuality)
	self.group 			 = data.group
	self.name 			 = data.name or ""
	self.intro 			 = data.intro or ""
	self.icon 			 = data.icon
	self.opened 		 = data.opened
	self.notOpenedReason = data.notOpenedReason or ""
	self.isHas 			 = data.isHas
	self.isActivated 	 = data.isActivated == 1
	self.rewards 		 = data.rewards
end

return TreasureHallData