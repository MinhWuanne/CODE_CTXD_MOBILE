local BagView = class("BagView")

function BagView:ctor(ui)
    self.ui = ui

    self.tab_idx = nil
    self.itemList = nil
    self.itemInfo = nil
    self.bagVid = -1
    self.bagInfoID = nil
    self.bagItemID = nil
    self.rpName = {"tbtn_all", "tbtn_consume", "tbtn_equip", "tbtn_material", "tbtn_piece", "tbtn_deco", "tbtn_gem"}

    self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.lbl_empty = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_empty")
    self.box       = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.panel_info= wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
    --
    self.icon_item = wolf.UnitUIMgr:GetUINode(self.panel_info, "item")
    self.lbl_name  = wolf.UnitUIMgr:GetUINode(self.panel_info, "lbl_name")
    self.lbl_num   = wolf.UnitUIMgr:GetUINode(self.panel_info, "lbl_num")
    self.lbl_intro = wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_intro/lbl_intro")
    self.lbl_extra = wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_intro/lbl_extra")
    self.lbl_date  = wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_intro/lbl_date")
    self.panel_price= wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_price")
    self.lbl_cost  = wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_price/lbl_cost")
    self.btn_share = wolf.UnitUIMgr:GetUINode(self.panel_info, "btn_share")
    self.btn_sell  = wolf.UnitUIMgr:GetUINode(self.panel_info, "btn_sell")
    self.btn_equip = wolf.UnitUIMgr:GetUINode(self.panel_info, "btn_equip")
    self.btn_merge = wolf.UnitUIMgr:GetUINode(self.panel_info, "btn_merge")
    self.btn_use   = wolf.UnitUIMgr:GetUINode(self.panel_info, "btn_use")
    --
    local _tTabText = {"bag_item_type_all", "bag_item_type_consumable", "bag_item_type_equipment", "bag_item_type_material", "bag_item_type_piece", "bag_item_type_deco", "bag_item_type_gem"}
    
    -- 命格加开关
    if not VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) and BagMgr.TabType.Type_Deco ~= nil then
        _tTabText = {"bag_item_type_all", "bag_item_type_consumable", "bag_item_type_equipment", "bag_item_type_material", "bag_item_type_piece", }
    end
    self.tabs, self.tbtns = UITab.MakeTabVer(self.panel_tab, 196, 678, _tTabText)
    self.tabs:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt)
        self:SwitchBagTab(evt)
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxItem(evt)
    end)
    --
    UIbtn.MakeBtn(self.btn_use, "bag_item_use", function()
        self:UseItem()
    end)
    UIbtn.MakeBtn(self.btn_equip, "bag_item_equip", function()
        self:EquipItem()
    end)
    UIbtn.MakeBtn(self.btn_sell, "bag_item_sell", function()
        self:SellItem()
    end)
    UIbtn.MakeBtn(self.btn_merge, "equip_synth", function()
        self:MergeItem()
    end)
    UIbtn.MakeBtn(self.btn_share, "bag_share_chat", function()
        self:ShareItem()
    end)
    --
    self:CreateTabRp()
end

function BagView:Start(tab_idx)
    self.tab_idx = tab_idx or BagMgr.TabType.Type_All

    self:SetUI()
    --
    self.tabs:InitTab(self.tab_idx)
end

function BagView:Over()
    self.bag_info = {}    

    self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_BagView_Info, self.bagInfoID)
    DoEvent.RemoveEvent(Evt.Evt_BagView_ItemInfo, self.bagItemID)

    TipsMgr.HideTreasureTip()
end

-- 创建页签红点
function BagView:CreateTabRp()
    for k, tbtn in ipairs(self.tbtns) do
        local rp = display.newFrame()
        rp:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        rp:SetAnchorPoint(cc.p(0.5, 0.5))
        rp:SetFrame("common_ts_1")
        tbtn:AddChild(rp)
        rp:SetLocalPos(cc.p(15, tbtn:GetSize().y-15))
        rp:SetNodeName(self.rpName[k])
        rp:Hide()
    end
end

function BagView:SetUI()
    self:ClearItemInfo()
    for i = 0, 4 do
        self:SetRpVisibleByIdx(i, false)
    end
    self.box:SetItemNum(0)
end

function BagView:ClearItemInfo()
    self.icon_item:Hide()
    self.lbl_name:SetTextStr("")

    self.lbl_num:SetTextStr("")

    self.lbl_intro:SetTextStr("")
    self.lbl_extra:SetTextStr("")
    self.lbl_date:SetTextStr("")
    self.lbl_cost:SetTextStr("")
    
    self.panel_price:Hide()
    self.btn_sell:Hide()
    self.btn_use:Hide()
    self.btn_equip:Hide()
    self.btn_merge:Hide()
    self.btn_share:Hide()
end

-- 设置红的显示
function BagView:SetRpVisibleByIdx(tab_idx, visible)
    local tbtn = self.tbtns[tab_idx+1]
    if tbtn then
        local rp = tbtn:GetChildByName(self.rpName[tab_idx+1]):SetVisible(visible)
    end
end

