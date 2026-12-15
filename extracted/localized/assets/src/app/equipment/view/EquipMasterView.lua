local EquipMasterView = class("EquipMasterView", require "src.app.common.view.UIDialogNew")

function EquipMasterView:ctor(ui)
    self.ui = ui
    self.hero_vid = -1
    self.hero_id  = -1
    self.equip_pos = -1
    self.master_type = -1
    self.master_lv = 0
    self.master_info = {}
    self.equipment_list = {} -- 装备数据列表
    self.treasure_list = {} -- 宝物数据列表
    self.pre_attribute = {}
    self.hero_info = nil

    self.title_txt = {"equip_master_strength", "equip_master_awake", "treasure_master_strength", "treasure_master_awake"}
    self.intro_txt = {"equip_click_equip_strength", "equip_click_equip_awake", "equip_click_treasure_strength", "equip_click_treasure_awake"}

    self.tab_attr_name = {
        [EquipmentMgr.MASTER_TYPE.EquipStrength]    = {"att", "def", "maxHp"},
        [EquipmentMgr.MASTER_TYPE.EquipRefine]      = {"extraDamage", "reduceDamage"},
        [EquipmentMgr.MASTER_TYPE.TreasureStrength] = {"att", "def", "maxHp"},
        [EquipmentMgr.MASTER_TYPE.TreasureAwake]    = {"crit", "dodge"},
    }

    self.ui:Hide()

    self.box_items   = wolf.UnitUIMgr:GetUINode(self.ui, "box_items")
    self.panel_attrs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
    self.page_info   = wolf.UnitUIMgr:GetUINode(self.ui, "page_info")
    self.panel_tab   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")

    self.lbl_intro = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_intro")
    self.lbl_title = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_title")
    self.lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_lv")
    self.lbl_lv_a = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_lv_a")
    self.lbl_sub_title = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "lbl_sub_title")

    local _tab_txt = {"equipment_strength_master", "equip_refine_master", "treasure_strength_master", "treasure_awake_master"}
    self.tab_master = UITab.MakeTabHorDlg(self.panel_tab, 1124, _tab_txt)

    UnLockMgr.AddTabEventLua(self.tab_master, {UnLock.ZBQH, UnLock.ZBJL, UnLock.BWQH, UnLock.BWSX}, function(event)
        self:_SwitchTab(event)
    end, UnLockMgr.RT)

    self.box_items:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:_SetBoxItem(evt) end)
    
    self.super.ctor(self, DialogType.tishi)
end

function EquipMasterView:Start(hero_vid, hero_id, equip_pos, master_type, master_lv)
    self.hero_vid = hero_vid
    self.hero_id  = hero_id
    self.equip_pos = equip_pos
    self.master_type = master_type or EquipmentMgr.MASTER_TYPE.EquipStrength
    self.master_lv = master_lv

    self.super.Start(self, self.ui, "equip_strength_master")


    self:getHeroInfo(self.hero_id)
    self:GetEquipList(self.hero_vid, function()
        self.tab_master:InitTab(master_type)
    end)
end

function EquipMasterView:Over()
    if self.ui then
        EquipmentMgr.equip_master = {}
        self.super.Over(self)
    end
end

