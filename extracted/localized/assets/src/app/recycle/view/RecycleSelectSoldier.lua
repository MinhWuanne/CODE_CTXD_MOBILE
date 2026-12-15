local RecycleSelectSoldier = class("RecycleSelectSoldier")

function RecycleSelectSoldier:ctor(ui)
    self.ui = ui
    
    self.MAXCNT  = 6
    self.sel_idx = -1
    self.sel_cnt = 0
    --
    self._tSel_vids = {}
    self._tOrignSel = {}
    self.soul_list  = {}
    --
    self.sel_num_bg = wolf.UnitUIMgr:GetUINode(self.ui, "select_nums")
    self.sel_num    = wolf.UnitUIMgr:GetUINode(self.ui, "select_nums/num")
    self.btn_left   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
    self.box_items  = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    --
    self.box_items:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetEquipSelectBox(event)
    end)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_items, 268)
end

function RecycleSelectSoldier:Start(sel_index, _tSelVid, callback)
    self.sel_idx  = sel_index
    self._tSel_vids = clone(_tSelVid)
    self._tOrignSel = clone(_tSelVid)
    self.callback = callback
    --
    self.heroArray = RecycleMgr.soulListCtrl:GetSoulList(2)
    self:UpdateUI()

    self.ui:Show()
end

function RecycleSelectSoldier:Over()
    self.ui:Hide()
end

function RecycleSelectSoldier:GetSelectVids()
    return self._tSel_vids
end

function RecycleSelectSoldier:UpdateUI()
    self.sel_cnt = self:GetSelectCnt()
    self.sel_num_bg:SetVisible(0 ~= self.sel_cnt)
    self.sel_num:SetTextStr(self.sel_cnt)

    self.box_items:SetItemNum(#self.heroArray)
end

-- 获得当前选择碎片或者武将的数量
function RecycleSelectSoldier:GetSelectCnt()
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

function RecycleSelectSoldier:SetEquipSelectBox(event)
    local item  = event:GetData_object()
    local ui   = item:GetUIControl()
    local index = item:GetIndex() + 1
    
    local soul_def = self.heroArray[index]
    if not soul_def then return end

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn_recycle_hero")
    local lbl_fate = wolf.UnitUIMgr:GetUINode(btn, "lbl_fate")
    local img_yes = wolf.UnitUIMgr:GetUINode(btn, "img_circle/img_yes")
    local panel_hero_card = wolf.UnitUIMgr:GetUINode(btn, "panel_card/panel_hero_card")
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_lv")
    local label_name = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_name")
    local label_name_n    = wolf.UnitUIMgr:GetUINode(panel_hero_card, "label_name_n")
    local img_bz = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_bz")
    local panel_star = wolf.UnitUIMgr:GetUINode(panel_hero_card, "star")
    local img_frame = wolf.UnitUIMgr:GetUINode(panel_hero_card, "img_frame")
    local img_hero = wolf.UnitUIMgr:GetUINode(panel_hero_card, "clip/icon")
    local img_juexing   = wolf.UnitUIMgr:GetUINode(btn, "img_juexing")

    label_name_n:Hide()
    label_lv:SetTextStr(soul_def.lv .. Utils.GetString("emperor_rule_info_7"))

    if false == table.indexof(self._tSel_vids[2], soul_def.vid) then
        img_yes:Hide()
    else
        img_yes:Show()
    end

    local hero_data = Config.tHERO_ID[tostring(soul_def.heroId)]
    img_bz:SetImageInfo(Utils.GetHeroArms(tonumber(hero_data.role)))
    img_frame:SetImageInfo("card_new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    img_juexing:SetVisible(soul_def.isJuexing~=0)
    lbl_fate:SetVisible(soul_def.showLink==true)
    
    if soul_def.qualLv-1 == 0 then
        label_name:SetTextStr(soul_def.name)
    else
        label_name:SetTextStr(soul_def.name .. "+" .. soul_def.qualLv-1)
    end
    label_lv:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))
    label_name_n:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_data.aptitude))

    img_hero:SetImageFileInfo("Data/Art/Frame/pic/miniCard.module")
    img_hero:SetImageInfo(soul_def.pic)
    img_hero:SetLocalScale(1.3)
    img_hero:SetLocalPos(cc.p(5, -15))

    local function SelectItem()
        local key = table.keyof(self._tSel_vids[2], soul_def.vid)
        if key then
            self._tSel_vids[2][key] = -1
            self.sel_cnt = self.sel_cnt - 1
            img_yes:Hide()
        else
            if self.sel_cnt >= self.MAXCNT then
                MessageInfo.ShowMsgError("recycle_soul_select_cnt_limit") 
            else
                if -1 == self._tSel_vids[2][self.sel_idx] and -1 == self._tSel_vids[1][self.sel_idx] then
                    self._tSel_vids[2][self.sel_idx] = soul_def.vid
                else
                    -- local idx = table.indexof(self._tSel_vids[2], -1)
                    local idx = self:FindIndex()
                    self._tSel_vids[2][idx] = soul_def.vid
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
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectItem)
end

function RecycleSelectSoldier:FindIndex()
    for i = 1, 6 do
        if -1 == self._tSel_vids[1][i] and -1 == self._tSel_vids[2][i] then
            return i
        end
    end
end

return RecycleSelectSoldier