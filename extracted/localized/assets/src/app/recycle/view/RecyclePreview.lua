local RecyclePreview = class("RecyclePreview", require "src.app.common.view.UIDialogNew")

function RecyclePreview:ctor(ui)
	self.ui = ui
	self.vid = -1
    self.idx = -1

    self.previewID = nil

    self.super.ctor(self, DialogType.tishi)

	self.box       = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")

    self.heroData = Config.GetDataWithId("hero", "id")

	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:_SetBoxItem(evt) end)
end

function RecyclePreview:Start(vid, idx, cost)
    self.vid, self.idx = vid, idx
    self.super.Start(self, self.ui, "recycle_recycle_preview")
    self.super.SetBtn(self, nil, function()
        CostLimitMgr.CostDiamond(CostLimitMgr.Type.HeroReborn, cost, function()
            RecycleMgr.RecycleConfirm(vid, idx)
        end)
    end)

    if RecycleMgr.SHOW_TAB.SOLIDER == idx then
        self.lbl_title:SetTextStr("recycle_soldier_obtain_items")
    elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
        self.lbl_title:SetTextStr("recycle_treasure_obtain_items")
    elseif RecycleMgr.SHOW_TAB.TREASURECHIP == idx then
        self.lbl_title:SetTextStr("recycle_treasure_chip_items")
    elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
        self.lbl_title:SetTextStr("recycle_treasure_chip_items")
    elseif RecycleMgr.SHOW_TAB.CHARIOTCHIP == idx then
        self.lbl_title:SetTextStr("recycle_chariot_chip_items")
    elseif RecycleMgr.SHOW_TAB.DecoChip == idx then
        self.lbl_title:SetTextStr("recycle_decos_chip_items")
    elseif RecycleMgr.SHOW_TAB.Deco == idx then
        self.lbl_title:SetTextStr("recycle_decos_reborn_obtain_items")
    end
    
	self.box:SetItemNum(0)

    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
        else
            self.box:SetItemNum(cnt)
        end
    end
    self.previewID = DoEvent.RequestEvent(Evt.Evt_Recycle_Preview, RefreshUI, {vid, idx})
end

function RecyclePreview:Over()
    self.super.Over(self)
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Preview, self.previewID)
end

function RecyclePreview:_SetBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local icon = wolf.UnitUIMgr:GetUINode(ui, "common_item_120")

    self.items = RecycleMgr.previewCtrl:GetPreviewByVid(self.vid, self.idx)
    local data = self.items[index]
    if not data then return end
    if data.type == 9 then
        data.lv = data.heroInfo.lv
        data.itemId = data.heroInfo.heroId
        data.pic = data.heroInfo.pic
        data.name = data.heroInfo.name
        data.quality = tonumber(self.heroData[tostring(data.heroInfo.heroId)].aptitude)
    end
    UIicon.SetItem(icon, UIicon.RecycleItemInfo(data))
end

return RecyclePreview