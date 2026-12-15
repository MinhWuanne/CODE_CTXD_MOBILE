local FeatView = class("FeatView")

function FeatView:ctor(  )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/feats.layout",true)
    wolf.UnitUIMgr:GetInstance():HideUI(self.ui)

    local layout_box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_box")
    self:HideRewards()
    layout_box:Hide()

    local btn_kaiqi1 = wolf.UnitUIMgr:GetUINode(layout_box, "panel_box/btn_kaiqi1")
    btn_kaiqi1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        FeatMgr.TryToOpenJungongChest(1)
    end)

    local btn_kaiqi2 = wolf.UnitUIMgr:GetUINode(layout_box, "panel_box/btn_kaiqi2")
    btn_kaiqi2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        FeatMgr.TryToOpenJungongChest(10)
    end)

    local btn_close = wolf.UnitUIMgr:GetUINode(layout_box, "panel_box/btn_close")
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:HideBoxPanel()
    end)

    btn_close = wolf.UnitUIMgr:GetUINode(layout_box, "panel_reward/btn_close")
    btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:HideRewards()
    end)

    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    layout_feats:Hide()

    local btn_refresh = wolf.UnitUIMgr:GetUINode(layout_feats, "btn_refresh")
    btn_refresh:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,FeatMgr.TryToRefreshDaily)

    local btn_rank = wolf.UnitUIMgr:GetUINode(layout_feats, "btn_rank")
    btn_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,FeatMgr.EnterRankView)

    local btn_help = wolf.UnitUIMgr:GetUINode(layout_feats, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRule()
    end)

    local box = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_box/box_feat")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowMissionItem(event,nil)
    end)

    local tab_feat = wolf.UnitUIMgr:GetUINode(layout_feats, "tab_feat")
    tab_feat:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function ( event )
            local idx = event:GetData_int()
            self:ChangeView(idx)
            FeatMgr.SwitchView(idx + 1)
    end)
    tab_feat:InitTab(0)

    local btn_box = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_feat_box/btn_box")
    btn_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, FeatMgr.TryToEnterBoxView)

    self.effects = wolf.UnitUIMgr:GetUINode(layout_feats, "img_effect")
    self.matter_effect = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_matter/matter_effect")
    self.effects:Hide()
    self.matter_effect:Hide()

end

function FeatView:Destroy(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function FeatView:ChangeView( index )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local tab_feat = wolf.UnitUIMgr:GetUINode(layout, "tab_feat")
    local tabItem = nil
    for i=0,1 do
        tabItem = tab_feat:GetTabControl(i)
        local Label_text = wolf.UnitUIMgr:GetUINode(tabItem, "Label_text")
        local Label_text_light = wolf.UnitUIMgr:GetUINode(tabItem, "Label_text_light")
        local img_light = wolf.UnitUIMgr:GetUINode(tabItem, "img_light")
        local x = 19
        img_light:Hide()
        
        if i == index then
            Label_text:Hide()
            Label_text_light:Show()
            local pos = tabItem:GetLocalPos()
            tabItem:SetLocalPos(cc.p(10,pos.y))
            -- x = 27
        else
            Label_text:Show()
            Label_text_light:Hide()
            local y = tabItem:GetLocalPos().y
            tabItem:SetLocalPos(cc.p(18,y))
        end
        Label_text:SetLocalPos(cc.p(x,Label_text:GetLocalPos().y))
    end
end

function FeatView:RefrshViewByType( type,data )
    local count = #data.dailyQuestInfo.questList
    local Layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    Layout_feats:Show()

    self:UpdataTopUI(data.dailyQuestInfo)

    local box = wolf.UnitUIMgr:GetUINode(Layout_feats, "panel_box/box_feat")--panel_box
    box:SetItemNum(count)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)

    self:UpdataBoxHonorPanel(data.honorInfo)
