local requestInfos = {}
local requests = {}
requests[3] = {}
requests[3].getAllGenerals = {sign = "hero@getAllGodlikeHeroes",params = nil}
requests[3].getEnterList = {sign = "hero@getGodlikeHeroStoreInfo",params = nil}
requests[3].getTaskInfo = {sign = "hero@getGodlikeHeroTaskInfo",params = {champId = 0}}
requests[3].doHeroTask = {sign = "hero@doGodlikeHeroTask",params = {heroId = 0}}
requests[3].toExchangeGenerals = {sign = "hero@recruitGodlikeHeroes",params = {champId = 0}}

requests[-3] = {}
requests[-3].getEnterList = {sign = "hero@getInheritGodlikeHeroes",params = nil}
requests[-3].getTaskInfo = {sign = "hero@getInheritGodlikeHeroInfo",params = {champId = 0}}
requests[-3].toExchangeGenerals = {sign = "hero@inheritGodlikeHero",params = {oldChampId = 0, newChampId = 0}}
requests[-3].getCanInheritGenerals = {sign = "hero@getCanExchangeGodlikeHero",params = {champId = 0}}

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

local FinalGodGeneralsData = class("FinalGodGeneralsData")

function FinalGodGeneralsData:SetRequestParams( params )

    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end

end

function FinalGodGeneralsData:ctor(type)
    self.listDatas = nil
    self.lists = {}
    requestInfos = requests[type]
end

function FinalGodGeneralsData:LoadListDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetListDatas(data, net_id)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
            FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
        end
    end

    checkRequestParams(requestInfos.getEnterList)
    local ret = Network.Send_A_2(requestInfos.getEnterList.sign,requestInfos.getEnterList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FinalGodGeneralsData:SetListDatas( datas, net_id)
    if FinalGodGeneralsMgr.view_type == FinalGodGeneralsMgr.EnterViewType.Exchange then
        self.listDatas = datas
        self:RequestAllGenerals(net_id)
    else
        self.listDatas = {playerGodlikeHeroStoreLv = 1}
        self.listDatas.godlikeHeroStoreInfoList = {}
        local heros = {}
        for i=1,#datas.godlikeHeroes do
            self.listDatas.godlikeHeroStoreInfoList[i] = {}
            self.listDatas.godlikeHeroStoreInfoList[i].godlikeHeroStoreLv = datas.godlikeHeroes[i].redHeroStoreLv or 0
            self.listDatas.godlikeHeroStoreInfoList[i].godlikeHeroId = datas.godlikeHeroes[i].redHeroId  or datas.godlikeHeroes[i].champId
            heros[i] =  datas.godlikeHeroes[i].hero or datas.godlikeHeroes[i]
        end
        self:AddHeroDetails(heros)
        FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
    end
end

function FinalGodGeneralsData:RequestAllGenerals( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:AddHeroDetails(data)
        else
            self.listDatas = nil
        end
        FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getAllGenerals)
    local ret = Network.Send_A_2(requestInfos.getAllGenerals.sign,requestInfos.getAllGenerals.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FinalGodGeneralsData:AddHeroDetails( heros )
     print("AddHeroDetails1")
    local cur = self.listDatas.playerGodlikeHeroStoreLv
    local open_heros = {}
    local lock_heros = {}

    for i=1,#self.listDatas.godlikeHeroStoreInfoList do
        local info = self.listDatas.godlikeHeroStoreInfoList[i]
        if info.godlikeHeroStoreLv <= cur then
            open_heros[info.godlikeHeroId] = info.godlikeHeroStoreLv
        else
            lock_heros[info.godlikeHeroId] = info.godlikeHeroStoreLv
        end
    end
   
    self.listDatas.hero_infos = {}
    for i=1,#heros do
        self.listDatas.hero_infos[i] = (require "src.app.drawCard.data.HeroDef").new()
        self.listDatas.hero_infos[i]:SetData(heros[i])
        local hid = self.listDatas.hero_infos[i].champ_id
        if open_heros[hid] then
            self.listDatas.hero_infos[i].open = open_heros[hid]
        elseif lock_heros[hid] then
            self.listDatas.hero_infos[i].lock_lv = lock_heros[hid]
        end
    end
end

function FinalGodGeneralsData:GetListDatas( )
    return self.listDatas
end

function FinalGodGeneralsData:GetDataByIdx( idx )
    return self.listDatas.hero_infos[idx]
end

function FinalGodGeneralsData:GetDataById( id )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.chariotId == id then
            break
        end
    end
    return data
end

function FinalGodGeneralsData:CheckListDatas( qid )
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

function FinalGodGeneralsData:RequestTaskInfo( net_id )
    local qid = requestInfos.getTaskInfo.params.questionId
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetTaskInfo(recv_data.data,qid)
        else
            self.taskInfo = nil
            print(recv_data.data.msg)
        end
        FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.recruit_data = nil
    checkRequestParams(requestInfos.getTaskInfo)
    local ret = Network.Send_A_2(requestInfos.getTaskInfo.sign,requestInfos.getTaskInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FinalGodGeneralsData:SetTaskInfo( info,id )
    self.taskInfo = info
end

function FinalGodGeneralsData:GetTaskInfo(  )
     return self.taskInfo
 end 

function FinalGodGeneralsData:AccecptTask( net_id )
    local id = nil
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetAnswerResluts(recv_data.data)
        else
            print(recv_data.data.msg)
        end
        FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.a_type = requestInfos.acceptTask.params.type
    self.succ = false
    local ret = Network.Send_A_2(requestInfos.acceptTask.sign,requestInfos.acceptTask.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FinalGodGeneralsData:SetAnswerResluts( datas )
    self.succ = true
end

function FinalGodGeneralsData:IsAnswerSucc( )
    return self.succ
end

--筛选最后两个
function FinalGodGeneralsData:CheckAnswers(  )
    if #self.listDatas.answers > 2 then
        local temp = {}
        for i=#self.listDatas.answers - 1,#self.listDatas.answers do
            temp[i - #self.listDatas.answers + 2] = self.listDatas.answers[i]
        end
        self.listDatas.answers = temp
    end
end

function FinalGodGeneralsData:RequestExChangeGenerals( net_id )
    local type = requestInfos.toExchangeGenerals.params.type
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetRewards(recv_data.data.itemList,type)
        else
            print(recv_data.data.msg)
        end
        FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.reward = nil
    local ret = Network.Send_A_2(requestInfos.toExchangeGenerals.sign,requestInfos.toExchangeGenerals.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FinalGodGeneralsData:SetRewards( rwd, type )
    self.reward = rwd
end

function FinalGodGeneralsData:GetReward(  )
    return self.reward
end

function FinalGodGeneralsData:RequestStartTask( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.start = true
        else
            print(recv_data.data.msg)
        end
        FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.start = false
    local ret = Network.Send_A_2(requestInfos.doHeroTask.sign,requestInfos.doHeroTask.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FinalGodGeneralsData:IsStart(  )
    return self.start
end

function FinalGodGeneralsData:RequestCanInheritGenerals( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local datas = recv_data.data
            self.heros = {}
            for i=1,#datas do
                self.heros[i] = (require "src.app.drawCard.data.HeroDef").new()
                self.heros[i]:SetData(datas[i])
            end
        else
            print(recv_data.data.msg)
        end
        FinalGodGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.heros = nil
    local ret = Network.Send_A_2(requestInfos.getCanInheritGenerals.sign,requestInfos.getCanInheritGenerals.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FinalGodGeneralsData:getCanInheritGenerals( )
    return self.heros
end

return FinalGodGeneralsData
