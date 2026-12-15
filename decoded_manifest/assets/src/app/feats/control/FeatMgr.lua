FeatMgr = tableEx("FeatMgr",FeatMgr)

FeatMgr.viewTypes = {None = 0,HonorDaily = 1,HonorBasic = 2}

FeatMgr.State_UI_None   = 0
FeatMgr.State_UI_Feat   = 1
FeatMgr.State_UI_Box    = 2
FeatMgr.Feat_Index_Quest    = 1
FeatMgr.Feat_Index_Daily    = 2
FeatMgr.Feat_Task_Type_Quest    = 10
FeatMgr.Feat_Task_Type_Daily    = 1
FeatMgr.DailyTypes = {Beheaded = 1, Kill = 2, Captured = 3}
FeatMgr.inc = 0.1

function FeatMgr.Init()
    FeatMgr.networkOperationQueue = {}
    FeatMgr.dataMgr = require("src.app.feats.control.FeatData").new()
    FeatMgr.view = nil
    Utils.SetLogTagEnable("Feat",false)
    FeatMgr.auto_queue = {}

end

function FeatMgr.Free()
    FeatMgr.networkOperationQueue = nil
    FeatMgr.dataMgr = nil
    FeatMgr.view = nil
    AppUser.RemoveUpdate("FeatMgr")
end

function FeatMgr.Clear( )
    FeatMgr.networkOperationQueue = {}
    FeatMgr.dataMgr = nil
    FeatMgr.view = nil
    FeatMgr.dataMgr = require("src.app.feats.control.FeatData").new()
    FeatMgr.auto_queue = {}
end

function FeatMgr.Start()
    -- Utils.DebugLog("Feat","NEW FeatMgr.Start@@@@@@")
    -- FeatMgr.networkOperationQueue = {}
    FeatMgr.LockAuto()
    FeatMgr.auto = true
    FeatMgr.view_type = FeatMgr.viewTypes.None
    
    --添加推送 
    FeatMgr.mFuncFeatModify = ValueModify.AddEventListen(ValueModify.type.honor, function ( ... )
        FeatMgr.PushCal("honor")
    end)
    FeatMgr.mFuncChestModify = ValueModify.AddEventListen(ValueModify.type.honorChest, function ( ... )
        FeatMgr.PushCal("honorChest")
    end)
    FeatMgr.mFuncExpModify = ValueModify.AddEventListen(ValueModify.type.player_exp, function ( ... )
        FeatMgr.PushCal("exp")
    end)
    -- FeatMgr.view:Start()
    FeatMgr.CheckShow()
    
end

function FeatMgr.CheckShow( )
    FeatMgr.LoadMainInfo(function ( ... )
        local info = FeatMgr.dataMgr:GetHonorInfo()
        if info then
            FeatMgr.view = require("src.app.feats.view.FeatViewNew").new()
            FeatMgr.view:Start()
            UITitle.SetTitle("FeatMgr","feats.layout",2,"title_gongxunbang")
            FeatMgr.LoadDailyInfo()
        else
            PageMgr.CloseMgr()
        end
    end)
end

function FeatMgr.Over()
    Utils.DebugLog("Feat","FeatMgr.Over")
    -- FeatMgr.networkOperationQueue = {}
    --删除推送
    ValueModify.RemoveEventListen(ValueModify.type.honor, FeatMgr.mFuncFeatModify)
    ValueModify.RemoveEventListen(ValueModify.type.honorChest, FeatMgr.mFuncChestModify)
    ValueModify.RemoveEventListen(ValueModify.type.player_exp, FeatMgr.mFuncExpModify)
    -- FeatMgr.view:Destroy()
    if FeatMgr.view then
        FeatMgr.view:Over()
    end
    FeatMgr.dataMgr:ClearViewDatas()
    FeatMgr.view = nil
    FeatMgr.view_type = FeatMgr.viewTypes.None
    table.remove(FeatMgr.networkOperationQueue,1)
    FeatMgr.auto = false
    FeatMgr.UnlockAuto()
end

function FeatMgr.SwitchView( type )

    if FeatMgr.view_type == FeatMgr.viewTypes.None then
        FeatMgr.LoadMainInfo()
    elseif type == FeatMgr.viewTypes.HonorDaily then
        FeatMgr.LoadQuestInfo()
    elseif type == FeatMgr.viewTypes.HonorBasic then
        FeatMgr.LoadDailyInfo()
    else
         return
    end

    FeatMgr.view_type = type
end

function FeatMgr.LoadMainInfo( calback )
    calback = calback or FeatMgr.ShowView
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = calback
    FeatMgr.dataMgr:LoadHonorInfo()