end
function FeatView:ShowMissionItem( evt,index,text )
    local idx = nil
    local ui = nil

    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")

    local box = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_box/box_feat")

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end

    local data = FeatMgr.GetHonorInfoByIndex(idx + 1)
    local isNew = data.isNew
    local taskId = data.taskId
    local name = data.name
    local icon = data.icon
    local state = data.state
    local completed = data.completed
    local expireMin = data.expireMin
    local taskType = data.taskType
    local taskId = data.taskId
    local taskInfo = {}
    taskInfo.completed = data.requestList[1].completed
    taskInfo.requestName = data.requestList[1].requestName
    taskInfo.currVal = data.requestList[1].currVal
    taskInfo.needVal = data.requestList[1].needVal
    taskInfo.requestId = data.requestList[1].requestId
    local img_bg = wolf.UnitUIMgr:GetUINode(ui, "img_bg")
    local label_mission_tip = wolf.UnitUIMgr:GetUINode(img_bg, "label_mission_tip")
    label_mission_tip:SetTextStr(taskInfo.requestName)

    local timer_left = wolf.UnitUIMgr:GetUINode(img_bg, "timer_left")
    self:SetTimerUI(timer_left,expireMin)

    local label_progress = wolf.UnitUIMgr:GetUINode(img_bg, "label_progress")

    local label_progress_value = wolf.UnitUIMgr:GetUINode(img_bg, "label_progress_value")
    label_progress_value:SetTextStr(taskInfo.currVal.."/"..taskInfo.needVal)

    local img_text_bg = wolf.UnitUIMgr:GetUINode(img_bg, "img_text_bg")
    if index then
        local pos = img_text_bg:GetWorldPos()
        pos.x = pos.x + img_text_bg:GetSize().x * img_text_bg:GetWorldScale().x / 2
        MessageInfo.ShowMsg(text,"ui_content_special",pos)
    end

    local rich_reward = wolf.UnitUIMgr:GetUINode(img_text_bg, "rich_reward")
    local tips = Utils.GenerateHtmlStr(
            {"mission_mission_feat", "ui_content5", 25},
            {"+"..data.rewardList[1].num, "ui_green", 25}
        )
    rich_reward:SetTextStr(tips)

    local img_progress_bg = wolf.UnitUIMgr:GetUINode(img_bg, "img_progress_bg")
    local progressBar = wolf.UnitUIMgr:GetUINode(img_progress_bg, "progressBar_wei_exp")

    if  FeatMgr.view_type == FeatMgr.viewTypes.HonorBasic then
        img_progress_bg:Show()
        progressBar:SetMaxNum(taskInfo.needVal)
        progressBar:SetCurNum(taskInfo.currVal, true)
        label_progress_value:SetLocalPos(cc.p(label_progress_value:GetLocalPos().x,250))
        label_progress:SetLocalPos(cc.p(label_progress:GetLocalPos().x,250))
        img_text_bg:SetLocalPos(cc.p(img_text_bg:GetLocalPos().x,155))
    else
        img_progress_bg:Hide()
        label_progress_value:SetLocalPos(cc.p(label_progress_value:GetLocalPos().x,324))
        label_progress:SetLocalPos(cc.p(label_progress:GetLocalPos().x,324))
        img_text_bg:SetLocalPos(cc.p(img_text_bg:GetLocalPos().x,230))
    end

    local img_finish_tip = wolf.UnitUIMgr:GetUINode(img_bg, "img_finish_tip")
    img_finish_tip:Hide()

    local Panel_reward_item = wolf.UnitUIMgr:GetUINode(img_bg, "Panel_reward_item")
    self:LayoutRewardItems(data.rewardList,Panel_reward_item)

    local container_btn = wolf.UnitUIMgr:GetUINode(img_bg, "container_btn")
    local btn_func = nil

    if missionStates then
        state = missionStates.state or state
        completed = missionStates.completed or completed
    end

    container_btn:SetUIState(true)
    container_btn:Show()
    local b_state = true
    local text = nil
    if state == 1 then
        container_btn:SetIndex(0)
        btn_func = function (  )
            FeatMgr.TryToAcceptQuest(idx + 1)
        end
        text = "town_hall_info_9"
        if FeatMgr.view_type == FeatMgr.viewTypes.HonorBasic then
            container_btn:SetIndex(2)
            b_state = false
            btn_func = function (  )
                FeatMgr.TryToFinish(idx + 1)
            end
            text = "san_slg_ui_btn_lingqu"
        end

    --已经领取
    elseif state == 3 then
        container_btn:Hide()
        img_finish_tip:Show()
        text = "town_hall_info_9"
    elseif completed then
        container_btn:SetIndex(2)
        text = "san_slg_ui_btn_lingqu"
        btn_func = function (  )
            FeatMgr.TryToFinish(idx + 1)
        end
    else
        container_btn:SetIndex(1)
        text = "san_slg_common_cancel"
        btn_func = function (  )
            FeatMgr.TryToCancelQuest(idx + 1)
        end
        if FeatMgr.view_type == FeatMgr.viewTypes.HonorBasic then 
            container_btn:SetIndex(2)
            text = "town_hall_info_9"
            b_state = false
            btn_func = function (  )
                FeatMgr.TryToFinish(idx + 1)
            end
        end
    end
    b_state = true
    local btn = container_btn:GetCurControl()
    wolf.UnitUIMgr:GetUINode(btn, "btn"):SetUIState(b_state)
    -- btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,btn_func)
    UIbtn.MakeBtn(btn, text, btn_func)
