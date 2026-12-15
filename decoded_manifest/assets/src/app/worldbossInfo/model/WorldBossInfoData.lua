--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getRankData1 = {sign = "boss@getNationHarmRank",params = nil}
requestInfos.getRankData2 = {sign = "boss@getPlayerHarmRank",params = nil}
requestInfos.getRankData4 = {sign = "boss@getKillerRewardInfo",params = nil}
requestInfos.getBossReport = {sign = "boss@getBossReport",params = nil}
requestInfos.joinChatShot = {sign = "joinNationReportChatChannel",params = {channelName = 0}}
requestInfos.leaveChatShot = {sign = "leaveNationReportChatChannel",params = {channelName = 0}}


local checkRequestParams = function ( request )
	Utils.DebugLog("Chain","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("Chain",k)
			Utils.DebugLog("Chain",v)
		end
	end

end

local function TimeOut( tag )
	WorldBossInfoMgr.NetWorkDidOver()
	MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local WorldBossInfoData = class("WorldBossInfoData")


function WorldBossInfoData:ctor()
	self.rankListDatas = {}

	self.resultDatas = nil

	self.shotDatas = {}

end

function WorldBossInfoData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

-- function WorldBossInfoData:GetPrayTypeByIdx( idx )
-- 	pray_idx = idx

-- 	return types[pray_idx]
-- end

function WorldBossInfoData:RequestRankDatas( tag )

	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetRankListDatas(tag.type,recv_data.data)
			tag.datas = self.rankListDatas[tag.type]
		else
			self.rankListDatas[tag.type] = nil
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		WorldBossInfoMgr.NetWorkDidOver(tag)
	end
	
	local request = requestInfos["getRankData".. tag.type]
	checkRequestParams(request)
	local ret = Network.Send_A_2(request.sign,request.params,recv,TimeOut)
	if ret == -1 then
		TimeOut(tag)
	end
end

function WorldBossInfoData:SetRankListDatas( type,datas )
	local temp = {}
	if datas.myRank then
		temp.self = datas.myRank
		temp.self = self:FormatRankDatas(temp.self,true,type)
	end
	if datas.killerForce then
		local temp = {}
		temp.rank = 99999
		temp.playerName = datas.killerName
		temp.harm = datas.harm
		temp.nationId = datas.killerForce
		temp.rewards = datas.rewards
		datas = {["rankList"] = {temp}}
	else
		datas.rankList = datas.rankList or {}
	end

	for i=1,#datas.rankList do
		local data = datas.rankList[i]
		temp[i] = self:FormatRankDatas(data,false,type)
	end

	if datas.failRewards then
		temp.failRewards = datas.failRewards
	end

	self.rankListDatas[type] = temp
end


function WorldBossInfoData:FormatRankDatas( data,is_self,type )
	local info_rank = UIRank.CreateRankData()
    local keys = {"harm","harm","harm","harm", [101] = "score", [1001] = "score"}
    if nil ~= data then
    	if is_self then
    		data.playerPic = data.playerPic or PlayerData.playerPic
    	end
    	info_rank.pic = data.pic or PlayerData.playerPic
        info_rank.myself         = is_self
        info_rank.rank           = data.rank
        info_rank.score			 = data.score
        info_rank.playerOccupy 	 = data.playerOccupy
        info_rank.rank_range	 = 100
        info_rank.icon_data      = UIicon.RolePics(data)
        info_rank.icon_data.pic  = data.playerPic
        -- info_rank.icon_fun		 = PlayerRankMgr.ShowPlayerPopMenu
        info_rank.name           = data.playerName or PlayerData.name
        info_rank.level          = data.playerLv or PlayerData.player_lv
        -- info_rank.honor			 = data.honor or ValueModify.GetValue(ValueModify.type.honor)
        -- info_rank.forceValue 	 = data.fightPower or ValueModify.GetValue(ValueModify.type.player_fight)
        info_rank.number         = data.harm--info_rank[keys[PlayerRankMgr.cur_type]]
        -- info_rank.number_pos	 = 4
        info_rank.number_font 	 = is_self and "new_zhanli"
        -- info_rank.uniqueId		 = data.uniqueId
        -- info_rank.serverId		 = data.serverId
        if data.rewards then
        	-- for i=1,#data.rewards do
        	-- 	local data = UIicon.SacrificeRwdData(data.rewards[i])
        	-- 	data.usename = false
	        -- 	info_rank["reward_data_"..i]  = data
	        -- end
	        info_rank.rewards = data.rewards
        end
        
        info_rank.playerId		 = data.playerId or PlayerData.id
        info_rank.force			 = data.nationId or PlayerData.force
        if type == 1 or type == 4 then
        	info_rank.search_func = nil
        	info_rank.force_pos = 2
        else
        	info_rank.search_func = WorldBossInfoMgr.ShowPlayerInfo
        end
    end
    return info_rank
end

function WorldBossInfoData:GetRankListDatas( type )
	return self.rankListDatas[type]
end

function WorldBossInfoData:RequestResultDatas( tag )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetResultDatas(recv_data.data)
			tag.datas = self.resultDatas
		else
			self.resultDatas = nil
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		WorldBossInfoMgr.NetWorkDidOver(tag)
	end

	checkRequestParams(requestInfos.getBossReport)
	local ret = Network.Send_A_2(requestInfos.getBossReport.sign,requestInfos.getBossReport.params,recv,TimeOut)
	if ret == -1 then
		TimeOut(tag)
	end
end

function WorldBossInfoData:SetResultDatas( datas )
	self.resultDatas = datas
end

function WorldBossInfoData:GetResultDatas( datas )
	return self.resultDatas
end

function WorldBossInfoData:RequestJoinShotChatGroup( tag )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetShotDatas(recv_data.data.data.messages)
			tag.datas = self.shotDatas
		else
			self.shotDatas = {}
			Utils.DebugLog("Chain",recv_data.data.msg)
		end

		WorldBossInfoMgr.NetWorkDidOver(tag)
	end
	checkRequestParams(requestInfos.joinChatShot)
	local ret = Network.Send_A_2(requestInfos.joinChatShot.sign,requestInfos.joinChatShot.params,recv,TimeOut)
	if ret == -1 then
		TimeOut(tag)
	end
end

function WorldBossInfoData:SetShotDatas( datas )
	datas = datas or {}
	local temp = {}
	for i=1,#datas do
		temp[i] = self:FormatShotData(datas[i])
	end
	self.shotDatas = temp
end

function WorldBossInfoData:FormatShotData( data )
	local shotData = {}
    shotData.name = data.from.name
    shotData.content = data.content
    shotData.forceId = data.from.forceId
	return shotData
end

function WorldBossInfoData:GetShotDatas(  )
	return self.shotDatas
end

function WorldBossInfoData:RequestLeaveChatShot( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Chain",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then

		else
			self:RequestLeaveChatShot()
		end
	end
	checkRequestParams(requestInfos.leaveChatShot)
	local ret = Network.Send_B_2(requestInfos.leaveChatShot.sign,requestInfos.leaveChatShot.params,recv,TimeOut)
	if ret == -1 then
		self:RequestLeaveChatShot()
	end
end

return WorldBossInfoData
