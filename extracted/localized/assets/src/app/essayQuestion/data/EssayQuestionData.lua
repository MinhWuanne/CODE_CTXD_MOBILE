local requestInfos = {}
requestInfos.getList = {sign = "initDailyQuiz",params = nil}
requestInfos.nextQuestion = {sign = "nextQuestion",params = {questionId = 0}}
requestInfos.answerQuestion = {sign = "answerQuestion",params = {questionId = 0,content = "",type = 0,voiceId = "",voiceLength = ""}}
requestInfos.getReward = {sign = "getReward",params = {type = 0}}
local function TimeOut( )
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local checkRequestParams = function ( request )
    print("checkRequestParams")
    if request.params then
        for k,v in pairs(request.params) do
            print(k)
            print(v)
        end
    end
end

local EssayQuestionData = class("EssayQuestionData")

function EssayQuestionData:SetRequestParams( params )

    if type(params) == "table" then

        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end
    end

end

function EssayQuestionData:ctor(  )
    self.listDatas = nil
    self.lists = {}
end

function EssayQuestionData:LoadListDatas( net_id )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetListDatas(data)
        else
            self.listDatas = nil
            print(recv_data.data.msg)
        end
        EssayQuestionMgr.NetWorkDidEnd( net_id )
    end

    checkRequestParams(requestInfos.getList)
    local ret = Network.Send_A_2(requestInfos.getList.sign,requestInfos.getList.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function EssayQuestionData:SetListDatas( datas )
    self.listDatas = datas
    self.lists[#self.lists + 1] = self.listDatas
    self:CheckAnswers()
    -- local nextLock = {datas.nextLockedChariot}
    -- for i=1,#nextLock do
    --     local data = nextLock[i]
    --     local type = data.picType
    --     for i=1,#self.listDatas do
    --         local _data = self.listDatas[i]
    --         if type == _data.picType then
    --             _data.lockedLv = data.lockedLv
    --             _data.lock = true
    --             table.remove(self.listDatas,i)
    --             table.insert(self.listDatas,1,_data)
    --             break
    --         end
    --     end
    -- end

end

function EssayQuestionData:GetListDatas( )
    return self.listDatas
end

function EssayQuestionData:GetDataById( id )
    local data = nil
    for i=1,#self.listDatas do
        data = self.listDatas[i]
        if data.chariotId == id then
            break
        end
    end
    return data
end

function EssayQuestionData:CheckListDatas( qid )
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

function EssayQuestionData:RequestNextQuestion( net_id )
    local qid = requestInfos.nextQuestion.params.questionId
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetNextQuestion(recv_data.data,qid)
        else
            print(recv_data.data.msg)
        end
        EssayQuestionMgr.NetWorkDidEnd( net_id )
    end
    self.recruit_data = nil
    checkRequestParams(requestInfos.nextQuestion)
    local ret = Network.Send_A_2(requestInfos.nextQuestion.sign,requestInfos.nextQuestion.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function EssayQuestionData:SetNextQuestion( info,id )
    local next_datas = clone(self.listDatas)
    next_datas.questionId = id + 1
    EssayQuestionMgr.qid = id + 1
    for k,v in pairs(info) do
        next_datas[k] = v
    end
    self.listDatas = next_datas
    self.lists[#self.lists + 1] = self.listDatas
    self:CheckAnswers()
end 

function EssayQuestionData:AnswerQuestion( net_id )
    local id = nil
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetAnswerResluts(recv_data.data)
        else
            print(recv_data.data.msg)
        end
        EssayQuestionMgr.NetWorkDidEnd( net_id )
    end
    self.a_type = requestInfos.answerQuestion.params.type
    self.succ = false
    local ret = Network.Send_A_2(requestInfos.answerQuestion.sign,requestInfos.answerQuestion.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function EssayQuestionData:SetAnswerResluts( datas )
    if datas.status == 1 then
        self.succ = true
        self.listDatas.exRewards = datas.exRewards
        self.listDatas.rewards = datas.rewards
    else
        self.succ = false
    end
    datas.answerContent = datas.content
    self.listDatas.answers[#self.listDatas.answers + 1] = datas
    -- for k,v in pairs(datas) do
    --     self.listDatas[k] = v
    -- end
    self:CheckAnswers()
end

function EssayQuestionData:IsAnswerSucc( )
    return self.succ
end

--筛选最后两个
function EssayQuestionData:CheckAnswers(  )
    if #self.listDatas.answers > 2 then
        local temp = {}
        for i=#self.listDatas.answers - 1,#self.listDatas.answers do
            temp[i - #self.listDatas.answers + 2] = self.listDatas.answers[i]
        end
        self.listDatas.answers = temp
    end
end

function EssayQuestionData:RequestGetReward( net_id )
    local type = requestInfos.getReward.params.type
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetRewards(recv_data.data,type)
        else
            print(recv_data.data.msg)
        end
        EssayQuestionMgr.NetWorkDidEnd( net_id )
    end
    self.reward = nil
    local ret = Network.Send_A_2(requestInfos.getReward.sign,requestInfos.getReward.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function EssayQuestionData:SetRewards( rwd, type )
    self.reward = rwd.rewardList
    if type == 1 then
        self.listDatas.exRewards = self.listDatas.exRewards - 1
    else
        self.listDatas.rewards = self.listDatas.rewards - 1
    end
    self.listDatas.receivedRewards   = rwd.receivedRewards
    self.listDatas.receivedExRewards = rwd.receivedExRewards
end

function EssayQuestionData:GetReward(  )
    return self.reward
end

return EssayQuestionData
