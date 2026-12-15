--[[
	相关的请求的协议信息
]]
local requestInfos = {}

local function ResetRequest(  )
	requestInfos.getMyRankInfo = {sign = "crossRank@getMyRankInfo",params = {activityId = -1}}--获得通用数据
	requestInfos.getRank = {sign = "crossRank@getRank",params = {activityId = -1}}--获得排名列表
	requestInfos.getRankInfo = {sign = "crossRank@getRankInfo",params = {activityId = -1}}--获得前30名排名奖励
	requestInfos.getRankReward = {sign = "crossRank@getRankReward",params = {activityId = 0}}--获得自己的排名奖励
	requestInfos.getScoreInfo = {sign = "crossRank@getScoreInfo",params = {activityId = 0}}--获得积分奖励列表
	requestInfos.getScoreReward = {sign = "crossRank@getScoreReward",params = {activityId = 0, taskId = 0,args = ""}}--获得积分奖励
end



local function TimeOut( )
	CostActRankMgr.NetWorkDidFinish()
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local checkRequestParams = function ( request )
	Utils.DebugLog("Seven","checkRequestParams")
	if request.params then
		for k,v in pairs(request.params) do
			Utils.DebugLog("Seven",k)
			Utils.DebugLog("Seven",v)
		end
	end

end

local CostActRankData = class("CostActRankData")


function CostActRankData:ctor(dynamic,is_new)
	self.ListDatas = nil
	ResetRequest()
end

function CostActRankData:SetRequestParams( params )
	local name = params.name
	if type(params) == "table" then
		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
	print(requestInfos[name])
end

function CostActRankData:TryToGetRankCommonInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetCommonInfo(recv_data.data)
		else
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		CostActRankMgr.NetWorkDidFinish()
	end
	self.commoninfo = nil
	local ret = nil
	ret = Network.Send_A_2(requestInfos.getMyRankInfo.sign,requestInfos.getMyRankInfo.params,recv)
end

function CostActRankData:SetCommonInfo( info )
	self.commoninfo = info
end

function CostActRankData:GetCommonInfo( info )
	return self.commoninfo
end

function CostActRankData:TryToGetRewards()
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetRewards(recv_data.data.rewardList)
		else
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		CostActRankMgr.NetWorkDidFinish()
	end
	self.rewards = nil
	local ret = nil
	ret = Network.Send_A_2(requestInfos.getRankReward.sign,requestInfos.getRankReward.params,recv,TimeOut)

	if ret == -1 then
		TimeOut()
	end
end

function CostActRankData:SetRewards( rewards )
	self.rewards = rewards
end

function CostActRankData:GetRewards( )
	return self.rewards
end

function CostActRankData:LoadRankRewardInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","CostActRankData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetRankRewardInfo(recv_data.data)
		else
			self.act_info = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end
		CostActRankMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getRankInfo.sign,requestInfos.getRankInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
	Utils.DebugLog("Seven","CostActRankData:LoadListDatas")
end

function CostActRankData:SetRankRewardInfo( info )
	self.rank_rewards = info
end

function CostActRankData:getRankRewardInfo( info )
	return self.rank_rewards
end

function CostActRankData:GetRewardByIdx( idx )
	return self.rank_rewards.rankInfoList[idx]
end

