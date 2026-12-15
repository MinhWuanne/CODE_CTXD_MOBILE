local TabEquipAwake = class("TabEquipAwake")

function TabEquipAwake:ctor(ui)
    self.ui = ui
    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.equip_pos = EquipmentMgr.EQUIP_POS_NONE
    self.equipment_strength_info = nil
    self.awake_stone_cnt = 0
    self.strengthID = nil

    self.ui:Hide()
    
    self.panel_icons   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_icons")
    self.panel_attrs   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
    self.panel_costs   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.panel_master  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")

    self.equip_icon_b  = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icon_b")
    self.equip_icon_a  = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icon_a")
    self.panel_star_b  = wolf.UnitUIMgr:GetUINode(self.panel_icons, "panel_star_b")
    self.panel_star_a  = wolf.UnitUIMgr:GetUINode(self.panel_icons, "panel_star_a")
    self.btn_awake     = wolf.UnitUIMgr:GetUINode(self.panel_costs, "btn_awake")
    self.icon_cost     = wolf.UnitUIMgr:GetUINode(self.panel_costs, "equip_icon")
    self.img_red       = wolf.UnitUIMgr:GetUINode(self.panel_costs, "img_red")

    UIbtn.MakeBtn(self.btn_awake, "equip_awake", function() self:_Awake() end)
end

function TabEquipAwake:Start(hero_vid, equip_pos)
    self.hero_vid = hero_vid
    self.equip_pos = equip_pos

    local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else  
            self.equipment_strength_info = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Awake)
            self:UpdateUI(args[1], args[2])
            self.ui:Show()
        end
    end
    self.strengthID = DoEvent.RequestEvent(Evt.Evt_Equip_Strength_Info, RefreshUI, {hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Awake})

end

function TabEquipAwake:Over()
    self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Equip_Strength_Info, self.strengthID)
end

function TabEquipAwake:_Awake()
    if self.awake_stone_cnt < self.equipment_strength_info.costs[1].num then
        local data = self.equipment_strength_info.costs[1]
        data.hasNum = self.awake_stone_cnt
        MessageInfo.ShowMsgError("equip_awake_material_not_enough")
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderEquipMergeData(data)))
    else
        local function Callback(preData, nextData)
            EquipmentMgr.equipTopCtrl:ShowSuccessView(EquipmentMgr.SUCCESS_TYPE.EquipmentAwake, preData, nextData)
            
            local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
            self.equipment_strength_info = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(self.hero_vid, self.equip_pos, EquipmentMgr.E_TAB_INDEX.Awake)
            equip_def.current = self.equipment_strength_info.current
            EquipmentMgr.eqiupView:UpdateEquipItems()

            self:UpdateUI(self.hero_vid, self.equip_pos)
        end
        EquipmentMgr.EquipmentUpStar(self.hero_vid, self.equip_pos, Callback)
    end
end

function TabEquipAwake:UpdateAttr()
    local i = 1
    if self.equipment_strength_info.current.attr.att then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "att", false)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.att))
        lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.att))
        i = i + 1
    end
    if self.equipment_strength_info.current.attr.def then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "def", true)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.def))
        lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.def))
        i = i + 1
    end
    if self.equipment_strength_info.current.attr.maxHp then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "maxHp", true)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.maxHp))
        lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.maxHp))
        i = i + 1
    end
    wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr2"):SetVisible(i >= 3)
end

function TabEquipAwake:UpdateUI(hero_vid, equip_pos)
    if self.hero_vid ~= hero_vid or self.equip_pos ~= equip_pos then return end
    if not self.equipment_strength_info then return end
    if not self.equipment_strength_info.next.attr then
        self.equipment_strength_info.next = self.equipment_strength_info.current
    end
    EquipmentMgr.eqiupView:UpdateMasterView(self.panel_master, EquipmentMgr.MASTER_TYPE.EquipAwake, self.equipment_strength_info.strLv)
    
    self.awake_stone_cnt = EquipmentMgr.equipStrengthCtrl:GetAwakeStoneCnt()

    local curr_quality = self.equipment_strength_info.current.quality
    local next_quality = self.equipment_strength_info.next.quality
    local curr_star = self.equipment_strength_info.current.star
    local next_star = self.equipment_strength_info.next.star
    self.panel_costs:SetVisible(curr_star<EquipmentMgr.MAX_STAR)
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_bg/img_huawen"):SetVisible(curr_star<EquipmentMgr.MAX_STAR)
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_bg/lbl_awake_max"):SetVisible(curr_star>=EquipmentMgr.MAX_STAR)
    wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_awake_max"):SetVisible(curr_star>=EquipmentMgr.MAX_STAR)

    Utils.ShowStar(self.panel_star_b, curr_star, false)
    Utils.ShowStar(self.panel_star_a, next_star, false)

    self.img_red:Hide()
    UIicon.SetIcon(self.equip_icon_b, self.equipment_strength_info.current.type, self.equipment_strength_info.current.pic)
    UIicon.SetIcon(self.equip_icon_a, self.equipment_strength_info.next.type, self.equipment_strength_info.next.pic)
    
    local data = self.equipment_strength_info.costs[1]
    data.hasNum = self.awake_stone_cnt
    UIicon.SetItem(self.icon_cost, UIicon.SoliderEquipMergeData(data))
    --
    self:UpdateAttr()
end

return TabEquipAwake