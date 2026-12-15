local requestInfos = {}
requestInfos.getBarrageList = {sign = "cross@barrage@getBarrageList",params = {type = -1}}
requestInfos.sendBarrage = {sign = "cross@barrage@sendBarrage",params = {type = -1,contend = ""}}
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

local CrossShotData = class("CrossShotData")

function CrossShotData:SetRequestParams( params )

    if type(params) == "table" then
        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
        print("+++++++++++++++++++++++++++++++++")
        print(params)
        print(target)
    end

end

function CrossShotData:ctor(  )
    self.listDatas = nil
    self.lists = {}
end

function CrossShotData:Over( )
    -- body
end

function CrossShotData:Clear(  )


end

function CrossShotData:LoadMsgList( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetMsgList(data.barrages)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
            
        end
        CrossShot.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getBarrageList)
    local ret = Network.Send_A_2(requestInfos.getBarrageList.sign,requestInfos.getBarrageList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end
--[[
    barrages+1+forceId [3]
              | +pic [http://q.qlogo.cn/qqapp/101363719/787D15D76E6EB9ABA671AB208377379F/100]
              | +contend [哈哈哈哈哈 好*啊！！]
              | +id [85]
              | +type [1]
              | +time [1504001579880]
              | +serverName [o8888]
              | +playerName [巩英资]
              +2+forceId [3]
              | +pic [http://q.qlogo.cn/qqapp/101363719/787D15D76E6EB9ABA671AB208377379F/100]
              | +contend [哈哈哈哈哈 好~啊！！]
              | +id [86]
              | +type [1]
              | +time [1504001580008]
              | +serverName [o8888]
              | +playerName [巩英资]
              +3+forceId [3]
              | +pic [http://q.qlogo.cn/qqapp/101363719/787D15D76E6EB9ABA671AB208377379F/100]
]]
function CrossShotData:SetMsgList( datas )
    self.listDatas = {}
    for i=1,#datas do
        local temp = datas[i]
        local data = {}
        data.name = temp.serverName.."-"..temp.playerName
        data.content = temp.contend
        self.listDatas[#self.listDatas + 1] = data
    end
end

function CrossShotData:GetMsgList( )
    return self.listDatas
end

function CrossShotData:SendShotMsg( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.new_msg = true
            self:AddShotMsg(data)
        else
            self.listDatas = nil
        end
        CrossShot.NetWorkDidEnd( net_id )
    end
    self.new_msg = false
    checkRequestParams(requestInfos.sendBarrage)
    local ret = Network.Send_A_2(requestInfos.sendBarrage.sign,requestInfos.sendBarrage.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function CrossShotData:AddShotMsg( msg )
    self.listDatas[#self.listDatas + 1] = msg
end

function CrossShotData:GetNewMsg( )
    return self.new_msg
end

function CrossShotData:GetDataByIdx( idx )
    return self.listDatas.hero_infos[idx]
end

function CrossShotData:GetDataById( id )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.chariotId == id then
            break
        end
    end
    return data
end

function CrossShotData:CheckListDatas( qid )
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

function CrossShotData:RequestTaskInfo( net_id )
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

function CrossShotData:SetTaskInfo( info,id )
    self.taskInfo = info
end

function CrossShotData:GetTaskInfo(  )
     return self.taskInfo
 end 

function CrossShotData:AccecptTask( net_id )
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

function CrossShotData:SetAnswerResluts( datas )
    self.succ = true
end

function CrossShotData:IsAnswerSucc( )
    return self.succ
end

--筛选最后两个
function CrossShotData:CheckAnswers(  )
    if #self.listDatas.answers > 2 then
        local temp = {}
        for i=#self.listDatas.answers - 1,#self.listDatas.answers do
            temp[i - #self.listDatas.answers + 2] = self.listDatas.answers[i]
        end
        self.listDatas.answers = temp
    end
end

function CrossShotData:RequestGetRedGenerals( net_id )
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

function CrossShotData:SetRewards( rwd, type )
    self.reward = rwd
end

function CrossShotData:GetReward(  )
    return self.reward
end

function CrossShotData:RequestStartTask( net_id )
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

function CrossShotData:IsStart(  )
    return self.start
end

function CrossShotData:RequestExchangeHeros( net_id )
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

function CrossShotData:GetExchangeHeros( )
    return self.heros
end

return CrossShotData