end

--获得每日军功
function FeatMgr.LoadDailyInfo( )
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.ShowView
    FeatMgr.dataMgr:LoadDailyInfo()
end

function FeatMgr.ShowView( overlook )
    local info = FeatMgr.dataMgr:GetHonorInfo()
    -- Utils.DebugLog("Feat",info)
    if info then
        -- FeatMgr.view:RefrshViewByType(FeatMgr.view_type,info)
        FeatMgr.view:Refresh(info,overlook)
        GuideMgr.CheckShow()
    end
end

function FeatMgr.GetHonorInfoByIndex( idx )
    return FeatMgr.dataMgr:GetHonorInfoByIndex(idx)
end

--领取宝箱
function FeatMgr.TryToReceiveChestRewards( idx )
    local info = FeatMgr.dataMgr:GetHonorInfo()
    info = info.honorInfo.honorSection[idx]

    if info.honor > ValueModify.GetValue(ValueModify.type.honor) then
        MessageInfo.ShowMsgError("feat_get_chest_tip1")
        return
    end

    if info.alreadyReceive then
        MessageInfo.ShowMsgError("feat_get_chest_tip2")
        return
    end

    local chest_id = info.id
    -- Utils.DebugLog("Feat",chest_id)
    local requestData = {name = "getPlayerHonorSectionChest",id = chest_id}
    FeatMgr.dataMgr:SetRequestParams(requestData)
    FeatMgr.chest_idx = idx
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.ReceiveChestRewards
    FeatMgr.dataMgr:GetChest()
end

function FeatMgr.ReceiveChestRewards( )
    local isFinish = FeatMgr.dataMgr.isFinish
    if isFinish then
        --显示
        local idx = FeatMgr.chest_idx
        local info = FeatMgr.dataMgr:GetHonorInfo()
        info = info.honorInfo.honorSection[idx]
        info.alreadyReceive = true
        FeatMgr.dataMgr:ResetFinish()
        FeatMgr.view:ShowGetChestBoxEffects(idx)
        -- FeatMgr.dataMgr:LoadDailyInfo()
        -- FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.ShowView
    end
end

--完成军功
function FeatMgr.TryToFinishDaily( idx,otherDatas )
    local taskid = nil 
    local calback = FeatMgr.FinishDaily

    if idx then
        taskid = FeatMgr.dataMgr:GetQuestIdByIdx(idx)
    else
        taskid = otherDatas.id
        calback = function (  )
            local isFinish = FeatMgr.dataMgr.isFinish
            otherDatas.calback(isFinish)
            if isFinish then
                FeatMgr.dataMgr:ResetFinish()
            end
        end
    end
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = calback

    local requestData = {name = "finishHonorBasicQuest",col = taskid}
    FeatMgr.dataMgr:SetRequestParams(requestData)
    FeatMgr.dataMgr:FinishDaily()
end

function FeatMgr.FinishDaily( )
    local isFinish = FeatMgr.dataMgr.isFinish
    if isFinish and FeatMgr.view then
        --显示
        local idx = FeatMgr.dataMgr:GetQuestIdx()
        local state = {completed = true}
        -- Utils.ShowRewards(FeatMgr.dataMgr.rewardList)
        FeatMgr.view:ShowHornorEffects(idx)
        FeatMgr.dataMgr:ResetFinish()
        -- FeatMgr.dataMgr:LoadDailyInfo()
        -- FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.ShowView
    end
end

function FeatMgr.TryToFinishAllDaily( idx,otherDatas )
    local taskid = nil 
    local calback = FeatMgr.FinishDaily

    if idx then
        taskid = FeatMgr.dataMgr:GetQuestIdByIdx(idx)
    else
        taskid = otherDatas.id
        calback = function (  )
            local isFinish = FeatMgr.dataMgr.isFinish
            otherDatas.calback(isFinish)
            if isFinish then
                FeatMgr.dataMgr:ResetFinish()
            end
        end
    end
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = calback

    local requestData = {name = "finishBasicToIncompleteLv",col = taskid}
    FeatMgr.dataMgr:SetRequestParams(requestData)
    FeatMgr.dataMgr:FinishAllDaily()
end

function FeatMgr.FinishAllDaily(  )
    local isFinish = FeatMgr.dataMgr.isFinish
    if isFinish then
        --显示
        local idx = FeatMgr.dataMgr:GetQuestIdByIdx()
        local state = {completed = true}
        FeatMgr.view:ShowMissionItem(nil,idx)
        FeatMgr.dataMgr:ResetFinish()
    end
end

