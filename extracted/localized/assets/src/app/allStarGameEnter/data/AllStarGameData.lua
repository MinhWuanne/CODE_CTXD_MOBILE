local requestInfos = {}
requestInfos.getStageInfo                   = {sign = "qmx@getStage", params = nil}
requestInfos.getCandidatesInfo              = {sign = "qmx@getCandidates", params = nil}
requestInfos.getSelectForceInfo             = {sign = "qmx@getChosenForceInfo", params = nil}
requestInfos.getQueuesInfo                  = {sign = "qmx@getTeamLeaders", params = {groupId = 0 }}
requestInfos.getQueueMembersList            = {sign = "qmx@getTeamInfo", params = {uniqueId = nil}}
requestInfos.getApplyMembersList            = {sign = "qmx@getApplicationInfo", params = nil}
requestInfos.getBattleState                 = {sign = "qmx@getBattleState", params = nil}
requestInfos.getRewardList                  = {sign = "qmx@getRewardInfo", params = nil}
requestInfos.getAppointInfo                 = {sign = "qmx@getAppointInfo", params = nil}

requestInfos.toVote                         = {sign = "qmx@vote", params = {uniqueId = nil}}
requestInfos.toSelectForce                  = {sign = "qmx@chooseForce", params = {forceId = 0}}
requestInfos.toJoinQueue                    = {sign = "qmx@joinTeam", params = {leaderUid = nil}}
requestInfos.toExamineJoin                  = {sign = "qmx@dealWithApplication", params = {playerUid = nil, type = 1}}
requestInfos.toAppoint                      = {sign = "qmx@appoint", params = {playerUid = nil, guanzhiId = nil}}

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

local AllStarGameData = class("AllStarGameData")

function AllStarGameData:SetRequestParams( params )
    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end
end

function AllStarGameData:ctor()
    self.stage_info = nil
    self.candidates_info = nil
    self.select_force_info = nil
    self.queues_info = {}
    self.select_success = false
    self.queues_members_list = nil
    self.apply_members_list = nil
    self.battle_state_info = nil
    self.reward_list = nil
    self.appoint_info = nil
end

function AllStarGameData:Over()

end