function BagView:GetBagData(tab_idx)
    local function RefreshUI(itemList)
        if not itemList then
            print("--- server error ---")
        end
        self.itemList = itemList
        self:UpdateUI()
        --
        self.ui:Show()
    end
    self.bagInfoID = DoEvent.RequestEvent(Evt.Evt_BagView_Info, RefreshUI, tab_idx)
end

function BagView:SwitchBagTab(evt)
    local index = evt:GetData_int()
    
    self.bagVid = -1
    self.tab_idx = index
    self:ClearItemInfo()
    self:GetBagData(self.tab_idx)
    --
    PageMgr.SetMgrStartArags("BagMgr", Common.Pack(self.tab_idx))
end

function BagView:UpdateUI()
    local itemNum = #self.itemList
    if itemNum and itemNum ~= 0 then
        self:RestView(false)
        self:SetTabPoint()
        self.box:SetItemNum(itemNum)
    elseif itemNum == 0 or not itemNum then
        self:RestView(true)
        self.box:SetItemNum(0)
    end
end

function BagView:SetBoxItem(evt)
    local item = evt:GetData_object()
    local index = item:GetIndex()+1
    local ui = item:GetUIControl()

    local data = self.itemList[index]

    UIicon.SelectItem(ui, data.bagVid == self.bagVid)
    local function SelectItem()
        self.bagVid = data.bagVid
        UIicon.SelectItem(ui, true)
        BagMgr.BagCtrl:ResetItemNew(data.type, data.bagVid)
        self:SetTabPoint()
        self.box:RefreshItem()
        self:RefreshItemInfo(self.bagVid)
    end
    UIicon.SetItem(ui, UIicon.BagItemData(data), SelectItem)
    --
    if data.bagVid == self.bagVid then
        UIicon.SelectItem(ui, true)
    elseif self.bagVid == BagMgr.ITEM_VID_NONE and index == 1 then
        UIicon.SelectItem(ui, true)
        SelectItem()
    else
        UIicon.SelectItem(ui, false)
    end
end

function BagView:RestView(isEmpty)
    if isEmpty then
        self.lbl_empty:Show()
        self:ClearItemInfo()
    else
        self.lbl_empty:Hide()
        self:ClearItemInfo()
    end
end

function BagView:SetBtnStatus(item_data)
    local item_type = item_data.type
    local info = BagMgr.BagCtrl:GetItemData(item_data.bagVid)
    if item_type == SanItemType.TYPE_EQUIPMENT or item_type == SanItemType.TYPE_TREASURE then
        self.btn_merge:Hide()
        self.btn_equip:Show()
        self.btn_use:Hide()
        local data = BagMgr.BagCtrl:GetItemData(self.bagVid)
        if item_type == SanItemType.TYPE_TREASURE then
            if data.itemId >= 2027 and data.itemId <= 2031 then
                self.btn_equip:Hide()
                self.btn_use:Show()
                self.btn_share:Hide()
            else
                self.btn_share:Show()
            end
        end
    elseif item_type == SanItemType.TYPE_CHIP or
        item_type == SanItemType.TYPE_TREASURE_CHIP or
        item_type == SanItemType.TYPE_DECO_CHIP then
        if info.isRedHeroChip or info.isGoldenHeroChip or info.itemId == 86 or info.itemId == 87 then
            self.btn_merge:Hide()
            self.btn_equip:Hide()
            self.btn_use:Show()
        else
            self.btn_merge:Show()
            self.btn_equip:Hide()
            self.btn_use:Hide()
            self.btn_share:Hide()
        end
    else
        self.btn_merge:Hide()
        self.btn_equip:Hide()
        self.btn_use:Show()
        self.btn_share:Hide()
    end
end

function BagView:SetTabPoint()
    local _tSet = BagMgr.BagCtrl:GetBagNewItemSet()
    local has_rp = false
    for i = 0, 4 do
        local tabNode = self.tabs:GetTabControl(i)
        if table.indexof(_tSet, i) then
            self:SetRpVisibleByIdx(i, true)
            has_rp = true
        else
            self:SetRpVisibleByIdx(i, false)
        end
    end
    self:SetRpVisibleByIdx(0, has_rp)
end