--进入宝箱领取界面
function FeatMgr.TryToEnterBoxView(  )
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.EnterBoxView
    FeatMgr.dataMgr:LoadFeatChestInfo()
end

function FeatMgr.TryToOpenJungongChest( times,type,left )
    if left < times then
         MessageBox.ShowMsg("宝箱不足!")
        return 
    end
    local requestData = {name = "openHonorChest",chestType = type,times = times}
    FeatMgr.dataMgr:SetRequestParams(requestData)
    UpgradeMgr.SetLevelUpState(false)
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.OpenJungongChest
    FeatMgr.dataMgr:OpenJungongChest()
end

function FeatMgr.OpenJungongChest(  )
    local data = FeatMgr.dataMgr.chestRewardDatas
    -- Utils.DebugLog("Feat","OpenJungongChest")
    if data then
        FeatMgr.view:ShowRewards(data)
    else
        self.lock_recive = false
    end
end

function FeatMgr.TryToOpenRandomChest(times, type, left)
    if left < times then
        MessageBox.ShowMsg("宝箱不足!")
        return 
    end
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            FeatMgr.view:PlayOpenEffects(function ( ... )
                PageMgr.OpenView("src.app.feats.view.FeatsReward", Common.Pack(recv_data, type), Common.Pack(nil))
            end)
            
        end
    end

    local function Timeout(evt_data)
        -- 请求超时
    end

    local net_msg = {}
    net_msg["id"] = type
    Network.Send_A("honor@getBoxRewardsPreview", net_msg, Recv, Timeout)
end

function FeatMgr.ShowRandomChest()
    if FeatMgr.view == nil then return end

    local data = FeatMgr.dataMgr.chestRewardDatas
    if data then
        --FeatMgr.view:ResetChestBox( data.chestNum )
        FeatMgr.view:ShowRewards(data,true)
    end
end

function FeatMgr.NetworkDidFinish(  )
    local operate = nil
    if FeatMgr.networkOperationQueue[1] then
        Utils.DebugLog("Feat","功勋网络请求完成")
        operate = FeatMgr.networkOperationQueue[1]
        table.remove(FeatMgr.networkOperationQueue,1)
        operate()
    end
end

function FeatMgr.PushCal( value_name )

    if FeatMgr.view == nil then
        return
    end

    if value_name == "honor" then
        local info = FeatMgr.dataMgr:GetHonorInfo()
        info.honorInfo.honor = ValueModify.GetValue(ValueModify.type.honor)
        FeatMgr.ShowView(true)
    elseif value_name == "honorChest" then
        -- FeatMgr.view:UpdataChestNum()
    elseif value_name == "exp" then
        FeatMgr.ShowView(true)
        -- if FeatMgr.view.isShowBox then
        --     FeatMgr.view:UpdataLevelAndExp()
        -- end
    end
end

function FeatMgr.EnterRankView(  )
    PageMgr.OpenMgr("PlayerRankMgr",{2})
end

function FeatMgr.GetChestRewardInfo( chest_id,cb )
    FeatMgr.dataMgr:GetChestRewards( chest_id,cb )
end

--通用的接口
function FeatMgr.InitFeatTask( calback )
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = function ( ... )

    end
    --重新刷新界面
    FeatMgr.dataMgr:LoadDailyInfo(true)
        
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = function ( ... )
        if calback then
            calback()
            MainUI.RefreshHonorMission()
            MainUI.DelayCal(function ( ... )
                FeatMgr.auto = true
                FeatMgr.CheckTask(true)
            end,1)
            
        end
    end

    FeatMgr.dataMgr:LoadQuestInfo()
    return 
end

function FeatMgr.GotoMainPanel( )
    -- FeatMgr.Start()
    PageMgr.OpenMgr("FeatMgr")
    return 
end

function FeatMgr.RecvTaskQuestChange( data )

    local _tmpData = nil

    local taskid = data.taskVid
    local target = nil
    local view_type = 3 - data.taskType
    if  FeatMgr.dataMgr.honorInfos.dailyQuestInfo then
        -- Utils.DebugLog("Feat","RecvTaskQuestChange will find :"..taskid..",")
        local questList = FeatMgr.dataMgr.honorInfos.dailyQuestInfo.questList
        for i=1,#questList do
            target = questList[i]
            -- Utils.DebugLog("Feat","finding :"..taskid..","..target.taskVid)
            if target.taskVid == taskid then
                -- Utils.DebugLog("Feat",find)
                break
            end
        end

        if data.taskType == FeatMgr.Feat_Task_Type_Quest then
            _tmpData = target
            FeatMgr.dataMgr.mQuestData[taskid] = _tmpData
        elseif data.taskType == FeatMgr.Feat_Task_Type_Daily then
            _tmpData = target
            FeatMgr.dataMgr.mDailyData[taskid] = _tmpData
        end

    else
        if data.taskType == FeatMgr.Feat_Task_Type_Quest then
            _tmpData = FeatMgr.dataMgr.mQuestData[taskid]
        elseif data.taskType == FeatMgr.Feat_Task_Type_Daily then
            _tmpData = FeatMgr.dataMgr.mDailyData[taskid]
        end
    end

    
    _tmpData.requestList[1].requestName = data.requestName
    _tmpData.requestList[1].currVal = data.currVal
    _tmpData.requestList[1].needVal = data.needVal
    _tmpData.requestList[1].completed = data.completed

    if FeatMgr.view then
        FeatMgr.ShowView()
    end

    return 
