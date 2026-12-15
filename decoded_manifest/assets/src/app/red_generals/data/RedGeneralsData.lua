local requestInfos = {}
requestInfos.getAllRedHeros = {sign = "hero@getAllRedHeroes",params = nil}
requestInfos.getEnterList = {sign = "hero@getRedHeroStoreInfo",params = nil}
requestInfos.getTaskInfo = {sign = "hero@getExchangeRedHeroInfo",params = {heroId = 0}}
requestInfos.acceptTask = {sign = "answerQuestion",params = {heroId = 0}}
requestInfos.getRedGenerals = {sign = "hero@exchangeRedHero",params = {oldHeroId = 0,newHeroId = 0}}
requestInfos.doHeroTask = {sign = "hero@doHeroTask ",params = {heroId = 0}}
requestInfos.getCanExchangeHero = {sign = "hero@getCanExchangeHero ",params = nil}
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

local RedGeneralsData = class("RedGeneralsData")

function RedGeneralsData:SetRequestParams( params )

    if type(params) == "table" then

        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end

end

function RedGeneralsData:ctor(  )
    self.listDatas = nil
    self.lists = {}
end

function RedGeneralsData:LoadListDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetListDatas(data)
            self:RequestAllRedHeros(net_id)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
            RedGeneralsMgr.NetWorkDidEnd( net_id )
        end
    end

    checkRequestParams(requestInfos.getEnterList)
    local ret = Network.Send_A_2(requestInfos.getEnterList.sign,requestInfos.getEnterList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function RedGeneralsData:SetListDatas( datas )
    self.listDatas = datas
end

function RedGeneralsData:RequestAllRedHeros( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:AddHeroDetails(data)
        else
            self.listDatas = nil
        end
        RedGeneralsMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getAllRedHeros)
    local ret = Network.Send_A_2(requestInfos.getAllRedHeros.sign,requestInfos.getAllRedHeros.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function RedGeneralsData:AddHeroDetails( heros )
     print("AddHeroDetails1")
    local cur = self.listDatas.playerRedHeroStoreLv
    local open_heros = {}
    local lock_heros = {}
    for i=1,#self.listDatas.redHeroStoreInfoList do
        local info = self.listDatas.redHeroStoreInfoList[i]
        print(info)
        if info.redHeroStoreLv <= cur then
            open_heros[info.redHeroId] = info.redHeroStoreLv
        else
            lock_heros[info.redHeroId] = info.redHeroStoreLv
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

function RedGeneralsData:GetListDatas( )
    return self.listDatas
end

function RedGeneralsData:GetDataByIdx( idx )
    return self.listDatas.hero_infos[idx]
end

function RedGeneralsData:GetDataById( id )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.chariotId == id then
            break
        end
    end
    return data
end

function RedGeneralsData:CheckListDatas( qid )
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

function RedGeneralsData:RequestTaskInfo( net_id )
    local qid = requestInfos.getTaskInfo.params.questionId
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetTaskInfo(recv_data.data,qid)
        else
            self.taskInfo = nil
            print(recv_data.data.msg)
        end
        RedGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.recruit_data = nil
    checkRequestParams(requestInfos.getTaskInfo)
    local ret = Network.Send_A_2(requestInfos.getTaskInfo.sign,requestInfos.getTaskInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function RedGeneralsData:SetTaskInfo( info,id )
    self.taskInfo = info
end

function RedGeneralsData:GetTaskInfo(  )
     return self.taskInfo
 end 

function RedGeneralsData:AccecptTask( net_id )
    local id = nil
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetAnswerResluts(recv_data.data)
        else
            print(recv_data.data.msg)
        end
        RedGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.a_type = requestInfos.acceptTask.params.type
    self.succ = false
    local ret = Network.Send_A_2(requestInfos.acceptTask.sign,requestInfos.acceptTask.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function RedGeneralsData:SetAnswerResluts( datas )
    self.succ = true
end

function RedGeneralsData:IsAnswerSucc( )
    return self.succ
end

--筛选最后两个
function RedGeneralsData:CheckAnswers(  )
    if #self.listDatas.answers > 2 then
        local temp = {}
        for i=#self.listDatas.answers - 1,#self.listDatas.answers do
            temp[i - #self.listDatas.answers + 2] = self.listDatas.answers[i]
        end
        self.listDatas.answers = temp
    end
end

function RedGeneralsData:RequestGetRedGenerals( net_id )
    local type = requestInfos.getRedGenerals.params.type
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetRewards(recv_data.data.itemList,type)
        else
            print(recv_data.data.msg)
        end
        RedGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.reward = nil
    local ret = Network.Send_A_2(requestInfos.getRedGenerals.sign,requestInfos.getRedGenerals.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function RedGeneralsData:SetRewards( rwd, type )
    self.reward = rwd
end

function RedGeneralsData:GetReward(  )
    return self.reward
end

function RedGeneralsData:RequestStartTask( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.start = true
        else
            print(recv_data.data.msg)
        end
        RedGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.start = false
    local ret = Network.Send_A_2(requestInfos.doHeroTask.sign,requestInfos.doHeroTask.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function RedGeneralsData:IsStart(  )
    return self.start
end

function RedGeneralsData:RequestExchangeHeros( net_id )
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
        RedGeneralsMgr.NetWorkDidEnd( net_id )
    end
    self.heros = nil
    local ret = Network.Send_A_2(requestInfos.getCanExchangeHero.sign,requestInfos.getCanExchangeHero.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function RedGeneralsData:GetExchangeHeros( )
    return self.heros
end

return RedGeneralsData