function EquipMasterView:GetEquipList(hero_vid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            for pos, equip_info in pairs(recv_data.data.equip) do
                local equip_def = require("src.app.equipment.data.EquipDef").new()
                equip_def:SetData(equip_info)
                if NEquipmentData.GetCurEquipType(tonumber(pos)) == EquipmentMgr.SHOW_TAB.Treasure then
                    if equip_def.heroVid then
                        table.insert(self.treasure_list, equip_def)
                    end
                else
                    table.insert(self.equipment_list, equip_def)
                end
            end
            table.sort(self.treasure_list, function(n1, n2) return n1.pos < n2.pos end)
            table.sort(self.equipment_list, function(n1, n2) return n1.pos < n2.pos end)
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("hero@getEquipInfo", {vid = hero_vid}, Recv)
end

function EquipMasterView:getHeroInfo(hero_id)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.hero_info = recv_data.data.heroInfo[1]
        end
    end
    Network.Send_A("hero@getHeroInfo", {heroId = hero_id}, Recv)    
end


function EquipMasterView:_SwitchTab(event)
    local index = event:GetData_int()
    self.list = {}
    if EquipmentMgr.MASTER_TYPE.EquipStrength == index or EquipmentMgr.MASTER_TYPE.EquipRefine == index then
        self.list = self.equipment_list
    else
        self.list = self.treasure_list
        if 0 == #self.list then
            self.tab_master:SetTab(self.master_type)
            MessageInfo.ShowMsgError("dress_treasure_first")
            return            
        end
    end
    self.master_type = index
    self.lbl_intro:SetTextStr(self.intro_txt[index+1])

    local function Callback()
        self.master_info = EquipmentMgr.equip_master[self.master_type+1]
        self:UpdateHeroInfo()
        self.box_items:SetItemNum(#self.list)
        self.ui:Show()
    end
    EquipmentMgr.GetEquipMaster(self.hero_vid, self.master_type+1, Callback)
end

function EquipMasterView:_SetBoxItem(event)
    local item = event:GetData_object()
    local panel = item:GetUIControl()
    local index = item:GetIndex()

    local btn            = wolf.UnitUIMgr:GetUINode(panel, "btn")
    local rich_strength = wolf.UnitUIMgr:GetUINode(btn, "rich_strength")
    local lbl_exp       = wolf.UnitUIMgr:GetUINode(btn, "lbl_exp")
    local bar_exp       = wolf.UnitUIMgr:GetUINode(btn, "bar_exp")
    local equip_name    = wolf.UnitUIMgr:GetUINode(btn, "name")
    local qual_bg       = wolf.UnitUIMgr:GetUINode(btn, "qual_bg")
    local equip_icon    = wolf.UnitUIMgr:GetUINode(btn, "common_item_90")

    local data = self.list[index+1]
    if not data then return end
    if EquipmentMgr.MASTER_TYPE.EquipStrength == self.master_type or EquipmentMgr.MASTER_TYPE.TreasureStrength == self.master_type then
        local cur_lv = data.current.lv
        local name = data.current.name
        local quality = data.current.quality

        UIicon.SetItem(equip_icon, UIicon.SoliderEquipData(data.current))
        Utils.UpdateFontColorByQuality(equip_name, quality, "new_", name)
        qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))

        lbl_exp:SetTextStr(cur_lv .. '/' .. (self.master_info.nextTarget or cur_lv))
        bar_exp:SetPercentage(cur_lv/(self.master_info.nextTarget or cur_lv), true)
    elseif EquipmentMgr.MASTER_TYPE.EquipRefine == self.master_type then
        local jlLv = data.current.jlLv
        local name = data.current.name
        local quality = data.current.quality

        UIicon.SetItem(equip_icon, UIicon.SoliderEquipData(data.current))
        Utils.UpdateFontColorByQuality(equip_name, quality, "new_", name)
        qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
        lbl_exp:SetTextStr(jlLv .. '/' .. (self.master_info.nextTarget or jlLv))
        bar_exp:SetPercentage(jlLv/(self.master_info.nextTarget or jlLv), true)

    else
        local cur_star = data.current.star
        local name = data.current.name
        local quality = data.current.quality

        UIicon.SetItem(equip_icon, UIicon.SoliderEquipData(data.current))
        Utils.UpdateFontColorByQuality(equip_name, quality, "new_", name)
        qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(quality))
        lbl_exp:SetTextStr(cur_star .. '/' .. (self.master_info.nextTarget or cur_star))
        bar_exp:SetPercentage(cur_star/(self.master_info.nextTarget or cur_star), true)
    end

    local function Click()
        PageMgr.CloseView()
        local tab_idx = EquipmentMgr.E_TAB_INDEX.Strength
        if self.master_type == EquipmentMgr.MASTER_TYPE.EquipStrength then
            tab_idx = EquipmentMgr.E_TAB_INDEX.Strength
        elseif self.master_type == EquipmentMgr.MASTER_TYPE.EquipRefine then
            tab_idx = EquipmentMgr.E_TAB_INDEX.Refine
        elseif self.master_type == EquipmentMgr.MASTER_TYPE.TreasureStrength then
            tab_idx = EquipmentMgr.T_TAB_INDEX.Strength
        elseif self.master_type == EquipmentMgr.MASTER_TYPE.TreasureAwake then
            tab_idx = EquipmentMgr.T_TAB_INDEX.Awake
        end
        EquipmentMgr.eqiupView:Intent(self.hero_vid, data.pos, tab_idx)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Click)
end

