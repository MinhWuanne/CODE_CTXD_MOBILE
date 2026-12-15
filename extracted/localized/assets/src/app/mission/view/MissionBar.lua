MissionBar = MissionBar or {}

MissionBar.ui = nil
MissionBar.box = nil
--如果出现了领取奖励的面板，则置为true
MissionBar.is_show_reward = false

MissionBar.update_time = 0.5

MissionBar.force_time = 5
MissionBar.start_time = 0

function MissionBar.CreateUI()
    MissionBar.items = MissionBar.items or {}
    MissionBar.datas = MissionBar.datas or {}
    if MissionBar.box then
        return
    end
    MissionBar.box = wolf.UnitUIMgr:GetUINode(MissionBar.ui, "Box")
    MissionBar.box:NotReleasePage()
    MissionBar.ui:Hide()
    MissionBar.tip = require "src.app.mission.view.MissionBarTiper"

    MissionBar.ivguide = wolf.UnitUIMgr:GetUINode(MissionBar.ui, "ivguide")
end
--
function MissionBar.DestroyUI()
    MissionBar.ui = nil
    MissionBar.is_show_reward = false
    MissionBar.tip.RemovePanel()
end

function MissionBar.AddItems( item )
    MissionBar.items[#MissionBar.items + 1] = item
end

function MissionBar.GetItems( name )
    if not MissionBar.items then
        return
    end
    local item = MissionBar.items[1]
    if item and item:GetNodeName() ~= name then --删除无效的item
        print("GetItemsGetItems---->")
        item = nil
    end
    table.remove(MissionBar.items,1)
    return item
end

function MissionBar.ClearItems(  )
    if not MissionBar.items then
        return
    end
    --删除page中的item
    local count = MissionBar.box:GetPageNum()
    for i=1,count do
        local ui = MissionBar.box:GetPageControl(i - 1)
        MissionBar.AddItems(ui)
    end
    MissionBar.box:ClearPage()

    --对表中的item清除
    for i=1,#MissionBar.items do
        local item = MissionBar.items[i]
        item:UnActive()
    end
    MissionBar.items = {}
end

function MissionBar.Start()
    MissionBar.isshow = false
    MissionBar.ui = MainUI.GetPanelByKey("mission")
    MissionBar.lock_item = MissionBar.lock_item or {} 
    MissionBar.CreateUI()
end

function MissionBar.Over()
    MissionBar.CloseSoftGuide()
    MissionBar.datas = {}
    MissionBar.ClearItems()
    MissionBar.DestroyUI()
    MissionBar.ClearTimer()
end

function MissionBar.ClearTimer( )
    if MissionBar.timer then
        MissionBar.timer:TimerOver()
    end
    MissionBar.timer = nil
end

function MissionBar.AddUpdateCommand( )

    if not MissionBar.timer then
        MissionBar.start_time = os.clock()
    end

    MissionBar.ClearTimer()

    local time = os.clock()

    --强制刷新
    if time - MissionBar.start_time >= MissionBar.force_time then
        MissionBar.UpdateUI()        
    else
        MissionBar.timer = Utils.Delay(function ( ... )
            MissionBar.timer = nil
            -- print("normalend")
            MissionBar.UpdateUI()
        end,MissionBar.update_time)
    end

end

function MissionBar.UpdateUI()
    print("MissionBar.UpdateUI")
    if nil == MissionBar.ui then return end
    --如果领取奖励的面板还在，先不更新，等点击了确定再更新
    if true == MissionBar.is_show_reward then return end
    MissionBar.ClearTimer()
    MissionBar.ShowSoftGuide()
    --把要显示的数据存放起来，方便对要显示的内容进行排序
    MissionBar.nationalPanel_finish = {}
    MissionBar.mainPanel_finish = {}
    MissionBar.featPanel_finish = {}
    MissionBar.mainPanel = {}
    MissionBar.featPanel = {}
    local datas = {}
    
    --以下进行数据的处理
    for taskVid, taskInfo in pairs(MissionMgr.TaskInfo) do
        --只处理一个需求列表的内容，策划说需求列表的项目只能是1个
        if MissionType.MainTask == taskInfo.taskType and MissionState.Carring == taskInfo.state then
            datas[#datas + 1] = taskInfo
        end
    end
    
    local left = 9999
    local id = nil
    for taskVid, taskInfo in pairs(FeatMgr.dataMgr.mQuestData) do
        if MissionState.Carring == taskInfo.state and left > 0 then
            datas[#datas + 1] = taskInfo
            left = left - 1
            id = taskVid
        elseif left < 1 then
            break
        end
    end

    local function TSort( table,compare_func )

        if not table or not compare_func then
            return
        end
        local temp = nil
        local ele_1 = nil
        local ele_2 = nil
        for i=1,#table do
            ele_1 = table[i]
            for j=i + 1,#table do
                ele_2 = table[j]
                if not compare_func(ele_1,ele_2) then
                    table[i] = ele_2
                    table[j] = ele_1
                    ele_1 = ele_2
                end
            end
            -- Utils.DebugLog("Seven","选定"..i)
            -- Utils.DebugLog("Seven",ele_1.intro)
        end
    end

    --排序逻辑
    --[[
        worldBoss
        completed
        isMain
        other
        id

        UnCompleted
        IsMain
        Other
    ]]
    local function compare( t1,t2 )
        if t1.completed ~= t2.completed then
            if t1.completed then
                return true
            else
                return false
            end
        elseif t1.taskType ~= t2.taskType then
            if t1.taskType == MissionType.MainTask then
                return true
            else
                return false
            end
        else
            if t1.taskId <= t2.taskId then
                return true
            else
                return false
            end
        end

        return true
    end

    TSort(datas,compare)

    local level = ValueModify.GetValue(ValueModify.type.player_lv)
    if 30 <= level then
        for i=#MissionMgr.top_task,1, -1 do
            local task = MissionMgr.top_task[i]
            table.insert(datas,1,task)
        end
    end

    

    if MissionBar.datas and MissionBar.datas[1] and datas[1].is_world_boss and not MissionBar.datas[1].is_world_boss then
        MissionBar.datas = {}
        MissionBar.box:ClearPage()
    end

    -- MissionBar.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( evt )
    --     MissionBar.UpdateMissionItem(evt)
    -- end)
    -- MissionBar.box:SetItemNum(#MissionBar.datas)
    local evts = MissionBar.CheckMissionBarDatas(datas)
    local dis = 0
    for i=1,#evts do
        local evt = evts[i]
        
        if evt.sign == "delete" then
            dis = dis - 1
        else
            evt.idx = evt.idx + dis
        end
    end
    MissionBar.lock_item = {}
    print("StartUp")
    for i=1,#evts do
        local evt = evts[i]
        MissionBar.UpdateMissionItem(evt,evt.idx)
    end
    MissionBar.datas = datas
    local scale = nil 
    if #MissionBar.datas > 2 then
        if #MissionBar.datas == 3 then
            scale = cc.p(1,0.53)
        end
        MainUI.SetScrollVisible(true,scale)
    else
        MainUI.SetScrollVisible(false)
    end
end

function MissionBar.CheckMissionBarDatas( datas )
    local evts = {}
    local count = math.max(#datas,#MissionBar.datas)
    for i=1,count do
        local task_last = MissionBar.datas[i]
        local task = datas[i]
        local evt = {}
        --删
        if not task and  task_last then
            evt.idx = i
            evt.sign = "delete"
            evt.data = task
            evts[#evts + 1] = evt
        --增
        elseif not task_last and task then
            evt.idx = i
            evt.sign = "add"
            evt.data = task
            evts[#evts + 1] = evt
        --改
        elseif task.taskVid ~= task_last.taskVid 
            or task.taskId ~= task_last.taskId 
            or task.completed ~= task_last.completed 
            or task.requestList[1].currVal ~= task_last.requestList[1].currVal 
            or task.requestList[1].needVal ~= task_last.requestList[1].needVal 
            or MissionBar.lock_item[task.taskVid.."_"..task.taskId] then
            evt.idx = i
            evt.sign = "change"
            evt.data = task
            evts[#evts + 1] = evt
        end
    end
    return evts
end

function MissionBar.UpdateMissionItem( evt,idx )
    print("MissionBar.UpdateMissionItem")
    print(idx)
    local ui = nil
    local box = MissionBar.box
    idx = evt.idx
    local data = evt.data
    local item_name = nil
    if data and data.is_world_boss then
        item_name = "item_boss_task"
    else
        item_name = "panel_mission_bar"
    end
    --增
    if data and not  MissionBar.datas[idx] then
        ui = MissionBar.GetItems(item_name)
        if not ui then
            ui = wolf.UnitUIMgr:CreateUITemplate(item_name)
        end
        MissionBar.box:AddPage(ui)
    --删
    elseif ( not data and MissionBar.datas[idx] ) or ( MissionBar.datas[idx].is_world_boss  and not data.is_world_boss ) then
        ui = MissionBar.box:GetPageControl(idx - 1)
        if ui then
            MissionBar.box:RemovePage(idx - 1)
            MissionBar.AddItems(ui)
        end
        return
    else
        ui = MissionBar.box:GetPageControl(idx - 1)
    end
    
    if data.is_world_boss then
        MissionBar.UpdateWorldBossTaskItem(ui,data)
        return
    end
    
    if ui:GetNodeName() ~= item_name then
        ui = MissionBar.GetItems(item_name)
    end
    -- if evt then
    --     local item = evt:GetData_object()
    --     idx = item:GetIndex()
    --     ui = item:GetUIControl()
    -- elseif idx then
    --     idx = index - 1
    --     local item = box:GetItemControl(idx)
    --     ui = item
    -- end
    --改
    ui = wolf.UnitUIMgr:GetUINode(ui, "PushButton_mission")
    local nationalPanel_finish = MissionBar.nationalPanel_finish
    local mainPanel_finish = MissionBar.mainPanel_finish
    local featPanel_finish = MissionBar.featPanel_finish
    local mainPanel = MissionBar.mainPanel
    local featPanel = MissionBar.featPanel
    local taskInfo = data
    local taskType = taskInfo.taskType
    local temPanel = nil
    --创建一个richtext出来
    local title = nil
    if MissionType.MainTask == taskType then
        title = "[" .. wolf.TranslateMgr:GetInstance():GetText("mission_mission_main") .. "] "
        title = Utils.GenerateHtmlStr({title, "new_xitong_3", MissionBarConstant.ContentSize_Title}) 
        if true == taskInfo.completed then
            temPanel = mainPanel_finish
        else
            temPanel = mainPanel
        end
    elseif FeatMgr.Feat_Task_Type_Quest == taskType then
        title = "[" .. wolf.TranslateMgr:GetInstance():GetText("mission_mission_branch") .. "] "
        title = Utils.GenerateHtmlStr({title, "new_xitong_2", MissionBarConstant.ContentSize_Title})
        if true == taskInfo.completed then
            temPanel = featPanel_finish
        else
            temPanel = featPanel
        end
    elseif MissionType.DailyTask == taskType then
        title = "[" .. wolf.TranslateMgr:GetInstance():GetText("mission_mission_daily") .. "] "
        title = Utils.GenerateHtmlStr({title, "new_xitong_1", MissionBarConstant.ContentSize_Title})
        if true == taskInfo.completed then
            temPanel = dialyPanel_finish
        else
            temPanel = dialyPanel
        end
    end
    local content1 = taskInfo.name
    local content2 = wolf.TranslateMgr:GetInstance():GetText("mission_bar_content_lt")
    content2 = content2 .. taskInfo.requestList[1].currVal .. "/" .. taskInfo.requestList[1].needVal
    content2 = content2 .. wolf.TranslateMgr:GetInstance():GetText("mission_bar_content_rt")
    
    local function MissionClick()
        if true == taskInfo.completed then
            MissionBar.is_show_reward = true
            local function OkClick()
                MissionMgr.GetTaskReward(taskInfo.taskType, taskInfo.taskId)
                MissionBar.is_show_reward = false
                MissionBar.CheckCompleteMissionTrack(taskInfo)
                MissionBar.UpdateUI(taskInfo)
            end
            Utils.ShowRewards(taskInfo.rewardList, OkClick)
        else
            --跳转
            Utils.DebugLog("MissionMgr",taskInfo)
            MissionBar.CheckUndoMissionTrack(taskInfo)
            if taskType == FeatMgr.Feat_Task_Type_Quest then
                -- MissionMgr.JumpToDestination("WorldScene,search")
                if taskInfo.access and string.len(taskInfo.access) > 2 then
                    Utils.DebugLog("MissionMgr",1)
                    MissionMgr.JumpToDestination(taskInfo.access)
                else
                    Utils.DebugLog("MissionMgr",2)
                    MissionMgr.JumpToDestination("WorldScene,search")
                end
            else
                MissionMgr.JumpToDestination(taskInfo.access)
            end
        end
        MissionBar.CloseSoftGuide()
    end

    local  richTextSize = MissionBar.CreateRichText(ui,title, content1, content2, MissionClick, taskInfo)

    --特效 环绕
    if true == taskInfo.completed then --== taskInfo.completed
        local particle = wolf.UnitUIMgr:GetUINode(ui, "particle")
        local particle_bg = wolf.UnitUIMgr:GetUINode(ui, "particle_bg")
        MissionBar.PlayCompleteEffect(particle,particle_bg,richTextSize)
        -- wolf.UnitUIMgr:GetUINode(ui, "particle"):Show()
        -- wolf.UnitUIMgr:GetUINode(ui, "particle"):SetLocalPos(cc.p(-32,-32))
        -- wolf.UnitUIMgr:GetUINode(ui, "particle_2"):Show()
        -- wolf.UnitUIMgr:GetUINode(ui, "particle_2"):SetLocalPos(cc.p(-32,-32))
    else
        wolf.UnitUIMgr:GetUINode(ui, "particle"):Hide()
        wolf.UnitUIMgr:GetUINode(ui, "particle_bg"):Hide()
    end
    --effect:GetLocalPos().x 
    if true == taskInfo.isNew then
        MissionBar.PlayNewEffect(ui,taskInfo)
    end 

    --某个元素消失的时候特效移除
    local function PanelHide(evt)
        local index = evt:GetData_int()
        local ui = MissionBar.box:GetPageControl(index)
        local effect = wolf.UnitUIMgr:GetUINode(ui, "PushButton_mission/particle_2")
        if not effect then
            return
        end
        effect:SetImageFileInfo("")
    end
    MissionBar.box:AddEventLua(Evt.Evt_Core_UI_Box_Page_Hide, PanelHide)

    -- if true == taskInfo.isNew then --如果是最新的插入到第一条
    --     table.insert(temPanel, 1, panel)
    -- else
    --     table.insert(temPanel, panel) --如果不是最新的放到最后
    -- end

end

function MissionBar.UpdateWorldBossTaskItem( ui , data )
    local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label_name:SetTextStr(data.name)

    local function _MoveTo( areaId )
        if not areaId then return end
        
        local function ShowArrow()
            WViewMgr.MoveTo(WRoadMgr.GetCityPos(areaId), true)

            WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(areaId), cc.p(0, 120)), 5)
        end

        if PageMgr.IsInWorldScene() then
            ShowArrow()
        else
            PageMgr.EnterScene("WorldScene",nil,function ()
                Utils.Delay(ShowArrow, 0.7)
            end)
        end
    end

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn_p")
    UIbtn.MakeBtn(btn, "world_ui_weizhi", function()      
        _MoveTo(data.areaId)
    end)
    local clock = wolf.UnitUIMgr:GetUINode(ui, "clock")
    MissionBar.SetTimerUI(
                wolf.UnitUIMgr:GetUINode(clock, "clock/nromal/timer"), 
                wolf.UnitUIMgr:GetUINode(clock, "clock/red/timer_ex"), 
                data.leftMilsec, 
                data.totalMilsec)
end

-- 设置定时器
function MissionBar.SetTimerUI(ui_timer, ui_timer_ex, leftMilsec, totalMilsec)
    ui_timer:Hide()
    ui_timer_ex:Hide()
    if leftMilsec < 60000 then
        ui_timer_ex:Show()
        ui_timer_ex:SetProgressTime(60)
        ui_timer_ex:SetMaxNum(60000)
        ui_timer_ex:SetCurNum(leftMilsec, true)
        ui_timer_ex:SetCurNum(0, false)
    else
        ui_timer:Show()
        ui_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        ui_timer:SetProgressTime(totalMilsec/1000)
        ui_timer:SetMaxNum(totalMilsec)
        ui_timer:SetCurNum(leftMilsec, true)
        ui_timer:SetCurNum(60000, false)
        WNTaskMgr.ui_time = ui_timer
        --
        local function RedTimer()
            ui_timer:Hide()
            ui_timer_ex:Show()
            ui_timer_ex:SetProgressTime(60)
            ui_timer_ex:SetMaxNum(60000)
            ui_timer_ex:SetCurNum(0, false)
            ui_timer_ex:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ()
                -- WNTaskMgr.is_carring = false
                -- MainUI.HideNationTasks()
            end)
        end
        ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, RedTimer)
    end
end

function MissionBar.GetNeedLevel( access )
    local level = 1

    if access then
        local str = {}
        local pos = string.find(access,";")
        if pos then
            str = string.sub(access,pos + 1)
            level = tonumber(str)
        end
    end

    return level
end

function MissionBar.CreateRichText(panel,title, content1, content2, MissionClick, taskInfo)
        -- print("MissionBar.CreateRichText")
        -- print(taskInfo)
        local offsetHeight = 0
        local tempHeight = 30
        local str2_template = ""
        local bg_name = "shijie_renwu_jinxingzhong"
        local title_template =  nil
        local dis = 0
        local need_level = MissionBar.GetNeedLevel(taskInfo.access)
        local level = ValueModify.GetValue(ValueModify.type.player_lv)
        if true == taskInfo.completed then --完成
            str2_template = "new_touxiang_caozuo"
            -- bg_name = "shijie_renwu_wancheng"
            dis = 0
        else
            str2_template = "new_touxiang_caozuo"
            -- bg_name = "shijie_renwu_jinxingzhong"
        end

        local str1 = wolf.TranslateMgr:GetInstance():GetText(content1)
        if not string.find(str1,"</FONT") then
            str1 = Utils.GenerateHtmlStr({content1, str2_template, MissionBarConstant.ContentSize_1})
        end
        local str2 = Utils.GenerateHtmlStr({content2, str2_template, MissionBarConstant.ContentSize_2})
        local str = title .. str1 .. str2
        local size = nil
        if need_level > level then
            local texts = tostring(need_level)
            texts = string.format(wolf.TranslateMgr:GetInstance():GetText("san_slg_common_level_limit"),texts)
            texts = "("..texts..")" 
            size = Utils.utf8Size(content1..content2,MissionBarConstant.ContentSize_2)
            if size + MissionBarConstant.ContentSize_2 * 13 > MissionBarConstant.BarWidth then
                -- print("next line")
                local fill_num = math.ceil((size + MissionBarConstant.ContentSize_2 * 13 - MissionBarConstant.BarWidth) / MissionBarConstant.ContentSize_2 )
                -- print(fill_num)
                texts = string.rep(" ",fill_num * 2)..texts
            end
            texts = Utils.GenerateHtmlStr({texts, "new_ts4", MissionBarConstant.ContentSize_2})
            str = str .. texts
            MissionBar.lock_item[taskInfo.taskVid.."_"..taskInfo.taskId] = true
        end

        local r_size = cc.p(MissionBarConstant.BarWidth - 10,64)
        str = Utils.GetStrToolInstance().richTextAdapter(str,r_size)

        local richText = UIHelper.CreateRichText(str, MissionBarConstant.BarWidth )
        richText:SetHorAligment(HorAligment.left)
        richText:SetVerAligment(VerAligment.top)
        
        --创建一个button
        local richTextSize = richText:GetSize()
        
        --获得button，并且设置区域
        local button = wolf.UnitUIMgr:GetUINode(panel, "btn")
        button:UseCloneControlData()
        local button_data = button:GetDataUI()
        button_data:SetWidth(270)
        button_data:SetHeight(65)
        button:SetControl(button_data)
        button:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, MissionClick)
        
        local text_height = richTextSize.y + offsetHeight
        if text_height > 34 then
            text_height = 68 - text_height / 2
        else
            text_height = 34
        end
        --获得text，设置内容
        local text = wolf.UnitUIMgr:GetUINode(panel, "btn/text")
        UIHelper.SetUISize(text, cc.p(richTextSize.x - dis, text_height))
        text:SetLocalPos(cc.p(10,offsetHeight / 2 + tempHeight / 2))
        text:SetTextStr(str)

        --背景
        local bg = wolf.UnitUIMgr:GetUINode(panel, "btn/bg")
        bg:UseCloneControlData()
        local bg_data = bg:GetDataUI()
        bg_data:SetWidth(MissionBarConstant.BarWidth)
        bg_data:SetHeight(68)
        bg:SetControl(bg_data)
        bg:SetImageInfo(bg_name)
        richText:UnActive()

        -- if taskInfo.completed then
        --     for i=1,2 do
        --         local line = wolf.UnitUIMgr:GetUINode(panel, "btn/line_"..i)
        --         line:UseCloneControlData()
        --         local bg_data = line:GetDataUI()
        --         bg_data:SetWidth(MissionBarConstant.BarWidth)
        --         bg_data:SetHeight(68)
        --         line:SetControl(bg_data)
        --         line:SetImageInfo("shijie_renwu_wancheng")
        --         line:Show()
        --     end
        -- end
        
        return richTextSize
end

--任务完成特效动画
function MissionBar.PlayCompleteEffect(node,bg_node,richTextSize)
    local offsetHeight = 0
    local tempHeight = 0
    local xTime = MissionBarConstant.BarWidth / MissionBarConstant.ParticleSpeed
    local yTime = richTextSize.y / MissionBarConstant.ParticleSpeed
    local moveAction1 = wolf.DoMoveTo:Create(xTime, cc.p(-32 + MissionBarConstant.BarWidth, -32))
    local mvoeActoin2 = wolf.DoMoveTo:Create(yTime, cc.p(-32 + MissionBarConstant.BarWidth, 68 - 32))
    local moveAction3 = wolf.DoMoveTo:Create(xTime, cc.p(-32, 68 - 32))
    local mvoeActoin4 = wolf.DoMoveTo:Create(yTime, cc.p(-32, -32 ))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    node:RemoveAllAction()
    node:SetLocalPos(cc.p(-32,-32))
    node:Show()
    node:RunAction(repeatForver)
    local moveAction1 = wolf.DoMoveTo:Create(xTime, cc.p(-32 + MissionBarConstant.BarWidth, -32))
    local mvoeActoin2 = wolf.DoMoveTo:Create(yTime, cc.p(-32 + MissionBarConstant.BarWidth, 68 - 32))
    local moveAction3 = wolf.DoMoveTo:Create(xTime, cc.p(-32, 68 - 32))
    local mvoeActoin4 = wolf.DoMoveTo:Create(yTime, cc.p(-32, -32 ))
    local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
    local repeatForver = wolf.DoRepeatForever:Create(sequence)
    bg_node:RemoveAllAction()
    bg_node:SetLocalPos(cc.p(-32,-32))
    bg_node:Show()
    bg_node:RunAction(repeatForver)
    -- return repeatForver
end

function MissionBar.PlayNewEffect( item,taskInfo )
    local effect = wolf.UnitUIMgr:GetUINode(item, "particle_2")
    local label = wolf.UnitUIMgr:GetUINode(item, "label")
    label:RemoveAllAction()
    label:Hide()
    if taskInfo.completed then
        effect:SetImageFileInfo(MissionBarConstant.FinishEffectFileName)
        effect:SetImageInfo(MissionBarConstant.FinishEffectImageName)
        label:SetTextStr("mission_bar_finish_tip")
    else
        effect:SetImageFileInfo(MissionBarConstant.NewEffectFileName)
        effect:SetImageInfo(MissionBarConstant.NewEffectImageName)
        label:SetTextStr("mission_bar_new_tip")
        --任务新增音效
        AudioMgr.PlaySound(AudioMgr.UISound.NewTask)
    end
    label:Show()
    effect:SetLocalPos(cc.p(MissionBarConstant.BarWidth + 20 - effect:GetSize().x / 2, item:GetSize().y / 2 - 10 - effect:GetSize().y/2))
    label:SetLocalPos(cc.p(effect:GetLocalPos().x + effect:GetSize().x / 2 - label:GetSize().x / 2,label:GetLocalPos().y))
    local image = effect:GetImage()
    image = image:GetDragonBones()
    if image then
        image:AddEventLua(Evt.Evt_Core_DB_START, function() taskInfo.isNew = false end)
        image:AddEventLua(Evt.Evt_Core_DB_COMPLETE, function() label:Hide() end)
    end
end

function MissionBar.ShowSoftGuide()
    if MissionBar.ivguide and MissionBar.isshow == false then
        if WTag.SOFE_LEVEL_1[PlayerData.player_lv] then
            WFogMgr.CloseSoftGuide()
            WRydMgr.ShowTaskRyd(WRydMgr.ID.RENWU,MissionBar.ivguide,"world_ryd_task",true)
            MissionBar.isshow = true
        else
            WRydMgr.CloseTaskRyd(WRydMgr.ID.RENWU)
            MissionBar.isshow =false
        end
    end
end

function MissionBar.CloseSoftGuide()
    WRydMgr.CloseTaskRyd(WRydMgr.ID.RENWU)
    MissionBar.isshow = false
end

function MissionBar.CheckShowSoftGuide()
    if GuideMgr.inGuide == false then
        MissionBar.ShowSoftGuide()
    end
end

function MissionBar.CheckCompleteMissionTrack( mission_info )
    --1,7级迷雾
    if tonumber(mission_info.taskType) == 3 and tonumber(mission_info.taskId) == 10007 then
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.FTUE, TrackerMgr.UserEventKey.FtueFinishForceGuide)
    elseif tonumber(mission_info.taskType) == 3 and tonumber(mission_info.taskId) == 10001 then
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.FTUE, TrackerMgr.UserEventKey.FtueGetRwd)
    end
    TrackerMgr.CalCustomTrackFunc("RecordingTask",mission_info)
end

function MissionBar.CheckUndoMissionTrack( mission_info )
    if tonumber(mission_info.taskType) == 3 and tonumber(mission_info.taskId) == 10001 then
        TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.FTUE, TrackerMgr.UserEventKey.FtueAtkFog1)
    end
end
