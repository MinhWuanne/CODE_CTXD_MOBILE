local MissionView = class("MissionView")

function MissionView:ctor()
    self.main_ui = nil
    --mission
    self.mission_panel = nil
    self.mission_main = nil
    self.mission_daily = nil
    self.mission_main_box = nil
    self.mission_daily_box = nil
    self.mission_active_panel = nil
    self.chest_box_origin_pos = nil
    --data
    self.ranked_mission_daily = {}
    self.ranked_mission_main = {}
    -- 保存新手引导的button
    self.new_player_guide_button = nil
end

function MissionView:CreateUI()
    self.main_ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/mission_new.layout")

    --mission
    self.mission_panel = wolf.UnitUIMgr:GetUINode(self.main_ui, "layout_mission/panel")
    self.mission_main = wolf.UnitUIMgr:GetUINode(self.mission_panel, "panel_main")
    self.mission_daily = wolf.UnitUIMgr:GetUINode(self.mission_panel, "panel_daily")
    local function TabCallback(event)
        local index = event:GetData_int()
        self:HaveCompleteMission()
        if 0 == index then
            self:ChangeToMissionDaily()
        elseif 1 == index then
            self:ChangeToMissionMain()
        elseif 2 == index then
            self:ChangeToRank()
        end
    end
    UnLockMgr.AddTabEventLua(wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab"), {UnLock.DailyTask, UnLock.TASK,UnLock.GXRW}, TabCallback, UnLockMgr.RT)
    RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),RedPointType.RiChangTab,{},wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab/pushButton_daily"))
    RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),RedPointType.RenWuTab  ,{},wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab/pushButton_renwu"))
    RedPointMgr.AddRdEvent(PageMgr.GetCurPageName(),RedPointType.GcPaiHangTab  ,{},wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab/pushButton_gongcheng"))

    self.panel_rank = wolf.UnitUIMgr:GetUINode(self.main_ui, "layout_mission/panel_rank")


    self.mission_main_box = wolf.UnitUIMgr:GetUINode(self.mission_main, "box_renwu")
    self.mission_daily_box = wolf.UnitUIMgr:GetUINode(self.mission_daily, "box_daily")
    self.rank_box = wolf.UnitUIMgr:GetUINode(self.panel_rank, "rank")
    self.mission_main_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetMissionMainItem(event) end)
    self.mission_daily_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetMissionDailyItem(event) end)
    self.mission_active_panel = wolf.UnitUIMgr:GetUINode(self.mission_daily, "panel_active")
    self.chest_box_origin_pos = wolf.UnitUIMgr:GetUINode(self.mission_daily, "panel_active/box_1/box_state/can_open/particle"):GetLocalPos()
    --默认显示日常任务
    if true == UnLockMgr.GetUnLockState(UnLock.DailyTask) then
        wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab"):InitTab(0)
    else
        wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab"):InitTab(1)
    end
    self:HaveCompleteMission()

    self:InitCommentInvateBtn()
end

function MissionView:Start()
    self:RankData()
    self:CreateUI()
end

function MissionView:DestroyUI()
    self.main_ui = nil
    --mission
    self.mission_panel = nil
    self.mission_main = nil
    self.mission_daily = nil
    self.chest_box_origin_pos = nil
    --data
    self.ranked_mission_daily = {}
    self.ranked_mission_main = {}
    self.new_player_guide_button = nil
end

function MissionView:Over()
    DownloadMgr.DeleteAllDownload("UIRank")
    self:DestroyUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/mission_new.layout")
end