function EquipMasterView:UpdateHeroInfo()
    local _tAttr = self.tab_attr_name[self.master_type]

    self._tpreAddInfo = string.split(self.master_info.currAddInfo, ";")
    self._tnewAddInfo = string.split(self.master_info.nextAddInfo, ";")

    self.page_info:ClearPage()
    -- for _, v in ipairs(_tAttr) do
    --     local matster_attr = wolf.UnitUIMgr:CreateUITemplate("panel_matster_attr")
    --     local img_icon = wolf.UnitUIMgr:GetUINode(matster_attr, "img_icon")
    --     local lbl_attr_b = wolf.UnitUIMgr:GetUINode(matster_attr, "lbl_attr_b")
    --     local lbl_attr_a = wolf.UnitUIMgr:GetUINode(matster_attr, "lbl_attr_a")

    --     local attr_b = self.hero_info[v]
    --     local attr_a = self.master_info.heroInfo[v]

    --     img_icon:SetImageInfo("common_icon_" .. v)
    --     lbl_attr_b:SetTextStr(attr_b)
    --     lbl_attr_a:SetTextStr(attr_a)

    --     self.page_info:AddPage(matster_attr)
    -- end
    self:UpdateAttrAdd()

    self.lbl_sub_title:SetTextStr(self.master_info.nextLvIntro or "")
    local cur_lv = self.master_info.currentLv or 0
    local next_lv = self.master_info.nextLevel or cur_lv
    self.lbl_lv_a:SetTextStr(next_lv .. Utils.GetString("equip_select_treasure_lv"))
    local strength_lv_txt = {"equip_strength_master_lv", "equip_refine_master_lv", "treasure_strength_master_lv", "treasure_awake_master_lv"}
    self.lbl_lv:SetTextStr(string.format(Utils.GetString(strength_lv_txt[self.master_type+1]), cur_lv))
    self.lbl_title:SetTextStr(string.format(Utils.GetString(strength_lv_txt[self.master_type+1]), cur_lv))
end

function EquipMasterView:UpdateAttrAdd()
    if "" == self._tpreAddInfo[1] then
        for i, attribute_info in ipairs(self._tnewAddInfo) do
            local matster_attr = wolf.UnitUIMgr:CreateUITemplate("panel_matster_attr")
            local img_icon = wolf.UnitUIMgr:GetUINode(matster_attr, "img_icon")
            local lbl_attr_b = wolf.UnitUIMgr:GetUINode(matster_attr, "lbl_attr_b")
            local lbl_attr_a = wolf.UnitUIMgr:GetUINode(matster_attr, "lbl_attr_a")

            if attribute_info and '' ~= attribute_info then
                local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
                attribute_def:SetData(attribute_info)

                if wolf.Utility:IsDataExist("Data/Art/UI_new/func_common_other.plist", "common_icon_" .. attribute_def.attribute_type) then
                    img_icon:SetImageInfo("common_icon_" .. attribute_def.attribute_type)
                end
                lbl_attr_a:SetTextStr(attribute_def:GetValueString())

                if attribute_def.add_type == 0 then
                    lbl_attr_b:SetTextStr(Utils.GetString("san_slg_attribute_" .. attribute_def.attribute_type) .. "+0%")
                else
                    lbl_attr_b:SetTextStr(Utils.GetString("san_slg_attribute_" .. attribute_def.attribute_type) .. "+0")
                end
            end
            self.page_info:AddPage(matster_attr)
        end
    else
        if self._tnewAddInfo[1] == "" then
            self._tnewAddInfo = self._tpreAddInfo
        end

        for i, attribute_info in ipairs(self._tpreAddInfo) do
            local matster_attr = wolf.UnitUIMgr:CreateUITemplate("panel_matster_attr")
            local img_icon = wolf.UnitUIMgr:GetUINode(matster_attr, "img_icon")
            local lbl_attr_b = wolf.UnitUIMgr:GetUINode(matster_attr, "lbl_attr_b")
            local lbl_attr_a = wolf.UnitUIMgr:GetUINode(matster_attr, "lbl_attr_a")

            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(attribute_info)

            if wolf.Utility:IsDataExist("Data/Art/UI_new/func_common_other.plist", "common_icon_" .. attribute_def.attribute_type) then
                img_icon:SetImageInfo("common_icon_" .. attribute_def.attribute_type)
            end
            lbl_attr_b:SetTextStr(attribute_def:GetNameString() .. attribute_def:GetValueString())
            
            local attribute_def_a = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def_a:SetData(self._tnewAddInfo[i])
            lbl_attr_a:SetTextStr(attribute_def_a:GetValueString())

            self.page_info:AddPage(matster_attr)
        end
    end
end

return EquipMasterView