local requestInfos = {}
requestInfos.getHonorInfo = {sign = "getHonorInfo",params = nil}
--getHonorDailyQuestInfo
requestInfos.getHonorDailyQuestInfo = {sign = "task@getList",params = {type = 10}}
requestInfos.refreshHonorDailyQuest = {sign = "refreshHonorDailyQuest",params = nil}

requestInfos.acceptHonorDailyQuest = {sign = "acceptHonorDailyQuest",params = {col = 1}}
requestInfos.cancelHonorDailyQuest = {sign = "cancelHonorDailyQuest",params = {col = 1}}
requestInfos.finishHonorDailyQuest = {sign = "finishHonorDailyQuest",params = {col = 1}}

requestInfos.getHonorBasicQuestInfo = {sign = "getHonorBasicQuestInfo",params = nil}
requestInfos.finishHonorBasicQuest = {sign = "finishHonorBasicQuest",params = {col = 1}}--完成军功任务(单个)
requestInfos.finishBasicToIncompleteLv = {sign = "finishBasicToIncompleteLv",params = {col = 1}}--完成军功任务(一次性)

requestInfos.getHonorChestInfo = {sign = "getHonorChestInfo",params = nil}
requestInfos.openHonorChest = {sign = "openHonorChest",params = {chestType = 1,times = 1}}
requestInfos.openVipHonorChest = {sign = "openVipHonorChest",params = {chestType = 2}}
--finishBasicToIncompleteLv
requestInfos.getPlayerHonorSectionChest = {sign = "getPlayerHonorSectionChest",params = {id = 0}}
requestInfos.previewBox = {sign = "honor@previewBox",params = {id = 0}}
local checkRequestParams = function ( request )
    -- print("checkRequestParams")
    if request.params then
        for k,v in pairs(request.params) do
            -- print(k)
            -- print(v)
        end
    end
end

local function TimeOut( )
    FeatMgr.NetworkDidFinish()
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local FeatData = class("FeatData")

function FeatData:SetRequestParams( params )

    if type(params) == "table" then

        local target = requestInfos[params.name]
        params.name = nil
        local param = target.params
        for k,v in pairs(params) do
            param[k] = v
        end

    end

end

function FeatData:ctor(  )
    self.mQuestData = {}
    self.mDailyData = {}
    self.chestDatas = {}
end

function FeatData:ClearViewDatas( )
    self.honorInfos = nil
    Utils.DebugLog("Feat","FeatData:ClearViewDatas")
end

