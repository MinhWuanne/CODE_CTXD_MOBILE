local FlopActView = class("FlopActView")

function FlopActView:ctor(owner)
	self.owner = owner

    self.TAB_INDEX = {FLOP = 0, TASK = 1}
    self.CHEST_STATE = {UNREACH = 0, REACH = 1, OPEN = 2}
    self.taskStatus = {UNREACH = 1, REACH = 2, COMPLETE = 3, OVERDUE = 4}
    self.tab_idx = nil
    self.rpName = {"tbtn_flop", "tbtn_task"}
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/flop_acitvity.layout")        
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

    self.panel_tab      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.panel_flop     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_flop")
	self.panel_task     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_task")
    self.lbl_time       = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time")
    self.lbl_cnt        = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cnt/lbl_cnt")
    self.btn_add        = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cnt/btn_add")

    local tab_txt = {"flop_activity_tab_info_1", "flop_activity_tab_info_2"}
    self.tabs, self.tbtns = UITab.MakeTabHorDlg(self.panel_tab, 850, tab_txt)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
        self:SwitchTab(evt)
    end)
    self:CreateTabRp()
    -- 活动
    self.panel_chests = wolf.UnitUIMgr:GetUINode(self.panel_flop, "panel_chests")
    self.rich_flop    = wolf.UnitUIMgr:GetUINode(self.panel_flop, "panel_costs/rich_flop")
    self.rich_reset   = wolf.UnitUIMgr:GetUINode(self.panel_flop, "panel_costs/rich_reset")
    self.box_rewards  = wolf.UnitUIMgr:GetUINode(self.panel_flop, "panel_rewards/box")
    self.panel_cards  = wolf.UnitUIMgr:GetUINode(self.panel_flop, "panel_cards")
    self.btn_reset    = wolf.UnitUIMgr:GetUINode(self.panel_flop, "btn_reset")
    self.box_rewards:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetRewardsBox(event)
    end)
    -- 任務
    self.lbl_times    = wolf.UnitUIMgr:GetUINode(self.panel_task, "lbl_times")
    self.box_task     = wolf.UnitUIMgr:GetUINode(self.panel_task, "box")
    self.panel_chests = wolf.UnitUIMgr:GetUINode(self.panel_task, "panel_chests")
    self.box_task:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetTaskBox(event)
    end)
    --
    self.btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self.tabs:SetTab(self.TAB_INDEX.TASK)
    end)
    UIbtn.MakeBtn(self.btn_reset, "flop_activity_card_reset", function()
        if self.baseInfo.resetCostNum > ValueModify.GetValue(ValueModify.type.diamond) then
            MessageInfo.ShowMsgError("flop_activity_msg_err_2")
        else
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.FlopReset, self.baseInfo.resetCostNum, function()
                self:ResetCards()
            end)
        end
    end)

    self.btn_drop    = wolf.UnitUIMgr:GetUINode(self.panel_flop, "btn_drop")
    UIbtn.MakeBtn(self.btn_drop, "flop_activity_debug_open", function()
        self.debug_rwd = {}
        self:DebugOpen()
    end)
    self.btn_drop:Hide()
    if true then
        self.btn_drop:Show()
    end
    self.ui:Hide()
end

function FlopActView:Start(tab)
    ActivityMgr.SetTime(-1)
    --
    self.tab_idx = tab or self.TAB_INDEX.FLOP
    self.tabs:InitTab(self.tab_idx)
end

function FlopActView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
end

-- 创建页签红点
function FlopActView:CreateTabRp()
    local rp = display.newFrame()
    rp:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
    rp:SetAnchorPoint(cc.p(0.5, 0.5))
    rp:SetFrame("common_ts_1")
    self.tbtns[2]:AddChild(rp)
    rp:SetLocalPos(cc.p(self.tbtns[2]:GetSize().x-15, self.tbtns[2]:GetSize().y-15))
    rp:SetNodeName("TASK_RED")
    rp:Hide()
end

