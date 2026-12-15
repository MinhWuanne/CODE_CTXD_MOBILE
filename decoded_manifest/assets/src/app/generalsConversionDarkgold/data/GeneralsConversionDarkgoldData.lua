local requestInfos = {}
local requests = {}
requests[1] = {}
requests[1].getAllRedHeros = {sign = "hero@getAllRedHeroes",params = nil}
requests[1].getEnterList = {sign = "hero@getOrangeCanEvolveHero",params = nil}
requests[1].getTaskInfo = {sign = "hero@getExchangeRedHeroInfo",params = {heroId = 0}}
requests[1].getRedGenerals = {sign = "hero@orangeToRedHero",params = {oldHeroId = 0,newHeroId = 0}}
requests[1].doHeroTask = {sign = "hero@doHeroTask ",params = {heroId = 0}}
requests[1].getCanExchangeHero = {sign = "hero@getCanEvolveHero",params = {champId = 0}}

requests[2] = {}
requests[2].getAllRedHeros = {sign = "hero@getAllGoldenlHeroes",params = nil}
requests[2].getEnterList = {sign = "hero@getRedCanEvolveHero",params = nil}
requests[2].getTaskInfo = {sign = "hero@getExchangeGoldenHeroInfo",params = {heroId = 0}}
requests[2].getRedGenerals = {sign = "hero@redToGoldenHero",params = {oldHeroId = 0,newHeroId = 0}}
requests[2].doHeroTask = {sign = "hero@doGoldenHeroTask ",params = {heroId = 0}}
requests[2].getCanExchangeHero = {sign = "hero@getCanEvolveHero",params = {champId = 0}}

requests[6] = {}
requests[6].getAllRedHeros = {sign = "hero@getAllPlatinumHeroes",params = nil}
requests[6].getEnterList = {sign = "hero@getAllPlatinumHeroes",params = nil}
requests[6].getTaskInfo = {sign = "hero@getInheritInfo",params = {heroId = 0}}
requests[6].getRedGenerals = {sign = "hero@inheritHero",params = {oldHeroId = 0,newHeroId = 0}}
requests[6].doHeroTask = {sign = "hero@doGoldenHeroTask ",params = {heroId = 0}}
requests[6].getCanExchangeHero = {sign = "hero@getCanExchangePlatinumHero",params = {champId = 0}}

--requests[7] = {}
--requests[7].getAllRedHeros = {sign = "hero@getAllGoldenlHeroes",params = nil}
--requests[7].getEnterList = {sign = "hero@getRedCanEvolveHero",params = nil}
--requests[7].getTaskInfo = {sign = "hero@getExchangeGoldenHeroInfo",params = {heroId = 0}}
--requests[7].getRedGenerals = {sign = "hero@redToGoldenHero",params = {oldHeroId = 0,newHeroId = 0}}
--requests[7].doHeroTask = {sign = "hero@doGoldenHeroTask ",params = {heroId = 0}}
--requests[7].getCanExchangeHero = {sign = "hero@getCanEvolveHero",params = {champId = 0}}
requests[7] = {}
requests[7].getAllRedHeros = {sign = "hero@getAllGoldenlHeroes",params = nil}
requests[7].getEnterList = {sign = "hero@getGoldCanEvolveHero",params = nil}
requests[7].getTaskInfo = {sign = "hero@getExchangePlatiHeroInfo",params = {heroId = 0}}
requests[7].getRedGenerals = {sign = "hero@goldToPlatinumHero",params = {oldHeroId = 0,newHeroId = 0}}
requests[7].doHeroTask = {sign = "hero@doPlatinumHeroTask ",params = {heroId = 0}}
requests[7].getCanExchangeHero = {sign = "hero@getCanEvolveHero",params = {champId = 0}}


local function TimeOut( )
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end
--
local checkRequestParams = function ( request )
    --print("checkRequestParams")
    if request.params then
        for k,v in pairs(request.params) do
            print(k)
            print(v)
        end
    end
end

local GeneralsConversionDarkgoldData = class("GeneralsConversionDarkgoldData")

function GeneralsConversionDarkgoldData:SetRequestParams( params )

    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end

end

function GeneralsConversionDarkgoldData:ctor( type )
    --print( "GeneralsConversionDarkgoldData::ctor( type )----------------------" )
    --print( type )
    
    self.listDatas = nil
    self.lists = {}
    requestInfos = requests[type]
end

