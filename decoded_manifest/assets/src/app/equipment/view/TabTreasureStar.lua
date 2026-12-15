local TabTreasureStar = class("TabTreasureStar")

function TabTreasureStar:ctor(ui)
	self.ui = ui
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.equip_pos = EquipmentMgr.EQUIP_POS_NONE
	self.treasure_info = nil

    self.treasureID = nil

    self.ui:Hide()

	self.panel_icons = wolf.UnitUIMgr:GetUINode(self.ui, "panel_icons")
	self.panel_attrs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
	self.panel_costs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
    self.panel_master = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")

	self.btn_awake	 		= wolf.UnitUIMgr:GetUINode(self.panel_costs, "btn_awake")
	self.equip_icon	 		= wolf.UnitUIMgr:GetUINode(self.panel_costs, "equip_icon")
	self.lbl_cost	 		= wolf.UnitUIMgr:GetUINode(self.panel_costs, "lbl_cost")
	self.panel_attr_name	= wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_name")
	self.panel_attr_val		= wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val")
	self.panel_star_b		= wolf.UnitUIMgr:GetUINode(self.panel_icons, "panel_star_b")
	self.panel_star_a		= wolf.UnitUIMgr:GetUINode(self.panel_icons, "panel_star_a")
    self.equip_icons        = wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons")
	self.pre_icon			= wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons/pre_icon")
	self.aft_icon			= wolf.UnitUIMgr:GetUINode(self.panel_icons, "equip_icons/aft_icon")

	UIbtn.MakeBtn(self.btn_awake, "equip_awake", function() self:_Awake() end)
end

function TabTreasureStar:Start(hero_vid, equip_pos)
	self.hero_vid, self.equip_pos = hero_vid, equip_pos
	local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
	local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if not equip_def and not hero_def then return end

    self:_ShowEquipIconMove()
    
	local function RefreshUI(args)
        if not args then
            print("--- server error ---")
        else  
		    self.treasure_info = args[2]
		    self:UpdateUI(args[1])
		    self.ui:Show()
            local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(hero_vid, equip_pos)
        	if equipDef and equipDef.bagVid and hero_def.army_id ~= 0 then
                Utils.Delay(function ()
                    RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.BaoWuJueXingBtn,{heroVid = hero_vid,bagId = equipDef.bagVid},self.btn_awake)
                end,0.1)
            end
        end
	end
	self.treasureID = DoEvent.RequestEvent(Evt.Evt_Treasure_Info, RefreshUI, {hero_vid, equip_def.bagVid})
end

function TabTreasureStar:Over()
	self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Treasure_Info, self.treasureID)
end

function TabTreasureStar:_ShowEquipIconMove()
    self.equip_icons:Hide()
    self.equip_icons:PlayShow()
    local function OnHideOver()
        self.equip_icons:PlayShow()
    end
    local function OnShowOver()
        self.equip_icons:PlayHide()
    end
    self.equip_icons:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
    self.equip_icons:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHideOver)
end

function TabTreasureStar:_Awake()
	local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
    local hasNum = EquipmentMgr.treasureInfoCtrl:GetHasNumByItemId(self.treasure_info.itemId)
    if equip_def.current.star >= EquipmentMgr.MAX_STAR then
        MessageInfo.ShowMsgError("hero_max_star")
    elseif hasNum >= self.treasure_info.needNum then
        local function Callback()
            EquipmentMgr.equipTopCtrl:ShowConsumeTreasure(self.hero_vid, equip_def.bagVid, self.treasure_info.needNum, function()
            	self:UpdateUI(self.hero_vid)
                self.treasure_info = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(equip_def.bagVid)
                equip_def.current = self.treasure_info.current
                EquipmentMgr.eqiupView:UpdateEquipItems()
            end)
        end
        EquipmentMgr.GetTreasureUpMaterials(equip_def.bagVid, 1, Callback)
    else
        MessageInfo.ShowMsgError("need_more_same_name_treasure")
        local data = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)  
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.TreasureUpstarMaterialData(data)))
    end	
end

function TabTreasureStar:_UpdateAttr()
    local i = 1
    if self.treasure_info.current.attr.att then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "att", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.att))
        lbl_val_a:SetTextStr(math.floor(self.treasure_info.next.attr.att))
        i = i + 1
    end
    if self.treasure_info.current.attr.def then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "def", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.def))
        lbl_val_a:SetTextStr(math.floor(self.treasure_info.next.attr.def))
        i = i + 1
    end
    if self.treasure_info.current.attr.maxHp then
        local b_attr = wolf.UnitUIMgr:GetUINode(self.panel_attr_name, "panel_attr" .. i)
        local lbl_val_b = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_b_" .. i)
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(self.panel_attr_val, "lbl_val_a_" .. i)
        Utils.CreateHeroAttrNode(b_attr, "maxHp", false)
        lbl_val_b:SetTextStr(math.floor(self.treasure_info.current.attr.maxHp))
        lbl_val_a:SetTextStr(math.floor(self.treasure_info.next.attr.maxHp))
    end
end

function TabTreasureStar:UpdateUI(hero_vid)
	if self.hero_vid ~= hero_vid then return end

    EquipmentMgr.eqiupView:UpdateMasterView(self.panel_master, EquipmentMgr.MASTER_TYPE.TreasureAwake, self.treasure_info.strAwakeLv)
    self:_UpdateAttr()
    Utils.ShowStar(self.panel_star_b, self.treasure_info.current.star, false)
    Utils.ShowStar(self.panel_star_a, self.treasure_info.next.star, false)
	UIicon.SetIcon(self.pre_icon, self.treasure_info.current.type, self.treasure_info.current.pic)
	UIicon.SetIcon(self.aft_icon, self.treasure_info.current.type, self.treasure_info.current.pic)
	-- cost
    local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
	local data = self.treasure_info.current
    data.hasNum = EquipmentMgr.treasureInfoCtrl:GetHasNumByItemId(self.treasure_info.itemId)--self.treasure_info.hasNum
    data.num = self.treasure_info.needNum
    data.itemId = equip_def.itemId
    UIicon.SetItem(self.equip_icon, UIicon.SoliderEquipMergeData(data))

    if equip_def.current.star >= EquipmentMgr.MAX_STAR then
        UIbtn.ForbidBtn(self.btn_awake)
    else
        UIbtn.ActiveBtn(self.btn_awake)
    end
end

return TabTreasureStar