end

function FeatView:LayoutRewardItems( rewards,root )
    local count = #rewards - 1
    count =  math.min(3,count)
    local img_reward_bg = root
    local reward_item = wolf.UnitUIMgr:GetUINode(img_reward_bg, "common_item_90_1")
    reward_item:Show()

    local itemSize = reward_item:GetSize().x - 10
    local interval = 20
    local totalWidth = itemSize * count + interval * (count - 1)
    local maxAvailableWidth = root:GetSize().x
    local availableWidth = root:GetSize().x
    availableWidth = math.min(maxAvailableWidth,availableWidth)
    UIHelper.SetUISize(img_reward_bg,availableWidth,img_reward_bg:GetSize().y)
    -- local label_pos = label_drop_tip:GetLocalPos()
    --Bg的位置偏移
    local pos_img = img_reward_bg:GetLocalPos()
    print("LayoutRewardItems")

    local posX = availableWidth / 2 - totalWidth / 2 
    local pos = reward_item:GetLocalPos()
    local itemInfo = nil

    for idx=1,3 do
        reward_item = wolf.UnitUIMgr:GetUINode(img_reward_bg, "common_item_90_"..idx)

        if idx  <= count then
            itemInfo = rewards[idx + 1]
            UIicon.SetItem(reward_item, UIicon.SacrificeRwdData(itemInfo))
            posX = posX
            reward_item:SetLocalPos(cc.p(posX,pos.y))
            reward_item:Show()
            posX = posX + itemSize + interval
        else
            reward_item:Hide()
        end
    end
end

function FeatView:UpdataTopUI( data )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local panel_feat_box = wolf.UnitUIMgr:GetUINode(layout, "panel_feat_box")--
    local label_left_times = wolf.UnitUIMgr:GetUINode(panel_feat_box, "label_left_times")
    local label_refresh_times = wolf.UnitUIMgr:GetUINode(panel_feat_box, "label_refresh_times")
    local btn_refresh = wolf.UnitUIMgr:GetUINode(layout, "btn_refresh")
    local label_quest_tip = wolf.UnitUIMgr:GetUINode(panel_feat_box, "img_bg/label")
    if not data.honorQuestAcceptTimes then
        label_left_times:Hide()
        label_refresh_times:Hide()
        btn_refresh:Hide()
        label_quest_tip:Show()
        return
    else
        label_left_times:Show()
        label_refresh_times:Show()
        btn_refresh:Show()
        label_quest_tip:Hide()
    end

    local label = wolf.UnitUIMgr:GetUINode(label_left_times, "label")
    label:SetTextStr(tostring(data.maxHonorQuestAcceptTimes - data.honorQuestAcceptTimes))
    local label_time = wolf.UnitUIMgr:GetUINode(label_refresh_times, "label_time")
    label_time:Show()
    local timer = wolf.UnitUIMgr:GetUINode(label_time, "timer")
    local left = data.refreshTimes == data.maxRefreshTimes and 0 or data.addTimesLeftMilsec
    self:SetTimerUI(timer,left)

    if left == 0 then
        label_time:Hide()
    end

    label = wolf.UnitUIMgr:GetUINode(label_refresh_times, "label")
    label:SetTextStr(tostring(data.refreshTimes))
end

