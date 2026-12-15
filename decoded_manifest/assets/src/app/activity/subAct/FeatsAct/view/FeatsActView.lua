local FeatsActView = class("FeatsActView")

function FeatsActView:ctor(owner)
	self.owner = owner
    --
    self.actInfo = nil

    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/activity_feats.layout")        
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")
    self.ui:Hide()

    self.lbl_time_dis = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time_dis")
    self.panel_time   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_time")
    self.box          = wolf.UnitUIMgr:GetUINode(self.ui, "panel_down/panel_box/box")
    self.lbl_num      = wolf.UnitUIMgr:GetUINode(self.panel_time, "panel_day/lbl_num")
    self.prog_time    = wolf.UnitUIMgr:GetUINode(self.panel_time, "prog_time")
    self.box_tag      = wolf.UnitUIMgr:GetUINode(self.ui, "box_tag")
    --
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetBoxItem(event)
    end)
    
    self.btn_buy_level = wolf.UnitUIMgr:GetUINode(self.ui, "btn_buy_level")
    UIbtn.MakeBtn(self.btn_buy_level, "activity_feats_btn_title_buy_level", function ()
        PageMgr.OpenView("src.app.activity.subAct.FeatsAct.view.FeatsActBuyView",{self.actInfo.levelCost, self.actInfo.maxLevel - self.actInfo.nowLevel, "activity_feats_buy_level", function (buy_num)
            self.owner:BuyLevel(buy_num, function ()
                PageMgr.CloseView()
                MessageInfo.ShowMsgError("activity_feats_buy_level_tips")
                self:UpdateBox()
            end)
        end})
    end)

    self.btn_buy_medal = wolf.UnitUIMgr:GetUINode(self.ui, "btn_buy_medal")
    UIbtn.MakeBtn(self.btn_buy_medal, "activity_feats_btn_title_buy_medal", function ()
        PageMgr.OpenView("src.app.activity.subAct.FeatsAct.view.FeatsActBuyView",{self.actInfo.activeCost, 1, "activity_feats_buy_medal", function ()
            self.owner:BuyMedal(function ()
                PageMgr.CloseView()
                MessageInfo.ShowMsgError("activity_feats_buy_medal_tips")
                self:UpdateBox()
            end)
        end})
    end)

    UIbtn.MakeBtn(wolf.UnitUIMgr:GetUINode(self.ui, "btn_receive"), "activity_feats_btn_title_receive", function ()
        self:ReceiveReward()
    end)
end

function FeatsActView:Start()
    ActivityMgr.SetTime(-1)
    self.owner:LoadActivityDatas(function(data)
        self.ui:Show()
        self.actInfo = data
        self:UpdateUI()
    end)
end

function FeatsActView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

function FeatsActView:UpdateUI()
    local label_level = wolf.UnitUIMgr:GetUINode(self.ui, "label_level")
    label_level:SetTextStr(self.actInfo.nowLevel)

    local label_exp = wolf.UnitUIMgr:GetUINode(self.ui, "label_exp")
    label_exp:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("activity_feats_medal_exp_tips"), 
        self.actInfo.upProgress, self.actInfo.upNeed, self.actInfo.dayMaxHonor or 1000))

    local bar = wolf.UnitUIMgr:GetUINode(self.ui, "img_bar_bg/bar")
    if self.actInfo.nowLevel == self.actInfo.maxLevel then
        bar:SetPercentage(100, true)
        self.btn_buy_level:Hide()
    else
        bar:SetPercentage(self.actInfo.upProgress / self.actInfo.upNeed, true)
    end

    self.lbl_time_dis:SetTextStr(
        os.date("%Y/%m/%d", Utils.TimeToGMT(self.actInfo.beginTime/1000)) .. "--" .. os.date("%Y/%m/%d", Utils.TimeToGMT(self.actInfo.endTime/1000)))
    self:UpdateTimer()

    if self.actInfo.activeExtRewards == 1 then
        self.btn_buy_medal:Hide()
    end

    self.box:SetItemNum(self.actInfo.maxLevel)
    local offset = self.actInfo.nowLevel * 110 - self.box:GetSize().x / 2 - 110 / 2
    if offset < 0 then
        offset = 0
    elseif offset > self.actInfo.maxLevel * 110 - self.box:GetSize().x then
        offset = self.actInfo.maxLevel * 110 - self.box:GetSize().x
    end
    self.box:SetCurScroll(offset)
end