--对数据进行排序，方便显示
function MissionView:RankData()
    --data
    self.ranked_mission_daily = {}
    self.ranked_mission_main = {}
    --日常任务的数据
    for taskVid, taskInfo in pairs(MissionViewMgr.DailyTask) do
        --只有在进行中的任务才在面板显示
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                table.insert(self.ranked_mission_daily, 1, taskInfo)
            else
                table.insert(self.ranked_mission_daily, taskInfo)
            end
        end
    end
    --主线、支线、成就的数据
    local mainFinished = {}
    local mainMission = {}
    local branchFinished = {}
    local brancMission = {}
    local achievementFinished = {}
    local achievementMission = {}
    for taskVid, taskInfo in pairs(MissionViewMgr.TaskMain) do
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                table.insert(mainFinished, taskInfo)
            else
                table.insert(mainMission, taskInfo)
            end
        end
    end
    for taskVid, taskInfo in pairs(MissionViewMgr.TaskBranch) do
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                table.insert(branchFinished, taskInfo)
            else
                table.insert(brancMission, taskInfo)
            end
        end
    end
    for taskVid, taskInfo in pairs(MissionViewMgr.TaskAchievement) do
        if MissionState.Carring == taskInfo.state then
            if true == taskInfo.completed then
                table.insert(achievementFinished, taskInfo)
            else
                table.insert(achievementMission, taskInfo)
            end
        end
    end
    --工具函数，连接俩个数组 把数组t2的值放到t1的后边
    local function ConcatTable(t1, t2)
        for index, v in ipairs(t2) do
            table.insert(t1, v)
        end
    end

    -- 根据进度百分比排序
    local function SortFunc(a, b)
        local aPercent = a.requestList[1].currVal / a.requestList[1].needVal
        local bPercent = b.requestList[1].currVal / b.requestList[1].needVal
        if aPercent > bPercent then
            return true
        end
        return false
    end

    --按照如下的顺序显示
    ConcatTable(self.ranked_mission_main, mainFinished)
    ConcatTable(self.ranked_mission_main, branchFinished)
    ConcatTable(self.ranked_mission_main, achievementFinished)
    ConcatTable(self.ranked_mission_main, mainMission)

    table.sort(brancMission, SortFunc)
    ConcatTable(self.ranked_mission_main, brancMission)

    table.sort(achievementMission, SortFunc)
    ConcatTable(self.ranked_mission_main, achievementMission)
end

