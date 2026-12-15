local KindomNationRankData = class("KindomNationRankData")

function KindomNationRankData:SetData(data)
	self.rewardTime   = data.rewardTime  -- 奖励领取倒计时
	self.level   	  = data.level       -- 段位等级
	self.hasGot		  = data.hasGot      -- 是否已领取奖励
	self.ranks 		  = data.ranks       -- 国家排行

	self.rank		  = data.rank		 -- 上次结算国家排名
	--
	self.forceRank	  = {[1] = {}, [2] = {}, [3] = {}}
	self:SetRanks()
	--
	if self.hasGot then
		self.selfRank = self.forceRank[PlayerData.force]
	else
		self.selfRank = self.rank[1]
	end
end

function KindomNationRankData:SetRanks()
	for _, rank in ipairs(self.ranks) do
        self:SetRankRewards(rank.rewards)
		self.forceRank[rank.force] = rank
	end
end

function KindomNationRankData:SetRankRewards(rewards)
	for _, reward in ipairs(rewards) do
		if 9 == reward.type then
            reward.type = 9
            reward.itemId = reward.itemId
            reward.name = reward.name
            reward.pic = reward.heroInfo.pic
            reward.quality = reward.heroInfo.aptitude
            reward.num = reward.num
		end
	end
end

return KindomNationRankData
