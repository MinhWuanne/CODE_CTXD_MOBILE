local TabEquipMerge = class("TabEquipMerge")

function TabEquipMerge:ctor(ui)
    self.ui = ui
    self.hero_vid = HeroMgr.HERO_VID_NONE
    self.equip_pos = EquipmentMgr.EQUIP_POS_NONE
    self.material_cnt = 0 -- 合成材料数量

    self.strengthID = nil
    self.action_a = nil
    self.action_b = nil
    self.fp_listener = nil
    self.isTopQual = false
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

    self.ui:Hide()
    
    self.panel_icons   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_icons")
    self.panel_attrs   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
    self.panel_costs   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.panel_master  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")

    self.equip_icons   = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons")
    self.equip_icon_b  = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons/equip_icon_b")
    self.equip_icon_a  = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons/equip_icon_a")
    self.lbl_name_b    = wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_name_b")
    self.lbl_name_a    = wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_name_a")
    self.btn_merge     = wolf.UnitUIMgr:GetUINode(self.panel_costs, "btn_merge")
    self.lbl_cost      = wolf.UnitUIMgr:GetUINode(self.panel_costs, "lbl_cost")
    self.icon_cost     = wolf.UnitUIMgr:GetUINode(self.panel_costs, "equip_icon_cost")
    self.img_red       = wolf.UnitUIMgr:GetUINode(self.panel_costs, "img_red")
    self.lbl_playerLv_limit = wolf.UnitUIMgr:GetUINode(self.panel_costs, "lbl_playerLv_limit")

    self.orignPos_b = self.equip_icon_b:GetLocalPos()
    self.orignPos_a = self.equip_icon_a:GetLocalPos()

    UIbtn.MakeBtn(self.btn_merge, "equip_synth", function() self:_Merge() end)
end

function TabEquipMerge:Start(hero_vid, equip_pos)
    self.hero_vid = hero_vid
    self.equip_pos = equip_pos

    self.isCallOver = false
    self.isTopQual = false

    self:_ShowEquipIconMove()

    local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else  
            self.equipment_strength_info = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Merge)
            self:UpdateUI(args[1], args[2])
            self.ui:Show()
            local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
            if equipDef and equipDef.bagVid then
                Utils.Delay(function ()
                    RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.ZhuangBeiHeChengBtn,{heroVid = hero_vid,bagId = equipDef.bagVid},self.btn_merge)
                end,0.1)
            end
        end
    end
    self.strengthID = DoEvent.RequestEvent(Evt.Evt_Equip_Strength_Info, RefreshUI, {hero_vid, equip_pos, EquipmentMgr.E_TAB_INDEX.Merge})

    if not self.funid_copper_listener then
        self.funid_copper_listener = ValueModify.AddEventListen(ValueModify.type.gold, function()
            if not self.isCallOver then
                self:UpdateUpgradeCostLabel()
            end
        end)
    end

    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
end

function TabEquipMerge:Over()
    self.isCallOver = true
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    if self.funid_copper_listener then
        ValueModify.RemoveEventListen(ValueModify.type.gold, self.funid_copper_listener)
        self.funid_copper_listener = nil
    end
    if self.action_a then
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action_a)
        wolf.DoActionMgr:GetInstance():RemoveAction(self.action_b)
        self.action_a = nil
        self.action_b = nil
    end
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn"):ClearChild()
    self.equip_icon_b:SetLocalPos(self.orignPos_b)
    self.equip_icon_a:SetLocalPos(self.orignPos_a)
    self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Equip_Strength_Info, self.strengthID)
end