function MissionView:ChangeToMissionMain()
    self.mission_main:Show()
    self.mission_daily:Hide()
    self.panel_rank:Hide()
    self.mission_main_box:SetItemNum(#self.ranked_mission_main)
end

function MissionView:ChangeToMissionDaily()
    self.mission_main:Hide()
    self.mission_daily:Show()
    self.panel_rank:Hide()
    self.mission_daily_box:SetItemNum(#self.ranked_mission_daily)

    self:SetActiveUI()
end

function MissionView:ChangeToRank( )
    self.mission_main:Hide()
    self.mission_daily:Hide()
    self.panel_rank:Show()
    MissionViewMgr.ShowRankView()
end

function MissionView:ChangeToAtt()
    self.mission_main:Hide()
    self.mission_daily:Hide()


    self:SetActiveUI()
end

function MissionView:RefreshMissionView()
    self:RankData()

    local table_index = wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab"):GetTab()
    if     table_index == 0 then
        self:ChangeToMissionDaily()
    elseif table_index == 1 then
        self:ChangeToMissionMain()
    elseif table_index == 2 then
        -- do nothing.
    end
    self:HaveCompleteMission()
end

function MissionView:HaveCompleteMission()
    local tab = wolf.UnitUIMgr:GetUINode(self.mission_panel, "tab")
    local daily_new = wolf.UnitUIMgr:GetUINode(tab, "pushButton_daily/container_new")
    local main_new = wolf.UnitUIMgr:GetUINode(tab, "pushButton_renwu/container_new")
    local daily_icon = wolf.UnitUIMgr:GetUINode(tab, "pushButton_daily/container_icon")
    local main_icon = wolf.UnitUIMgr:GetUINode(tab, "pushButton_renwu/container_icon")
    local daily_label = wolf.UnitUIMgr:GetUINode(tab, "pushButton_daily/container_label")
    local main_label = wolf.UnitUIMgr:GetUINode(tab, "pushButton_renwu/container_label")
    local attack_new = wolf.UnitUIMgr:GetUINode(tab, "pushButton_gongcheng/container_new")
    local attack_icon = wolf.UnitUIMgr:GetUINode(tab, "pushButton_gongcheng/container_icon")
    local attack_label = wolf.UnitUIMgr:GetUINode(tab, "pushButton_gongcheng/container_label")
    if 0 == tab:GetTab() then
        daily_new:SetIndex(0)
        main_new:SetIndex(1)
        daily_icon:SetIndex(0)
        main_icon:SetIndex(1)
        daily_label:SetIndex(0)
        main_label:SetIndex(1)
        attack_new:SetIndex(1)
        attack_icon:SetIndex(1)
        attack_label:SetIndex(1)
    elseif 1 == tab:GetTab() then
        daily_new:SetIndex(1)
        main_new:SetIndex(0)
        daily_icon:SetIndex(1)
        main_icon:SetIndex(0)
        daily_label:SetIndex(1)
        main_label:SetIndex(0)
        attack_new:SetIndex(1)
        attack_icon:SetIndex(1)
        attack_label:SetIndex(1)
    else
        daily_new:SetIndex(1)
        main_new:SetIndex(1)
        daily_icon:SetIndex(1)
        main_icon:SetIndex(1)
        daily_label:SetIndex(1)
        main_label:SetIndex(1)
        attack_new:SetIndex(0)
        attack_icon:SetIndex(0)
        attack_label:SetIndex(0)
    end
    
    if true == MissionViewMgr.HaveCompleteDailyMission() then
        daily_new:Hide()
    else
        daily_new:Hide()
    end

    if true == MissionViewMgr.HaveCompleteMainMission() then
        main_new:Hide()
    else
        main_new:Hide()
    end
    -- print(tostring(RedPointMgr.GetFuncState(RedPointType.GcPaiHang)))
    -- if true == RedPointMgr.GetFuncState(RedPointType.GcPaiHangTab) then
    --     attack_new:Show()
    -- else
    --     attack_new:Hide()
    -- end
    attack_new:Hide()
end

--活跃度的UI
function MissionView:SetActiveUI()
    if nil == MissionViewMgr.DailyLive.liveness then self.mission_active_panel:Hide() return end
    
    --设置当前的活跃度
    self.mission_active_panel:Show()
    local rich_text = Utils.GenerateHtmlStr(
            {"mission_panel_active_degree_2","new_ts1",24},
            {MissionViewMgr.DailyLive.liveness,"new_common",24}
        )
    local degreeCurrent = wolf.UnitUIMgr:GetUINode(self.mission_active_panel, "huoyuedu")
    degreeCurrent:SetTextStr(rich_text)

    for i = 1, #(MissionViewMgr.DailyLive.levels) do
        local chestBox = wolf.UnitUIMgr:GetUINode(self.mission_active_panel, "box_" .. i)
        local box_huoyuedu = wolf.UnitUIMgr:GetUINode(chestBox, "huoyuedu")
        local bg_huoyuedu = wolf.UnitUIMgr:GetUINode(chestBox, "bg_big")
        local live_huoyuedu = MissionViewMgr.DailyLive.levels[i].value
        box_huoyuedu:SetTextStr(live_huoyuedu)
        if MissionViewMgr.DailyLive.liveness >= live_huoyuedu then
            bg_huoyuedu:Show()
        else
            bg_huoyuedu:Hide()
        end
    end

    -- 设置进度条
    for i = 1, MissionPanelConstant.ActiveLevelNum do
        local bar_huoyuedu = wolf.UnitUIMgr:GetUINode(self.mission_active_panel, "bar_" .. i)
        local before_value = 0
        if i > 1 then before_value = MissionViewMgr.DailyLive.levels[i - 1].value end
        local next_value = MissionViewMgr.DailyLive.levels[i].value
        local delta_value = next_value - before_value
        local current_delta_value = MissionViewMgr.DailyLive.liveness - before_value
        if current_delta_value < 0 then current_delta_value = 0 end
        bar_huoyuedu:SetMaxNum(delta_value)
        bar_huoyuedu:SetCurNum(current_delta_value)
    end

    --设置活跃度面板
    for i = 1, MissionPanelConstant.ActiveLevelNum do
        local chestBox = wolf.UnitUIMgr:GetUINode(self.mission_active_panel, "box_" .. i)
        local chestBoxState = wolf.UnitUIMgr:GetUINode(chestBox, "box_state")

        local degreeNum = MissionViewMgr.DailyLive.levels[i].value
        local state = MissionViewMgr.DailyLive.levels[i].state

        local canOpen = wolf.UnitUIMgr:GetUINode(chestBoxState, "can_open")
        local opened = wolf.UnitUIMgr:GetUINode(chestBoxState, "opened")
        local canNotOpen = wolf.UnitUIMgr:GetUINode(chestBoxState, "can_not_open")
        -- Center 120x120 chest sprites on 96x96 bg_big circle (box_state is at y=5)
        canOpen:SetLocalPos(cc.p(-12, -17))
        opened:SetLocalPos(cc.p(-17, -17))
        canNotOpen:SetLocalPos(cc.p(-12, -17))

        if MissionActiveState.UnReach == state then
            chestBoxState:SetIndex(2)
        elseif MissionActiveState.Finish == state then
            chestBoxState:SetIndex(0)
            --这里加个特效
            self:ChestEffect(chestBoxState)
        elseif MissionActiveState.GetReward == state then
            chestBoxState:SetIndex(1)
        end
        local function ShowChestReward()
            self:ShowChestReward(i)
        end
        canOpen:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ShowChestReward)
        opened:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ShowChestReward)
        canNotOpen:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ShowChestReward)
    end
