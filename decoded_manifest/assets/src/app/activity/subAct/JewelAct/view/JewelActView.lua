local JewelActView = class("JewelActView")

function JewelActView:ctor(owner)
	self.owner = owner

    self.TAB_INDEX = {ACTIVITY = 0, STORE = 1}
    self.CHEST_STATE = {UNREACH = 0, REACH = 1, OPEN = 2}
    self.taskStatus = {UNREACH = 1, REACH = 2, COMPLETE = 3, OVERDUE = 4}
    self.tab_idx = nil
    self.diaChnID = nil
    --
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/jewel_acitvity.layout")        
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/panel_jewel")

    self.panel_tab      = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.panel_activity = wolf.UnitUIMgr:GetUINode(self.ui, "panel_activity")
	self.panel_store    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_store")
    self.lbl_cnt        = wolf.UnitUIMgr:GetUINode(self.ui, "panel_jewel/lbl_cnt")

    local tab_txt = {"activity_jewel_charge_info_6", "activity_jewel_charge_info_7"}
    self.tabs = UITab.MakeTabHorDlg(self.panel_tab, 850, tab_txt)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
        self:SwitchTab(evt)
    end)
    -- 活动
    self.panel_chests = wolf.UnitUIMgr:GetUINode(self.panel_activity, "panel_chests")
    self.lbl_pt       = wolf.UnitUIMgr:GetUINode(self.panel_activity, "panel_point/lbl_pt")
    self.box_activity = wolf.UnitUIMgr:GetUINode(self.panel_activity, "box")
	self.box_activity:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetActivityBox(event)
    end)
    -- 商店
    self.lbl_times  = wolf.UnitUIMgr:GetUINode(self.panel_store, "lbl_times")
    self.box_store  = wolf.UnitUIMgr:GetUINode(self.panel_store, "box")
    self.btn_jump   = wolf.UnitUIMgr:GetUINode(self.panel_store, "btn_jump")
    self.btn_obtain = wolf.UnitUIMgr:GetUINode(self.panel_store, "btn_obtain")
    UIbtn.MakeBtn(self.btn_jump, "activity_jewel_charge_info_10", function()
        if not self.owner:IsBuyAllItems() and not ActivityMgr.JEWEL_STORE_IGNORE then
            local tipStr = Utils.GenerateHtmlStr({"activity_jewel_charge_info_11", "new_common", 25})
            PageMgr.OpenView("src.app.common.view.UIDialogBox",
                Common.Pack("", tipStr, nil, "san_slg_btn_common_ok", function()
                    self.owner:RefreshStoreItems(function() self:UpdateStore() end)
                end))
            --
            local view = PageMgr.GetCurPage()
            local select_compent = wolf.UnitUIMgr:CreateUITemplate("item_select_tip", true)
            view:AddCompents(select_compent,cc.p(540, -150))
            local img_select = wolf.UnitUIMgr:GetUINode(select_compent, "btn_select_box/img_select")
            img_select:Hide()
            local btn_select_box = wolf.UnitUIMgr:GetUINode(select_compent, "btn_select_box")
            btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                img_select:SetVisible(not img_select:IsVisible())
                ActivityMgr.JEWEL_STORE_IGNORE = img_select:IsVisible()
            end)
        else
            self.owner:RefreshStoreItems(function() self:UpdateStore() end)
        end
    end)
    UIbtn.MakeBtn(self.btn_obtain, "activity_jewel_charge_info_8", function()
        self.tabs:SetTab(self.TAB_INDEX.ACTIVITY)
    end)
    self.box_store:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetStoreBox(event)
    end)
    --
    self.ui:Hide()
end

function JewelActView:Start(tab)
    ActivityMgr.SetTime(-1)
    --
    self.tab_idx = tab or self.TAB_INDEX.ACTIVITY
    self.tabs:InitTab(self.tab_idx)
    self.ui:Show()
    --
    if not self.diaChnID then
        self.diaChnID = ValueModify.AddEventListen(ValueModify.type.diamond, function()
            if self.tab_idx == self.TAB_INDEX.STORE then
                self.box_store:RefreshItem()
            end
        end)
    end
end

function JewelActView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
    if self.diaChnID then
        ValueModify.RemoveEventListen(ValueModify.type.diamond, self.diaChnID)
    end
end

function JewelActView:SwitchTab(evt)
    local idx = evt:GetData_int()
    self.tab_idx = idx
    --
    self.panel_activity:SetVisible(idx == self.TAB_INDEX.ACTIVITY)
    self.panel_store:SetVisible(idx == self.TAB_INDEX.STORE)
    if idx == self.TAB_INDEX.ACTIVITY then
        self.owner:LoadActivityDatas(function()
            self:UpdateActivity()
        end)
    elseif idx == self.TAB_INDEX.STORE then
        self.owner:LoadStoreDatas(function()
            self:UpdateStore()
        end)
    end
end