function TabEquipMerge:_ShowEquipIconMove()
    if not self.action_a then
        self.action_a = UIHelper.FloatUpAndDown(self.equip_icon_b, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
        self.action_b = UIHelper.FloatUpAndDown(self.equip_icon_a, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
    end
end

function TabEquipMerge:_Merge()
    local hasNum = self.material_cnt
    local costs = self.equipment_strength_info.costs
    local costNum = #costs == 0 and 0 or costs[1].num
    local costCoin = #costs == 0 and "--" or costs[2].num
    local playerLv_limit = self.equipment_strength_info.playerLv

    if hasNum < costNum then
        local data = self.equipment_strength_info.costs[1]
        data.hasNum = self.material_cnt
        MessageInfo.ShowMsgError("equip_merge_material_not_enough")
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderEquipMergeData(data)))
    elseif ValueModify.GetValue(ValueModify.type.gold) < costCoin then
        MessageInfo.ShowMsgError("equip_strength_coin_shortage")
    elseif ValueModify.GetValue(ValueModify.type.player_lv) < playerLv_limit then
        MessageInfo.ShowMsgError("equip_merge_playerLv_low")
    else
        TipsMgr.SetTipsShowStatus(false)
        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        local function Callback(preData, nextData)
            EquipmentMgr.equipTopCtrl:ShowSuccessView(EquipmentMgr.SUCCESS_TYPE.EquipmentMerge, preData, nextData)
       
            local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
            self.equipment_strength_info = EquipmentMgr.equipStrengthCtrl:GetEquipStrengthByVid(self.hero_vid, self.equip_pos, EquipmentMgr.E_TAB_INDEX.Merge)
            equip_def.current = self.equipment_strength_info.current
            EquipmentMgr.eqiupView:UpdateEquipItems()

            self:UpdateUI(self.hero_vid, self.equip_pos)
            --
            AudioMgr.PlaySound(AudioMgr.UISound.Equip_Merge)
        end
        EquipmentMgr.EquipmentMerge(self.hero_vid, self.equip_pos, Callback)
    end
end

function TabEquipMerge:UpdateUI(hero_vid, equip_pos)   
    if self.hero_vid ~= hero_vid or self.equip_pos ~= equip_pos then return end
    if not self.equipment_strength_info then return end
    if not self.equipment_strength_info.next.attr then
        self.isTopQual = true
    end

    EquipmentMgr.eqiupView:UpdateChainLv(self.panel_master, ChainMgr.chainTypes.EQUIPMENT_QULITY)

    self.material_cnt = EquipmentMgr.equipStrengthCtrl:GetMergeMaterialCnt(hero_vid, equip_pos)

    local hasNum = self.material_cnt
    local costs = self.equipment_strength_info.costs
    local costNum = #costs == 0 and 0 or costs[1].num
    local costCoin = #costs == 0 and "--" or costs[2].num
    local playerLv_limit = self.equipment_strength_info.playerLv
    local quality = self.equipment_strength_info.current.quality

    wolf.UnitUIMgr:GetUINode(self.panel_costs, "lbl_quality_max"):SetVisible(self.isTopQual)
    wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_quality_max"):SetVisible(self.isTopQual)
    wolf.UnitUIMgr:GetUINode(self.panel_costs, "icon_cost"):SetVisible(not self.isTopQual)
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_bg/img_huawen"):SetVisible(not self.isTopQual)
    self.lbl_cost:SetVisible(not self.isTopQual)
    self.btn_merge:SetVisible(not self.isTopQual)
    self.img_red:SetVisible(false)
    self.icon_cost:SetVisible(not self.isTopQual)

    if not self.isTopQual then
        local data = self.equipment_strength_info.costs[1]
        data.hasNum = hasNum
        UIicon.SetItem(self.icon_cost, UIicon.SoliderEquipMaterialData(data))
    end
    self.lbl_cost:SetTextStr(costCoin)
    self:UpdateUpgradeCostLabel()

    local curr_quality = self.equipment_strength_info.current.quality
    self.lbl_name_b:SetTextStr(self.equipment_strength_info.current.name)
    Utils.UpdateFontColorByQuality(self.lbl_name_b, curr_quality, "new_")
    UIicon.SetIcon(self.equip_icon_b, self.equipment_strength_info.current.type, self.equipment_strength_info.current.pic)
    if not self.isTopQual then
        local next_quality = self.equipment_strength_info.next.quality
        self.lbl_name_a:SetTextStr(self.equipment_strength_info.next.name)
        Utils.UpdateFontColorByQuality(self.lbl_name_a, next_quality, "new_")
        UIicon.SetIcon(self.equip_icon_a, self.equipment_strength_info.next.type, self.equipment_strength_info.next.pic)
    else
        local next_quality = self.equipment_strength_info.current.quality
        self.lbl_name_a:SetTextStr(self.equipment_strength_info.current.name)
        Utils.UpdateFontColorByQuality(self.lbl_name_a, next_quality, "new_")
        UIicon.SetIcon(self.equip_icon_a, self.equipment_strength_info.current.type, self.equipment_strength_info.current.pic)
    end

    if ValueModify.GetValue(ValueModify.type.player_lv) >= playerLv_limit or self.isTopQual then
        self.lbl_playerLv_limit:Hide()
    else
        self.lbl_playerLv_limit:Show()
        self.lbl_playerLv_limit:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("equip_merge_lv_limit"), playerLv_limit))
    end
    self.img_red:SetVisible(self.equipment_strength_info.canSynthesis)

    
    self:UpdateAttr()