end

function MissionView:ChestEffect(chest)
    local orbitW, orbitH = 64, 64
    local xTime = orbitW / MissionPanelConstant.ChestActionSpeed
    local yTime = orbitH / MissionPanelConstant.ChestActionSpeed
    local moveAction1 = wolf.DoMoveBy:Create(xTime, cc.p(orbitW, 0))
    local mvoeActoin2 = wolf.DoMoveBy:Create(yTime, cc.p(0, orbitH))
    local moveAction3 = wolf.DoMoveBy:Create(xTime, cc.p(-orbitW, 0))
    local mvoeActoin4 = wolf.DoMoveBy:Create(yTime, cc.p(0, -orbitH))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    local particle = wolf.UnitUIMgr:GetUINode(chest, "can_open/particle")
    particle:RemoveAllAction()
    particle:SetImageInfo(MissionPanelConstant.ChestImageName)
    particle:SetLocalPos(cc.p(-4, -4))
    particle:RunAction(repeatForver)
end

function MissionView:SetMissionMainItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    index = index + 1
    local taskInfo = self.ranked_mission_main[index]
    self:SetMissionItem(taskInfo, ui)
end

function MissionView:SetMissionDailyItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    index = index + 1
    local taskInfo = self.ranked_mission_daily[index]
    self:SetMissionItem(taskInfo, ui)
end

function MissionView:SetMissionItem(taskInfo, ui)
    local speed = wolf.UnitUIMgr:GetUINode(ui, "panel_info/panel_progress/bar")
    local task_info = wolf.UnitUIMgr:GetUINode(ui, "panel_info/task")
    local task_type = wolf.UnitUIMgr:GetUINode(ui, "panel_info/type")
    local container_bt = wolf.UnitUIMgr:GetUINode(ui, "panel_info/container_button")

    -- 不到万的直接写数字，到了的用数字加W，如果出现小数向下取整
    local speed_cur = taskInfo.requestList[1].currVal
    local speed_need = taskInfo.requestList[1].needVal
    if speed_need > 9999 then
        speed_need = math.floor(speed_need/10000) .. wolf.TranslateMgr:GetInstance():GetText("mission_reward_speed")
    end
    if speed_cur > 9999 then
        speed_cur = math.floor(speed_cur/10000) .. wolf.TranslateMgr:GetInstance():GetText("mission_reward_speed")
    end
    wolf.UnitUIMgr:GetUINode(ui, "panel_info/panel_progress/progress_num"):SetTextStr(speed_cur .. "/" .. speed_need)
    speed:SetMaxNum(taskInfo.requestList[1].needVal)
    speed:SetCurNum(taskInfo.requestList[1].currVal)

    -- 任务类型
    if nil ~= task_type then
        if     taskInfo.taskType == MissionViewType.Task_Main then
            task_type:Show()
            task_type:SetIndex(0)
        elseif taskInfo.taskType == MissionViewType.Task_Branch then
            task_type:Show()
            task_type:SetIndex(1)
        else
            task_type:Hide()
        end
    end
    
    -- 任务描述
    local str1 = taskInfo.name
    if string.find(str1, "</FONT>") == nil then
        str1 = "<FONT \"template\"=\"new_ts3\" \"size\"=\"24\">" .. str1 .. "</FONT>"
        task_info:SetTextStr(str1)
    else
        task_info:SetTextStr(str1)
    end
    local task_info_num = wolf.UnitUIMgr:GetUINode(ui, "panel_info/num")
    if nil ~= task_info_num then
        task_info_num:SetTextStr(taskInfo.liveness)
    end

    local function GetTaskReward()
        local function OkClick()
            MissionViewMgr.GetMissionViewData(taskInfo.taskType)
            Utils.ShowSimpleRewards(taskInfo.rewardList)
        end
        MissionMgr.GetTaskReward(taskInfo.taskType, taskInfo.taskId, OkClick)
    end
    local function GoToTask()
        MissionMgr.JumpToDestination(taskInfo.access)
    end
    if true == taskInfo.completed then
        container_bt:SetIndex(0)
        UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(container_bt, "ui_btn_yellow"), wolf.TranslateMgr:GetInstance():GetText("mission_panel_bt_get"), GetTaskReward)
    else
        container_bt:SetIndex(1)
        UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(container_bt, "ui_btn_blue"), wolf.TranslateMgr:GetInstance():GetText("mission_panel_bt_go"), GoToTask)
    end

    -- 写死 for 新手引导
    if MissionViewMgr.GuideLoignType == taskInfo.taskId then
        self.new_player_guide_button = wolf.UnitUIMgr:GetUINode(container_bt, "ui_btn_yellow/btn")
    end
     -- 写死 for 新手引导
    if MissionViewMgr.GuideUp14Type == taskInfo.taskId then
        self.new_player_guide_button = wolf.UnitUIMgr:GetUINode(container_bt, "ui_btn_yellow/btn")
        WLog("self.new_player_guide_butto2n",self.new_player_guide_button)
    end

    --任务奖励
    local reward = wolf.UnitUIMgr:GetUINode(ui, "panel_info/mission_reward_big_icon")
    local rewardInfo = taskInfo.rewardList[1]
    local item_datas = UIicon.BoxRwd2ItemData(rewardInfo)
    if nil ~= rewardInfo then
        UIicon.SetItem(reward, item_datas, nil)
        reward:Show()
    else
        reward:Hide()
    end
        
    --设置另一个UI
    local reward_huoyuedu = wolf.UnitUIMgr:GetUINode(ui, "panel_info/huoyuedu")
    local reward_huoyuedu_info = taskInfo.rewardList[2]
    if nil ~= reward_huoyuedu_info then
        if nil ~= reward_huoyuedu then
            wolf.UnitUIMgr:GetUINode(reward_huoyuedu, "label"):SetTextStr(reward_huoyuedu_info.name .. " " ..
            reward_huoyuedu_info.num)
        end
    else
        if nil ~= reward_huoyuedu then
            reward_huoyuedu:Hide()
        end
    end
