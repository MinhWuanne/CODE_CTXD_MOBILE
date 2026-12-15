local GeneralActView = class("GeneralActView")

function GeneralActView:ctor()
    self.champId = nil
    self.coinNum = 0
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/activity_general.layout")        
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout")
    local close_btn         = wolf.UnitUIMgr:GetUINode(self.ui, "close_btn")
    close_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.CloseView()
    end)
    local panel_activity    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_activty")
    self.panel_has          = wolf.UnitUIMgr:GetUINode(panel_activity, "panel_has")
    self.label_time         = wolf.UnitUIMgr:GetUINode(panel_activity, "time_tip_bg/label_timer")
	self.box_info           = wolf.UnitUIMgr:GetUINode(panel_activity, "box_info")
    self.box_info:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,function ( evt )
        self:ShowInfoItem(evt)
    end)
    self.panel_button1      = wolf.UnitUIMgr:GetUINode(panel_activity, "panel_button_1")
    local btn_draw          = wolf.UnitUIMgr:GetUINode(self.panel_button1, "btn_draw")
    UIbtn.MakeBtn(btn_draw, "generals_activity_draw_one", function() self:PrepareDraw(1) end)

    self.panel_button2      = wolf.UnitUIMgr:GetUINode(panel_activity, "panel_button_2")
    local btn_draw          = wolf.UnitUIMgr:GetUINode(self.panel_button2, "btn_draw")
    UIbtn.MakeBtn(btn_draw, "generals_activity_draw_ten", function() self:PrepareDraw(10) end)

    self.label_score        = wolf.UnitUIMgr:GetUINode(panel_activity, "panel_box/label_score/label_value")

    self.img_general        = wolf.UnitUIMgr:GetUINode(panel_activity, "img_general")
    self.btn_lookattr       = wolf.UnitUIMgr:GetUINode(self.img_general, "btn_lookattr")
    self.btn_lookattr:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(self.champId))
    end)

    self.box_chest          = wolf.UnitUIMgr:GetUINode(panel_activity, "panel_box/box")
    self.box_chest:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,function ( evt )
        self:ShowChestItem(evt)
    end)
    self.ui:Hide()
end

function GeneralActView:ReStart(  )
    self:Start(self.id)
end

function GeneralActView:Intent(  )
    self:Start(self.id)
end

function GeneralActView:Start( id )
    print("GeneralActView----------------->Start")
    self.id = id
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            self.champId = data.champId
            self.coinNum = data.coinNum or 0
            self:UpdateView(data)
        elseif not self.ui:IsVisible() then
            PageMgr.CloseView()
        end
    end

    local ret = Network.Send_A("seekHero@getInfo",{["activityId"] = id},recv)

end

