--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getRankList = {sign = "getFightPowerActivityInfo",params = nil}	--排名奖励
requestInfos.getRankReward = {sign = "getFightPowerRankReward",params = nil} --领取排名奖励
requestInfos.rank = {sign = "rank",params = {rankType  = 100,fromRank = 0,toRank = 20}} --获取排行

local function TSort( table,compare_func )
    if not table or not compare_func then
        return
    end
    local temp = nil
    local ele_1 = nil
    local ele_2 = nil
    for i=1,#table do
        ele_1 = table[i]
        for j=i + 1,#table do
            ele_2 = table[j]
            if not compare_func(ele_1,ele_2) then
                table[i] = ele_2
                table[j] = ele_1
                ele_1 = ele_2
            end
        end
    end
end

local function sort( datas )
    lv = ValueModify.GetValue(ValueModify.type.player_lv)

    local isPurchased = datas.isPurchased or true
    local buy_num = datas.hasPurchasedNum or 0
    local needVipLv = datas.needVipLv or 0

    local function compare(a, b)
	    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	    local vip_lv = ValueModify.GetValue(ValueModify.type.player_vip)
	    local need_lv = a.receivePlayerLv or 1
	    local peoples = a.needBuyNum or 0
	    local opened = a.opened
	    local id_1 = a.welfareId or a.fundId
	    local can_receive_1 = true

	    if not isPurchased or needVipLv > vip_lv or need_lv > lv or buy_num < peoples then
	        can_receive_1 = false
	    end

	    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
	    local vip_lv = ValueModify.GetValue(ValueModify.type.player_vip)
	    local need_lv = b.receivePlayerLv or 1
	    local peoples = b.needBuyNum or 0
	    local opened = b.opened
	    local id_2 = b.welfareId or b.fundId
	    local rewards_2 = b.rewardNum or b.rewards
	    local can_receive_2 = true

	    if not isPurchased or needVipLv > vip_lv or need_lv > lv or buy_num < peoples then
	        can_receive_2 = false
	    end

	    if not a.isReceived and b.isReceived then
	    	return true
	    elseif a.isReceived and not b.isReceived then
	    	return false
	    end

	    if can_receive_1 ~= can_receive_2 then
	    	return can_receive_1
	    else
	    	if id_1 < id_2 then
	    		return true
	    	else
	    		return false
	    	end
	    	-- return true
	    end
    end

    TSort(datas.secRewards, compare)
    return datas
end


local RankActData = class("RankActData")
function RankActData:ctor( owner )
	self.owner = owner
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil
end

function RankActData:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function RankActData:LoadRankInfo(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetListDatas(recv_data.data)
		else
			self.ListDatas = nil
			print(recv_data.data.msg)
		end
		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getRankList.sign,requestInfos.getRankList.params,recv)
	-- self:LoadOtherDatas( function ( ... )
	-- 	Network.Send_A(requestInfos.getRankList.sign,requestInfos.getRankList.params,recv)
	-- end)
end


function RankActData:LoadOtherDatas(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:AddRankInfo(recv_data.data)
		else
			self.otherDatas = nil
			print(recv_data.data.msg)
		end
		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.rank.sign,requestInfos.rank.params,recv)
end

function RankActData:AddRankInfo( info )
	self.rank_info = {}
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

function RankActData:GetRankInfo(  )
	return self.rank_info
end

function RankActData:TransformRankData( data )
    local info_rank = UIRank.CreateRankData()
    local keys = {"level","honor","forceValue","playerOccupy"}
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
        info_rank.icon_data      = UIicon.FeatRankHeroDatas(data)
        info_rank.name           = data.playerName or PlayerData.name
        info_rank.level          = data.playerLv or PlayerData.player_lv
        info_rank.honor			 = data.honor or ValueModify.GetValue(ValueModify.type.honor)
        info_rank.forceValue 	 = data.fightPower or ValueModify.GetValue(ValueModify.type.player_fight)
        info_rank.number         = info_rank["forceValue"]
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

function RankActData:RefreshRedDatas( )
	if self.rank > 0 and self.ListDatas.isGetReward == 0 and self.ListDatas.leftRewardTime <= 0 then
		self.red_datas = true
	else
		self.red_datas = false
	end

end

function RankActData:GetRedDatas( )
	return self.red_datas
end

function RankActData:SetListDatas( datas )
	self.ListDatas = datas
	self.rank = self.ListDatas.myRank
	self:ReLoadListDatas()

end

function RankActData:GetListDatas( )
	return self.ListDatas
end

function RankActData:ReLoadListDatas( )
	-- sort(self.ListDatas)
	self:RefreshRedDatas()
end

function RankActData:GetRewards( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			if self.rank > 0 then
				self.ListDatas.isGetReward = 1
			end
			self:ReLoadListDatas()
			self:SetRewardDatas(recv_data.data.rewardList)
		else
			self.rewardDatas = nil
			print(recv_data.data.msg)
		end

		self.owner:NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getRankReward.sign,requestInfos.getRankReward.params,recv)
end

function RankActData:SetRewardDatas( datas )
	self.rewardDatas = datas
end

function RankActData:GetRewardDatas( )
	return self.rewardDatas
end

function RankActData:GetRankShowIdx(  )
	local idx = nil
	if self.rank > 0 then
		for i=1,#self.rank_info do
			local rank = self.rank_info[i].rank
			if rank == self.rank then
				idx = i
				break
			end
		end

		if idx then
			idx = math.max(0,idx - 2)
		end
	end
	return idx
end

return RankActData