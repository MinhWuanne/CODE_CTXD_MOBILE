local SecretArenaData = class("SecretArenaData")

function SecretArenaData:SetData(data)
	self.maxTimes = data.maxTimes
	self.times = data.times
	self.cost = data.cost
	self.myRank = data.myRank
	self.serverName = data.serverName
	self.challengeKing = data.challengeKing
	self.kingdomInfo = data.kingdomInfo
	self.battleRecords = data.battleRecords
	self.list = data.list or {}
	-- playerLv
 	-- fightPower
 	-- playerUid
 	-- rank
 	-- playerName
 	-- pic
 	-- serverId
 	-- serverName
	--
	self.list_uId = {}
	self:FormatHerosList()
end

function SecretArenaData:FormatHerosList()
	for _, info in ipairs(self.list) do
		if not self.list_uId[info.playerUid] then
			self.list_uId[info.playerUid] = info
		end
	end
end

function SecretArenaData:RefreshInfo(data)
	self.list = {}
	self.list_uId = {}
	self.list = data.list
	self.challengeKing = data.challengeKing
	self.kingdomInfo = data.kingdomInfo
	self.battleRecords = data.battleRecords
	self.myRank = data.myRank
	self.serverName = data.serverName
	--
	self:FormatHerosList()
end

function SecretArenaData:RefreshHerosList(list)
	self.list = {}
	self.list_uId = {}
	self.list = list
	self:FormatHerosList()
end

function SecretArenaData:RefreshKindInfo(challengeKing, kingInfo)
	self.challengeKing = challengeKing
	self.kingdomInfo = kingInfo
end

function SecretArenaData:GetInfoById(uId)
	return self.list_uId[uId]
end

function SecretArenaData:GetTotalRankList()
	local list = table.deepCopy(self.list)
	local myIdx = 0
	if self.myRank == 0 or self.myRank > list[#list].rank then
		local _t = {
			serverName = self.serverName,
			rank = self.myRank,
			forceId = PlayerData.force,
			playerName = PlayerData.name,
			serverId =  PlayerData.serverId,
			playerUid = PlayerData.uniqueId,
		}
		table.insert(list, _t)
		myIdx = #list
	else
		for i, info in ipairs(list) do
			if info.rank > self.myRank then
				local _t = {
					serverName = self.serverName,
					rank = self.myRank,
					forceId = PlayerData.force,
					playerName = PlayerData.name,
					serverId =  PlayerData.serverId,
					playerUid = PlayerData.uniqueId,
				}
				table.insert(list, i, _t)
				myIdx = i
				break
			end
		end
	end
	return list, myIdx
end

return SecretArenaData