end

--显示宝箱奖励
function MissionView:ShowChestReward(index)
    local str1 = wolf.TranslateMgr:GetInstance():GetText("mission_reward_info_1")
    local str2 = MissionViewMgr.DailyLive.levels[index].value
    local str3 = wolf.TranslateMgr:GetInstance():GetText("mission_reward_info_2")
    local str = str1 .. str2 .. str3

    str = string.format(Utils.GetString("mission_reward_info_3"), MissionViewMgr.DailyLive.levels[index].value)

    local rewardList = MissionViewMgr.DailyLive.levels[index].rewardList
    local list = {}
    for _, v in pairs(rewardList) do
        table.insert(list, UIicon.SacrificeRwdData(v))
    end
    local rewardState = MissionViewMgr.DailyLive.levels[index].state

    if rewardState == RewardsState.available then
        MissionViewMgr.GetDailyTaskBoxReward(index, function() self:SetActiveUI() end)
    else
        PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, rewardState, "mission_reward_chest", str, DialogSign.none, nil))
    end
end

function MissionView:ScrollToDes(missionType, vid)
    local temBox = self.mission_main_box
    local boxData = self.ranked_mission_main

    if vid == nil then vid = 6 end

    if missionType == MissionViewType.Task_Main or missionType == MissionViewType.Task_Branch or missionType == MissionViewType.Task_Achievement then
        temBox = self.mission_main_box
        boxData = self.ranked_mission_main
    elseif missionType == MissionViewType.Daily_Task then
        temBox = self.mission_daily_box
        boxData = self.ranked_mission_daily
    else
        return
    end

    for index, taskData in ipairs(boxData) do
        if taskData.taskId == vid then
            temBox:SetFirstItem(index - 1)
            break
        end
    end
end

function MissionView:SetChangeNum( ... )

end

