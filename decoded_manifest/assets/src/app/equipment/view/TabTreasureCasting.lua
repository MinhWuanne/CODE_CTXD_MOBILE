local TabTreasureCasting = class("TabTreasureCasting")

function TabTreasureCasting:ctor(ui)
	self.ui = ui

	self.hero_vid 	   = HeroMgr.HERO_VID_NONE
	self.equip_pos 	   = EquipmentMgr.EQUIP_POS_NONE
	self.forege_info   = {}
	self.needItems	   = {}
    self.forgeLv       = nil
    self.forgeSerial   = nil
    self.currLv        = nil
    self.currSerial    = nil
    self.timer = nil

    self.consume_list = {}
    self.select_list = {}
    self.costIconList = {}

    self.treasureID = nil
    self.fp_listener = nil
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

    self.ui:Hide()

	self.rCard           = wolf.UnitUIMgr:GetUINode(self.ui, "rCard")
	self.panel_attrs     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
    self.panel_mid       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_mid")
	self.panel_costs     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.panel_master    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")
    self.panel_top_limit = wolf.UnitUIMgr:GetUINode(self.ui, "panel_top_limit")
    self.lbl_top_eff     = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_top_eff")
    self.lbl_cond        = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_cond")
    self.lbl_eff         = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_eff")
    self.btn_left        = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
    self.btn_right       = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")

	self.btn_cast	 = wolf.UnitUIMgr:GetUINode(self.panel_costs, "btn_cast")

	UIbtn.MakeBtn(self.btn_cast, "treasure_casting_info_5", function()
        self:ConfirmCasting()
    end)

    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchLv("LEFT")
    end)
    self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchLv("RIGHT")
    end)

    self.rCard:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Active, function(evt) self:RotaryCardActive(evt) end)
end

function TabTreasureCasting:Start(hero_vid, equip_pos)
	self.hero_vid  = hero_vid
	self.equip_pos = equip_pos
	self.equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
    self.forgeLv = self.equip_def.forgeLevel
    self.currLv = self.equip_def.forgeLevel
    --
    self:RequestInfo()
end

function TabTreasureCasting:Over()
	self.ui:Hide()
    self.btn_left:SetUIState(true)
    self.btn_right:SetUIState(true)
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    DoEvent.RemoveEvent(Evt.Evt_Treasure_Casting, self.treasureID)
end

function TabTreasureCasting:RequestInfo()
    local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else
            self.forege_info = EquipmentMgr.treasureCastingCtrl:GetCastingDef(self.equip_def.bagVid, self.currLv)
            self.forgeSerial = self.forege_info.currentSerial
            self.rCard:SetLogicNum(8)
            self.currSerial  = self.forege_info.currentSerial
            if self.currSerial < 8 then
                self.rCard:SetActiveItem(self.currSerial)
            else
                self.rCard:SetActiveItem(7)
            end
            self:UpdateUI()
            self.ui:Show()
        end
    end
    self.treasureID = DoEvent.RequestEvent(Evt.Evt_Treasure_Casting, RefreshUI, {self.equip_def.bagVid, self.currLv})
end

function TabTreasureCasting:UpdateUI()
    self:UpdateCircleItems()
    self:UpdateTitle()
    self:UpdateCost()
    --
    self.btn_left:SetUIState(self.currLv>1)
    self.btn_right:SetUIState(self.currLv<EquipmentMgr.TREASURE_MAX_CASTING_LV)
end

function TabTreasureCasting:UpdateTitle()
    local topAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, 9)
    local str = topAttrDef.tRewardStr[1]:GetNameString() .. topAttrDef.tRewardStr[1]:GetValueString()
    self.lbl_top_eff:SetTextStr(string.format(Utils.GetString("treasure_casting_info_4"), self.currLv, str, 8))
    --
    local curAttrDef = nil
    if self.currSerial < 9 then
        curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.currSerial+1)
    else
        curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.currSerial)
    end
    local str = curAttrDef.tRewardStr[1]:GetNameString() .. curAttrDef.tRewardStr[1]:GetValueString()
    self.lbl_eff:SetTextStr(string.format(Utils.GetString("treasure_casting_info_2"), str))
    self.lbl_cond:SetTextStr(string.format(Utils.GetString("treasure_casting_info_3"), Utils.GetString("treasure_casting_info_10")))
end

function TabTreasureCasting:RotaryCardActive(event)
    local index = event:GetData_object():GetKey()
    local item = event:GetData_object():GetUIControl()
    --
    self.currSerial = index
    if self.forgeSerial >= 8 then
        -- self:UpdateCost()
    end
    self:UpdateTitle()
end

function TabTreasureCasting:UpdateCircleItems()
    for i = 0, 7 do
        local node = self.rCard:GetItem(i)
        self:UpdateCircleItem(node, i)
    end
    --
    wolf.UnitUIMgr:GetUINode(self.panel_mid, "img_open"):SetVisible(8 < self.forgeSerial and self.forgeLv >= self.currLv)
    wolf.UnitUIMgr:GetUINode(self.panel_mid, "img_shine"):SetVisible(8 == self.forgeSerial and self.forgeLv >= self.currLv)
end