function GeneralsConversionDarkgoldData:LoadListDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetListDatas(data)
            -- self:RequestAllRedHeros(net_id)
        else
            self.listDatas = nil
            --print(recv_data.data.msg)
        end
        GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getEnterList)
    local ret = Network.Send_A_2(requestInfos.getEnterList.sign,requestInfos.getEnterList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsConversionDarkgoldData:SetListDatas( datas )
    self.listDatas = {currRedNum = 0,canHaveGoldenNum = 0,playerGoldenHeroStoreLv = 1}
    self.listDatas.goldenHeroStoreInfoList = {}
    local heros = {}
    if not datas.redHeros or #datas.redHeros < 1 then
        GeneralsConversionDarkgoldMgr.Quit()
        return
    end

    for i=1,#datas.redHeros do
        self.listDatas.goldenHeroStoreInfoList[i] = {}
        self.listDatas.goldenHeroStoreInfoList[i].goldenHeroStoreLv = datas.redHeros[i].redHeroStoreLv or 0
        self.listDatas.goldenHeroStoreInfoList[i].playerLvNeed = datas.redHeros[i].playerLvNeed or 0
        self.listDatas.goldenHeroStoreInfoList[i].goldenHeroId = datas.redHeros[i].redHeroId  or datas.redHeros[i].champId
        self.listDatas.goldenHeroStoreInfoList[i].nextLvGoldenHeroNum = datas.redHeros[i].nextLvRedHeroNum
        heros[i] =  datas.redHeros[i].hero or datas.redHeros[i]
    end
    self.listDatas.playerLvLimit = {playerLv = 0,canHaveNum = 0}
    self:AddHeroDetails(heros)
end

function GeneralsConversionDarkgoldData:RequestAllRedHeros( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:AddHeroDetails(data)
        else
            self.listDatas = nil
        end
        GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getAllRedHeros)
    local ret = Network.Send_A_2(requestInfos.getAllRedHeros.sign,requestInfos.getAllRedHeros.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsConversionDarkgoldData:AddHeroDetails( heros )
     --print("GeneralsConversionDarkgoldData:AddHeroDetails1")
    --print( heros )
    
    local cur = self.listDatas.playerGoldenHeroStoreLv or 1
    local open_heros = {}
    local lock_heros = {}
    for i=1,#self.listDatas.goldenHeroStoreInfoList do
        local info = self.listDatas.goldenHeroStoreInfoList[i]
        if info.goldenHeroStoreLv <= cur then
            open_heros[info.goldenHeroId] = info.goldenHeroStoreLv
        else
            lock_heros[info.goldenHeroId] = info.goldenHeroStoreLv
        end
    end
    --print(open_heros)
    --print(lock_heros)
    self.listDatas.hero_infos = {}
    for i=1,#heros do
        self.listDatas.hero_infos[i] = (require "src.app.drawCard.data.HeroDef").new()
        self.listDatas.hero_infos[i]:SetData(heros[i])
        local hid = self.listDatas.hero_infos[i].champ_id
        if open_heros[hid] then
            self.listDatas.hero_infos[i].open = true
        elseif lock_heros[hid] then
            self.listDatas.hero_infos[i].lock_lv = lock_heros[hid]
        end
    end
end

function GeneralsConversionDarkgoldData:GetListDatas( )
    return self.listDatas
end

function GeneralsConversionDarkgoldData:GetDataByIdx( idx )
    return self.listDatas.hero_infos[idx]
end

function GeneralsConversionDarkgoldData:GetDataById( id )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.chariotId == id then
            break
        end
    end
    return data
end

function GeneralsConversionDarkgoldData:CheckListDatas( qid )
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

function GeneralsConversionDarkgoldData:RequestTaskInfo( net_id )
    local qid = requestInfos.getTaskInfo.params.questionId
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetTaskInfo(recv_data.data,qid)
        else
            self.taskInfo = nil
            print(recv_data.data.msg)
        end
        GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
    end
    self.recruit_data = nil
    checkRequestParams(requestInfos.getTaskInfo)
    local ret = Network.Send_A_2(requestInfos.getTaskInfo.sign,requestInfos.getTaskInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsConversionDarkgoldData:SetTaskInfo( info,id )
    self.taskInfo = info
end

function GeneralsConversionDarkgoldData:GetTaskInfo(  )
     return self.taskInfo
 end 

function GeneralsConversionDarkgoldData:AccecptTask( net_id )
    local id = nil
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetAnswerResluts(recv_data.data)
        else
            --print(recv_data.data.msg)
        end
        GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
    end
    self.a_type = requestInfos.acceptTask.params.type
    self.succ = false
    local ret = Network.Send_A_2(requestInfos.acceptTask.sign,requestInfos.acceptTask.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsConversionDarkgoldData:SetAnswerResluts( datas )
    self.succ = true
end

function GeneralsConversionDarkgoldData:IsAnswerSucc( )
    return self.succ
end

--筛选最后两个
function GeneralsConversionDarkgoldData:CheckAnswers(  )
    if #self.listDatas.answers > 2 then
        local temp = {}
        for i=#self.listDatas.answers - 1,#self.listDatas.answers do
            temp[i - #self.listDatas.answers + 2] = self.listDatas.answers[i]
        end
        self.listDatas.answers = temp
    end
end

function GeneralsConversionDarkgoldData:RequestGetRedGenerals( net_id )
    local type = requestInfos.getRedGenerals.params.type
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetRewards(recv_data.data.itemList,type)
        else
            print(recv_data.data.msg)
        end
        GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
    end
    self.reward = nil
    local ret = Network.Send_A_2(requestInfos.getRedGenerals.sign,requestInfos.getRedGenerals.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsConversionDarkgoldData:SetRewards( rwd, type )
    self.reward = rwd
end

function GeneralsConversionDarkgoldData:GetReward(  )
    return self.reward
end

function GeneralsConversionDarkgoldData:RequestStartTask( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self.start = true
        else
            print(recv_data.data.msg)
        end
        GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
    end
    self.start = false
    local ret = Network.Send_A_2(requestInfos.doHeroTask.sign,requestInfos.doHeroTask.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsConversionDarkgoldData:IsStart(  )
    return self.start
end

function GeneralsConversionDarkgoldData:RequestExchangeHeros( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local datas = #recv_data.data > 0 and recv_data.data or {recv_data.data}
            --print(datas)
            self.heros = {}
            for i=1,#datas do
                self.heros[i] = (require "src.app.drawCard.data.HeroDef").new()
                self.heros[i]:SetData(datas[i])
            end
        else
            --print(recv_data.data.msg)
        end
        GeneralsConversionDarkgoldMgr.NetWorkDidEnd( net_id )
    end
    self.heros = nil
    requestInfos.getCanExchangeHero.params.champId = requestInfos.getTaskInfo.params.heroId
    
    local ret = Network.Send_A_2(requestInfos.getCanExchangeHero.sign,requestInfos.getCanExchangeHero.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function GeneralsConversionDarkgoldData:GetExchangeHeros( )
    return self.heros
end

return GeneralsConversionDarkgoldData
