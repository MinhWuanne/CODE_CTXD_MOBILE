local FestivalExchangeView = class("FestivalExchangeView", require "src.app.common.view.UIDialogNew")

function FestivalExchangeView:ctor(ui)
    self.ui = ui
    self.owner = nil

    self.buy_num = 0
    self.can_buy_num = 0

    self.pic_item    = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_pic/common_item_120")
    self.label_name  = wolf.UnitUIMgr:GetUINode(self.ui, "Label_name")
    self.label_intro = wolf.UnitUIMgr:GetUINode(self.ui, "Label_intro")
    self.panel_price = wolf.UnitUIMgr:GetUINode(self.ui, "panel_price")
    self.panel_own   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_own")

    -- self.editbox_num = wolf.UnitUIMgr:GetUINode(self.ui, "EditBox_num")
    -- self.btn_add = wolf.UnitUIMgr:GetUINode(self.ui, "Btn_add")
    -- self.btn_remove = wolf.UnitUIMgr:GetUINode(self.ui, "Btn_remove")
    -- self.btn_add_100 = wolf.UnitUIMgr:GetUINode(self.ui, "Btn_add_10")

    -- self.editbox_num:AddEventLua(Evt.Evt_Core_UI_EditBox_Text_Changed, function() self:OnEditBoxNumChanged_() end)
    -- self.btn_add:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:Add1_() end)
    -- self.btn_remove:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:Remove1_() end)
    -- self.btn_add_100:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:Add10_() end)

    self.super.ctor(self, DialogType.tishi)
end

function FestivalExchangeView:Start(owner, task_type, idx, callback)
    self.owner = owner
    self.task_type = task_type
    self.idx = idx
    self.baseInfo = self.owner:GetBaseInfo()
    self.taskInfo = self.owner:GetTaskInfoByType(task_type)[idx]
    self.propRes  = self.owner:GetCostPropInfo()                   -- 消耗的道具
    self.costs    = self.owner:GetTaskCosts(task_type, idx)        -- 消耗的物品
    self.reward   = self.owner:GetTaskReward(task_type, idx)[1]    -- 兑换后的物品
    self.leftCnt  = self.taskInfo.leftTryCount                     -- 剩余可以兑换的次数
    self.callback = callback


    self:GetCanBuyNum()
    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_num") 
    local ui_panel_slider = wolf.UnitUIMgr:GetUINode(self.ui, "ui_panel_slider")
    Utils.Delay(function ()
        UIHelper.ShowSlide(ui_panel_slider, 1, self.can_buy_num, function (num)
            self:SetBuyNum_(num)
        end)
    end, 0.1)

    self:UpdateUI_()

    self.super.Start(self, self.ui, "activity_festival_activity_exchange_tips")
    self.super.SetBtn(self, "activity_festival_activity_exchange", function() self:Exchange() end)
end

function FestivalExchangeView:Over()
    self.super.Over(self)
end

function FestivalExchangeView:GetCanBuyNum()
    local buy_num = {}
    for i=1,#self.costs do
        local cur = 0
        for j=1,#self.propRes do
            if self.propRes[j].itemId == self.costs[i].itemId then
                cur = self.propRes[j].num
            end
        end
        local price = self.costs[i].needNum
        buy_num[i] = math.floor(cur / price)
    end

    table.sort( buy_num, function(a, b)
        if a < b then
            return true
        end
        return false
    end)

    self.can_buy_num = buy_num[1]
    if self.leftCnt and self.leftCnt > 0 and self.can_buy_num > self.leftCnt then
        self.can_buy_num = self.leftCnt
    end
end

function FestivalExchangeView:UpdateUI_()
    UIicon.SetItem(self.pic_item, UIicon.BagItemData(self.reward))
    -- self.label_name:SetTextColor(Utils.GetQualityColor(self.item_info.quality))
    self.label_name:SetTextStr(self.reward.name)
    local html_str = Utils.GenerateOtherHtmlStr(string.format(Utils.GetString("activity_festival_activity_own_cnt"), self.reward.num), 
                        {temp = "new_ts1", size = 24},
                        {temp = "new_common", size = 24})
    self.label_intro:SetTextStr(html_str)

    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.panel_own, "lbl_num"..i):SetTextStr(self.propRes[i].num)
        wolf.UnitUIMgr:GetUINode(self.panel_own, "img_price"..i):SetImageInfo(self.baseInfo.tabPic..i)
    end

    -- self:SetBuyNum_(1)
end

function FestivalExchangeView:SetBuyNum_(num)
    if not num then num = 1 end
    if num < 1 then num = 1 end
    self.buy_num = num

    self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
        {"recycle_soul_num", "new_common", 22},
        {tostring(self.buy_num), "new_common", 22},
        {"/" .. tostring(self.can_buy_num), "new_common", 22}
    ))

    self:UpdatePriceLabel_()
end

function FestivalExchangeView:UpdatePriceLabel_()
    local costCnt = #self.costs
    for i = 1, 2 do
        local panel_price = wolf.UnitUIMgr:GetUINode(self.panel_price, "price"..i)
        panel_price:SetVisible(i<=costCnt)
        if i <= costCnt then
            local cost = self.costs[i].needNum*self.buy_num
            local index = 0
            if cost > self.costs[i].num or self.taskInfo.leftTryCount < self.buy_num then
                index = 1
            end
            local con_price = wolf.UnitUIMgr:GetUINode(panel_price, "con_price")
            wolf.UnitUIMgr:GetUINode(con_price, index):SetTextStr(cost)
            con_price:SetIndex(index)
            if costCnt == 1 then
                wolf.UnitUIMgr:GetUINode(panel_price, "img_price"):SetImageInfo(self.baseInfo.tabPic..self.task_type)
            else
                wolf.UnitUIMgr:GetUINode(panel_price, "img_price"):SetImageInfo(self.baseInfo.tabPic..i)
            end
        end
    end
end

function FestivalExchangeView:Exchange()
    -- if self.taskInfo.leftTryCount < self.buy_num then
    --     MessageInfo.ShowMsgError("activity_festival_activity_tips_1")
    -- else
    --     local bRet = false
    --     for _, cost in ipairs(self.costs) do
    --         if cost.needNum*self.buy_num > cost.num then
    --             bRet = true
    --         end
    --     end
    --     if bRet then
    --         MessageInfo.ShowMsgError("activity_festival_activity_tips_2")
    --     else
            self.owner:TryToGetRewards(self.task_type, self.taskInfo.taskId, self.buy_num, function()
                PageMgr.CloseView()
                MessageInfo.ShowMsgNormal("activity_festival_activity_tips_3")
            end)
    --     end
    -- end
end

return FestivalExchangeView