local BagUseView = class("BagUseView", require "src.app.common.view.UIDialogNew")

function BagUseView:ctor(ui)
    self.ui = ui

    self.item_vid_current = BagMgr.ITEM_VID_NONE
    self.use_num_current = 0
    self.callback = nil
    self.super.ctor(self, DialogType.tishi)

    self.item = wolf.UnitUIMgr:GetUINode(self.ui, "item")
    self.lbl_name = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_name")
    self.lbl_num = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_num")

    self.ui_panel_slider = wolf.UnitUIMgr:GetUINode(self.ui, "ui_panel_slider")
end

function BagUseView:Start(item_vid, callback,usefunc)
    if nil == self.ui or (self.ui:IsVisible() and self.item_vid_current == item_vid) then return end
    if BagMgr.ITEM_VID_NONE == item_vid then return end

    local item_info = BagMgr.ItemCtrl:GetItemInfo(item_vid)
    if nil == item_info then return end
    self.maxNum = item_info.num
    self.usefunc = usefunc
    self.super.Start(self, self.ui, "bag_item_use")
    self.super.SetBtn(self, "san_slg_ui_btn_use", function() self:DoUse_() end)

    self.item_vid_current = item_vid
    self.callback = callback

    self:UpdateUI_()

    UIHelper.ShowSlide(self.ui_panel_slider, self.maxNum, self.maxNum, function (num)
        self:ChangeUseNum(num)
    end)
end

function BagUseView:Over()
    if nil == self.ui or not self.ui:IsVisible() then return end

    self.item_vid_current = BagMgr.ITEM_VID_NONE
    self.use_num_current = 0
    self.callback = nil
    self.super.Over(self)
    self.ui = nil
end

function BagUseView:UpdateUI_()
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
    if nil == item_info then return end
    UIicon.SetItem(self.item, UIicon.BagItemInfo(item_info))
    self.lbl_name:SetTextColor(Utils.GetQualityColor(item_info["quality"]))
    self.lbl_name:SetTextStr(item_info["name"])
end

function BagUseView:ChangeUseNum(num)
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.item_vid_current)
    if nil == item_info then return end

    if num < 0 then num = 0 end
    if num > item_info["num"] then num = self.maxNum end

    self.use_num_current = num  
    self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
        {"bag_item_use_num", "new_common", 22},
        {tostring(self.use_num_current), "new_common", 22},
        {"/" .. tostring(self.maxNum), "new_common", 22}
    ))
end

function BagUseView:DoUse_()
    if self.use_num_current <= 0 then return end
    local function OnUsed(item_vid, num)
        if nil == self.ui or not self.ui:IsVisible() then return end

        if nil ~= self.callback then
            self.callback(item_vid, num)
            self.callback = nil
        end
        PageMgr.CloseView()
    end
    if self.usefunc then
        self.usefunc(self.item_vid_current,self.use_num_current,OnUsed)
    else
        BagMgr.UseItem(self.item_vid_current, self.use_num_current, OnUsed)
    end
    
end

return BagUseView