-- 设置红的显示
function FlopActView:SetRpVisible(visible)
    self.tbtns[2]:GetChildByName("TASK_RED"):SetVisible(visible)
end

function FlopActView:SwitchTab(evt)
    local idx = evt:GetData_int()
    self.tab_idx = idx
    --
    self.panel_flop:SetVisible(idx == self.TAB_INDEX.FLOP)
    self.panel_task:SetVisible(idx == self.TAB_INDEX.TASK)
    if idx == self.TAB_INDEX.FLOP then
        self.owner:LoadActivityDatas(function()
            self.baseInfo = self.owner:GetBaseInfo()
            self.lbl_time:SetTextStr(string.format(Utils.GetString("flop_activity_open_date"),
                os.date("%m", Utils.TimeToGMT(self.baseInfo.beginTime/1000)),
                os.date("%d", Utils.TimeToGMT(self.baseInfo.beginTime/1000)),
                os.date("%m", Utils.TimeToGMT(self.baseInfo.endTime/1000)),
                os.date("%d", Utils.TimeToGMT(self.baseInfo.endTime/1000))))
            self:UpdateCoin()
            self:UpdateFlop()
            self:SetRpVisible(self.baseInfo.taskTabIsRed)
            self.ui:Show()
        end)
    elseif idx == self.TAB_INDEX.TASK then
        self.owner:LoadTaskDatas(function()
            self:UpdateTask()
        end)
    end
end

function FlopActView:UpdateCoin()
    self.lbl_cnt:SetTextStr(self.baseInfo.coinInfo[1].num)
end

function FlopActView:UpdateFlop()
    self.cardsInfo = self.owner:GetCardsInfo()
    -- self.cardRewards = self.owner:GetCardRewards()
    self.bestReward, self.cardRewards = self.owner:GetBestCardReward()
    --
    self:UpdateLeftOpenTimes()
    self:UpdateFlopCosts()
    self:UpdateCards()
    self:UpdateBestReward()
    self.box_rewards:SetItemNum(#self.cardRewards)
end

function FlopActView:UpdateTask()
    self.baseInfo = self.owner:GetBaseInfo()
    self.taskList = self.owner:GetTaskList()
    self.scoreList = self.owner:GetScoreList()
    self.box_task:SetItemNum(#self.taskList)
    self.lbl_times:SetTextStr(string.format(Utils.GetString("flop_activity_info_7"), self.baseInfo.totalOpenTimes))
    self:SetRpVisible(self.baseInfo.taskTabIsRed)
    --
    local currScore = 0 -- 保存前一个宝箱的值
    for i, scoreInfo in ipairs(self.scoreList) do
        local chest_box = wolf.UnitUIMgr:GetUINode(self.panel_chests, "chest_"..i)
        local bar = wolf.UnitUIMgr:GetUINode(self.panel_chests, "bar_"..i)
        local particle = wolf.UnitUIMgr:GetUINode(chest_box, "particle")
        local num = wolf.UnitUIMgr:GetUINode(chest_box, "bg_num/num")
        local btn = wolf.UnitUIMgr:GetUINode(chest_box, "btn")
        local chest = wolf.UnitUIMgr:GetUINode(chest_box, "btn/chest")
        local circle = wolf.UnitUIMgr:GetUINode(chest_box, "circle")

        chest:SetImageInfo("zhuangbeibaoxiang_"..Utils.GetQuality(i+1))
        num:SetTextStr(scoreInfo.needTimes)
        particle:SetVisible(self.CHEST_STATE.REACH == scoreInfo.boxState)
        circle:SetVisible(self.CHEST_STATE.UNREACH ~= scoreInfo.boxState)
        if self.CHEST_STATE.UNREACH == scoreInfo.boxState then
            bar:SetPercentage((self.baseInfo.totalOpenTimes-currScore)/(scoreInfo.needTimes-currScore), true)
            currScore = self.baseInfo.totalOpenTimes
            --
            chest:BreakPlay()
        elseif self.CHEST_STATE.REACH == scoreInfo.boxState then
            bar:SetPercentage(1, true)
            currScore = currScore + scoreInfo.needTimes
            --
            chest:PlayUser(UIAct.user_0)
            chest:AddEventLua(Evt.Evt_Core_UI_Action_Over, function ( ... )
                chest:PlayUser(UIAct.user_0)
            end)
        elseif self.CHEST_STATE.OPEN == scoreInfo.boxState then
            bar:SetPercentage(1, true)
            currScore = currScore + scoreInfo.needTimes
            --
            chest:UIForbid()
            chest:BreakPlay()
        end
        --
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
            if self.CHEST_STATE.UNREACH == scoreInfo.boxState then
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(scoreInfo.rewardList, RewardsState.unavailable, "mission_reward_chest", "", DialogSign.none))
            elseif self.CHEST_STATE.REACH == scoreInfo.boxState then
                self.owner:GetScoreRewards(scoreInfo.boxId, function()
                    self.baseInfo = self.owner:GetBaseInfo()
                    self:UpdateCoin()
                    self:UpdateTask()
                end)
            elseif self.CHEST_STATE.OPEN == scoreInfo.boxState then
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(scoreInfo.rewardList, RewardsState.received, "mission_reward_chest", "", DialogSign.none))
            end
        end)
    end