end

function TabEquipMerge:UpdateAttr()    
    -- base attr
    local i = 1
    if self.equipment_strength_info.current.attr.att then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "att", false)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.att))
        if self.isTopQual then
            lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.current.attr.att))
        else
            lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.att))
        end
        i = i + 1
    end
    if self.equipment_strength_info.current.attr.def then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "def", true)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.def))
        if self.isTopQual then
            lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.current.attr.def))
        else
            lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.def))
        end
        i = i + 1
    end
    if self.equipment_strength_info.current.attr.maxHp then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "maxHp", true)
        lbl_val:SetTextStr(math.floor(self.equipment_strength_info.current.attr.maxHp))
        if self.isTopQual then
            lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.current.attr.maxHp))
        else
            lbl_val_a:SetTextStr(math.floor(self.equipment_strength_info.next.attr.maxHp))
        end
        i = i + 1
    end
    wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr2"):SetVisible(i >= 3)
end

function TabEquipMerge:ShowChainPromote(lv)
    local panel_chn = wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn")
    local chain_db  = wolf.UnitUIMgr:GetUINode(self.panel_master, "chain_db")
    UIHelper.RunImageDB(chain_db)

    local lbl_chain_chn = UIHelper.CreateText("+1", "new_common", 20, {w = 128, h = 32})
    panel_chn:AddChild(lbl_chain_chn)
    lbl_chain_chn:SetLocalPos(cc.p(0, 63))
    local move = wolf.DoMoveBy:Create(2.4, cc.p(0, 40))
    local fadeout = wolf.DoFadeOut:Create(2.4)
    local sp = wolf.DoSpawn:Create(move, fadeout)
    local callback = wolf.DoCallFunc:Create(function()
        lbl_chain_chn:LeaveParent()
        lbl_chain_chn:UnActive()
        lbl_chain_chn = nil
    end)
    lbl_chain_chn:RunAction(wolf.DoSequence:Create(sp, callback))
end

function TabEquipMerge:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = true,
            attrs = {
                att = -1,
                def = -1,
                maxHp = -1,
            },
            TipsType = 1,
        }
        TipsMgr.AddTips(_t_tips)
    end
end

function TabEquipMerge:UpdateUpgradeCostLabel()
    local copper = ValueModify.GetValue(ValueModify.type.gold)
    local font = "new_common"
    local costCoin = 0
    if #self.equipment_strength_info.costs == 0 then
        costCoin = 0
    else
        costCoin = self.equipment_strength_info.costs[2].num
    end
    if copper < costCoin then
        font = "new_red"
    end
    self.lbl_cost:SetTextTemplate(font)
end

return TabEquipMerge
