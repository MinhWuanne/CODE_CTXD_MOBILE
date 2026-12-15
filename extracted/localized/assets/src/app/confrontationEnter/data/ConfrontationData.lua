local requestInfos = {}
requestInfos.getInfo = {sign = "ovo@getOvoState",params = nil}--获得当前1v1状态信息

requestInfos.getSubscribeInfo = {sign = "ovo@getSubscribe",params = nil}--获得充能信息
requestInfos.subscribe = {sign = "ovo@ovoSubscribe",params = nil}--充能

requestInfos.getRankInfo = {sign = "ovo@getOvoNationRank",params = nil}--获得排名信息
requestInfos.getRankReward = {sign = "ovo@getOvoNationRankReward",params = nil}--获得奖励信息

-- requestInfos.setTargetArea = {sign = "legion@setTargetArea",params = {legionType = 0}}
-- requestInfos.getApplicantList = {sign = "legion@getApplicantList",params = nil}
-- requestInfos.join = {sign = "legion@join",params = nil}--
-- requestInfos.leaveTeam = {sign = "legion@leaveTeam",params = nil}--
-- requestInfos.applyForLeader = {sign = "legion@applyForLeader",params = nil}
-- requestInfos.setHostState = {sign = "legion@setHostState",params = {hostState = 0}}
-- requestInfos.getLeardersInfo = {sign = "legion@getLeardersInfo",params = nil}--
local function TimeOut( )
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end
--
local checkRequestParams = function ( request )
    print("checkRequestParams")
    if request.params then
        for k,v in pairs(request.params) do
            print(k)
            print(v)
        end
    end
end

local ConfrontationData = class("ConfrontationData")

function ConfrontationData:SetRequestParams( params )
    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end
end

function ConfrontationData:ctor(  )
    self.infos = nil
end

function ConfrontationData:Over(  )

end

function ConfrontationData:AddJumpLogic( )
    self.jump_idx = 1 
end

function ConfrontationData:GetJumpLogic( )
    local idx = self.jump_idx
    self.jump_idx = nil
    return idx
end

function ConfrontationData:LoadInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetInfos(data)
        else
            self.infos = nil
            print(recv_data.data.msg)
            
        end
        ConfrontationEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getInfo)
    local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function ConfrontationData:SetInfos( datas )
    self.infos = datas
    self.match_info = {}
    self.battle_info = nil
    --匹配信息
    if datas.turnInfo and datas.turnInfo.groupList then
        for i=1,#datas.turnInfo.groupList do
            local info = datas.turnInfo.groupList[i]
            local groupId = datas.turnInfo.groupList[i].groupId
            self.match_info[groupId] = self.match_info[groupId] or {}
            local temp = self.match_info[groupId]
            temp[#temp + 1] = info
        end
        self.match_info.state               = datas.state
        self.match_info.turnId              = datas.turnInfo.turnId
        self.match_info.can_watch           = datas.turnInfo.nationTaskStartTime < 0 and  datas.turnInfo.nationTaskEndTime > 0
        if self.jump_idx then
            self.jump_idx = 2
        end
    end
    self.match_info.idx = nil
    --战斗信息
    if datas.state > 1 then
        self.match_info.begain_time = datas.turnInfo.nationTaskStartTime
        self.match_info.end_time = datas.turnInfo.nationTaskEndTime
        self.match_info.trun_time = datas.turnInfo.turnEndTime
        for i=1,#datas.turnInfo.groupList do
            local info = datas.turnInfo.groupList[i]
            if ( info.bServerId == PlayerData.serverId and info.bNationId == PlayerData.force) or  ( info.aServerId == PlayerData.serverId and info.aNationId == PlayerData.force ) then
                self.battle_info = clone(info)
                self.battle_info.begain_time = datas.turnInfo.nationTaskStartTime
                self.battle_info.end_time = datas.turnInfo.nationTaskEndTime
                self.battle_info.trun_time = datas.turnInfo.turnEndTime
                info.isSelf = true
                self.match_info.idx = info.groupId
                if self.jump_idx and self.battle_info.begain_time < 0 and self.battle_info.end_time > 0 then
                    self.jump_idx = 3
                end
                break
            end
        end
    end
    
end

function ConfrontationData:GetInfos( )
    return self.infos
end

function ConfrontationData:GetMatchInfo(  )
    return self.match_info
end

function ConfrontationData:GetBattleInfo(  )
    return self.battle_info
end

function ConfrontationData:LoadSubscribeInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetSubscribeInfos(data)
        else
            self.subscribe_infos = nil
            print(recv_data.data.msg)
        end
        ConfrontationEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getSubscribeInfo)
    local ret = Network.Send_A_2(requestInfos.getSubscribeInfo.sign,requestInfos.getSubscribeInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function ConfrontationData:SetSubscribeInfos( datas )
    self.subscribe_infos = datas
    self.subscribe_infos.state = self.infos.state
end

function ConfrontationData:GetSubscribeInfos( )
    return self.subscribe_infos
end

function ConfrontationData:RequestSubscribe( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.subscribe_infos.energy = recv_data.data.energy
            self.subscribe_infos.isSubcribe = true
            self.sub_subscribe = recv_data.data.subEnergy
        else
            print(recv_data.data.msg)
        end
        ConfrontationEnterMgr.NetWorkDidEnd( net_id )
    end
    self.sub_subscribe = 0
    checkRequestParams(requestInfos.subscribe)
    local ret = Network.Send_A_2(requestInfos.subscribe.sign,requestInfos.subscribe.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function ConfrontationData:SubscribeSubEnergy(  )
    return self.sub_subscribe
end


function ConfrontationData:LoadRankInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetRankInfos(data.nationRanks)
            if not data.nationRanks or #data.nationRanks == 0 then
                ConfrontationEnterMgr.NetWorkDidEnd( net_id )
                return
            end
            self:LoadRankRewardInfo(net_id)
        else
            self.rank_info = nil
            print(recv_data.data.msg)
            ConfrontationEnterMgr.NetWorkDidEnd( net_id )
        end
    end

    checkRequestParams(requestInfos.getRankInfo)
    local ret = Network.Send_A_2(requestInfos.getRankInfo.sign,requestInfos.getRankInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function ConfrontationData:SetRankInfos( datas )
    self.rank_info = datas
end

function ConfrontationData:LoadRankRewardInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:AddRankRewardInfos(data.ovoNationRankRewards)
        else
            self.rank_info = nil
            print(recv_data.data.msg)
        end
        ConfrontationEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getRankReward)
    local ret = Network.Send_A_2(requestInfos.getRankReward.sign,requestInfos.getRankReward.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function ConfrontationData:AddRankRewardInfos( datas )
   for i=1,#datas do
        local reward = datas[i]
        local rank_info = self.rank_info[reward.rank]
        rank_info.rewards = reward.rewards
   end
end

function ConfrontationData:GetRankInfos( )
    return self.rank_info
end

return ConfrontationData
