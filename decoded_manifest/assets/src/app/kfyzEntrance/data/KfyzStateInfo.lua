local KfyzStateInfo = class("KfyzStateInfo")

function KfyzStateInfo:SetData(data)
	self.turn 		= data.turn
	self.yzState 	= data.yzState 		-- 0、轮次开始  1、预约1  2、预约2  3、备战  4、战斗  5、结束
	self.nation 	= data.nation  		-- 1，优先国，2 非优先国 0 无资国
	self.isAtt		= data.isAtt   		-- true 攻击国， false 防守国
	self.hasTask    = data.hasTask 		-- true 有任务， false 无任务
	self.serverList = data.serverList   -- yuState:1/2
	self.nationList = data.nationList   -- yuState:3/4
	self.timeToSub2 = data.timeToSub2 	-- 到预约2的倒计时（毫秒）
	self.myPower 	= data.myPower or 0 -- 本国战力
	self.myServerName = data.myServerName -- 所属服务器国家
	self.npcPower   = data.npcPower or tonumber(data.myPower)/2
	self.npcRewardRatio = data.npcRewardRatio or 0.3
	self.timeToSubEnd = data.timeToSubEnd 				  -- 到备战的倒计时（毫秒）
	self.timeToTask = data.timeToTask 					  --到任务开始倒计时（毫秒）
	self.timeToTaskEnd = data.timeToTaskEnd 			  -- 到任务结束倒计时（毫秒）
	--
	if self.nationList and "table" == type(self.nationList) then
		self:FormatNationList()
	end
end

function KfyzStateInfo:FormatNationList()
	table.sort(self.nationList, function(a, b)
		return a.serverId > b.serverId
	end)
	for _, info in ipairs(self.nationList) do
		info.forceId2 = tonumber(info.forceId)
	end
	if self.nationList[1].serverId ~= self.nationList[2].serverId then
		self.nationList[1].forceId2 = 7
	else
		self.nationList[4].forceId2 = 7
	end
	table.sort(self.nationList, function(a, b)
		return a.forceId2 < b.forceId2
	end)
end

function KfyzStateInfo:GetNationInfo(serverId, forceId)
	for _, info in ipairs(self.nationList) do
		if serverId == info.serverId and forceId == info.forceId then
			return info
		end
	end
end

function KfyzStateInfo:GetServerInfo(serverId)
	for k, info in ipairs(self.serverList) do
		if serverId == info.serverId then
			return info, k
		end
	end    
end

function KfyzStateInfo:GetServerInfoByIdx(idx)
	for k, info in ipairs(self.serverList) do
		if k == idx then
			return info
		end
	end  
end

return KfyzStateInfo