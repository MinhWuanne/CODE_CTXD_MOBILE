local KFGZGroupData = class("KFGZGroupData")

function KFGZGroupData:SetData(data)
	self.zoonName 	= data.zoonName or ""
	self.state 		= data.state or 0  			-- 0 未开始 1 开始 2 结束
	self.turnId 	= data.turnId
	self.turnStart 	= data.turnStart
	self.turnEnd 	= data.turnEnd
	self.groupTh    = data.groupTh
	self.groupTurns = data.groupTurns
	self.groupId    = self.groupTurns[1].groupId
	--
	self.own_nation_taskId = nil  -- 所属国家的taskid
	--
	self.groupTurnsEx = {}
	self:SetGroupTurnsEx()
end

function KFGZGroupData:SetGroupTurnsEx()
	local tmp = {}
	local idx = 1
	for _, info in ipairs(self.groupTurns) do
		for id, v in ipairs({"a", "b", "c"}) do
			tmp[idx] = {}
			tmp[idx].serverName = info[v.."ServerName"]
			tmp[idx].nationUid 	= info[v.."NationUid"]
			tmp[idx].rankScore 	= info[v.."RankScore"]
			tmp[idx].rank 		= info[v.."Rank"]
			tmp[idx].nationScore= info[v.."NationScore"]
			tmp[idx].crossSid 	= info["crossSid"]
			tmp[idx].turnId 	= info["turnId"]
			tmp[idx].zoonId 	= info["zoonId"]
			tmp[idx].zoonName 	= info["zoonName"]
			tmp[idx].vId 		= info["vId"]
			tmp[idx].taskId 	= info["taskId"]
			tmp[idx].groupId 	= info["groupId"]
			tmp[idx].forceId 	= id
			--
			idx = idx + 1
		end
	end
	self.groupTurns = tmp
	--
	for _, info in ipairs(self.groupTurns) do
		local _t = string.split(info.nationUid, "#")
		info.serverId = tonumber(_t[1])     -- 所属的服务器ID
		info.own_forceId = tonumber(_t[2])  -- 所属的原有势力ID
		if PlayerData.force == info.own_forceId and PlayerData.serverId == info.serverId then
			info.isOwn = true
			self.own_nation_taskId = info.taskId
		else
			info.isOwn = false
		end
		info.server_nation = info.serverName .. '-' .. Utils.GetString(Utils.GetAreaName2(info.own_forceId))
		info.total_score = info.nationScore + info.rankScore
		--
		if not self.groupTurnsEx[info.taskId] then
			self.groupTurnsEx[info.taskId] = {}
		end
		table.insert(self.groupTurnsEx[info.taskId], info)
	end
	--
	self:SortGroupTurnsByScore()
end

function KFGZGroupData:SortGroupTurnsByScore()
	for _, _tInfo in ipairs(self.groupTurnsEx) do
		table.sort(_tInfo, function(a, b) return a.total_score > b.total_score end)
	end
end

function KFGZGroupData:SortGroupTurnsByNation()
	for _, _tInfo in ipairs(self.groupTurnsEx) do
		table.sort(_tInfo, function(a, b) return a.isOwn end)
	end
end

function KFGZGroupData:GetGroupTurnsEx()
	return self.groupTurnsEx
end

return KFGZGroupData