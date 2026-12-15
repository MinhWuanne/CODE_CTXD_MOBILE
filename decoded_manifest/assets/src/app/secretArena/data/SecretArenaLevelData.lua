local SecretArenaLevelData = class("SecretArenaLevelData")

function SecretArenaLevelData:SetData(data)
	self.rankRewards = data.rankRewards
	self.myRewards = data.myRewards
end

function SecretArenaLevelData:RemoveUpLvRewardByLv(rank)
	for k, reward in ipairs(self.myRewards) do
		if reward.rank == rank then
			table.remove(self.myRewards, k)
			break
		end
	end
end

-- 

function SecretArenaLevelData:SetRankRewardGot(rewardId)
	for _, rankReward in ipairs(self.rankRewards) do
		if rewardId == rankReward.rewardId then
			rankReward.hasGot = true
			break
		end
	end
end

return SecretArenaLevelData