function BagView:RefreshItemInfo(bagVid)
    local function UpdateItemInfo(item_data)
        if item_data then
            self:SetBtnStatus(item_data)      
            UIicon.SetItem(self.icon_item, UIicon.BagItemInfo(item_data))
            self.icon_item:Show()
            self.lbl_name:SetTextStr(item_data.name)
            self.lbl_name:SetTextTemplate("ui_icon_title_" .. Utils.GetQuality(item_data.quality))

            self.lbl_num:SetTextStr(Utils.GenerateHtmlStr(
                {"item_access_stock_1", "new_common", 20},
                {tostring(item_data.num), "new_common", 20},
                {"item_access_stock_2", "new_common", 20}
            ))

            self.lbl_intro:SetTextStr(item_data.intro)
            self.lbl_extra:SetTextStr(item_data.introAdditional)
            if nil ~= item_data.expireDate and "" ~= item_data.expireDate then
                self.lbl_date:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("bag_item_expire_date"), item_data.expireDate))
            else
                self.lbl_date:SetTextStr("")
            end

            self.btn_sell:Show()
            if item_data.price <= 0 then
                self.panel_price:Hide()
                UIbtn.ForbidBtn(self.btn_sell)
            else
                self.panel_price:Show()
                self.lbl_cost:SetTextStr(tostring(item_data.price))
                UIbtn.ActiveBtn(self.btn_sell)
            end
            --
            if item_data.type == SanItemType.TYPE_TREASURE and (item_data.itemId < 2027 or item_data.itemId > 2031) then
                TipsMgr.ShowTreasureTip(item_data, self.icon_item, "left", 60, 1, 1)
            elseif item_data.type == SanItemType.TYPE_GEM then
                GemMgr.GetStoneInfo(item_data.bagVid, function(itemInfo)
                    TipsMgr.ShowTreasureTip(itemInfo, self.icon_item, "left", 60, 1, 4)
                end)
            elseif item_data.type == SanItemType.TYPE_VIP_CHEST then
                if TipsMgr.IsHaveVipChestTip() then
                    TipsMgr.HideVipChestTip()
                else
                    TipsMgr.ShowVipChestTip(item_data, self.icon_item, "left", 60, 1)
                end
            else
                TipsMgr.HideTreasureTip()
            end
        end
    end
    self.bagItemID = DoEvent.RequestEvent(Evt.Evt_BagView_ItemInfo, UpdateItemInfo, bagVid)
end

function BagView:UseItem()
    if BagMgr.ITEM_VID_NONE == self.bagVid or not self.bagVid then return end
    
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
    if item_info.type == SanItemType.TYPE_CHEST
        or item_info.type == SanItemType.TYPE_VIPCARD
        or item_info.type == SanItemType.TYPE_PHANTOM
        or item_info.type == SanItemType.TYPE_DECO_ESSENCE 
        or item_info.type == SanItemType.TYPE_VIP_CHEST
        then
        TipsMgr.HideVipChestTip()
        PageMgr.OpenView("src.app.bag.view.BagUseView", Common.Pack(self.bagVid, function()
            self.bagVid = -1
            self:GetBagData(self.tab_idx)
        end), Common.Pack(BagMgr.ui_use))
    elseif item_info.type == SanItemType.TYPE_DYN_CHEST then
        local function GetRewards( data )
            local rewardNum = data.rewardNum
            local rewards = data.rewardList
            rewards.bagVid = item_info.bagVid
            Utils.ShowRewards(rewards, function ( num )
                BagMgr.BagCtrl:ResetBagItemNum(item_info.bagVid,item_info.num - num)
                BagMgr.ItemCtrl:ResetItemNum(item_info.bagVid,item_info.num - num)
                self.bagVid = -1
                self:GetBagData(0)
            end,false, nil,rewardNum,item_info.num)
        end
        UIicon.CheckIcon(UIicon.BagItemData(item_info), GetRewards)
    elseif item_info.type == SanItemType.TYPE_DYN_RANDOM_CHEST then--随机宝箱
        PageMgr.OpenView("src.app.bag.view.BagUseView", Common.Pack(self.bagVid,nil,function ( _,num,cb )
            local function GetRewards( data )
                local rewardNum = -1
                local rewards = data.rewardList
                rewards.bagVid = item_info.bagVid
                Utils.ShowRewards(rewards, function ( num )
                    BagMgr.BagCtrl:ResetBagItemNum(item_info.bagVid,item_info.num - num)
                    BagMgr.ItemCtrl:ResetItemNum(item_info.bagVid,item_info.num - num)
                    self.bagVid = -1
                    self:GetBagData(0)
                    end,false, nil,rewardNum,num)
            end
            UIicon.CheckIcon(UIicon.BagItemData(item_info), GetRewards)
            if cb then
                cb()
            end
        end), Common.Pack(BagMgr.ui_use))
    else
        JumpMgr.Jump(item_info.useAccess)
    end
end

function BagView:EquipItem()
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
    JumpMgr.Jump(item_info.useAccess)
end

function BagView:SellItem()
    PageMgr.OpenView("src.app.bag.view.BagSellView", Common.Pack(self.bagVid, function()
        self.bagVid = -1
        self:GetBagData(self.tab_idx)
    end), Common.Pack(BagMgr.ui_sell))
end

function BagView:MergeItem()
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
    if item_info.type == SanItemType.TYPE_TREASURE_CHIP or
        item_info.type == SanItemType.TYPE_DECO_CHIP then
        PageMgr.OpenView("src.app.bag.view.BagMergeView", Common.Pack(self.bagVid, function()
            self.bagVid = -1
            self:GetBagData(self.tab_idx)
        end), Common.Pack(BagMgr.ui_merge))
    else
        JumpMgr.Jump(item_info.useAccess)
    end
end

function BagView:ShareItem()
    local item_info = BagMgr.ItemCtrl:GetItemInfo(self.bagVid)
    ChatMgr.ShowOffTreasure(item_info.bagVid, item_info.name, item_info.quality)
end

return BagView
