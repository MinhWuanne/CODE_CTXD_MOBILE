local KindomLevelRankData = class("KindomLevelRankData")

function KindomLevelRankData:SetData(data)
	self.playerUpLvRewards = data.playerUpLvRewards or {}
	self.levelRewards 	   = data.levelRewards or {}
	--
	self.upLvRewards = {}  -- 玩家升阶奖励
	self.upLvRewards = self.playerUpLvRewards
	-- self:AddPlayerUpLvRewards()
end

function KindomLevelRankData:AddPlayerUpLvRewards()
	for _, info in ipairs(self.playerUpLvRewards) do
		for i = #self.levelRewards, 1, -1 do
			local lvReward = self.levelRewards[i]
			if info.level == lvReward.level then
				table.insert(self.upLvRewards, lvReward)
				break
			end
		end 
	end
end

function KindomLevelRankData:RemoveUpLvRewardByLv(level)
	for k, reward in ipairs(self.upLvRewards) do
		if reward.level == level then
			table.remove(self.upLvRewards, k)
			break
		end
	end
end

return KindomLevelRankData
