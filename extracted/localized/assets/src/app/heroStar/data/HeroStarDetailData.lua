local HeroStarDetailData = class("HeroStarDetailData")

function HeroStarDetailData:SetData(data)
	self.pic 		  = data.pic
	-- self.secondReward = data.secondReward
	-- self.firstReward  = data.firstReward
	self.rewardMap	  = data.rewardMap
	self.nextOpenLimit= data.nextOpenLimit
	self.nextLvCount  = data.nextLvCount
	self.nextLvName	  = data.nextLvName
	self.name 		  = data.name
	self.positionInfo = data.positionInfo
	--
	self.activiteCnt = 0
	for _, info in ipairs(self.positionInfo) do
		if info.isActivate then
			self.activiteCnt = self.activiteCnt + 1
		end
	end
	--
	self.result_str = {}
	for k, reward in ipairs(self.rewardMap) do
		local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
		attrDef:SetData(reward.rewards)
		local _t = {}
		_t.rewardStr = attrDef:GetNameString()..attrDef:GetValueString()
		_t.count = reward.count
		table.insert(self.result_str, _t)
	end
	if self.nextLvCount ~= 0 then
		local _t = {}
		_t.rewardStr = string.format(Utils.GetString("jiangxinglu_activity_result_2"), self.nextLvName)
		_t.count = self.nextLvCount
		table.insert(self.result_str, _t)
		table.sort(self.result_str, function(a, b)
			return a.count < b.count
		end)
	end
end

function HeroStarDetailData:IsCompLiner(idx1, idx2)
	return self.positionInfo[idx1].isActivate and self.positionInfo[idx2].isActivate
end

function HeroStarDetailData:SetOnePtActivate(itemId, isActivate)
    for _, info in ipairs(self.positionInfo) do
    	if info.itemId == itemId then
    		if isActivate and not info.isActivate then
    			info.isActivate = isActivate
				self.activiteCnt = self.activiteCnt + 1
    		end
    		info.hasItem.num = info.hasItem.num - 1
    		break
    	end
    end
end

return HeroStarDetailData