function FeatsActView:UpdateTimer()
    self.actInfo.leftTime = self.actInfo.endTime - self.actInfo.beginTime
    local day = math.floor(self.actInfo.leftTime / (3600*24*1000))
    local leftTime = self.actInfo.leftTime - day*3600*24*1000
    if leftTime == 0 and day >= 1 then
        leftTime = 3600*24*1000
        day = day - 1
    end

    if leftTime > 0 then
        self.lbl_num:SetTextStr(day)

        self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        self.prog_time:SetProgressTime(3600*24)
        self.prog_time:SetMaxNum(3600*24*1000)
        self.prog_time:SetCurNum(leftTime, true)
        self.prog_time:SetCurNum(0, false)
        --
        local function TimerOver()
            self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self:UpdateTimer()
        end
        self.prog_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
    end
end

function FeatsActView:SetBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.actInfo.levelList[idx]
    if not data then return end

    local label_level = wolf.UnitUIMgr:GetUINode(ui, "label_level")
    label_level:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("activity_feats_level"), idx))

    for i=1,3 do
        local reward_data = data.rewardList[i]
        local panel_item = wolf.UnitUIMgr:GetUINode(ui, "panel_item"..i)
        if reward_data then
            panel_item:Show()
            local item_node = wolf.UnitUIMgr:GetUINode(panel_item, "item")
            UIicon.SetItem(item_node, UIicon.FeatsActivityItem(reward_data.reward))

            local mask = wolf.UnitUIMgr:GetUINode(panel_item, "mask")
            mask:Show()
            local img_select = wolf.UnitUIMgr:GetUINode(mask, "img_select")
            img_select:Hide()
            local img_lock = wolf.UnitUIMgr:GetUINode(mask, "img_lock")
            img_lock:Hide()

            if reward_data.recived == 0 then
                img_lock:Show()
                self:HideFinishEffects(panel_item)
            elseif reward_data.recived == 1 then
                mask:Hide()
                self:ShowFinishEffects(panel_item)
            elseif reward_data.recived == 2 then
                img_select:Show()
                self:HideFinishEffects(panel_item)
            end

            local btn = wolf.UnitUIMgr:GetUINode(panel_item, "btn")
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
                self:ReceiveReward(reward_data)
            end)
        else
            panel_item:Hide()
        end

    end
end

function FeatsActView:ShowFinishEffects( item )
    local speed = 100
    local img_effect = wolf.UnitUIMgr:GetUINode(item,"img_effect")
    img_effect:RemoveAllAction()
    img_effect:SetLocalPos(cc.p(-32,-32))
    local ui = wolf.UnitUIMgr:GetUINode(item,"item")
    local function CompleteEffect()
        local xTime = img_effect:GetSize().x / speed
        local yTime = img_effect:GetSize().y / speed
        local moveAction1 = wolf.DoMoveBy:Create(xTime, cc.p(ui:GetSize().x, 0))
        local mvoeActoin2 = wolf.DoMoveBy:Create(yTime, cc.p(0, ui:GetSize().y))
        local moveAction3 = wolf.DoMoveBy:Create(xTime, cc.p(-ui:GetSize().x, 0))
        local mvoeActoin4 = wolf.DoMoveBy:Create(yTime, cc.p(0, -ui:GetSize().y ))
        local sequence = wolf.DoSequence:Create(moveAction1, mvoeActoin2, moveAction3, mvoeActoin4)
        local repeatForver = wolf.DoRepeatForever:Create(sequence)
        return repeatForver
    end

    local action = CompleteEffect()
    img_effect:RunAction(action)
    img_effect:Show()
end

function FeatsActView:HideFinishEffects( item )
    local img_effect = wolf.UnitUIMgr:GetUINode(item,"img_effect")
    img_effect:RemoveAllAction()
    img_effect:Hide()
end

function FeatsActView:UpdateBox(cur_offset)
    self.owner:LoadActivityDatas(function(data)
        self.actInfo = data
        local offset = self.box:GetCurScroll()
        self:UpdateUI()
        if cur_offset then
            self.box:SetCurScroll(offset)
        end
    end)
end

function FeatsActView:ReceiveReward(reward_data)
    local rewardId = 0
    if reward_data then
        rewardId = reward_data.rewardId
    end
    self.owner:ReceiveReward(rewardId, function ()
        MessageInfo.ShowMsgError("activity_feats_receive_tips")
        local list = {}
        if rewardId ~= 0 then
            table.insert(list, UIicon.FeatsActivityItem(reward_data.reward))

            self:UpdateBox(true)
        else
            for i=1,#self.actInfo.levelList do
                for j=1,#self.actInfo.levelList[i].rewardList do
                    local data = self.actInfo.levelList[i].rewardList[j]
                    if data.recived == 1 then
                        table.insert(list, UIicon.FeatsActivityItem(data.reward))
                    end
                end
            end           
            self:UpdateBox(false)
        end
        Utils.ShowRewards(list)
    end)
end

return FeatsActView