function TabTreasureCasting:UpdateCircleItem(node, idx)
    local img_open  = wolf.UnitUIMgr:GetUINode(node, "img_open")
    local lbl_num   = wolf.UnitUIMgr:GetUINode(node, "lbl_num")
    local img_shine = wolf.UnitUIMgr:GetUINode(node, "img_shine")
    --
    lbl_num:SetTextStr(idx+1)
    if self.currLv < self.forgeLv then
        img_open:SetVisible(true)
        img_shine:SetVisible(true)
    else
        img_open:SetVisible(idx < self.forgeSerial and self.forgeLv >= self.currLv)
        img_shine:SetVisible(idx == self.forgeSerial and self.forgeLv >= self.currLv)
    end
    --
    self:UpdateTitle()
end

function TabTreasureCasting:UpdateCost()
    if self.currLv > self.forgeLv then
        self.panel_costs:Hide()
        self.panel_top_limit:Show()
        wolf.UnitUIMgr:GetUINode(self.panel_top_limit, "lbl_top_qual"):SetTextStr(treasure_casting_info_12)
    elseif self.currLv == self.forgeLv then
        if self.forgeSerial < 9 then
            self.panel_costs:Show()
            self.panel_top_limit:Hide()
            local curAttrDef = nil
            if self.forgeSerial < 9 then
                curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.forgeSerial+1)
            else
                curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.forgeSerial)
            end
            if curAttrDef.cost then
                local costItem = wolf.UnitUIMgr:GetUINode(self.panel_costs, "costs/cost_1")
                UIicon.SetItem(costItem, UIicon.SoliderEquipMergeData(curAttrDef.cost[1]))
            end
            self:UpdateSelectItem()
        else
            self.panel_costs:Hide()
            self.panel_top_limit:Show()
            wolf.UnitUIMgr:GetUINode(self.panel_top_limit, "lbl_top_qual"):SetTextStr(string.format(Utils.GetString("treasure_casting_info_11"), self.forgeLv))
        end
    else
        self.panel_costs:Hide()
        self.panel_top_limit:Show()
        wolf.UnitUIMgr:GetUINode(self.panel_top_limit, "lbl_top_qual"):SetTextStr(string.format(Utils.GetString("treasure_casting_info_11"), self.currLv))
    end
end

function TabTreasureCasting:UpdateSelectItem()
    local curAttrDef = nil
    if self.forgeSerial < 9 then
        curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.forgeSerial+1)
    else
        curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.forgeSerial)
    end
    local cnt = curAttrDef.needTreasureNum
    local function SelectConsumeTreasure()
        EquipmentMgr.GetTreasureRefineMaterials(self.equip_def.bagVid, function(list)
            self.consume_list = list
            PageMgr.OpenView("src.app.equipment.view.TreasureRefineConsume", Common.Pack(list, cnt, self.select_list, function(select_list)
                self.select_list = select_list
                self:UpdateSelectItem()
            end))
        end)
    end
    for i = 1, 3 do
        local icon_cost = wolf.UnitUIMgr:GetUINode(self.panel_costs, "costs/cost_"..(i+1))
        icon_cost:SetVisible(i<=cnt)
        if not self.costIconList[i] then
            local cost_obj = require("src.app.equipment.view.CommonItemWithPlus").new(icon_cost)
            table.insert(self.costIconList, cost_obj)
        end
        local cost_info = self:GetConsumeInfo(self.select_list[i])
        self.costIconList[i]:Start(UIicon.TreasureUpstarMaterialData(cost_info), not self.select_list[i], function()
            EquipmentMgr.GetTreasureRefineMaterials(self.equip_def.bagVid, SelectConsumeTreasure)
        end)
    end
end

function TabTreasureCasting:GetConsumeInfo(bagVid)
    for _, info in ipairs(self.consume_list) do
        if info.bagVid == bagVid then
            return info
        end
    end
    return {}
end

function TabTreasureCasting:SwitchLv(dir)
    if "LEFT" == dir then
        if self.currLv > 1 then
            self.currLv = self.currLv - 1
        end
    elseif "RIGHT" == dir then
        if self.currLv < EquipmentMgr.TREASURE_MAX_CASTING_LV then
            self.currLv = self.currLv + 1
        end
        if self.currLv > self.forgeLv then
            self.currSerial = 0
        end
    end
    self:RequestInfo()
end

function TabTreasureCasting:ConfirmCasting()
    self.btn_left:SetUIState(false)
    self.btn_right:SetUIState(false)
    local function DelayTime()
        EquipmentMgr.ActiveTouch()
        self.btn_left:SetUIState(true)
        self.btn_right:SetUIState(true)
        self.timer = nil
    end
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(DelayTime, 0.5, true)
    local function Callback()
        self.forege_info = EquipmentMgr.treasureCastingCtrl:GetCastingDef(self.equip_def.bagVid, self.currLv)
        self.forgeSerial = self.forege_info.currentSerial
        local castingDef = EquipmentMgr.treasureCastingCtrl:GetCastingDef(self.equip_def.bagVid, self.currLv)
        local curAttrDef = nil
        if self.forgeSerial < 9 then
            curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.forgeSerial+1)
        else
            curAttrDef = EquipmentMgr.treasureCastingCtrl:GetForgeLevelInfo(self.equip_def.bagVid, self.currLv, self.forgeSerial)
        end
        if self.forgeSerial < 9 then
            self.forgeSerial = self.forgeSerial+1
            self:UpdateUI()
            self.rCard:SetActiveItem(self.forgeSerial)
        else
            self:SwitchLv("RIGHT")
        end
        EquipmentMgr.eqiupView:UpdateHeroAttr()
    end
    EquipmentMgr.TreasureCasting(self.hero_vid, self.equip_def.bagVid, self.currLv, self.forgeSerial, self.select_list, Callback)
end

return TabTreasureCasting