function FeatView:UpdataBoxHonorPanel( datas )
    if not datas then
        return
    end

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local panel_feat_box = wolf.UnitUIMgr:GetUINode(layout, "panel_feat_box")
    
    local label_chest_num = wolf.UnitUIMgr:GetUINode(panel_feat_box, "btn_box/img_label_bg/label")
    local img_progress_bg = wolf.UnitUIMgr:GetUINode(panel_feat_box, "img_progress_bg")

    local progressBar = wolf.UnitUIMgr:GetUINode(img_progress_bg, "progressBar")
    local cur = datas.honor
    local max = datas.honorSection[5].honor
    progressBar:SetMaxNum(max)
    local box = nil
    local line = nil
    local label = nil
    local chest = ValueModify.GetValue(ValueModify.type.honorChest) --datas.chestNum
    local progress_bg_size = img_progress_bg:GetSize()
    local x = 0
    local y = 0
    local interval = 1 / 5  * progress_bg_size.x
    local honor = max / 5
    local idx = 0
    for i=1,5 do
        local data = datas.honorSection[i]
        box = wolf.UnitUIMgr:GetUINode(img_progress_bg, "img_box_"..i)
        label = wolf.UnitUIMgr:GetUINode(box, "label")
        label:SetTextStr("X"..tostring(data.chestNum))
        if data.honor > cur then
            box:SetImageInfo("baoxiang2")
        else
            box:SetImageInfo("baoxiang3")
            idx = i
        end
        x = i * interval
        y = box:GetLocalPos().y
        box:SetLocalPos(cc.p(x - box:GetSize().x / 2,y))

        line = wolf.UnitUIMgr:GetUINode(img_progress_bg, "img_line_"..i)
        y = line:GetLocalPos().y
        line:SetLocalPos(cc.p(x - line:GetSize().x / 2,y))
        label = wolf.UnitUIMgr:GetUINode(line, "label")
        label:SetTextStr(tostring(data.honor))
    end
    local next_idx = (idx + 1) % 5
    if next_idx == 0 then
        next_idx = 5
    end
    local _cur = math.min(cur,max)
    local last = 0
    if idx > 0 then
        last = datas.honorSection[idx].honor
    end
    local progress_value = idx * (max / 5) + (_cur - last) / (datas.honorSection[next_idx].honor - last) * honor
    progressBar:SetCurNum(progress_value, true)
    print(progress_value)
    local img_feat = wolf.UnitUIMgr:GetUINode(layout, "img_feat")
    local label_value = wolf.UnitUIMgr:GetUINode(img_feat, "label_value")
    label_value:SetTextStr(tostring(cur))

    label_chest_num:SetTextStr("X"..tostring(chest))

end

function FeatView:UpdataLevelAndExp( )
    if not self.isShowBox then
        return
    end

    local exp = ValueModify.GetValue(ValueModify.type.player_exp)
    local maxExp = ValueModify.GetValue(ValueModify.type.next_Lv_exp)
    local level = ValueModify.GetValue(ValueModify.type.player_lv)

    local layout_box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_box")
    local panel_box = wolf.UnitUIMgr:GetUINode(layout_box, "panel_box")

    local progressBar = wolf.UnitUIMgr:GetUINode(layout_box, "progressBar_wei_exp")
    progressBar:SetMaxNum(maxExp)
    progressBar:SetCurNum(exp, true)

    local label = wolf.UnitUIMgr:GetUINode(progressBar, "label")
    label:SetTextStr(exp.."/"..maxExp)

    local label_lv = wolf.UnitUIMgr:GetUINode(progressBar, "label_lv")
    label_lv:SetTextStr(tostring(level))
end

function FeatView:ShowHornorEffects( idx )
    self.matter_effect:Show()
    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local box = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_box/box_feat")
    local item = box:GetItemControl(idx - 1)
    local img_text_bg = wolf.UnitUIMgr:GetUINode(item, "img_bg/img_text_bg")
    local pos = img_text_bg:GetWorldPos()
    pos.x = pos.x + img_text_bg:GetSize().x * img_text_bg:GetWorldScale().x / 2
    MessageInfo.ShowMsg("feat_recv_tip","ui_content_special",pos)
    local container_btn = wolf.UnitUIMgr:GetUINode(item, "img_bg/container_btn")
    local btn = container_btn:GetCurControl()
    self:ShowUpEffects( btn )
