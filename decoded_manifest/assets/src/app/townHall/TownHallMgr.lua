TownHallMgr = tableEx("TownHallMgr")

TownHallMgr.town_data = nil --存放主要数据
TownHallMgr.targets = nil
TownHallMgr.hero_list = nil
TownHallMgr.ui_root = nil
TownHallMgr.town_view = nil
TownHallMgr.view_ctrl = nil
TownHallMgr.info_view = nil

TownHallMgr.TaskType = 
{
    ZhanYi = 1,
    NeiZheng = 2,
    JunBei = 3,
    JiMou = 4,
    ChuZheng = 5,
}

TownHallMgr.TaskQuality = 
{
    White = 1,
    Green = 2,
    Blue = 3,
    Purple = 4,
    Orange = 5,
}

function TownHallMgr.Init()

end

function TownHallMgr.Free()

end

function TownHallMgr.Start()
    TownHallMgr.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/town_hall_new.layout")
    
    TownHallMgr.town_view = require("src.app.townHall.TownHallView").new()
    TownHallMgr.town_view:Start()
    TownHallMgr.GetList()

    --viewctrl
    TownHallMgr.view_ctrl = require("src.app.townHall.views.TownHallViewCtrl").new()
    TownHallMgr.view_ctrl:Start()

    if PageMgr.IsViewOpened("TownHallTaskInfo") and TownHallMgr.info_view == nil then
        PageMgr.CloseStackView("TownHallTaskInfo")
    end
end

function TownHallMgr.Over()
    PageMgr.CloseMgrViews("TownHallMgr")
    --
    TownHallMgr.town_data = nil
    TownHallMgr.targets = nil
    TownHallMgr.hero_list = nil
    TownHallMgr.ui_root = nil
    if TownHallMgr.town_view ~= nil then
        TownHallMgr.town_view:Over()
        TownHallMgr.town_view = nil
    end
    --viewctrl
    if TownHallMgr.view_ctrl ~= nil then
        TownHallMgr.view_ctrl:Over()
        TownHallMgr.view_ctrl = nil
    end
    TownHallMgr.info_view = nil

    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/town_hall_new.layout")
end

function TownHallMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/town_hall_new.layout")
end

function TownHallMgr.RefreshTownHall()
    if TownHallMgr.town_view ~= nil then
        UITitle.SetTitle("TownHallMgr", "town_hall_new.layout", 3, "title_yizhengting")

        TownHallMgr.town_view:RefreshGetTask(TownHallMgr.town_data)
    end
end

function TownHallMgr.RefreshAdditionalCondition(callback)
    if nil ~= TownHallMgr.targets then
        callback(TownHallMgr.targets)
    end
end

function TownHallMgr.RefreshTaskInfo(taskItem)
    PageMgr.OpenView("src.app.townHall.views.TownHallTaskInfo", Common.Pack(taskItem), Common.Pack(nil), false)
end

function TownHallMgr.ShowTownHallHeroInfo(taskItem)
    PageMgr.OpenView("src.app.townHall.views.TownHallHero", Common.Pack(taskItem), Common.Pack(nil), false)
end

function TownHallMgr.RefreshTaskInfoHero(taskItem)
    local ret, taskInfo = PageMgr.IsViewOpened("TownHallTaskInfo")
    if true == ret then
        taskInfo:RefreshTaskInfoHero(taskItem)
    end
end

function TownHallMgr.GetTaskItemByTaskId(taskId)
    for _, taskInfo in ipairs(TownHallMgr.town_data.tasks) do
        if taskInfo.ngaId == taskId then
            return taskInfo
        end
    end
end

--数据
function TownHallMgr.GetList()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            TownHallMgr.town_data = recv_data.data
            TownHallMgr.RefreshTownHall()
        else
            
        end
    end

    if TownHallMgr.town_view ~= nil then
        local net_msg = {}
        Network.Send_A("nga@getList", net_msg, Recv)
    end
end

function TownHallMgr.RefreshTask(taskId, callback)
    --刷新数据
    local function RefreshTaskData(taskData)
        for i = 1, #TownHallMgr.town_data.tasks do
            if TownHallMgr.town_data.tasks[i].ngaId == taskId then
                TownHallMgr.town_data.tasks[i] = taskData
                break
            end
        end
    end
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            TownHallMgr.town_data.freshNum = recv_data.data.freshNum
            RefreshTaskData(recv_data.data.task)
            TownHallMgr.RefreshTownHall()
            if callback ~= nil then callback(TownHallMgr.town_data) end
        end
    end

    local net_msg = {}
    net_msg["taskId"] = tonumber(taskId)
    Network.Send_A("nga@freshTask", net_msg, Recv)
end

--检查俩个额外条件
function TownHallMgr.CheckHero(taskId, heroIds, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            TownHallMgr.targets = recv_data.data.targets
            TownHallMgr.RefreshAdditionalCondition(callback)
        else
            
        end
    end
    local net_msg = {}
    net_msg["taskId"] = taskId
    net_msg["heroIds"] = heroIds
    Network.Send_A("nga@checkHero", net_msg, Recv)
end

function TownHallMgr.GetHeroList(taskId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            TownHallMgr.hero_list = recv_data.data.heroList
            callback()
        else
            
        end
    end
    local net_msg = {}
    net_msg["taskId"] = taskId
    Network.Send_A("nga@getHeroList", net_msg, Recv)
end

function TownHallMgr.TaskBegin(taskId, heroIds)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            TownHallMgr.GetList()
        else
            
        end
    end
    local net_msg = {}
    net_msg["taskId"] = taskId
    net_msg["heroIds"] = heroIds
    Network.Send_A("nga@startTask", net_msg, Recv)
end

--任务完成推送
function TownHallMgr.TaskStatePush(data)
    if nil == TownHallMgr.town_view then return end
    local taskItem = TownHallMgr.GetTaskItemByTaskId(data.ngaId)
    taskItem.state = data.state
    if TownHallMgr.town_view:IsShowGetTaskUI() then
        --TownHallMgr.RefreshTownHall()
        TownHallMgr.GetList()
    end
end

--领取任务
function TownHallMgr.GetTaskReward(taskId)
    local function RefreshTaskData(taskData)
        for i = 1, #TownHallMgr.town_data.tasks do
            if TownHallMgr.town_data.tasks[i].ngaId == taskId then
                TownHallMgr.town_data.tasks[i] = taskData
                break
            end
        end
    end
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local rewards = {}
            for _, reward in ipairs(recv_data.data.rewards) do
                table.insert(rewards, reward)
            end
            if nil ~= recv_data.data.extraReward1 then
                for _, reward in ipairs(recv_data.data.extraReward1) do
                    table.insert(rewards, reward)
                end
            end
            if nil ~= recv_data.data.extraReward2 then
                for _, reward in ipairs(recv_data.data.extraReward2) do
                    table.insert(rewards, reward)
                end
            end
            Utils.ShowRewards(rewards, callback)
            RefreshTaskData(recv_data.data.task)
            --TownHallMgr.RefreshTownHall()
            TownHallMgr.GetList()
        else
            
        end
    end
    local net_msg = {}
    net_msg["taskId"] = taskId
    Network.Send_A("nga@getTaskReward", net_msg, Recv)
end