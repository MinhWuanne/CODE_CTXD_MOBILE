local requestInfos = {}
requestInfos.getInfo = {sign = "legion@getInfo",params = nil}--
requestInfos.appointLeader = {sign = "legion@appointLeader",params = {legionType = 0,playerUid = ""}}
requestInfos.dissappointLeader = {sign = "legion@dissappointLeader",params = {legionType = 0}}
requestInfos.setLimitLevel = {sign = "legion@setLimitLevel",params = {minLevel = 0}}--
requestInfos.setTargetArea = {sign = "legion@setTargetArea",params = {legionType = 0}}
requestInfos.getApplicantList = {sign = "legion@getApplicantList",params = nil}
requestInfos.join = {sign = "legion@join",params = nil}--
requestInfos.leaveTeam = {sign = "legion@leaveTeam",params = nil}--
requestInfos.applyForLeader = {sign = "legion@applyForLeader",params = nil}
requestInfos.setHostState = {sign = "legion@setHostState",params = {hostState = 0}}
requestInfos.getLeardersInfo = {sign = "legion@getLeardersInfo",params = nil}--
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

local CorpsData = class("CorpsData")

function CorpsData:SetRequestParams( params )
    if type(params) == "table" then

        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end
end

function CorpsData:ctor(  )
    self.listDatas = nil
    self.lists = {}
end

function CorpsData:LoadListDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetListDatas(data)
            WJtxtMgr.SetHostState(data.hostState,data.hostEndTime)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
            
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getInfo)
    local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:SetListDatas( datas )
    self.listDatas = datas
end

function CorpsData:GetListDatas( )
    return self.listDatas
end

function CorpsData:GetLegionDataByIdx( idx )
    return self.listDatas.legionList[idx]
end

function CorpsData:RequestChangeState( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.change_suc = true
            self.listDatas.hostEndTime = recv_data.data.hostEndTime
            self.listDatas.hostState   = requestInfos.setHostState.params.hostState
            WJtxtMgr.SetHostState(self.listDatas.hostState,self.listDatas.hostEndTime)
        else
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    self.change_suc = false
    checkRequestParams(requestInfos.setHostState)
    local ret = Network.Send_A_2(requestInfos.setHostState.sign,requestInfos.setHostState.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:GetIsChangeSucc(  )
    return self.change_suc
end

function CorpsData:GetState(  )
    local state = requestInfos.setHostState.params.hasClicked
    if state == 0 then
        state = false
    else
        state = true
    end

    return state
end

function CorpsData:RequestChangeMinLevel( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then

        else
            self.change_lv = - 1
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    self.change_lv = requestInfos.setLimitLevel.params.minLevel
    checkRequestParams(requestInfos.setLimitLevel)
    local ret = Network.Send_A_2(requestInfos.setLimitLevel.sign,requestInfos.setLimitLevel.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:GetMinLv(  )
    return self.change_lv
end

function CorpsData:RequestJoin( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.listDatas.hasJoin = true
            WJtxtMgr.SetLegionMember(true)
        else
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.join)
    local ret = Network.Send_A_2(requestInfos.join.sign,requestInfos.join.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:IsJoin(  )
    return self.listDatas.hasJoin
end

function CorpsData:RequestQuit( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.listDatas.hasJoin = false
            WJtxtMgr.SetLegionMember(false)
        else
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    self.quit = false
    checkRequestParams(requestInfos.leaveTeam)
    local ret = Network.Send_A_2(requestInfos.leaveTeam.sign,requestInfos.leaveTeam.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:IsQuit(  )
    return not self.listDatas.hasJoin
end

function CorpsData:RequestLeadInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetLeadInfo(data)
        else
            self:SetLeadInfo()
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    checkRequestParams(requestInfos.getLeardersInfo)
    local ret = Network.Send_A_2(requestInfos.getLeardersInfo.sign,requestInfos.getLeardersInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:SetLeadInfo( info )
    self.leadInfo = info
end

function CorpsData:GetLeadInfo( )
    return self.leadInfo
end

function CorpsData:RequestMemberList( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetMemberList(data)
        else
            self:SetMemberList()
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    checkRequestParams(requestInfos.getApplicantList)
    local ret = Network.Send_A_2(requestInfos.getApplicantList.sign,requestInfos.getApplicantList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:SetMemberList( list )
    self.memberList = list
end

function CorpsData:GetMemberList(  )
    return self.memberList
end

function CorpsData:RequestApply( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.apply_suc = true
            self.leadInfo.isApplying = true
        else
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    self.apply_suc = false
    checkRequestParams(requestInfos.applyForLeader)
    local ret = Network.Send_A_2(requestInfos.applyForLeader.sign,requestInfos.applyForLeader.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:IsApplySuc(  )
    return self.apply_suc
end

function CorpsData:RequestOffField( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.off_suc = true
            self:SetCorpsLeadState(requestInfos.dissappointLeader.params.legionType)
        else
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    self.off_suc = false
    checkRequestParams(requestInfos.dissappointLeader)
    local ret = Network.Send_A_2(requestInfos.dissappointLeader.sign,requestInfos.dissappointLeader.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:IsOffSuc(  )
    return self.off_suc
end

function CorpsData:RequestSetCorps( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.set_suc = true
        else
            print(recv_data.data.msg)
        end
        CorpsMgr.NetWorkDidEnd( net_id )
    end
    self.set_suc = false
    checkRequestParams(requestInfos.appointLeader)
    local ret = Network.Send_A_2(requestInfos.appointLeader.sign,requestInfos.appointLeader.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CorpsData:IsSetSuc(  )
    return self.set_suc
end

function CorpsData:SetCorpsLeadState( legionType,detail_info )
    if not self.leadInfo then
        return
    end

    local data = nil
    for i=1,#self.leadInfo.legionLeaders do
        local info = self.leadInfo.legionLeaders[i]
        if info.legionType == legionType then
            data = info
            break
        end 
    end

    if data then
        if detail_info then
            for k,v in pairs(detail_info) do
                data[k] = v
            end
            data.hasLeader = true
        else
            data.hasLeader = false
        end
    end
    self.leadInfo.isApplying = false
end

return CorpsData