function CostActRankData:LoadRankLists( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","CostActRankData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetRankList(recv_data.data)
		else
			self.act_info = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end
		CostActRankMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getRank.sign,requestInfos.getRank.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
	Utils.DebugLog("Seven","CostActRankData:LoadListDatas")
end

function CostActRankData:SetRankList( list )
	self.rank_list = {}
	self.rank = list.self.rank
	self.rank_list.cur = self.rank
	if self.rank > 0 then
		self.rank_list.cur = self.rank_list.cur - 1
	end
	for i=1,#list.rankList do
		local data = list.rankList[i]
		self.rank_list[i] = self:TransformRankData(data)
	end
end

function CostActRankData:GetRankList( )
	return self.rank_list
end

function CostActRankData:TransformRankData( data )
    local info_rank = UIRank.CreateRankData()
    if nil ~= data then
    	if is_self then
    		data.pic = data.pic or PlayerData.playerPic
    	end	
        info_rank.myself         = data.rank == self.rank
        info_rank.rank           = data.rank
        info_rank.playerOccupy 	 = data.playerOccupy
        info_rank.bg_type		 = 1
        info_rank.img_select     = true
        info_rank.rank_range	 = 100
        info_rank.icon_data      = UIicon.RolePics(data)
        info_rank.name           = data.playerName or PlayerData.name
        info_rank.level          = data.lv or PlayerData.player_lv
        info_rank.honor			 = data.honor or ValueModify.GetValue(ValueModify.type.honor)
        info_rank.forceValue 	 = data.fightPower or ValueModify.GetValue(ValueModify.type.player_fight)
        info_rank.number         = data.score
        info_rank.number_font 	 = is_self and "new_zhanli"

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
        info_rank.number_pos	 = 4
    end
    return info_rank
end

function CostActRankData:LoadScoreRewards(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("Seven","CostActRankData:LoadDayInfo")
		-- Utils.DebugLog("Seven",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetScoreRewards(recv_data.data)
		else
			self.act_info = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end
		CostActRankMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getScoreInfo.sign,requestInfos.getScoreInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
	Utils.DebugLog("Seven","CostActRankData:LoadListDatas")
end

function CostActRankData:SetScoreRewards( rewards )
	self.score_rewards = rewards
	self.score_rewards.taskList = self:SortScoreTaskLists(self.score_rewards.taskList)
end

function CostActRankData:SortScoreTaskLists( list )
	local function campare( task1,task2 )
		return task1.requestList[1].needVal < task2.requestList[1].needVal 
	end
	table.sort( list, campare )
	return list
end


function CostActRankData:GetScoreRewards( )
	return self.score_rewards
end

function CostActRankData:GetScoreRewardByIdx( idx )
	return self.score_rewards.taskList[idx]
end

function CostActRankData:TryToScoreItemReward(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetScoreRewards(recv_data.data)
		else
			self.score_item_reward = nil
			Utils.DebugLog("Seven",recv_data.data.msg)
		end

		CostActRankMgr.NetWorkDidFinish()
	end
	local ret = Network.Send_A_2(requestInfos.getScoreReward.sign,requestInfos.getScoreReward.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function CostActRankData:SetScoreItemReward( reward )
	self.score_item_reward = reward
end

function CostActRankData:GetScoreItemReward(  )
	return self.score_item_reward
end

function CostActRankData:SetRedDatas( red_string )
	local function split( string )
		local arrs = {}
	    local pos_s,pos_e = string.find(string,",")
	    local pos_f = 0
	    local sub = nil
	    while pos_s do
	    	sub = string.sub(string,pos_f,pos_s - 1)
	    	if tonumber(sub) ~= nil then
	    		arrs[sub] = tonumber(sub)
	    	end
	        pos_f = pos_e + 1
	        pos_s,pos_e = string.find(string,",",pos_f)
	    end
	    sub = string.sub(string,pos_f)
	    if tonumber(sub) ~= nil then
    		arrs[sub] = tonumber(sub)
    	end
	    return arrs
	end

	self.red_datas = split(red_string)
	self:CheckSubRedDatas(requestInfos.getInfo.params.day)
end

function CostActRankData:GetRedDatas(  )
	return self.red_datas
end

function CostActRankData:CheckSubRedDatas( day )
	if day == 0 then
		day = self.info_day.showDay
	end

	if not self.red_datas or not self.red_datas[tostring(day)] then
		self.red_sub_datas = nil
		return
	end
	self.red_sub_datas = {}
	local list = self.info_day.list
	local tasks = nil
	local task = nil

	for i=1,#list do
		tasks = list[i].tasks
		local red = false
		for i=1,#tasks do
			task = tasks[i]
			if task.state == 2 and task.requestList[1].completed then
				red = true
				break
			end
		end
		self.red_sub_datas[i] = red
	end
end

function CostActRankData:GetSubRedData( idx )
	local red = false
	-- if self.red_sub_datas then
	-- 	red = self.red_sub_datas[idx]
	-- end
	return red
end

return CostActRankData
