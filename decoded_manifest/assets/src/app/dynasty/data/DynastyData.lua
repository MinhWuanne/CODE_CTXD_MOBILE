local requestInfos = {}
requestInfos.useTalent = {sign = "dynasty@useTalent",params = {section = 0, talentId = 0}}--
requestInfos.getTalentInfo = {sign = "dynasty@getTalentInfo",params = {section = 0}}--
requestInfos.reward = {sign = "dynasty@reward",params = {section = 0, star = 0}}--
requestInfos.getRewardList = {sign = "dynasty@getRewardList",params = nil}--
requestInfos.getInfo = {sign = "dynasty@getInfo",params = nil}--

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

local DynastyData = class("DynastyData")

function DynastyData:SetRequestParams( params )

    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end

end

function DynastyData:ctor(  )
    self.listDatas = nil
    self.lists = {}
end

function DynastyData:LoadListDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetListDatas(data)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
        end
        DynastyMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getInfo)
    local ret = Network.Send_A_2(requestInfos.getInfo.sign,requestInfos.getInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function DynastyData:SetListDatas( datas )
    self.listDatas = datas
end

function DynastyData:GetListDatas( )
    return self.listDatas
end

function DynastyData:RequestTalentInfo( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            data.section = requestInfos.getTalentInfo.params.section
            self:SetTalentData(data)
        else
            self.talentDatas = nil
        end
        DynastyMgr.NetWorkDidEnd( net_id )
    end

    local ret = Network.Send_A_2(requestInfos.getTalentInfo.sign,requestInfos.getTalentInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function DynastyData:SetTalentData( datas )
    self.talentDatas = datas
end

function DynastyData:GetTalentData( datas )
    return self.talentDatas
end

function DynastyData:GetDataByIdx( idx )
    return self.listDatas.hero_infos[idx]
end

function DynastyData:GetDataById( id )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.chariotId == id then
            break
        end
    end
    return data
end

function DynastyData:CheckListDatas( qid )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.questionId == qid then
            break
        end
    end

    if data then
        data.exRewards = self.listDatas.exRewards
        data.rewards = self.listDatas.rewards
        self.listDatas = data
        return true
    end

    return false
end

function DynastyData:RequestUseTalent( net_id )
    local qid = requestInfos.useTalent.params.questionId
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.use_suc = true
        else
            print(recv_data.data.msg)
        end
        DynastyMgr.NetWorkDidEnd( net_id )
    end
    self.use_suc = false
    requestInfos.useTalent.params.section = requestInfos.getTalentInfo.params.section
    checkRequestParams(requestInfos.useTalent)
    local ret = Network.Send_A_2(requestInfos.useTalent.sign,requestInfos.useTalent.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function DynastyData:GetUseResults(  )
     return self.use_suc
 end 

function DynastyData:RequestRewardList( net_id )
    local id = nil
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetRewardList(recv_data.data)
        else
            print(recv_data.data.msg)
        end
        DynastyMgr.NetWorkDidEnd( net_id )
    end
    self.rewardList = nil
    local ret = Network.Send_A_2(requestInfos.getRewardList.sign,requestInfos.getRewardList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function DynastyData:SetRewardList( datas )
    self.rewardList = datas
end

function DynastyData:GetRewardList( )
    return self.rewardList
end

--筛选最后两个
function DynastyData:CheckAnswers(  )
    if #self.listDatas.answers > 2 then
        local temp = {}
        for i=#self.listDatas.answers - 1,#self.listDatas.answers do
            temp[i - #self.listDatas.answers + 2] = self.listDatas.answers[i]
        end
        self.listDatas.answers = temp
    end
end

function DynastyData:RequestStartTask( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.start = true
        else
            print(recv_data.data.msg)
        end
        DynastyMgr.NetWorkDidEnd( net_id )
    end
    self.start = false
    local ret = Network.Send_A_2(requestInfos.doHeroTask.sign,requestInfos.doHeroTask.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function DynastyData:IsStart(  )
    return self.start
end

function DynastyData:RequestReward( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.rewards = recv_data.data.rewardList
        else
            print(recv_data.data.msg)
        end
        DynastyMgr.NetWorkDidEnd( net_id )
    end
    self.rewards = nil
    local ret = Network.Send_A_2(requestInfos.reward.sign,requestInfos.reward.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function DynastyData:GetReward( )
    return self.rewards
end

return DynastyData