-- 获取跨服全明星阶段信息
function AllStarGameData:RequestStageInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.stage_info = data
        else
            self.stage_info = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getStageInfo)
    local ret = Network.Send_A_2(requestInfos.getStageInfo.sign, requestInfos.getStageInfo.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetStageInfo()
    return self.stage_info
end

-- 获取候选人列表接口
function AllStarGameData:RequestCandidatesInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.candidates_info = data
        else
            self.candidates_info = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getCandidatesInfo)
    local ret = Network.Send_A_2(requestInfos.getCandidatesInfo.sign, requestInfos.getCandidatesInfo.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetCandidatesInfo( )
    return self.candidates_info
end

-- 投票候选者
function AllStarGameData:ToVote( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.select_success = true

            if recv_data.data.rewardList then
                Utils.ShowRewards(recv_data.data.rewardList)
            end
        else
            self.select_success = false
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.toVote)
    local ret = Network.Send_A_2(requestInfos.toVote.sign, requestInfos.toVote.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetIsSelectSuccess()
   return self.select_success
end

function AllStarGameData:SetIsSelectSuccess(select)
    self.select_success = select
end

-- 获取队长国家势力选择情况的接口
function AllStarGameData:RequestSelectForceInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.select_force_info = data
        else
            self.select_force_info = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getSelectForceInfo)
    local ret = Network.Send_A_2(requestInfos.getSelectForceInfo.sign, requestInfos.getSelectForceInfo.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetSelectForceInfo( )
    return self.select_force_info
end

-- 队长选择势力
function AllStarGameData:ToSelectForce( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.select_success = true

            print( " ToSelectForce ===================== " )
        else
            self.select_success = false
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.toVote)
    local ret = Network.Send_A_2(requestInfos.toSelectForce.sign, requestInfos.toSelectForce.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

-- 获取战队信息列表接口
function AllStarGameData:RequestQueuesInfo( net_id , group_id)
    if self:GetQueuesInfo(group_id) then
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
        return
    end
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.queues_info[group_id] = data
        else
            self.queues_info = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getQueuesInfo)
    local ret = Network.Send_A_2(requestInfos.getQueuesInfo.sign, requestInfos.getQueuesInfo.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetQueuesInfo(group_id)
    return self.queues_info[group_id]
end

function AllStarGameData:ResetQueuesInfo()
    self.queues_info = {}
end

function AllStarGameData:GetFirstQueuesInfo()
    local queues_info = nil
    for _, data in pairs(self.queues_info) do
        queues_info = data
        break
    end
    return queues_info
end

-- 加入队列
function AllStarGameData:ToJoinQueue( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        local status = nil
        if UserDefine.MsgRecvOK == recv_data.state then
            self.select_success = true
            status = recv_data.data.status
        else
            self.select_success = false
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id , status)
    end

    checkRequestParams(requestInfos.toJoinQueue)
    local ret = Network.Send_A_2(requestInfos.toJoinQueue.sign, requestInfos.toJoinQueue.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

--请求队列成员列表
function AllStarGameData:RequestQueueMembersList( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.queue_members_list = data
        else
            self.queue_members_list = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getQueueMembersList)
    local ret = Network.Send_A_2(requestInfos.getQueueMembersList.sign, requestInfos.getQueueMembersList.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetQueueMembersList( )
    return self.queue_members_list
end

--请求队列成员列表
function AllStarGameData:RequestApplyMembersList( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.apply_members_list = data
        else
            self.apply_members_list = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getApplyMembersList)
    local ret = Network.Send_A_2(requestInfos.getApplyMembersList.sign, requestInfos.getApplyMembersList.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetApplyMembersList( )
    return self.apply_members_list
end

-- 审批同意或拒绝加入队列
function AllStarGameData:ToExamineJoin( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        local status = nil
        if UserDefine.MsgRecvOK == recv_data.state then
            self.select_success = true
            status = recv_data.data.status
        else
            self.select_success = false
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id , status)
    end

    checkRequestParams(requestInfos.toExamineJoin)
    local ret = Network.Send_A_2(requestInfos.toExamineJoin.sign, requestInfos.toExamineJoin.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

--获取战斗入口界面信息接口
function AllStarGameData:RequestBattleState( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.battle_state_info = data
        else
            self.battle_state_info = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getBattleState)
    local ret = Network.Send_A_2(requestInfos.getBattleState.sign, requestInfos.getBattleState.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetBattleStateInfo( )
    return self.battle_state_info
end

--获取奖励列表
function AllStarGameData:RequestRewardList( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.reward_list = data

            if #self.reward_list then
                table.sort(self.reward_list, function (a, b)
                    if a.rank > b.rank then
                        return true
                    end
                    return false
                end)
            end
        else
            self.reward_list = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getRewardList)
    local ret = Network.Send_A_2(requestInfos.getRewardList.sign, requestInfos.getRewardList.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetRewardList( )
    return self.reward_list
end

--获取奖励列表
function AllStarGameData:RequestAppointInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.appoint_info = data
        else
            self.appoint_info = nil
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getAppointInfo)
    local ret = Network.Send_A_2(requestInfos.getAppointInfo.sign, requestInfos.getAppointInfo.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function AllStarGameData:GetAppointInfo( )
    return self.appoint_info
end

-- 任命官职接口
function AllStarGameData:ToAppoint( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.select_success = true
        else
            self.select_success = false
            print(recv_data.data.msg)
        end
        AllStarGameEnterMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.toAppoint)
    local ret = Network.Send_A_2(requestInfos.toAppoint.sign, requestInfos.toAppoint.params, recv, TimeOut)
    if ret == -1 then
        TimeOut()
    end
end


return AllStarGameData