end

function FeatMgr.RecvTaskChange( data )
    local missions = {}
    local mission = clone(data)
    mission.requestList[1].add = 0
    missions[1] = mission
    local taskid = data.taskVid
    local target = nil
    local view_type = 3 - data.taskType
    local idx = nil
    local last = 0
    --view_type == FeatMgr.view_type and
    if  FeatMgr.dataMgr.honorInfos then
        -- Utils.DebugLog("Feat","RecvTaskChange will find :"..taskid..",")
        local questList = FeatMgr.dataMgr.honorInfos.dailyQuestInfo.questList or {}

        for i=1,#questList do
            target = questList[i]
            -- Utils.DebugLog("Feat","finding :"..taskid..","..target.taskVid)
            if target.taskVid == taskid then
                -- Utils.DebugLog("Feat","find")
                idx = i
                break
            end
            target = nil
        end
    end 

    if data.taskType == FeatMgr.Feat_Task_Type_Quest then
        FeatMgr.dataMgr.mQuestData[data.taskVid] = data
    elseif data.taskType == 10 then
        FeatMgr.dataMgr.mQuestData[data.taskVid] = data
    elseif data.taskType == FeatMgr.Feat_Task_Type_Daily then
        if FeatMgr.dataMgr.mDailyData[data.taskVid] and data.requestList[1].needVal == FeatMgr.dataMgr.mDailyData[data.taskVid].requestList[1].needVal then
            mission.requestList[1].add = data.requestList[1].currVal - FeatMgr.dataMgr.mDailyData[data.taskVid].requestList[1].currVal
        end
        if FeatMgr.dataMgr.mDailyData[data.taskVid] and data.requestList[1].needVal ~= FeatMgr.dataMgr.mDailyData[data.taskVid].requestList[1].needVal then
            data.requestList[1].last_num = FeatMgr.dataMgr.mDailyData[data.taskVid].requestList[1].needVal
        elseif FeatMgr.dataMgr.mDailyData[data.taskVid] then
            data.requestList[1].last_num = FeatMgr.dataMgr.mDailyData[data.taskVid].requestList[1].last_num
        else
            data.last_num = 0
        end

        if target ~= nil then
            FeatMgr.dataMgr.honorInfos.dailyQuestInfo.questList[idx] = data
        end
        FeatMgr.dataMgr.mDailyData[data.taskVid] = data
    end


    if mission.requestList[1].add and mission.requestList[1].add < 1 then
        --..FeatMgr.dataMgr.mDailyData[data.taskVid].currVal
        Utils.DebugLog("Feat","无效推送"..data.requestList[1].currVal.."/"..last)
        Utils.DebugLog("Feat","只刷新")
        FeatMgr.CheckTask()
        return
    end

    if FeatMgr.view then
        FeatMgr.ShowView()
    end
    
    if not FeatMgr.auto_task then
        MainUI.RefreshHonorMission()
    end
    FeatMgr.CheckTask()
    return 
end

--获取对应item的btn
function FeatMgr.GetAccpetBtn( idx )
    if FeatMgr.view then
        return FeatMgr.view:GetMissionBtn( idx )
    end
end

function FeatMgr.Update( delta )
    if PageMgr.IsInWorldScene() and PageMgr.IsInWorldMgr() then
        FeatMgr.SetAuto(true)
    elseif PageMgr.GetCurMgrName() ~= "FeatMgr" then
        FeatMgr.SetAuto(false)
    elseif PageMgr.GetCurMgrName() == "FeatMgr" then
        FeatMgr.SetAuto(false)
    end
end

--[[
    自动领取任务逻辑
]]

--数据
function FeatMgr.LockAuto( )
    FeatMgr.isLock = true
end

function FeatMgr.UnlockAuto( )
    FeatMgr.isLock = false
end

