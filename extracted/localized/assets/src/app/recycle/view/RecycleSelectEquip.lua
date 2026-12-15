local RecycleSelectEquip = class("RecycleSelectEquip", require "src.app.common.view.UIDialogNew")

function RecycleSelectEquip:ctor(ui)
    self.ui = ui
    
    self.MAXCNT = 6
    self.sel_idx = -1
    self.sel_cnt = 0
    self._tSel_vids = {}
    self.equip_list = {}

    self.sel_num_bg	= wolf.UnitUIMgr:GetUINode(self.ui, "select_nums")
    self.sel_num 	= wolf.UnitUIMgr:GetUINode(self.ui, "select_nums/num")
    self.box_items  = wolf.UnitUIMgr:GetUINode(self.ui, "box_items")

    self.box_items:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetEquipSelectBox(event) end)
    
    self.super.ctor(self, DialogType.tishi)
end

function RecycleSelectEquip:Start(sel_index, _tSelVid, callback)
    self.sel_idx  = sel_index
    self._tSel_vids = clone(_tSelVid)
    self.callback = callback
    
    self.equip_list = RecycleMgr.equipmentListCtrl:GetEquipList()
    self:UpdateUI()

    local function SelectOK()
        if self.callback then
        	self.callback(self._tSel_vids)
        end
        PageMgr.CloseView()
    end
    self.super.Start(self, self.ui, "recycle_soul_select_chip", nil, nil, nil, function()
        self._tSel_vids = self._tOrignSel
    end)
    self.super.SetBtn(self, nil, SelectOK)
end

function RecycleSelectEquip:Over()
    self.super.Over(self)
end

function RecycleSelectEquip:UpdateUI()
    for _, v in ipairs(self._tSel_vids) do
        if -1 ~= v then
            self.sel_cnt = self.sel_cnt + 1
        end
    end
    self.sel_num_bg:SetVisible(0 ~= self.sel_cnt)
    self.sel_num:SetTextStr(self.sel_cnt)

    self.box_items:SetItemNum(#self.equip_list)
end

function RecycleSelectEquip:SetEquipSelectBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()

    local btn_select 	= wolf.UnitUIMgr:GetUINode(ui, "ui_btn_select")
    local img_yes 		= wolf.UnitUIMgr:GetUINode(ui, "img_yes")
    local img_noarmy    = wolf.UnitUIMgr:GetUINode(ui, "img_noarmy")
    local hero_icon 	= wolf.UnitUIMgr:GetUINode(ui, "common_item_90")
    local rich_exp 		= wolf.UnitUIMgr:GetUINode(ui, "rich_exp")
    local equip_name 	= wolf.UnitUIMgr:GetUINode(ui, "name")
    local quality_bg 	= wolf.UnitUIMgr:GetUINode(ui, "qual_bg")    
    local lbl_fate      = wolf.UnitUIMgr:GetUINode(ui, "lbl_fate")
    
    local equip_def = self.equip_list[index + 1]
    if not equip_def then return end

    lbl_fate:Hide()
    if false == table.indexof(self._tSel_vids, equip_def.bagVid) then
        img_yes:Hide()
    else
        img_yes:Show()
    end

    img_noarmy:SetVisible(equip_def.notRecruit)

    local function SelectItem()
        local key = table.keyof(self._tSel_vids, equip_def.bagVid)
        if key then
            self._tSel_vids[key] = -1
            self.sel_cnt = self.sel_cnt - 1
            img_yes:Hide()
        else
            if self.sel_cnt >= self.MAXCNT then
                MessageInfo.ShowMsgError("recycle_soul_select_cnt_limit") 
            else
                if -1 == self._tSel_vids[self.sel_idx] then
                    self._tSel_vids[self.sel_idx] = equip_def.bagVid
                else
                    local idx = table.indexof(self._tSel_vids, -1)
                    self._tSel_vids[idx] = equip_def.bagVid
                end
                img_yes:Show()
                self.sel_cnt = self.sel_cnt + 1
            end
        end
        self.sel_num_bg:SetVisible(0 ~= self.sel_cnt)
        self.sel_num:SetTextStr(self.sel_cnt)
    end
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectItem)
        
    UIicon.SetItem(hero_icon, UIicon.RecycleSoulData(equip_def))
    --
    local html_str = Utils.GenerateHtmlStr({"recycle_soul_num", "new_common2_24"}, {equip_def.num, "new_common_24"})
    rich_exp:SetTextStr(html_str)
    local quality = equip_def.quality and equip_def.quality or 1
    equip_name:SetTextStr(equip_def.name)
    Utils.UpdateFontColorByQuality(equip_name, quality, "new_")
    quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
end

return RecycleSelectEquip