function MissionView:Show( data )
    local top_data = data.self

    self:SetRankNum(#data,top_data)
end

function MissionView:SetRankNum( num, top_data, scroll )
    local titles = {"san_slg_common_lv","feat_gongxun_reward","emperor_rank_col3","activity_common_text_reward"}

    local text = "capital_nation"

    if PlayerRankMgr.cur_type == 2 then
        text = "feat_gongxun"
    elseif PlayerRankMgr.cur_type == 4 then
        text = "occupy_rank"
    end

    UIRank.InitUI(self.rank_box, 540, num, PlayerRankMgr.GetDatasByIdx, "kindom_battle_rank_info_9", "kindom_battle_dialogbox_info_20", text, titles[PlayerRankMgr.cur_type], nil, PlayerRankMgr.CheckDatas, nil, top_data)
    if scroll then
        local box = wolf.UnitUIMgr:GetUINode(self.rank_box,"rank")
        box:SetCurScroll(scroll)
    end
end

function MissionView:ShowBoxPanel( datas )
    local box_panel =  wolf.UnitUIMgr:GetUINode(self.panel_rank,"panel_box")
    local box = wolf.UnitUIMgr:GetUINode(box_panel,"box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowChestItem(event)
    end)
    self.rank_datas = datas
    box:SetItemNum(#self.rank_datas.rewardList)
    -- box:SetItemNum(1)
    box_panel:Show()
    -- local btn_help = wolf.UnitUIMgr:GetUINode(self.mission_main,"Layout/btn_help")
    -- btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    --     self:ShowRules()
    -- end)
    -- btn_help:Show()
    -- local label_reset_time = wolf.UnitUIMgr:GetUINode(self.mission_main,"Layout/label_reset_time")
    -- label_reset_time:Show()
end

function MissionView:ShowChestItem( evt )
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    local data_last = self.rank_datas.rewardList[idx] or {count = 0}
    local data = self.rank_datas.rewardList[idx + 1]
    local data_next = self.rank_datas.rewardList[idx + 2]
    local chestBox = wolf.UnitUIMgr:GetUINode(ui, "box_1")
    local box_huoyuedu = wolf.UnitUIMgr:GetUINode(chestBox, "huoyuedu")
    local bg_huoyuedu = wolf.UnitUIMgr:GetUINode(chestBox, "bg_big")
    box_huoyuedu:SetTextStr(data.count)

    local id = data.id
    local can_open = self.rank_datas.myCount >= data.count
    local finish = false

    print("start")
    print(type(self.rank_datas.myRewardIds))
    for i=1,#self.rank_datas.myRewardIds do
        local _id = self.rank_datas.myRewardIds[i]
        print(_id)
        print(id)
        if tonumber(id) == tonumber(_id) then
            finish = true
            break
        end
    end
    print("over")
    --中
    if can_open then
        bg_huoyuedu:Show()
    else
        bg_huoyuedu:Hide()
    end

    local bar_huoyuedu = wolf.UnitUIMgr:GetUINode(ui, "bar_left/pro")
    local before_value = data_last.count
    local value = data.count
    local next_value = nil
    --左
    local left_value = 0
    local delta_value = 0
    print(self.rank_datas.myCount)
    if before_value == 0 then
        print("11")
        delta_value = value - before_value
        if self.rank_datas.myCount > value then
            left_value = value    
        else
            left_value = self.rank_datas.myCount
        end
    else
        print("22")
        delta_value = (value - before_value) / 2
        if self.rank_datas.myCount >= value then
            left_value = delta_value    
        else
            left_value = self.rank_datas.myCount - before_value - delta_value
        end 
        left_value = math.max(0,left_value)
    end
    print(delta_value)
    print(left_value)

    bar_huoyuedu:SetMaxNum(delta_value)
    bar_huoyuedu:SetCurNum(left_value,true)
    -- --右
    print("右")
    local bar_right = wolf.UnitUIMgr:GetUINode(ui, "bar_right")
    local bar_huoyuedu = wolf.UnitUIMgr:GetUINode(bar_right, "pro")
    local right_value = 0
    local delta_value = 0

    if not data_next then
        delta_value = 100
        right_value = 0
        bar_right:Hide()
    else
        next_value = data_next.count
        delta_value = (next_value - value) / 2
        if self.rank_datas.myCount >= next_value - delta_value then
            print("sadf")
            right_value = delta_value   
        else
            print("sa1df")
            right_value = self.rank_datas.myCount - value
        end 
        right_value = math.max(0,right_value)
        bar_right:Show()
    end
    print(right_value)
    bar_huoyuedu:SetMaxNum(delta_value)
    bar_huoyuedu:SetCurNum(right_value,true)

     --设置活跃度面板
    local chestBoxState = wolf.UnitUIMgr:GetUINode(chestBox, "box_state")

    if not can_open then
        chestBoxState:SetIndex(2)
    elseif can_open and not finish then
        chestBoxState:SetIndex(0)
        --这里加个特效
        self:ChestEffect(chestBoxState)
    elseif finish then
        chestBoxState:SetIndex(1)
    end
    
    local function GetRewards( )
        PlayerRankMgr.TryToGetChestRewards(id)
    end

    local function ShowRewards( )
        self:ShowAttChestReward(idx + 1)
    end

    local func = GetRewards
    if not can_open then
        func = ShowRewards
    end

    wolf.UnitUIMgr:GetUINode(chestBoxState, "can_open"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    wolf.UnitUIMgr:GetUINode(chestBoxState, "opened"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    wolf.UnitUIMgr:GetUINode(chestBoxState, "can_not_open"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)

end

function MissionView:ChestEffect(chest)
    local richTextSize = wolf.UnitUIMgr:GetUINode(chest, "can_open"):GetSize()
    local xTime = richTextSize.x / MissionPanelConstant.ChestActionSpeed
    local yTime = richTextSize.y / MissionPanelConstant.ChestActionSpeed
    local moveAction1 = wolf.DoMoveBy:Create(xTime, cc.p(richTextSize.x, 0))
    local mvoeActoin2 = wolf.DoMoveBy:Create(yTime, cc.p(0, richTextSize.y))
    local moveAction3 = wolf.DoMoveBy:Create(xTime, cc.p(-richTextSize.x, 0))
    local mvoeActoin4 = wolf.DoMoveBy:Create(yTime, cc.p(0, -richTextSize.y))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    local o_pos = cc.p(-32,-32)
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):RemoveAllAction()
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):SetImageInfo(MissionPanelConstant.ChestImageName)
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):SetLocalPos(o_pos)
    wolf.UnitUIMgr:GetUINode(chest, "can_open/particle"):RunAction(repeatForver)
