local BagSellView = class("BagSellView", require "src.app.common.view.UIDialogNew")

function BagSellView:ctor(ui)
    self.item_vid_current = BagMgr.ITEM_VID_NONE
    self.sell_num_current = 0
    self.callback = nil

    self.ui = ui

    -- self.onlyOne = false
    
    self.super.ctor(self, DialogType.tishi)

    self.item = wolf.UnitUIMgr:GetUINode(self.ui, "item")
    self.lbl_name = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_name")

    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_num")
    self.lbl_cost = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_cost")

--     self.scroll = wolf.UnitUIMgr:GetUINode(self.ui, "scroll")
--     self.prog_bar = wolf.UnitUIMgr:GetUINode(self.ui, "prog_bar")
--     self.btn_min = wolf.UnitUIMgr:GetUINode(self.ui, "btn_min")
--     self.btn_max = wolf.UnitUIMgr:GetUINode(self.ui, "btn_max")
--     self.scroll:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, function() self:OnScroll_() end)
--     self.btn_min:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:OnMin_() end)
--     self.btn_max:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:OnMax_() end)

    self.ui_panel_slider = wolf.UnitUIMgr:GetUINode(self.ui, "ui_panel_slider")
end

function BagSellView:Start(item_vid, callback)
    if nil == self.ui or (self.ui:IsVisible() and self.item_vid_current == item_vid) then return end
    if BagMgr.ITEM_VID_NONE == item_vid then return end

    local item_info = BagMgr.ItemCtrl:GetItemInfo(item_vid)
    if nil == item_info then return end
    -- if item_info.num > 1 then
    --     self.maxNum = item_info.num - 1
    -- else
    --     self.onlyOne = true
    -- end
    self.maxNum = item_info.num
    
    self.super.Start(self, self.ui, "bag_item_sell")
    self.super.SetBtn(self, "bag_item_btn_sell", function() self:DoSell_() end)

    self.item_vid_current = item_vid
    self.callback = callback

    self:UpdateUI_()
    UIHelper.ShowSlide(self.ui_panel_slider, 1, self.maxNum, function (num)
        self:ChangeUseNum(num)
    end)
end

function BagSellView:Over()
    if nil == self.ui or not self.ui:IsVisible() then return end
    
    self.item_vid_current = BagMgr.ITEM_VID_NONE
    self.sell_num_current = 0
    self.callback = nil
    self.super.Over(self)
    self.ui = nil
end

function BagSellView:UpdateUI_()
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
    if nil == item_info then return end

    UIicon.SetItem(self.item, UIicon.BagItemInfo(item_info))
    self.lbl_name:SetTextColor(Utils.GetQualityColor(item_info["quality"]))
    self.lbl_name:SetTextStr(item_info["name"])
end


function BagSellView:ChangeUseNum(num)
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
    if nil == item_info then return end

    if num < 0 then num = 0 end
    if num > item_info["num"] then num = self.maxNum end

    self.sell_num_current = num
    self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
        {"bag_item_sell_num", "new_common", 30},
        {tostring(self.sell_num_current), "new_common", 30},
        {"/" .. tostring(self.maxNum), "new_common", 30}
    ))
    self.lbl_cost:SetTextStr(tostring(item_info["price"] * (self.sell_num_current)))
end

-- function BagSellView:OnScroll_(event)
--     local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
--     if nil == item_info then return end
--     if self.onlyOne then
--         self.scroll:SetPercentage(100)
--         return
--     end

--     local percentage = event:GetData_float()
--     self.prog_bar:SetPercentage(percentage)
--     local num = math.floor(percentage * self.maxNum)

--     self:ChangeSellNum_(num, false)
-- end

-- function BagSellView:OnMin_()
--     local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
--     if nil == item_info then return end
--     if self.onlyOne then return end
--     self.prog_bar:SetPercentage(0)
--     self:ChangeSellNum_(0, true)
-- end

-- function BagSellView:OnMax_()
--     local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
--     if nil == item_info then return end
--     if self.onlyOne then return end
--     self.prog_bar:SetPercentage(100)
--     self:ChangeSellNum_(self.maxNum, true)
-- end

-- function BagSellView:ChangeSellNum_(num, move_scroll)
--     local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
--     if nil == item_info then return end

--     if num < 0 then num = 0 end
--     if num > self.maxNum then num = self.maxNum end

--     self.sell_num_current = num

--     if true == move_scroll then
--         self.scroll:RemoveEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer)
--         self.scroll:SetPercentage(self.sell_num_current / (self.maxNum))
--         self.prog_bar:SetPercentage(self.sell_num_current / (self.maxNum))
--         self.scroll:AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, function(event) self:OnScroll_(event) end)
--     end

--     if self.onlyOne then
--         self.sell_num_current = self.sell_num_current - 1
--         self.maxNum = self.maxNum - 1
--     end
--     self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
--         {"bag_item_sell_num", "new_common", 30},
--         {tostring(self.sell_num_current+1), "new_common", 30},
--         {"/" .. tostring(self.maxNum+1), "new_common", 30}
--     ))
--     self.lbl_cost:SetTextStr(tostring(item_info["price"] * (self.sell_num_current+1)))
--     -- if self.sell_num_current+1 > 0 then
--     --     UIbtn.ActiveBtn(self.btn_sell)
--     -- else
--     --     UIbtn.ForbidBtn(self.btn_sell)
--     -- end
-- end

function BagSellView:DoSell_()
    if self.sell_num_current <= 0 then return end
    local function OnSold(item_vid, num)
        if nil == self.ui or not self.ui:IsVisible() then return end

        if nil ~= self.callback then
            self.callback()
            self.callback = nil
        end
        PageMgr.CloseView()

        self:Over()
    end

    BagMgr.SellItem(self.item_vid_current, self.sell_num_current, OnSold)
end

return BagSellView