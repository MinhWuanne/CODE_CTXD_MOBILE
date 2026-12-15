local KFGZRuleData = class("KFGZRuleData")

function KFGZRuleData:SetData(data)
	self.zoonId 	 	= data.zoonId
	self.recordScore 	= data.recordScore
	self.rank 		 	= data.rank
	self.score 		 	= data.score
	self.cdTime 	 	= data.cdTime
	self.open 		 	= data.open
	self.divName	 	= data.divName
	self.recordDivName  = data.recordDivName
	self.divisions   	= data.divisions
	self.turn 			= data.turn
	self.div 			= data.div
	self.taskStart		= data.taskStart
	self.toNextDivScore = data.toNextDivScore
	self.nextDivName	= data.nextDivName
	--
	self.action			= data.action
	self.zoonName		= data.zoonName
	self.nextTime		= data.nextTime
	self.cd				= data.cd
	self.seasonOver		= data.seasonOver
	--
	self.forceDivList   = data.forceDivList
	-- self.canRewardCnt	= 0
	-- self.myDivName 		= Utils.GetString("world_kfgz_division_"..(math.floor((self.div-1)/4)+1))
	-- self.divisionsEx 	= {}
	-- self:SetDivisions()
end

function KFGZRuleData:GetDivInfoByDiv(div)
	if div < 1 and div > #self.divisions then
		return {}
	else
		return self.divisions[div]
	end
end

-- function KFGZRuleData:SetDivisions()
-- 	for _, info in ipairs(self.divisions) do
-- 		local div = math.floor((info.division-1)/4)+1
-- 		if self.divisionsEx[div] == nil then
-- 			self.divisionsEx[div] = {}
-- 		end
-- 		table.insert(self.divisionsEx[div], info)
-- 		--
-- 		if not info.beReward and self.div >= info.division then
-- 			self.canRewardCnt = self.canRewardCnt + 1
-- 		end
-- 	end
-- end

-- function KFGZRuleData:GetDivisonsByDiv(div)
-- 	return self.divisionsEx[div]
-- end

function KFGZRuleData:SetDivRewardStatus(div, status)
	local info = self:GetDivInfoByDiv(div)
	info.beReward = status
	if status then
		self.canRewardCnt = self.canRewardCnt - 1
	end
end

function KFGZRuleData:CanReward()
	return self.canRewardCnt > 0 
end

return KFGZRuleData