function FeatData:LoadHonorInfo()
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:SetHonorInfo(data)
        else
            self.honorInfos = nil
            -- Utils.DebugLog("Feat",recv_data.data.msg)
        end
        FeatMgr.NetworkDidFinish()
    end

    checkRequestParams(requestInfos.getHonorInfo)
    local ret = Network.Send_A_2(requestInfos.getHonorInfo.sign,requestInfos.getHonorInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end

end

function FeatData:SetHonorInfo( datas )
    self.honorInfos = datas
    if self.mDailyData[1] then
        Utils.DebugLog("Feat","使用本地缓存")
        self:SetDailyInfo()
        return
    end
end

function FeatData:GetHonorInfo( )
    return self.honorInfos
end

function FeatData:GetHonorInfoByIndex( index )
    local data = nil

    if self.honorInfos then
        data = self.honorInfos.dailyQuestInfo.questList[index]
    end

    return data
end

function FeatData:GetQuestIdByIdx( idx )
    self.questIdx = idx
    return self.honorInfos.dailyQuestInfo.questList[idx].taskVid
end

function FeatData:GetQuestIdx(  )
    return self.questIdx
end

function FeatData:LoadDailyInfo( forceClear )
    Utils.DebugLog("Feat","FeatMgr.LoadDailyInfo --  ")
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetDailyInfo -- ")
            self:SetDailyInfo(recv_data.data)
        else
            self.honorInfos = nil
            MessageBox.ShowMsg(recv_data.data.msg)
        end
        FeatMgr.NetworkDidFinish()
    end

    if not forceClear and self.mDailyData[1] then
        Utils.DebugLog("Feat","使用本地缓存")
        self:SetDailyInfo()
        FeatMgr.NetworkDidFinish()
        return
    end

    local ret = Network.Send_A_2(requestInfos.getHonorBasicQuestInfo.sign,requestInfos.getHonorBasicQuestInfo.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FeatData:SetDailyInfo( info )
    Utils.DebugLog("Feat","SetDailyInfo",info)
    if info then
        for i=1,3 do
            local quest = info.basicQuestInfo.questList[i]
            self.mDailyData[quest.taskVid] = quest
            quest.requestList[1].last_num = info.basicQuestInfo.preNeedNumArray[i][1] or 0 --设置前一个任务的目标值
            Utils.DebugLog("Feat","last_num",info.basicQuestInfo.preNeedNumArray[i][1])
        end
    end

    if self.honorInfos then
         self.honorInfos.dailyQuestInfo = {questList={self.mDailyData[1],self.mDailyData[2],self.mDailyData[3]}}
    end
end

function FeatData:LoadQuestInfo(  )
    -- Utils.DebugLog("Feat","FeatMgr.GetQuestInfo --  ")
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
            Utils.DebugLog("Feat","OnRecvGetQuestInfo -- ")
        if UserDefine.MsgRecvOK == recv_data.state then
            self:SetQuestInfo(recv_data.data)
        else
            self.honorInfos = nil
            MessageBox.ShowMsg(recv_data.data.msg)
        end
        FeatMgr.NetworkDidFinish()
    end
    local net_msg = {}
    local seq = Network.Send_B(requestInfos.getHonorDailyQuestInfo.sign, requestInfos.getHonorDailyQuestInfo.params, recv)

    if Network.NET_SEQ_NULL == seq then
        MessageBox.ShowMsg("服务器异常", "")
    end
end

function FeatData:SetQuestInfo( info )
    for i=1,#info.tasks do
        local quest = info.tasks[i]
        self.mQuestData[quest.taskVid] = quest
    end

    if self.honorInfos then
        self.honorInfos.dailyQuestInfo = info.tasks
    end
    --初始化任务数据
    for _, task in ipairs(info) do
        MissionMgr.TaskInfo[tostring(task.taskType).."_"..tostring(task.taskVid)] = task
    end
end

function FeatData:FinishQuestSuccessed( rewardList )
    self.isFinish = true
    self.rewardList = rewardList
end

function FeatData:ResetFinish( )
    self.isFinish = false
    self.rewardList = nil
end

function FeatData:FinishDaily( )
    -- Utils.DebugLog("Feat","FeatMgr.FinishDaily --  ")
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvFinishQuest -- ")
            self:FinishQuestSuccessed(recv_data.data.rewardList)
        else
            self:ResetFinish()
        end
        FeatMgr.NetworkDidFinish()
    end
    -- local net_msg = {}
    -- net_msg.col = id
    local seq = Network.Send_B(requestInfos.finishHonorBasicQuest.sign, requestInfos.finishHonorBasicQuest.params, recv)
    if Network.NET_SEQ_NULL == seq then
        MessageBox.ShowMsg("服务器异常", "")
    end
end

function FeatData:FinishAllDaily( )
    -- Utils.DebugLog("Feat","FeatMgr.FinishQuest --  ")
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvFinishQuest -- ")
            self:FinishQuestSuccessed()
        else
            self:ResetFinish()
        end
        FeatMgr.NetworkDidFinish()
    end
    -- local net_msg = {}
    -- net_msg.col = id
    local seq = Network.Send_B(requestInfos.finishBasicToIncompleteLv.sign, requestInfos.finishBasicToIncompleteLv.params, recv)
    if Network.NET_SEQ_NULL == seq then
        MessageBox.ShowMsg("服务器异常", "")
    end
end

--功勋宝箱
function FeatData:LoadFeatChestInfo(  )
    -- Utils.DebugLog("Feat","FeatMgr.GetFeatChestInfo --  ")
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvGetFeatChestInfo -- ")
            self:SetFeatChestInfo(recv_data.data)
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
        FeatMgr.NetworkDidFinish()
    end
    -- local net_msg = {}
    local seq = Network.Send_B(requestInfos.getHonorChestInfo.sign, requestInfos.getHonorChestInfo.params, recv)
    if Network.NET_SEQ_NULL == seq then
        MessageBox.ShowMsg("服务器异常", "")
    end
end

function FeatData:SetFeatChestInfo( info )
    self.mChestInfoData = info
end

function FeatData:OpenJungongChest(  )
    -- Utils.DebugLog("Feat","FeatMgr.OpenJungongChest --  ")
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvOpenJungongChest -- ")
            self:SetChestRewardDatas(recv_data.data)
        else
            self.chestRewardDatas = nil
            MessageBox.ShowMsg(recv_data.data.msg)
        end
        FeatMgr.NetworkDidFinish()
    end
    -- local net_msg = {}
    -- net_msg.chestType = type
    checkRequestParams(requestInfos.openHonorChest)
    local seq = Network.Send_A(requestInfos.openHonorChest.sign, requestInfos.openHonorChest.params, recv)
    if Network.NET_SEQ_NULL == seq then
        MessageBox.ShowMsg("服务器异常", "")
    end
end

function FeatData:SetChestRewardDatas( datas )
    self.chestRewardDatas = {}
    self.chestRewardDatas.chestNum = datas.chestNum
    self.chestRewardDatas.rewards = {}
    --分解
    local data = nil
    local dirent = {}
    local hero_datas = nil
    for i=1,#datas.rewardList do
        data = datas.rewardList[i]
        for j=1,#data do
            local reward = data[j]
            local idx = #self.chestRewardDatas.rewards + 1
            local info = reward--UIicon.SacrificeRwdData(reward)

            if reward.heroInfo then
                info.pic = reward.heroInfo.pic
                if not hero_datas then
                    hero_datas = Config.GetDataWithId("hero", "champ_id")
                end
                info.quality = tonumber(hero_datas[tostring(reward.heroInfo.champId)].aptitude)
            end

            local key = info.type..","..info.itemId
            local dir = dirent[key]
            dir = nil
            --整合
            if dir then
                idx = dir
                local ele = self.chestRewardDatas.rewards[idx]
                ele.num = ele.num + info.num
            else
                dirent[key] = idx
                self.chestRewardDatas.rewards[idx] = info
            end
        end
    end
    Utils.DebugLog("Feat",self.chestRewardDatas)
end

function FeatData:GetChest( )
    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            -- Utils.DebugLog("Feat","OnRecvOpenVipChest -- ")
            self:FinishQuestSuccessed()
        else
            self:ResetFinish()
            MessageBox.ShowMsg(recv_data.data.msg)
        end
        FeatMgr.NetworkDidFinish()
    end
    -- local net_msg = {}
    -- net_msg.chestType = type
    local seq = Network.Send_B(requestInfos.getPlayerHonorSectionChest.sign, requestInfos.getPlayerHonorSectionChest.params, recv)
    if Network.NET_SEQ_NULL == seq then
        MessageBox.ShowMsg("服务器异常", "")
    end
end

function FeatData:GetChestRewards( chestId,cb )
    local data = self.chestDatas[chestId]
    if data then
        cb(data)
    else
        local requestData = {name = "previewBox",id = chestId }
        self:SetRequestParams(requestData)
        FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = function ( ... )
            data = self.chestDatas[chestId]
            cb(data)
        end
        self:LoadChestReward()
    end
end

function FeatData:LoadChestReward( )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self:AddChestRewardData(data)
        else
            -- Utils.DebugLog("Feat",recv_data.data.msg)
        end
        FeatMgr.NetworkDidFinish()
    end

    checkRequestParams(requestInfos.getHonorInfo)
    local ret = Network.Send_A_2(requestInfos.previewBox.sign,requestInfos.previewBox.params,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

function FeatData:AddChestRewardData( datas )
    local infos = {}
    local data = nil
    for i=1,#datas do
        data = datas[i]
        infos[i] = UIicon.SacrificeRwdData(data)
    end

    self.chestDatas[requestInfos.previewBox.params.id] = infos
end

return FeatData