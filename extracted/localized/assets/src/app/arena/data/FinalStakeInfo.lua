local FinalStakeInfo = class("FinalStakeInfo")

function FinalStakeInfo:SetData(data)
	self.stakeAmount  	   = data.stakeAmount	     -- 押注需要的元宝数量
  	self.stakeStopLeftTime = data.stakeStopLeftTime  -- 押注截止倒计时（毫秒）
  	self.stakeList 		   = data.stakeList			 -- 已经押注过的list
        -- stakeState 1 押注成功 2押注失败 -1：可以押注 0 已押注，但还未有结果 -2 未押注
		-- stage     阶段（0 （积分赛阶段） 1 （16进8阶段） 2（8进4） 3（4进2） 4（总决赛））
		-- groupId  组Id
		-- stakeWinUniqueId  自己押注的玩家uniqueId  未押注的为空
		-- attUniqueId 攻击者uniqueId
		-- attServerId 攻击者服务器ID
		-- attPlayerName 攻击者玩家名称
		-- attPic 攻击者pic
		-- attLv  攻击者等级
		-- attFightPower 攻击者战力
		-- attWinCount  攻击者胜利次数
		-- defUniqueId 防守者uniqueId
		-- defServerId 防守者服务器Id
		-- defPlayerName 防守者玩家名称
		-- defPic 防守者pic
		-- defLv 防守者等级
		-- defFightPower 防守者战力
		-- defWinCount 防守者胜利次数
		-- myStakeUniqueId  我的押注方uniqueId   如果没有就空字符串
  	self.canStakeList = {} or data.canStakeList 		-- 可以押的list

  	self.stakeStopLeftTime_list = self.stakeStopLeftTime  -- 押注截止倒计时（毫秒） 押注列表時間
  	self.stakeStopLeftTime_detail = self.stakeStopLeftTime  -- 押注截止倒计时（毫秒） 押注詳情時間

  	self.stakeListEx = table.mergeArray(self.canStakeList, self.stakeList)
  	--
  	self:SortStakeList()
end

function FinalStakeInfo:SortStakeList()
	local cnt = #self.stakeListEx
	for i = 1, cnt do
		for j = i+1, cnt do
			if self.stakeListEx[i].stage < self.stakeListEx[j].stage then
				self.stakeListEx[i], self.stakeListEx[j] = self.stakeListEx[j], self.stakeListEx[i]
			elseif self.stakeListEx[i].stage == self.stakeListEx[j].stage then
				if  self.stakeListEx[i].stakeState == self.stakeListEx[j].stakeState and
					self.stakeListEx[i].groupId < self.stakeListEx[j].groupId then
					self.stakeListEx[i], self.stakeListEx[j] = self.stakeListEx[j], self.stakeListEx[i]
				-- elseif self.stakeListEx[i].stakeState == 2 and self.stakeListEx[j].stakeState == 1 then
				-- 	self.stakeListEx[i], self.stakeListEx[j] = self.stakeListEx[j], self.stakeListEx[i]
				end
			end
		end
	end
end

function FinalStakeInfo:GetStakeByGroupId(id)
	for idx, info in ipairs(self.stakeListEx) do
		if id == info.groupId then
			return info, idx, #self.stakeListEx
		end
	end
end

function FinalStakeInfo:GetStakeByIdx(idx)
	return self.stakeListEx[idx]
end

function FinalStakeInfo:SetUniqueIdByGroupId(groupId, uniqueId)
	local info = self:GetStakeByGroupId(groupId)
	info.myStakeUniqueId = uniqueId
	info.stakeState = 0
end

return FinalStakeInfo