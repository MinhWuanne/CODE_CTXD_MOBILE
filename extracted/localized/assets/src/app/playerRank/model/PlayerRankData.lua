--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.rank = {sign = "rank",params = {rankType  = 0,fromRank = 0,toRank = 0}}
requestInfos.getPlayerOccupySectionInfo = {sign = "getPlayerOccupySectionInfo",params = nil}
requestInfos.getPlayerOccupySectionChest = {sign = "getPlayerOccupySectionChest",params = {id = 0}}
local function TimeOut( )
	PlayerRankMgr.NetWorkDidOver()
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end
---4

local PlayerRankData = class("PlayerRankData")

function PlayerRankData:ctor( owner )
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}
	self.owner = owner
	self.rewardDatas = nil
end

function PlayerRankData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
			
		end
	end
end

function PlayerRankData:LoadRankInfo( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("PlayerRank",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:AddRankInfo(recv_data.data)
		else
			Utils.DebugLog("PlayerRank",recv_data.data.msg)
		end
		if self.owner then
			self.owner:NetWorkDidOver()
		else
			PlayerRankMgr.NetWorkDidOver()
		end
		
		
	end

	local ret = Network.Send_A_2(requestInfos.rank.sign,requestInfos.rank.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function PlayerRankData:ClearData( )
	self.rank_info = {}
end

function PlayerRankData:AddRankInfo( info )
	self.rank_info = self.rank_info or {}
	self.rank_info.self = self:TransformRankData(info.self,true)
	self.allCount = info.allCount
	local datas = info.rankList
	local data  = nil
	-- self.rank_info = info

	for i=1,#datas do
		data = datas[i]
		local info = self:TransformRankData(data)
		self.rank_info[#self.rank_info + 1] = info
	end
end

function PlayerRankData:GetRankInfo( )
	return self.rank_info
end

function PlayerRankData:GetRankInfoByIdx( idx )
	local info = self.rank_info[idx]
	return info
end

function PlayerRankData:TransformRankData( data ,is_self )
    local info_rank = UIRank.CreateRankData()
    local keys = {"level","honor","forceValue","playerOccupy", [101] = "score", [1001] = "score"}
    if nil ~= data then
    	if is_self then
    		data.pic = data.pic or PlayerData.playerPic
    		data.headframe = data.headframe or PlayerData.headframe
    	end	
    	print(data)
        info_rank.myself         = is_self
        info_rank.rank           = data.rank
        info_rank.score			 = data.score
        info_rank.playerOccupy 	 = data.playerOccupy
        info_rank.rank_range	 = 100
        info_rank.icon_data      = UIicon.RolePics(data)
        info_rank.icon_fun		 = PlayerRankMgr.ShowPlayerPopMenu
        info_rank.name           = data.playerName or PlayerData.name
        info_rank.level          = data.playerLv or PlayerData.player_lv
        info_rank.honor			 = data.honor or ValueModify.GetValue(ValueModify.type.honor)
        info_rank.forceValue 	 = data.fightPower or ValueModify.GetValue(ValueModify.type.player_fight)
        info_rank.number         = info_rank[keys[PlayerRankMgr.cur_type]]
        info_rank.number_pos	 = 4
        info_rank.number_font 	 = is_self and "new_zhanli"
        info_rank.uniqueId		 = data.uniqueId
        info_rank.serverId		 = data.serverId

        if data.rewardList then
        	for i=1,#data.rewardList do
        		local data = UIicon.SacrificeRwdData(data.rewardList[i])
        		data.usename = false
	        	info_rank["reward_data_"..i]  = data
	        end
        end
        
        info_rank.playerId		 = data.playerId or PlayerData.id
        info_rank.force			 = data.forceId or PlayerData.force
        info_rank.force_pos		 = 3
        info_rank.search_func	 = PlayerRankMgr.ShowPlayerInfo

        if PlayerRankMgr.cur_type == 2 then
        	info_rank.force_pos = -1
        	info_rank.number_pos = 3
        elseif PlayerRankMgr.cur_type == 4 then
        	info_rank.force_pos = -1
        	info_rank.number_pos = 3
        elseif PlayerRankMgr.cur_type == 5 then
        	info_rank.force_pos = 3
        	if data.section then
        		info_rank.number 	= string.format(wolf.TranslateMgr:GetInstance():GetText("boundless_dungeon_rank_chapter_format"),data.section,data.level) 
        	else
        		info_rank.number 	= "boundless_dungeon_rank_chapter_none_tip" 
        	end

        	
        	info_rank.search_func = nil
        elseif PlayerRankMgr.cur_type == 2001 then
            info_rank.force_pos = -1
            info_rank.number = data.score
            info_rank.number_pos = 3
        end

    end
    return info_rank
end

function PlayerRankData:LoadOccupyChestSection( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("PlayerRank",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetOccupyChestSectionInfo(recv_data.data)
		else
			self:SetOccupyChestSectionInfo(nil)
			Utils.DebugLog("PlayerRank",recv_data.data.msg)
		end
		PlayerRankMgr.NetWorkDidOver()
	end

	local ret = Network.Send_A_2(requestInfos.getPlayerOccupySectionInfo.sign,requestInfos.getPlayerOccupySectionInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function PlayerRankData:SetOccupyChestSectionInfo( info )
	self.chest_info = info
	self.chest_info.myRewardIds = string.split(self.chest_info.myRewardIds,",")


end

function PlayerRankData:GetOccupyChestSectionInfo(  )
	return self.chest_info
end

function PlayerRankData:RequestChestRewards( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("PlayerRank",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetChestRewards(recv_data.data.rewardList)
		else
			self:SetChestRewards(nil)
			Utils.DebugLog("PlayerRank",recv_data.data.msg)
		end
		if self.owner then
			self.owner:NetWorkDidOver()
		else
			PlayerRankMgr.NetWorkDidOver()
		end
	end

	local ret = Network.Send_A_2(requestInfos.getPlayerOccupySectionChest.sign,requestInfos.getPlayerOccupySectionChest.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function PlayerRankData:SetChestRewards( rewards )
	self.rewards = rewards
end

function PlayerRankData:GetChestRewards( )
	return self.rewards
end

return PlayerRankData