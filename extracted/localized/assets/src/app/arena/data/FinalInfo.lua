local FinalInfo = class("FinalInfo")

function FinalInfo:SetData(data)
	self.stage 			   = data.stage   			  --阶段（0 （积分赛阶段） 1 （16进8阶段） 2（8进4） 3（4进2） 4（总决赛））
	self.myStage 		   = data.myStage   		  --我到达的阶段
	self.nextMatchLeftTime = data.nextMatchLeftTime   --下次比赛倒计时
	self.groupList 		   = data.groupList
	--
	self.myFinalRank = data.myFinalRank
	    --    groupId   			--组ID
		-- stage     			--阶段
		-- isFinish   			--是否结束
		-- isStopStake  		--是否可以押注
		-- attName   			--攻击者名字
		-- attUniqueId 		--攻击者uniqueId
		-- attWinCount 		--攻击者胜利次数
		-- defName   			--防守者名字
		-- defUniqueId 		--防守者uniqueId
		-- defWinCount 		--防守者胜利次数
		-- canWatch  当前是否可以观战
		-- battleId  观战需要传到服务器的id   只有可以观战才有此数据
		-- myStakeUniqueId
	--
	self.groupListEx = {
		[1] = {},
		[2] = {},
		[3] = {},
		[4] = {},
	}
	self:SetGroupList()
	--
	self.isFinish = true
	self.isStopStake = true
	self:SetGroupStatus()
end

function FinalInfo:SetGroupStatus()
	if self.stage > 0 then
		for _, info in ipairs(self.groupListEx[self.stage]) do
			self.isFinish = self.isFinish and info.isFinish
			self.isStopStake = self.isStopStake and info.isStopStake
		end
	end
end

function FinalInfo:SetGroupList()
	for _, info in ipairs(self.groupList) do
		self:SetGroupResult(info)
		--
		-- if not info.canWatch and self.nextMatchLeftTime <= 0 and self.stage > 0 then 
		-- 	info.prepare = true
		-- else
		-- 	info.prepare = false
		-- end
		--
		if 1 == info.stage then
			info.groupIdEx = (info.groupId-1)%8+1
			table.insert(self.groupListEx[1], info)
		elseif 2 == info.stage then
			info.groupIdEx = (info.groupId-8-1)%4+1
			table.insert(self.groupListEx[2], info)
		elseif 3 == info.stage then
			info.groupIdEx = (info.groupId-8-4-1)%2+1
			table.insert(self.groupListEx[3], info)
		elseif 4 == info.stage then
			info.groupIdEx = (info.groupId-8-4-2-1)%2+1
			table.insert(self.groupListEx[4], info)
		end
	end
end

function FinalInfo:SetGroupResult(info)
	if info.attWinCount == 0 and info.defWinCount == 0 then
		info.attWin = true
		info.defWin = true
	elseif math.abs(info.attWinCount - info.defWinCount) >= 2 or (info.attWinCount + info.defWinCount) >= 3 then
		info.attWin = info.attWinCount > info.defWinCount
		info.defWin = info.attWinCount <= info.defWinCount
	else
		info.attWin = true
		info.defWin = true
	end	
end

function FinalInfo:GetGroupListByStage(stage)
	if stage > 0 and stage < 5 then
		return self.groupListEx[stage]
	else
		return nil
	end
end

function FinalInfo:GetGroupInfoByIndex(idx)
    return self.groupList[idx]
end

function FinalInfo:GetGroupInfoById(groupId)
	for idx, info in ipairs(self.groupList) do
		if groupId == info.groupId then
			return info, idx
		end
	end
end

function FinalInfo:SetUniqueIdByGroupId(groupId, uniqueId)
	local info, _ = self:GetGroupInfoById(groupId)
	info.myStakeUniqueId = uniqueId
end

function FinalInfo:SetNextMatchTime(leftTime)
	self.nextMatchLeftTime = leftTime
end

return FinalInfo