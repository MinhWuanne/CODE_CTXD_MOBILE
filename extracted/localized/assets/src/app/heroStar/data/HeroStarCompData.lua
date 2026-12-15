local HeroStarCompData = class("HeroStarCompData")

function HeroStarCompData:SetData(data)
	self.reward = data.reward
	self.info = data.info
	--
	self.isActivated = 0 -- 0:未激活 1:已激活
	self.activateCnt = 0
	self:SetCompActivate()
	--
	self.attributeDef = require("src.app.hero.model.AttributeRewardDef").new()
	self.attributeDef:SetData(self.reward)
end

function HeroStarCompData:SetCompActivate()
	self.isActivated = 1
	for _, info in ipairs(self.info) do
		if not info.isActivated then
			self.isActivated = 0
		else
			self.activateCnt = self.activateCnt + 1
		end
	end
end

function HeroStarCompData:SetOnePtActivate(itemId)
	for _, info in ipairs(self.info) do
		if info.itemId == itemId then
			info.isActivated = true
		end
	end
	--
	self:SetCompActivate()
end

function HeroStarCompData:IsOwnUnActivate(itemId)
	if #self.info - self.activateCnt == 1 then
		for _, v in ipairs(self.info) do
			if not v.isActivate then
				if itemId == v.itemId then
					return true
				else
					return false
				end
			end
		end
	else
		return false
	end
end

return HeroStarCompData