function GeneralActView:Over()
    print("GeneralActView----------------->Over")
    self:ClearTimer()
    -- UICreature.Release("GeneralActView", self.img_general)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function GeneralActView:UpdateView( datas )
    local time  = datas.endTime - datas.startTime
    time        = datas.leftTime
    self:UpdateTime(time)
    local score = datas.currentScore
    local coinNum = datas.coinNum or 0
    self.isFree = datas.freeTimes and datas.freeTimes > 0
    self:SetScore(score)
    print("-------------------------------------------<><")
    local pic = HeroConfig.GetName(datas.champId, target)
    print("-------------------------------------------<><" .. pic)
    self.img_general:SetImageInfo(pic)
    -- UICreature.Set("GeneralActView", self.img_general, false, datas.champId, nil, true, nil, true)

    local label_price = wolf.UnitUIMgr:GetUINode(self.panel_button1, "label_price")
    local tip = nil
    if self.isFree then
        tip = string.format(Utils.GetString("generals_activity_draw_free"),tostring(datas.freeTimes))
    else
        tip = string.format(Utils.GetString("generals_activity_cost_tip"),tostring(datas.perCost))
    end
    label_price:SetTextStr(tip)
    self.perCost = datas.perCost
    local img_red = wolf.UnitUIMgr:GetUINode(self.panel_button1, "img_red")
    if not self.isFree and self.perCost >= coinNum then
        img_red:Hide()
    else
        img_red:Show()
    end

    local label_price = wolf.UnitUIMgr:GetUINode(self.panel_button2, "label_price")
    label_price:SetTextStr(string.format(Utils.GetString("generals_activity_cost_tip"),tostring(datas.tenCost)))
    self.tenCost = datas.tenCost
    local img_red = wolf.UnitUIMgr:GetUINode(self.panel_button2, "img_red")
    if self.tenCost >= coinNum then
        img_red:Hide()
    else
        img_red:Show()
    end

    local label_tip = wolf.UnitUIMgr:GetUINode(self.panel_button2, "label_tip")
    -- label_tip:SetTextStr(datas.prompt)
    -- label_tip:Hide()

    self.recordList = datas.recordList
    self.chestList  = datas.taskList
    self.box_info:SetItemNum(#self.recordList)
    self.max_idx = -1
    self.box_chest:SetItemNum(#self.chestList)
    self.max_idx = math.max(0,self.max_idx)
    self.box_chest:SetFirstItem(self.max_idx)
    local label_have_value = wolf.UnitUIMgr:GetUINode(self.panel_has, "label_have_value")
    label_have_value:SetTextStr(coinNum)

    self.ui:Show()
end

function GeneralActView:PrepareDraw( times )
    if ((not self.isFree and times == 1 and self.coinNum < self.perCost) or (times == 10 and self.coinNum < self.tenCost)) then
        self:ClearTimer()
        PageMgr.OpenMgr("ActivityMgr", Common.Pack(null,Utils.GetString("fromserver_sevenday_activity_2")))
        Utils.Delay(function ( ... )
            MessageInfo.ShowMsgError("generals_activity_tip_charge")
        end,1)
    else
        self:Draw(times)
    end
end

function GeneralActView:Draw( times )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            Utils.ShowRewards(data.rewardList)
            self:Start(self.id)
        else

        end
    end

    local ret = Network.Send_A("seekHero@seek",{["activityId"] = self.id,["times"] = times},recv)
end

function GeneralActView:ShowInfoItem(evt)
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    local data = self.recordList[idx + 1]
    local name = data.playerName
    local count = 10
    local itemName = data.itemInfo.name .."X".. data.itemInfo.num
    local rich_info= wolf.UnitUIMgr:GetUINode(ui, "rich_info")
    local rich_str = Utils.CombinationRichText("generals_activity_info_tip",{temp = "new_common",size = 28},
            Utils.CombinationRichText(name,{temp = "new_common",size = 28}),
            Utils.CombinationRichText(count,{temp = "new_common",size = 28}),
            Utils.CombinationRichText(itemName,{temp = "new_ts2",size = 28})
        )
    rich_info:SetTextStr(rich_str)
end

function GeneralActView:ClearTimer(  )
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end


function GeneralActView:UpdateTime(time)
    self:ClearTimer()
    print("UpdateTime")
    print(time)
    self:ClearTimer()
    self.timer = Utils.SetTextTimerUI( self.label_time,time,function (  )
        self:ClearTimer()
        PageMgr.CloseView()
    end , nil,"activity_cost_rank_time")
    -- self.label_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, PageMgr.CloseView)
end

function GeneralActView:ShowChestItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex()

    local data_last = self.chestList[idx] or {requestList = {{needVal = 0}}}
    local data = self.chestList[idx + 1]
    local data_next = self.chestList[idx + 2]
    local value = wolf.UnitUIMgr:GetUINode(ui, "value")
    value:SetTextStr(data.requestList[1].needVal)

    local id = data.taskId
    local can_open = data.requestList[1].needVal <= data.requestList[1].currVal
    local finish = data.completed
    local taskState = data.state

    local bar_left    = wolf.UnitUIMgr:GetUINode(ui, "bar_left")
    local bar_huoyuedu = wolf.UnitUIMgr:GetUINode(ui, "bar_left/pro")
    local before_value = data_last.requestList[1].needVal
    local value = data.requestList[1].needVal
    local next_value = nil
    --左
    local left_value = 0
    local delta_value = 0
    if before_value == 0 then
        print("11")
        delta_value = value - before_value
        if self.score > value then
            left_value = value    
        else
            left_value = self.score
        end
    else
        delta_value = (value - before_value) / 2
        if self.score >= value then
            left_value = delta_value    
        else
            left_value = self.score - before_value - delta_value
        end 
        left_value = math.max(0,left_value)
    end
    print(delta_value)
    print(left_value)

    if idx == 0 then
        bar_left:Hide()
    else
        bar_left:Show()
    end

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
        next_value = data_next.requestList[1].needVal
        delta_value = (next_value - value) / 2
        if self.score >= next_value - delta_value then
            print("sadf")
            right_value = delta_value   
        else
            print("sa1df")
            right_value = self.score - value
        end 
        right_value = math.max(0,right_value)
        bar_right:Show()
    end
    print(right_value)
    bar_huoyuedu:SetMaxNum(delta_value)
    bar_huoyuedu:SetCurNum(right_value,true)

     --设置活跃度面板
    local chestBoxState = wolf.UnitUIMgr:GetUINode(ui, "box_state")
    if not can_open then
        chestBoxState:SetIndex(2)
    elseif can_open and finish and taskState ~= 3 then
        chestBoxState:SetIndex(0)
        --这里加个特效
        self:ChestEffect(chestBoxState)
        if self.max_idx == -1 then
          self.max_idx = idx
        end
         
    elseif finish and taskState == 3 then
        chestBoxState:SetIndex(1)
    end
    
    local function GetRewards( )
        self:RequestChestRwd(id)
    end

    local function ShowRewards( )
        local str1 = wolf.TranslateMgr:GetInstance():GetText("generals_activity_score_tip1")
        local str2 = data.requestList[1].needVal
        local str3 = wolf.TranslateMgr:GetInstance():GetText("generals_activity_score_tip2")
        local str = str1 .. str2 .. str3

        local rewardList = data.rewardList
        local list = {}
        for _, v in pairs(rewardList) do
            table.insert(list, UIicon.SacrificeRwdData(v))
        end
        PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(list, RewardsState.unavailable, "mission_reward_chest", str, DialogSign.none, nil))
    end

    local func = GetRewards
    if not can_open then
        func = ShowRewards
    end

    wolf.UnitUIMgr:GetUINode(chestBoxState, "can_open"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    wolf.UnitUIMgr:GetUINode(chestBoxState, "opened"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    wolf.UnitUIMgr:GetUINode(chestBoxState, "can_not_open"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    wolf.UnitUIMgr:GetUINode(chestBoxState, "can_not_open/img_box"):SetUIState(false)
end

function GeneralActView:ChestEffect(chest)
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

function GeneralActView:RequestChestRwd( taskId )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data = recv_data.data
            Utils.ShowRewards(data.rewardItemList)
            self:Start(self.id)
        else

        end
    end

    local ret = Network.Send_A("seekHero@getReward",{["activityId"] = self.id,["taskId"] = taskId},recv)
end

function GeneralActView:SetScore( score )
    self.label_score:SetTextStr(score)
    self.score = score
end

function GeneralActView:GetTaskStatus(taskInfo)
    if taskInfo.completed then
        if taskInfo.state == 3 then
            return self.taskStatus.COMPLETE
        else
            return self.taskStatus.REACH
        end
    else
        if taskInfo.state == 4 then
            return self.taskStatus.OVERDUE
        else
            return self.taskStatus.UNREACH
        end
    end
end

return GeneralActView