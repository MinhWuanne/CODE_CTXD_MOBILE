local AstrologyData = class("AstrologyData")

function AstrologyData:SetData(data)
	self.type 		   = data.type 				--
	self.vipMaxNum 	   = data.vipMaxNum 		--当前VIP可以祭祀的次数
	self.nextHigherVip = data.nextHigherVip		--下一VIP等级
	self.nextVipMaxNum = data.nextVipMaxNum		--下一VIP可以祭祀的次数
	self.buyNum		   = data.buyNum			--还可以购买祭祀的次数
	self.freeNum	   = data.freeNum			--免费次数
	self.diamond	   = data.diamond			--祭祀一次
	self.fivePrayCost  = data.fivePrayCost		--祭祀五次
end

return AstrologyData