function FeatMgr.SetAuto( auto )

    if FeatMgr.isLock then
        return
    end
    FeatMgr.auto = auto
    if FeatMgr.auto then
        FeatMgr.CheckTask()
    else
        FeatMgr.StopAutoGet()
    end
end

function FeatMgr.SafeRemoveAutoTask(  )
    if FeatMgr.auto_task then
        FeatMgr.StopAutoGet()
    end
end

function FeatMgr.CheckTask( all )
    if not FeatMgr.auto or not FeatMgr.dataMgr then
        return
    end

    if MainUI.CheckBoxAct() then
        return
    end

    for k,v in pairs(FeatMgr.dataMgr.mDailyData) do
        if v.requestList[1].currVal >= v.requestList[1].needVal then
            local task = nil
            for i=1,#FeatMgr.auto_queue do
                task = FeatMgr.auto_queue[i]
                if task.taskVid == v.taskVid then
                    break
                end
                task = nil
            end
            if not task then
                FeatMgr.auto_queue[#FeatMgr.auto_queue + 1] = v
            end
        end
    end
    if all then
        FeatMgr.SetAutoAll()
    end
    FeatMgr.StartAutoGet()
end

function FeatMgr.SetAutoAll( )
    if not FeatMgr.auto_queue then
        return
    end
    for i=1,#FeatMgr.auto_queue do
        local task = FeatMgr.auto_queue[i]
        task.isAll = true
    end
end

function FeatMgr.StartAutoGet( )
    --自动领取队列为0或者当前有正在完成的任务，不做任何操作
    if #FeatMgr.auto_queue == 0 or FeatMgr.auto_task then
        return
    end
    FeatMgr.auto_task = {task = FeatMgr.auto_queue[1],state = "Start"}
    if FeatMgr.view then
        local requestDatas = {}
        requestDatas.id = FeatMgr.auto_task.task.taskVid
        requestDatas.calback =  function ( ... )
            if FeatMgr.auto_task then
                FeatMgr.auto_task.state = "NetWorkEnd"
                FeatMgr.StopAutoGet()
            end
            FeatMgr.FinishDaily()
            -- FeatMgr.CheckTask()
            -- FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.ShowView
            -- FeatMgr.dataMgr:LoadDailyInfo()
        end -- FeatMgr.FinishDaily
        FeatMgr.TryToFinishDaily( nil,requestDatas )
    else
        FeatMgr.BegainShowGetAction()
    end
end

function FeatMgr.StopAutoGet(  )
    local task = FeatMgr.auto_task
    FeatMgr.auto_task = nil
    if task then
        if task.state == "NetWorkEnd" then
            FeatMgr.RemoveAutoTaskFromQue()
        end
        MainUI.ClearHornorAction()
        if task.ui then
            for i=1,#task.ui.texts do
                local text = task.ui.texts[i]
                text:RemoveAllAction()
                text:LeaveParent()
                text:UnActive()
            end
        end
    end
end

function FeatMgr.RemoveAutoTaskFromQue( )
    table.remove(FeatMgr.auto_queue,1)
end

--表现
function FeatMgr.BegainShowGetAction( )
    local function request(  )
        if not FeatMgr.auto_task then
            return
        end
        local requestDatas = {}
        requestDatas.id = FeatMgr.auto_task.task.taskVid
        requestDatas.calback = FeatMgr.RequsetTaskEnd
        if FeatMgr.auto_task.task.isAll then
            FeatMgr.TryToFinishAllDaily( nil,requestDatas )
        else
            FeatMgr.TryToFinishDaily( nil,requestDatas )
        end
    end
    MainUI.PlayFinishTaskEffectsByHonorTaskVid(FeatMgr.auto_task.task.taskVid,request)
end

function FeatMgr.RequsetTaskEnd( is_succ )
    if FeatMgr.auto_task  then
        FeatMgr.auto_task.state = "NetWorkEnd"
    end
    if not is_succ or not FeatMgr.auto_task then
        FeatMgr.StopAutoGet()
        FeatMgr.CheckTask()
        return
    end
    local rewards = FeatMgr.auto_task.task.rewardList
    local taskVid = FeatMgr.auto_task.task.taskVid
    FeatMgr.auto_task.ui = MainUI.ShowHornorTaskRewardsText( FeatMgr.auto_task.task )
    MainUI.PlayRefreshTaskEffects(taskVid)
    local function fly(  )
        if not FeatMgr.auto_task then
            return
        end
        MainUI.HornorRewardsTextFlyEffects({FeatMgr.auto_task.ui},function ( ... )
            FeatMgr.StopAutoGet()
            FeatMgr.CheckTask()
        end)
    end
    MainUI.DelayCal(fly,0.5)
end