end

function FeatView:ShowUpEffects( btn )
    local pos = btn:GetWorldPos()
    local size = btn:GetSize()
    size.x = size.x * btn:GetWorldScale().x
    size.y = size.y * btn:GetWorldScale().y
    self.effects:SetWorldPos(cc.p(pos.x + size.x / 2 - self.effects:GetSize().x / 2 * self.effects:GetWorldScale().x,pos.y - self.effects:GetSize().y * 0.4 * self.effects:GetWorldScale().y))
    self.effects:Show()
    local durtion = 0.3
    local up = wolf.DoEaseInOut:Create(wolf.DoMoveBy:Create(durtion , cc.p(0,btn:GetSize().y * 2)),0.15)
    local delay = wolf.DoDelayTime:Create(0.2)
    local move = wolf.DoCallFunc:Create(function (  )
        self:MoveToHonorPrograssBar()
    end)
    local effects = {up,delay,move}
    local action = wolf.DoSequence:Create(unpack(effects))
    self.effects:RunAction(action)
end

function FeatView:ShowBtnEffects( btn )

    --还原位置和缩放
    local pos = btn.pos
    if not pos then
        pos = btn:GetLocalPos()
        btn.pos = pos
    end

    btn:SetLocalPos(pos)
    

    local scale = btn.scale

    if not scale then
        scale = btn:GetLocalScale()
        btn.scale = scale
    end
    btn:SetLocalScale(scale)

    local scale_max = 1.4
    local scale_min = 0.6
    local decay = 0.8

    --缩放

    local scale_acts = {}

    for i=1,2 do
        local scaleAction1 = wolf.DoScaleTo:Create(duration, scale.x,scale.y * scale_min * math.pow(decay,i - 1))
        local easeScaleAction1 = wolf.DoEaseInOut:Create(scaleAction1, 2)
        scale_acts[#scale_acts + 1] = easeScaleAction1

        local scaleAction2 = wolf.DoScaleTo:Create(duration, scale.x,scale.y * scale_max * math.pow(decay,i - 1))
        local easeScaleAction2 = wolf.DoEaseInOut:Create(scaleAction2, 2)
        scale_acts[#scale_acts + 1] = easeScaleAction2

        local scaleAction = wolf.DoScaleTo:Create(duration, scale.x,scale.y)
        local easeScaleAction = wolf.DoEaseInOut:Create(scaleAction, 2)
        scale_acts[#scale_acts + 1] = easeScaleAction

        local delay = wolf.DoDelayTime:Create(0.1)
        scale_acts[#scale_acts + 1] = delay
    end
    --wolf.DoSpawn:Create(easeMoveAction, easeScaleAction)
    local seq_scale = wolf.DoSequence:Create(unpack(scale_acts))


    --位移
    local move_max = 20
    local move_min = -10
    local move_acts = {}

    for i=1,2 do
        local moveAction1 = wolf.DoMoveTo:Create(duration, cc.p(pos.x,pos.y + move_min * math.pow(decay,i - 1)))
        local easeMoveAction1 = wolf.DoEaseInOut:Create(moveAction1, 2)
        move_acts[#move_acts + 1] = easeMoveAction1

        local moveAction2 = wolf.DoMoveTo:Create(duration, cc.p(pos.x,pos.y + move_max * math.pow(decay,i - 1)))
        local easeMoveAction2 = wolf.DoEaseInOut:Create(moveAction2, 2)
        move_acts[#move_acts + 1] = easeMoveAction2

        local moveAction = wolf.DoMoveTo:Create(duration, cc.p(pos.x,pos.y))
        local easeMoveAction = wolf.DoEaseInOut:Create(moveAction, 2)
        move_acts[#move_acts + 1] = easeMoveAction

        local delay = wolf.DoDelayTime:Create(0.1)
        move_acts[#move_acts + 1] = delay
    end
    local seq_move = wolf.DoSequence:Create(unpack(move_acts))

    local spawn = wolf.DoSpawn:Create(seq_scale, seq_move)

    local action = wolf.DoRepeatForever:Create(spawn)
    btn:RunAction(action)
    -- local pos = btn:GetWorldPos()
    -- local size = btn:GetSize()
    -- size.x = size.x  * 0.9
    -- size.y = size.y  * 0.85
    -- self.effects:SetWorldPos(cc.p(pos.x  - self.effects:GetSize().x / 2 * self.effects:GetWorldScale().x,pos.y - self.effects:GetSize().y * 0.4 * self.effects:GetWorldScale().y))
    -- self.effects:Show()
    -- local durtion = 0.55
    -- local right = wolf.DoMoveBy:Create(durtion, cc.p(size.x,0))
    -- local up = wolf.DoMoveBy:Create(durtion - 0.2, cc.p(0,size.y))
    -- local left = wolf.DoMoveBy:Create(durtion, cc.p(-size.x,0))
    -- local move = wolf.DoCallFunc:Create(function (  )
    --     self:MoveToHonorPrograssBar()
    -- end)
    -- local effects = {right,up,left,move}
    -- local action = wolf.DoSequence:Create(unpack(effects))
    -- self.effects:RunAction(action)
end

function FeatView:MoveToHonorPrograssBar(  )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local panel_feat_box = wolf.UnitUIMgr:GetUINode(layout, "panel_feat_box")
    
    local img_progress_bg = wolf.UnitUIMgr:GetUINode(panel_feat_box, "img_progress_bg")
    local progressBar = wolf.UnitUIMgr:GetUINode(img_progress_bg, "progressBar")
    local scale = progressBar:GetPercentage()
    local size = progressBar:GetSize().x * scale * progressBar:GetWorldScale().x
    local pos = cc.p(progressBar:GetWorldPos().x + size - self.effects:GetSize().x / 2 * self.effects:GetWorldScale().x,progressBar:GetWorldPos().y - self.effects:GetSize().y / 2 * self.effects:GetWorldScale().y)
    local orgin_pos = self.effects:GetLocalPos()
    self.effects:SetWorldPos(pos)
    pos = self.effects:GetLocalPos()
    self.effects:SetLocalPos(orgin_pos)
    local move = wolf.DoMoveTo:Create(1.0, pos)
    local change = wolf.DoCallFunc:Create(function (  )
        self:ChangeHornor()
    end)
    local delay = wolf.DoDelayTime:Create(0.3)
    local actions = {move,delay,change}
    local action = wolf.DoSequence:Create(unpack(actions))
    self.effects:RunAction(action)
end

function FeatView:ChangeHornor( )
    self.effects:Hide()
    self.matter_effect:Hide()
    FeatMgr.dataMgr:LoadDailyInfo()
    FeatMgr.networkOperationQueue[#FeatMgr.networkOperationQueue + 1] = FeatMgr.ShowView
end

function FeatView:ShowBoxPanel( data )

    local layout_box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_box")
    local panel_box = wolf.UnitUIMgr:GetUINode(layout_box, "panel_box")

    local rich_remain_box_tip = wolf.UnitUIMgr:GetUINode(panel_box, "img_text_bg/rich_remain_box_tip")
    local tips = Utils.GenerateHtmlStr(
            {"feat_chest_num", "ui_content", 25},
            {tostring(data.chest), "ui_green", 25}
        )
    rich_remain_box_tip:SetTextStr(tips)


    layout_box:Show()
    self.isShowBox = true

    --人物经验
    self:UpdataLevelAndExp()
end


function FeatView:HideBoxPanel(  )
    local layout_box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_box")
    layout_box:Hide()

    self:HideRewards()

    self.isShowBox = false
end

function FeatView:ShowRewards( datas )
    -- print("ShowRewards")
    -- print(datas)
    local rewards = datas.rewardList
    local criticals = datas.critical
    local layout_box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_box")
    local panel_box = wolf.UnitUIMgr:GetUINode(layout_box, "panel_box")
    panel_box:Hide()
    local panel_reward = wolf.UnitUIMgr:GetUINode(layout_box, "panel_reward")
    local container = wolf.UnitUIMgr:GetUINode(panel_reward, "container")

    local idx = nil
    local count = #rewards
    if count > 1 then
        idx = 0
    else
        idx = 1
    end
    container:SetIndex(idx)

    local box = container:GetCurControl()
    local function ItemShow(event)
        local box_item = event:GetData_object()
        local index = box_item:GetIndex() + 1
        local ui = box_item:GetUIControl()

        local datas = rewards[index]
        local data = datas [1]

        if not data.intro then
            data = datas [2]
        end
        local parent = wolf.UnitUIMgr:GetUINode(ui, "Panel_pic/fb_item_120")
        wolf.UnitUIMgr:GetUINode(ui, "Panel_name"):Hide()
        
        local item = wolf.UnitUIMgr:GetUINode(parent, "common_item_120")
        if not item then
            item = wolf.UnitUIMgr:CreateUITemplate("common_item_120")
        end
        parent:AddChild(item)
        UIicon.SetItem(item, UIicon.SacrificeRwdData(data))
        -- pic:SetLocalAlpha(0)
        -- name:SetLocalAlpha(0)

        local label_critical = wolf.UnitUIMgr:GetUINode(ui, "Panel_pic/label_critical")
        local critical = criticals[index] or 0
        if critical > 0 then
            local text_num = wolf.TranslateMgr:GetInstance():GetText("battle_begin_fog_level_"..(critical))
            local text_critical = text_num..wolf.TranslateMgr:GetInstance():GetText("feat_chest_reward_critical")
            label_critical:SetTextStr(text_critical)
        else
            label_critical:SetTextStr(" ")
        end
    end

    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ItemShow)
    box:SetItemNum(count)
    local times = 1
    local btn_text = "feat_open_chest_1"
    if count > 1 then
        self:SetRewardBoxPos(box,count)
        times = 10
        btn_text = "feat_open_chest_10"
    end
    
    local btn_ok = wolf.UnitUIMgr:GetUINode(panel_reward, "btn_ok")
    btn_ok:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        FeatMgr.TryToOpenJungongChest(times)
    end)
    local label =  wolf.UnitUIMgr:GetUINode(btn_ok, "label")
    label:SetTextStr(btn_text)

    local btn_cancel = wolf.UnitUIMgr:GetUINode(panel_reward, "btn_cancel")
    btn_cancel:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:HideRewards()
    end)
    panel_reward:Show()
end

function FeatView:SetRewardBoxPos( box,itemCount )
    local x = -468
    local size = box:GetSize()
    local item = box:GetItemControl(0)
    local itemSize = item:GetSize()
    local offset = 0
    if itemCount < 5 then
        offset = size.x / 2 - ( itemCount * itemSize.x ) / 2
    end
    
    box:SetLocalPos(cc.p(x + offset,box:GetLocalPos().y))
end

function FeatView:HideRewards(  )
    local layout_box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_box")
    local panel_box = wolf.UnitUIMgr:GetUINode(layout_box, "panel_box")
    panel_box:Show()
    local panel_reward = wolf.UnitUIMgr:GetUINode(layout_box, "panel_reward")
    panel_reward:Hide()
    UpgradeMgr.SetLevelUpState(true)
end

function FeatView:SetTimerUI( ui_timer,leftTime )
    if not leftTime or leftTime <= 0 then
        ui_timer:Hide()
        return
    end
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, nil)
    local totalMilsec = 2 * 24 * 3600 * 1000
    ui_timer:Show()
    ui_timer:SetProgressTime(totalMilsec/1000)
    ui_timer:SetMaxNum(totalMilsec)
    ui_timer:SetCurNum(leftTime, true)
    ui_timer:SetCurNum(0, false)
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ( ... )

    end)
end

--规则
local FeatRule = {}
FeatRule.Constant = 
{
    MaxRule = 6, --规则的条数
    RuleContentPageWidth = 980,
    RuleContentSize = 30,
}

function FeatView:ShowRule()
    PageMgr.OpenView("src.app.feats.view.FeatsRule", nil,{self.ui})
end

function FeatView:HideRule()
    
end

function FeatView:GetMissionBtn( idx )
    local layout_feats = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_feats")
    local box = wolf.UnitUIMgr:GetUINode(layout_feats, "panel_box/box_feat")
    idx = idx - 1
    local item = box:GetItemControl(idx)
    local ui = item

    local container_btn = wolf.UnitUIMgr:GetUINode(ui, "img_bg/container_btn")
    local btn = container_btn:GetCurControl()
    --btn = wolf.UnitUIMgr:GetUINode(btn, "btn")
    return btn
end

return FeatView