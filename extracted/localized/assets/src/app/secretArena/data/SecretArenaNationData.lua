local SecretArenaNationData = class("SecretArenaNationData")

function SecretArenaNationData:ctor()
	self.allCount = 0
	self.selfRank = nil
	self.rankList = {}
end

function SecretArenaNationData:InitRankCnt(allCount)
	self.allCount = allCount
end

function SecretArenaNationData:InitSelfRank(selfRank)
	self.selfRank = selfRank
end

function SecretArenaNationData:InsertRankList(rankList)
	for _, info in ipairs(rankList) do
		table.insert(self.rankList, info)
	end
end

function SecretArenaNationData:GetRankCnt()
	return #self.rankList
end

return SecretArenaNationData