function JewelActView:UpdateActivity()
    self.taskList = self.owner:GetTaskList()
    self.scoreList = self.owner:GetScoreList()
    self.baseInfo = self.owner:GetBaseInfo()
    self.box_activity:SetItemNum(#self.taskList)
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
        num:SetTextStr(scoreInfo.score)
        particle:SetVisible(self.CHEST_STATE.REACH == scoreInfo.boxState)
        circle:SetVisible(self.CHEST_STATE.UNREACH ~= scoreInfo.boxState)
        if self.CHEST_STATE.UNREACH == scoreInfo.boxState then
            bar:SetPercentage((self.baseInfo.playerScore-currScore)/(scoreInfo.score-currScore), true)
            currScore = self.baseInfo.playerScore
            --
            chest:BreakPlay()
        elseif self.CHEST_STATE.REACH == scoreInfo.boxState then
            bar:SetPercentage(1, true)
            currScore = currScore + scoreInfo.score
            --
            chest:PlayUser(UIAct.user_0)
            chest:AddEventLua(Evt.Evt_Core_UI_Action_Over, function ( ... )
                chest:PlayUser(UIAct.user_0)
            end)
        elseif self.CHEST_STATE.OPEN == scoreInfo.boxState then
            bar:SetPercentage(1, true)
            currScore = currScore + scoreInfo.score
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
                    self:UpdateActivity()
                end)
            elseif self.CHEST_STATE.OPEN == scoreInfo.boxState then
                PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(scoreInfo.rewardList, RewardsState.received, "mission_reward_chest", "", DialogSign.none))
            end
        end)
    end
    --
    self.lbl_cnt:SetTextStr(self.baseInfo.playerJewelry)
    self.lbl_pt:SetTextStr(string.format(Utils.GetString("activity_jewel_charge_info_2"), self.baseInfo.playerScore))
end

function JewelActView:UpdateStore()
    self.storeDatas = self.owner:GetStoreDatas()

    self.lbl_times:SetTextStr(string.format(Utils.GetString("activity_jewel_charge_info_3"), self.storeDatas.freeFreshTimes.."/"..self.storeDatas.freeFreshMaxTimes))
    self.lbl_cnt:SetTextStr(self.storeDatas.playerJewelry)
    self.box_store:SetItemNum(#self.storeDatas.items)
end

function JewelActView:SetActivityBox(evt)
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
            self.owner:GetTaskRewards(data.taskId, function() self:UpdateActivity() end)
        end)
    elseif taskStatus == self.taskStatus.UNREACH then
        panel_unreach:Show()
        lbl_num:SetVisible(data.isProcessing)
        if data.isProcessing then
            lbl_num:SetTextStr(data.requestList[1].currVal..'/'..data.requestList[1].needVal)
        end
        UIbtn.MakeBtn(btn_unreach, "san_slg_common_to_charge", function()
            PageMgr.OpenMgr("ChargeMgr")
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

function JewelActView:SetStoreBox(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1

    local data = self.storeDatas.items[idx]
    if not data then return end

    local btn          = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local buy_tip      = wolf.UnitUIMgr:GetUINode(ui, "buy_tip")
    local discount_bg  = wolf.UnitUIMgr:GetUINode(ui, "discount_bg")
    local lbl_discount = wolf.UnitUIMgr:GetUINode(discount_bg, "panel_discount/lbl_discount")
    local item         = wolf.UnitUIMgr:GetUINode(ui, "item")
    local name         = wolf.UnitUIMgr:GetUINode(ui, "name")
    local cost_1       = wolf.UnitUIMgr:GetUINode(ui, "cost_1")
    local cost_2       = wolf.UnitUIMgr:GetUINode(ui, "cost_2")

    if data.isBuy and data.boughtTimes >= data.maxTimes then
        buy_tip:Hide()
        buy_tip:PlayShow()
        data.isBuy = false
    else
        buy_tip:SetVisible(data.boughtTimes >= data.maxTimes)
    end
    
    discount_bg:SetVisible(data.discount~=nil and data.discount~=0)
    lbl_discount:SetTextStr(string.format(Utils.GetString("activity_jewel_charge_info_9"), data.discount or 0))
    for i = 1, 2 do
        local cost = data.costList[i]
        local child = wolf.UnitUIMgr:GetUINode(ui, "cost_"..i)
        child:SetVisible(nil~=cost)
        if cost then
            local icon = wolf.UnitUIMgr:GetUINode(child, "icon")
            local price = wolf.UnitUIMgr:GetUINode(child, "price")
            local template = "new_common"
            if ResourceSign.diamond == cost.type then
                cost.pic = "diamondOne"
                if cost.num > ValueModify.GetValue(ValueModify.type.diamond) then
                    template = "new_red"
                end
            else
                if cost.num > self.storeDatas.playerJewelry then
                    template = "new_red"
                end
            end
            UIicon.SetIcon(icon, cost.type, cost.pic)
            price:SetTextStr(cost.num)
            price:SetTextTemplate(template)
        end
    end
    name:SetTextStr(data.item.name)
    name:SetTextTemplate("new_" .. Utils.GetQuality(data.item.quality))
    UIicon.SetItem(item, UIicon.JewelStoreItem(data.item))
    ui:SetUIState(data.boughtTimes < data.maxTimes)
    buy_tip:SetUIState(true)

    data.costList[1].other_costs = data.costList[2]
    data.item.buyInfo = data.costList[1]
    data.item.buyInfo.not_show_title = true
    UIInfoTip.RegisterItemInfo(ui, 200, "click", data.item, function()
            self.owner:BuyStoreItems(data.storeId, function()
            self:UpdateStore()
        end)
    end)
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        -- UIInfoTip.RegisterItemInfo(ui, 200, "click", data.item, function()
            self.owner:BuyStoreItems(data.storeId, function()
                self:UpdateStore()
            end)
        -- end)
    end)
end

function JewelActView:GetTaskStatus(taskInfo)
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

return JewelActView