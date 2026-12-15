local BagMergeView = class("BagMergeView", require "src.app.common.view.UIDialogNew")

function BagMergeView:ctor(ui)
    self.ui = ui
    self.item_data = nil
    self.need_num = 0
    self._tNeed = Config.GetData("item_transfer")

    self.item      = wolf.UnitUIMgr:GetUINode(self.ui, "item")
    self.lbl_merge = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_merge")
    self.lbl_name  = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_name")
    self.lbl_num   = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_num")
    self.prog_bar  = wolf.UnitUIMgr:GetUINode(self.ui, "prog_bar")

    self.super.ctor(self, DialogType.tishi)
end

function BagMergeView:Start(bagVid, callback)
    self.bagVid = bagVid
    self.callback = callback
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
    for _, v in pairs(self._tNeed) do
        if item_info.itemId == tonumber(v.item_id) then
            self.need_num = tonumber(v.num)
            break
        end
    end

    self.super.Start(self, self.ui, "")
    
    self:_SetView()
    self.lbl_num:SetTextStr("")
    self.lbl_name:SetTextStr("")

    self:UpdateView()
    self.ui:Show()
end

function BagMergeView:Over()
    if self.ui then
        self.lbl_num:SetTextStr("")
        self.lbl_name:SetTextStr("")
        self.ui:Hide()
        self.super.Over(self)
        self.ui = nil
    end
end

function BagMergeView:OnHideOver()
    if self.item_data then
        Utils.ShowRewards({self.item_data})
        self.item_data = nil
    end
end

-- 设置显示来源/合成
function BagMergeView:_SetView()
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
    if item_info.num < self.need_num then
        local function GetItemSource()
            PageMgr.CloseView()
            local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.BagItemInfo(item_info)))
        end
        self:SetTitle("bag_item_source")
        self.super.SetBtn(self, "san_slg_ui_btn_use", GetItemSource)
    else
        local function MergeItem()
            local function Callback(data)
                self.item_data = data
                if self.callback then
                    self.callback()
                end
                PageMgr.CloseView()
            end
            BagMgr.ComposeChips(self.bagVid, Callback)
        end
        self:SetTitle("equip_synth")
        self.super.SetBtn(self, "san_slg_ui_btn_use", MergeItem)
    end
end

function BagMergeView:UpdateView()
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
    UIicon.SetItem(self.item, UIicon.BagItemInfo(item_info))
    local num = item_info.num
    if item_info.num < self.need_num then
        local html_str = Utils.GenerateHtmlStr({"item_access_stock_1", "new_common", 25}, 
                                {item_info.num .. '/' .. self.need_num, "new_common", 25})
        self.lbl_num:SetTextStr(html_str)
    else
        local html_str = Utils.GenerateHtmlStr({"item_access_stock_1", "new_common", 25}, 
                                {item_info.num .. '/' .. self.need_num, "new_common", 25})
        self.lbl_num:SetTextStr(html_str)
    end
    self.prog_bar:SetPercentage(item_info.num/self.need_num, true)
    self.lbl_name:SetTextStr(item_info.name)
    Utils.UpdateFontColorByQuality(self.lbl_name, item_info.quality, "new_")
    self.lbl_merge:SetTextStr(item_info.intro)
end

return BagMergeView
