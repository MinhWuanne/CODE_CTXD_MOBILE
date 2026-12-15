local ArenaInfo = class("ArenaInfo")

function ArenaInfo:SetData(data)
	self.matchState 		= data.matchState
	self.isTurn 			= data.isTurn                  -- 是否轮空boolean
	self.turnScore  		= data.turnScore			   -- 轮空获得积分奖励 只有轮空了才有此数据
	self.turnGlory  		= data.turnGlory			   -- 轮空获得荣誉奖励 只有轮空了才有此数据
	self.arenaDay   		= data.arenaDay			       -- 当前是擂台第几天
	self.nextRound  		= data.nextRound			   -- 下一轮的轮数
	self.nextMatchLeftTime  = data.nextMatchLeftTime	   -- 下次战斗开始倒计时 单位秒
	self.level  			= data.level	               -- 玩家当前段位
	self.levelPic  			= data.levelPic	               -- 玩家当前段位图片
	self.score   			= data.score	               -- 玩家当前积分
	self.nextLevelScore  	= data.nextLevelScore	       -- 下段位所需积分
	self.winCount  			= data.winCount				   -- 玩家胜利次数
	self.glory   			= data.glory				   -- 玩家当前荣誉值
	self.myRank  			= data.myRank				   -- 玩家当前积分排名
	self.levelRewardList   	= data.levelRewardList		   -- 段位奖励数组
	self.needTurnRemind		= data.needTurnRemind   	   -- 是否需要弹轮空提醒
	self.records  			= data.records				   -- 玩家战斗记录数组
	--
	self.rewardLevelSet     = data.rewardLevelSet		   -- 玩家已经领取过的奖励等级数组(跨服)
	--
	self.recordList = {
		[1] = {},
		[2] = {},
		[3] = {},
	}
	self:SetRecords()
	--
	self:SortRecords()
end

function ArenaInfo:SetRecords()
	for _, record in ipairs(self.records) do
		-- if not self.recordList[record.day] then
		-- 	self.recordList[record.day] = {}
		-- end
		table.insert(self.recordList[record.day], record)
	end
end

function ArenaInfo:SortRecords()
	table.sort(self.records, function(a, b) return a.vid > b.vid end)
end
-- 跨服擂台段位奖励
function ArenaInfo:SetLevelRewardInfo(list)
	self.levelRewardList = list
	for i, info in ipairs(self.rewardLevelSet) do
		for j, reward in ipairs(self.levelRewardList) do
			if info.level == reward.level then
				reward.isReward = true
			else
				if nil == reward.isReward then
					reward.isReward = false
				end
			end
		end
	end
end

-- 得到当前正在进行的轮次
function ArenaInfo:GetCurrTurn()
	local totalTurn = #self.recordList[self.arenaDay]
	if totalTurn < 5 then
		return self.arenaDay, totalTurn+1
	else
		return self.arenaDay+1, 1
	end
end

function ArenaInfo:IsArenaRaceEnd()
	local totalTurn = #self.recordList[self.arenaDay]
	if self.arenaDay == 3 and totalTurn >= 5 then 
		return true
	else
		return false
	end
end

function ArenaInfo:IsJoinRace(day)
	if day >= 3 then
		return true
	else
		if day < self.arenaDay and #self.recordList[day] == 0 then
			return false
		else
			return true
		end
	end
end

function ArenaInfo:GetFirstRewardIndex()
	for i = 1, #self.levelRewardList do
		local rewardDef = self.levelRewardList[i]
		if not rewardDef.isReward then
			return i-1
		end
	end
	return #self.levelRewardList
end

return ArenaInfo