end

function FlopActView:UpdateBestReward()
    local item = wolf.UnitUIMgr:GetUINode(self.panel_flop, "panel_rewards/best_reward")
    UIicon.SetItem(item, UIicon.ActivityFestivalPropData(self.bestReward.reward[1]))
    item:SetUIState(not self.bestReward.hasGot)
end

function FlopActView:SetRewardsBox(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.cardRewards[idx]
    if not data then return end
    UIicon.SetItem(ui, UIicon.ActivityFestivalPropData(data.reward[1]))
    ui:SetUIState(not data.hasGot)
end

function FlopActView:UpdateLeftOpenTimes()
    local lbl_times = wolf.UnitUIMgr:GetUINode(self.panel_flop, "lbl_times")
    lbl_times:SetTextStr(string.format(Utils.GetString("flop_activity_info_9"), self.baseInfo.leftOpenTimes))
end

function FlopActView:UpdateFlopCosts()
    if self.baseInfo.leftFreeOpenTimes > 0 then
        self.rich_flop:SetTextStr(string.format(Utils.GetString("flop_activity_info_6"), Utils.GetString("flop_activity_info_4")))
    else
        self.rich_flop:SetTextStr(string.format(Utils.GetString("flop_activity_info_5"), Utils.GetString("flop_activity_info_4"), "fanpaibi", self.baseInfo.openCostNum))
    end
    --
    if self.baseInfo.leftFreeResetTimes > 0 then
        self.rich_reset:SetTextStr(string.format(Utils.GetString("flop_activity_info_6"), Utils.GetString("flop_activity_info_3")))
    else
        self.rich_reset:SetTextStr(string.format(Utils.GetString("flop_activity_info_11"), Utils.GetString("flop_activity_info_3"), "diamond1", self.baseInfo.resetCostNum))
    end
end

function FlopActView:UpdateCards()
    self.dropCards = {}
    for i = 1, 7 do
        local card = wolf.UnitUIMgr:GetUINode(self.panel_cards, tostring(i))
        local con = wolf.UnitUIMgr:GetUINode(card, "con")
        local data = self.cardsInfo[i]
        con:SetIndex(false == data.isHasOpen and 0 or 1)
        if not data.isHasOpen then
            local temp = clone(data)
            temp.con = con
            self.dropCards[#self.dropCards + 1] = temp
            local btn = wolf.UnitUIMgr:GetUINode(con, "0/btn")
            local icon = wolf.UnitUIMgr:GetUINode(con, "0/clip/icon")
            icon:SetImageInfo(data.pic or "caoren")
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                if self.baseInfo.openCostNum > self.baseInfo.coinInfo[1].num then
                    MessageInfo.ShowMsgError("flop_activity_msg_err_1")
                else
                    self.owner:OpenCard(data.cardId, function(reward, isAutoReset)
                        self.baseInfo = self.owner:GetBaseInfo()
                        self.cardsInfo = self.owner:GetCardsInfo()
                        -- self.cardRewards = self.owner:GetCardRewards()
                        self.bestReward, self.cardRewards = self.owner:GetBestCardReward()
                        --
                        con:SetIndex(1)
                        -- self:UpdateLeftOpenTimes()
                        -- self:UpdateCoin()
                        -- self:UpdateFlopCosts()
                        -- self.box_rewards:RefreshItem()
                        local icon_reward = wolf.UnitUIMgr:GetUINode(con, "1/icon_reward")
                        UIicon.SetItem(icon_reward, UIicon.ActivityFestivalPropData(reward[1]))
                        if isAutoReset then
                            Utils.ShowRewards(reward, nil, nil, function()
                                MessageBox.ShowMsg("flop_activity_info_10", "san_slg_common_ok", function()
                                    -- con:SetIndex(1)
                                    self:UpdateLeftOpenTimes()
                                    self:UpdateCoin()
                                    self:UpdateFlopCosts()
                                    self.box_rewards:RefreshItem()
                                    self:UpdateBestReward()
                                    self:UpdateCards()
                                end)
                            end)
                        else
                            Utils.ShowRewards(reward)
                            -- con:SetIndex(1)
                            self:UpdateLeftOpenTimes()
                            self:UpdateCoin()
                            self:UpdateFlopCosts()
                            self.box_rewards:RefreshItem()
                            self:UpdateBestReward()
                        end
                    end)
                end
            end)
        else
            local icon_reward = wolf.UnitUIMgr:GetUINode(con, "1/icon_reward")
            local reward = self.owner:GetCardRewardById(data.rewardId)
            UIicon.SetItem(icon_reward, UIicon.ActivityFestivalPropData(reward))
        end
    end
end

function FlopActView:SetTaskBox(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.taskList[idx]
    if not data then return end

    local panel_btns    = wolf.UnitUIMgr:GetUINode(ui, "panel_btns")
    local panel_rewards = wolf.UnitUIMgr:GetUINode(ui, "panel_rewards")
    local img_huawen    = wolf.UnitUIMgr:GetUINode(ui, "img_huawen")
    local lbl_prog      = wolf.UnitUIMgr:GetUINode(ui, "lbl_prog")
    local btn_reach     = wolf.UnitUIMgr:GetUINode(panel_btns, "btn_reach")
    local panel_unreach = wolf.UnitUIMgr:GetUINode(panel_btns, "panel_unreach")
    local btn_unreach   = wolf.UnitUIMgr:GetUINode(panel_btns, "panel_unreach/btn_unreach")
    local lbl_num       = wolf.UnitUIMgr:GetUINode(panel_btns, "panel_unreach/lbl_prog")
    local img_recv      = wolf.UnitUIMgr:GetUINode(panel_btns, "img_recv")
    local img_overdue   = wolf.UnitUIMgr:GetUINode(panel_btns, "img_overdue")
    --
    img_recv:Hide()
    panel_unreach:Hide()
    btn_reach:Hide()
    img_overdue:Hide()
    --
    img_huawen:SetImageInfo(self.baseInfo.smallIcon)
    local pre_fix = ""
    if 1 == data.resetType or 2 == data.resetType then
        pre_fix = Utils.GetString("activity_jewel_charge_task_"..data.resetType)
    end
    lbl_prog:SetTextStr(string.format(Utils.GetString("activity_common_activity_prog"), pre_fix..data.requestList[1].requestName, data.requestList[1].currVal, data.requestList[1].needVal))
    local taskStatus = self:GetTaskStatus(data)
    if taskStatus == self.taskStatus.COMPLETE then
        img_recv:Show()
    elseif taskStatus == self.taskStatus.REACH then
        btn_reach:Show()
        UIbtn.MakeBtn(btn_reach, "san_slg_ui_btn_lingqu", function()
            self.owner:GetTaskRewards(data.taskId, function()
                self:UpdateCoin()
                self:UpdateTask()
            end)
        end)
    elseif taskStatus == self.taskStatus.UNREACH then
        panel_unreach:Show()
        lbl_num:SetVisible(data.isProcessing)
        if data.isProcessing then
            lbl_num:SetTextStr(data.requestList[1].currVal..'/'..data.requestList[1].needVal)
        end
        UIbtn.MakeBtn(btn_unreach, "item_access_jump", function()
            JumpMgr.Jump(data.jumpAddress)
        end)
    elseif taskStatus == self.taskStatus.OVERDUE then
        img_overdue:Show()
    end

    local cnt = #data.rewardList > 4 and 4 or #data.rewardList
    local _tObj = {}
    for i = 1, 4 do
        local icon = wolf.UnitUIMgr:GetUINode(panel_rewards, "reward"..i)
        icon:SetVisible(i <= cnt)
        if i <= cnt then
            local reward = data.rewardList[i]
            if reward.type == 9 then
                reward.lv = reward.heroInfo.lv
                reward.itemId = reward.heroInfo.heroId
                reward.pic = reward.heroInfo.pic
                reward.name = reward.heroInfo.name
                reward.num = -1
                reward.quality = tonumber(Config.tHERO_ID[tostring(reward.heroInfo.heroId)].aptitude)
            end
            UIicon.SetItem(icon, UIicon.ActivityFestivalPropData(reward))
        end
    end
end

function FlopActView:ResetCards()
    self.owner:ResetCards(function()
        self.baseInfo = self.owner:GetBaseInfo()
        self.cardsInfo = self.owner:GetCardsInfo()
        -- self.cardRewards = self.owner:GetCardRewards()
        self.bestReward, self.cardRewards = self.owner:GetBestCardReward()
        --
        self.box_rewards:RefreshItem()
        self:UpdateBestReward()
        self:UpdateCoin()
        self:UpdateFlopCosts()
        self:UpdateCards()
        self:UpdateLeftOpenTimes()
    end)
end

function FlopActView:GetTaskStatus(taskInfo)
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

------debug_func------
local function MixTab( target,tab )
    
    if not target or not tab then
        return target
    end

    for i=1,#tab do
        target[#target + 1] = tab[i]
    end

    return target
end

function FlopActView:DebugOpen(  )
    if #self.dropCards < 3 then
        return
    end

    if self.baseInfo.openCostNum > self.baseInfo.coinInfo[1].num then
        Utils.ShowRewards(self.debug_rwd,function ( ... )
            self.debug_rwd = {}
        end)
        return
    end

    local idx   = math.random(1,#self.dropCards)
    local data  = self.dropCards[idx]
    local id    = data.cardId
    local con   = data.con
    self.owner:OpenCard(id, function(reward, isAutoReset)
                        self.baseInfo = self.owner:GetBaseInfo()
                        self.cardsInfo = self.owner:GetCardsInfo()
                        -- self.cardRewards = self.owner:GetCardRewards()
                        self.bestReward, self.cardRewards = self.owner:GetBestCardReward()
                        --
                        con:SetIndex(1)
                        local icon_reward = wolf.UnitUIMgr:GetUINode(con, "1/icon_reward")
                        UIicon.SetItem(icon_reward, UIicon.ActivityFestivalPropData(reward[1]))
                        if isAutoReset then
                            MixTab(self.debug_rwd,reward)
                            self:UpdateLeftOpenTimes()
                            self:UpdateCoin()
                            self:UpdateFlopCosts()
                            self.box_rewards:RefreshItem()
                            self:UpdateBestReward()
                            self:UpdateCards()
                            self:DebugOpen()
                        else
                            MixTab(self.debug_rwd,reward)
                            self:UpdateLeftOpenTimes()
                            self:UpdateCoin()
                            self:UpdateFlopCosts()
                            self.box_rewards:RefreshItem()
                            self:UpdateBestReward()
                            self:UpdateCards()
                            self:DebugOpen()
                        end
                    end)

end

return FlopActView