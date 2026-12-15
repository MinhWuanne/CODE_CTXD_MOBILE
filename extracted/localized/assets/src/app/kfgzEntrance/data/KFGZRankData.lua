local KFGZRankData = class("KFGZRankData")

function KFGZRankData:SetData(data)
	self.zoonName   = data.zoonName
	self.seasonOver = data.seasonOver
	self.seasonUid  = data.seasonUid
	self.myRankItem = data.myRankItem
	self.startTime  = data.startTime
	self.endTime	= data.endTime
	self.serverName = data.serverName
	self.ranks 		= data.ranks
	--
	self.selfIdx = 1
	for i, info in ipairs(self.ranks) do
		if (tonumber(info.forceId) == PlayerData.force) and (tonumber(info.serverId) == PlayerData.serverId) then
			self.selfIdx = i
			break
		end
	end
end

return KFGZRankData