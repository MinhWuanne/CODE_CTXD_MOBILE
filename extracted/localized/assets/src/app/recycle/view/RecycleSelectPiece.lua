local RecycleSelectPiece = class("RecycleSelectPiece")

function RecycleSelectPiece:ctor(ui)
    self.ui = ui
    
    self.MAXCNT  = 6
    self.sel_idx = -1
    self.sel_cnt = 0
    --
    self._tSel_vids = {}
    self._tOrignSel = {}
    self.soul_list  = {}
    --
    self.sel_num_bg	= wolf.UnitUIMgr:GetUINode(self.ui, "select_nums")
    self.sel_num 	= wolf.UnitUIMgr:GetUINode(self.ui, "select_nums/num")
    self.box_items  = wolf.UnitUIMgr:GetUINode(self.ui, "box_items")
    --
    self.box_items:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetEquipSelectBox(event) end)    
end

function RecycleSelectPiece:Start(sel_index, _tSelVid, callback)
    self.sel_idx  = sel_index
    self._tSel_vids = clone(_tSelVid)
    self._tOrignSel = clone(_tSelVid)
    self.callback = callback
    
    self.soul_list = RecycleMgr.soulListCtrl:GetSoulList(1)
    self:UpdateUI()

    self.ui:Show()
end

function RecycleSelectPiece:Over()
    self.ui:Hide()
end

function RecycleSelectPiece:GetSelectVids()
    return self._tSel_vids
end

function RecycleSelectPiece:UpdateUI()
    self.sel_cnt = self:GetSelectCnt()
    self.sel_num_bg:SetVisible(0 ~= self.sel_cnt)
    self.sel_num:SetTextStr(self.sel_cnt)

    self.box_items:SetItemNum(#self.soul_list)
end

-- 获得当前选择碎片或者武将的数量
function RecycleSelectPiece:GetSelectCnt()
    local selectCnt = 0
    for _, _tVid in ipairs(self._tSel_vids) do
        for _, v in ipairs(_tVid) do
            if -1 ~= v then
                selectCnt = selectCnt + 1
            end
        end
    end
    return selectCnt
end

function RecycleSelectPiece:SetEquipSelectBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()

    local btn_select 	= wolf.UnitUIMgr:GetUINode(ui, "ui_btn_select")
    local img_yes 		= wolf.UnitUIMgr:GetUINode(ui, "img_yes")
    local img_noarmy    = wolf.UnitUIMgr:GetUINode(ui, "img_noarmy")
    local lbl_fate      = wolf.UnitUIMgr:GetUINode(ui, "lbl_fate")
    local hero_icon 	= wolf.UnitUIMgr:GetUINode(ui, "common_item_90")
    local rich_exp 		= wolf.UnitUIMgr:GetUINode(ui, "rich_exp")
    local equip_name 	= wolf.UnitUIMgr:GetUINode(ui, "name")
    local quality_bg 	= wolf.UnitUIMgr:GetUINode(ui, "qual_bg")
    
    local soul_def = self.soul_list[index + 1]
    if not soul_def then return end

    if false == table.indexof(self._tSel_vids[1], soul_def.bagInfo.bagVid) then
        img_yes:Hide()
    else
        img_yes:Show()
    end

    img_noarmy:SetVisible(soul_def.bagInfo.notRecruit)
    local txt = ""
    local template = "new_common"
    if soul_def.bagInfo.inFormation then
        txt = "card_battle_allready"
        template = "new_zhanli2"
    elseif soul_def.bagInfo.notRecruit and soul_def.showLink then
        txt = "card_yuanfen"
        template = "new_touxiang_tishi"
    end
    lbl_fate:SetTextStr(txt)
    lbl_fate:SetTextTemplate(template)

    local function SelectItem()
        local key = table.keyof(self._tSel_vids[1], soul_def.bagInfo.bagVid)
        if key then
            self._tSel_vids[1][key] = -1
            self.sel_cnt = self.sel_cnt - 1
            img_yes:Hide()
        else
            if self.sel_cnt >= self.MAXCNT then
                MessageInfo.ShowMsgError("recycle_soul_select_cnt_limit") 
            else
                if -1 == self._tSel_vids[1][self.sel_idx] and -1 == self._tSel_vids[2][self.sel_idx] then
                    self._tSel_vids[1][self.sel_idx] = soul_def.bagInfo.bagVid
                else
                    -- local idx = table.indexof(self._tSel_vids[1], -1)
                    local idx = self:FindIndex()
                    self._tSel_vids[1][idx] = soul_def.bagInfo.bagVid
                end
                img_yes:Show()
                self.sel_cnt = self.sel_cnt + 1
            end
        end
        self.sel_num_bg:SetVisible(0 ~= self.sel_cnt)
        self.sel_num:SetTextStr(self.sel_cnt)
        --
        if self.callback then
            self.callback(self._tSel_vids)
        end
    end
    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectItem)
        
    UIicon.SetItem(hero_icon, UIicon.RecycleSoulData(soul_def.bagInfo))
    --
    local html_str = Utils.GenerateHtmlStr({"recycle_soul_num", "new_common2_24"}, {soul_def.bagInfo.num, "new_common_24"})
    rich_exp:SetTextStr(html_str)
    local quality = (soul_def.bagInfo and soul_def.bagInfo.quality) and soul_def.bagInfo.quality or 1
    equip_name:SetTextStr(soul_def.bagInfo.name)
    Utils.UpdateFontColorByQuality(equip_name, quality, "new_")
    quality_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
end

function RecycleSelectPiece:FindIndex()
    for i = 1, 6 do
        if -1 == self._tSel_vids[1][i] and -1 == self._tSel_vids[2][i] then
            return i
        end
    end
end

return RecycleSelectPiece