end

function MissionView:HideBoxPanel( )
    local box_panel =  wolf.UnitUIMgr:GetUINode(self.panel_rank,"panel_box")
    -- local label_reset_time = wolf.UnitUIMgr:GetUINode(self.mission_main,"Layout/label_reset_time")
    -- label_reset_time:Hide()
    box_panel:Hide()
    -- local btn_help = wolf.UnitUIMgr:GetUINode(self.mission_main,"Layout/btn_help")
    -- btn_help:Hide()
end


--显示宝箱奖励
function MissionView:ShowAttChestReward(index)
    local str1 = wolf.TranslateMgr:GetInstance():GetText("occupy_reward_info_1")
    local str2 = self.rank_datas.rewardList[index].count
    local str3 = wolf.TranslateMgr:GetInstance():GetText("occupy_reward_info_2")
    local str = str1 .. str2 .. str3

    local rewardList = self.rank_datas.rewardList[index].rewards
    local list = {}
    for _, v in pairs(rewardList) do
        table.insert(list, UIicon.SacrificeRwdData(v))
    end
    PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, RewardsState.unavailable, "mission_reward_chest", str, DialogSign.none, nil))
end

--评价奖励按钮
function MissionView:InitCommentInvateBtn()
    self.panelcmt = wolf.UnitUIMgr:GetUINode(self.main_ui, "layout_mission/panel_cmt")
    self.panelcmt:Hide()
    
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        print("CMT:getInfo1:recv_data"..Tab2String(recv_data))
        if UserDefine.MsgRecvOK == recv_data.state then
            if recv_data.data.isShow == "true" then
               self.panelcmt:Show()  

                self.btncmt   = wolf.UnitUIMgr:GetUINode(self.panelcmt, "btn")
                self.btncmt:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                    PageMgr.OpenView("src.app.comment.CommentView", Common.Pack(CommentMgr.GetRedState() == true and 2 or 1))
                end)
                wolf.UnitUIMgr:GetUINode(self.panelcmt, "btn/new"):SetVisible(CommentMgr.GetRedState())
            end
        else
            print("evaluation@getInfo response data error")
        end
    end
    Network.Send_B("evaluation@getInfo", {}, Recv)
end

function MissionView:CheckCommentRed()
    if self.panelcmt then
        wolf.UnitUIMgr:GetUINode(self.panelcmt, "btn/new"):SetVisible(CommentMgr.GetRedState())
        self.panelcmt:Hide()
    end
end

return MissionView