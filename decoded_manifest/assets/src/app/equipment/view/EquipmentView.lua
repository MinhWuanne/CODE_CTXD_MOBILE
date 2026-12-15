local EquipmentView = class("EquipmentView")

function EquipmentView:ctor(ui)
	self.hero_vid 	= HeroMgr.HERO_VID_NONE
	self.equip_pos 	= EquipmentMgr.EQUIP_POS_NONE 		-- 选中icon位置
	self.show_tab	= EquipmentMgr.SHOW_TAB.Treasure 	-- 装备/宝物tab
	self.tab_index	= -1 								-- 装备/宝物tab index
	self.show_master = -1 								-- 强化大师页签
	self.isFromHero = false
	self.selectHero = false

	self._tTabEquipView		= {}
	self._tTabTreasureView	= {}
	self._tTabEquipLayout 	= {"equipment_strength", "equipment_refine", "equipment_merge", "equipment_gem"}
	self._tTabTreasureLayout= {"treasure_attr", "treasure_strength", "treasure_exchange", "treasure_awake", "treasure_casting"}
	self._tTabEquipPanel	= {"TabEquipStrength", "TabEquipRefine", "TabEquipMerge", "TabEquipGem"}
	self._tTabTreasurePanel = {"TabTreasureAttr", "TabTreasureStrength", "TabTreasureExchange", "TabTreasureRefine", "TabTreasureCast"}

    -- 网络事件ID
    self.herosID = nil
    self.equipsID = nil

	self.ui = ui

	self.con_tabs 		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_tabs/con_tabs")
	self.panel_left 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_left")
	self.box_heros		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_heros/box_heros")
	self.btn_left		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_heros/btn_left")
	self.btn_right		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_heros/btn_right")
	self.panel_name 	= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_hero_name")
	self.rich_fp		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_hero_fp/rich_fp")
	self.panel_attr		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_attr")
	self.panel_hero		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_hero")
	self.panel_icons	= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_icons")
	self.btn_lookattr	= wolf.UnitUIMgr:GetUINode(self.panel_left, "btn_lookattr")

	self.panel_right	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_right")

	self.lbl_name		= wolf.UnitUIMgr:GetUINode(self.panel_name, "lbl_name")
	self.name_bg		= wolf.UnitUIMgr:GetUINode(self.panel_name, "name_bg")
	self.panel_star		= wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_star")
	self.p_attr_name	= wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_name")
	self.p_attr_val 	= wolf.UnitUIMgr:GetUINode(self.panel_attr, "panel_val")
	self.img_hero		= wolf.UnitUIMgr:GetUINode(self.panel_hero, "img_hero")
	self.box_switch		= wolf.UnitUIMgr:GetUINode(self.panel_hero, "box_switch")

	self.btn_lookattr:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if not UnLockMgr.GetUnLockState(UnLock.WJAT) then
			MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(UnLock.WJAT))
		else
			EquipmentMgr.layout_root:Hide()
			local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
			PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(hero_def.champ_id, function()
					EquipmentMgr.layout_root:Show()
				end, "title_yangcheng"))
		end
	end)

	local _tab_equip = {"hero_educate", "equip_refine", "equip_synth", "equip_gem"}
	self._tab_treasure = {"equip_attr", "hero_educate", "treasure_exchange", "equip_refine", "treasure_casting_info_5"}

	-- 宝物锻造加开关
	if not VersionMgr.IsEnable(VersionMgr.FuncEnum.BWDZ) and EquipmentMgr.T_TAB_INDEX.Casting ~= nil then
		table.remove(self._tTabTreasurePanel, EquipmentMgr.T_TAB_INDEX.Casting+1)
		table.remove(self._tTabTreasureLayout, EquipmentMgr.T_TAB_INDEX.Casting+1)
		self._tab_treasure = {"equip_attr", "hero_educate", "treasure_exchange", "equip_refine"}
		EquipmentMgr.T_TAB_INDEX = {Attr = 0, Strength = 1, Exchange = 2, Refine = 3}
	end
	self.tab_equip, self.tabequips = UITab.MakeTabHor(self.con_tabs:GetControlByIndex(0), 712, _tab_equip)
	self.tab_treasure, self.tabtreasures = UITab.MakeTabHor(self.con_tabs:GetControlByIndex(1), 712, self._tab_treasure)

	UnLockMgr.AddTabEventLua(self.tab_equip, {UnLock.ZBQH, UnLock.ZBJL, UnLock.ZBHC, UnLock.ZBHC}, function(event)
		self:_SwitchEquipTabs(event)
	end, UnLockMgr.RT)

	UnLockMgr.AddTabEventLua(self.tab_treasure, {UnLock.TREA, UnLock.BWQH, UnLock.TREA, UnLock.BWSX, UnLock.BWDZ}, function(event)
		self:_SwitchTreasureTabs(event)
	end, UnLockMgr.RT)

	self.box_switch:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt)
		local idx = evt:GetData_int()
		if not self.selectHero then
			self.box_heros:SetFirstItem(idx)
		end
		self:SwitchHero(idx)
	end)

	self.box_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:_SetBoxItem(evt) end)
	self.box_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(evt) self:_HideBoxItem(evt) end)

	UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_heros, 92)

	EquipmentMgr.SetEquip1Btn(self.panel_icons:GetChildByName(5))

	self.ui:Hide()
end

function EquipmentView:Start(hero_vid, equip_pos, tab_idx, show_master, isFromHero)
	self.hero_vid = hero_vid
	self.equip_pos = equip_pos or EquipmentMgr.DEFAULT_POS
	self.show_tab = NEquipmentData.GetCurEquipType(equip_pos)
	self.tab_index = tab_idx
	self.show_master = show_master
	self.isFromHero = isFromHero
	
    -- 获取装备列表(知道hero_vid)
	if self.hero_vid then
		-- self:_GetEquipListInfo()
		self:GetEquipsList(function()
			self:_SetTab(self.tab_index)
	    	self:_UpdateItemsSelectStatus()
    		self:_RegistTabRp()
		end)
	end

	-- 获取英雄列表
    local function GetHerosList(heros_cnt)
    	if 0 == heros_cnt then
            print("--- server error ---")
        else
            self.heros_array = EquipmentMgr.heroCtrl:GetHerosList()
            if not self.hero_vid then
        	    self.hero_vid = self.heros_array[1].hero_vid
        	    -- self:_GetEquipListInfo()
				self:GetEquipsList(function()
					self:_SetTab(self.tab_index)
			    	self:_UpdateItemsSelectStatus()
		    		self:_RegistTabRp()
				end)
            end
            self:UpdateHeroLeft(self.hero_vid)
            self.box_heros:SetItemNum(heros_cnt)
            self.box_switch:SetItemNum(heros_cnt)
            self:_SetBoxItemFirst()

		    local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
		    local player_fight = ValueModify.GetValue(ValueModify.type.player_fight)
            HeroMgr.hero_attr_b = {["fightPower"] = player_fight,
    							    ["att"] = hero_def.att, ["def"] = hero_def.def,
    							    ["maxHp"] = hero_def.hp_max}
    	    HeroMgr.hero_attr_a = {["fightPower"] = player_fight,
    							    ["att"] = hero_def.att, ["def"] = hero_def.def,
    							    ["maxHp"] = hero_def.hp_max}

            -- 跳转
            if show_master then
			    EquipmentMgr.equipTopCtrl:ShowMasterView(self.hero_vid, hero_def.hero_id, self.equip_pos, show_master)
		    end
	        self.ui:Show()
            if UITitle.ui_back and not UITitle.ui_back:GetParent() and PageMgr.GetCurMgrName() == "EquipmentMgr" then
                UITitle.SetTitle("EquipmentMgr", "equipment.layout", 0, "title_yangcheng")
            end
        end
    end
    self.herosID = DoEvent.RequestEvent(Evt.Evt_Heros_List, GetHerosList)
end

function EquipmentView:Intent(hero_vid, equip_pos, tab_idx)
	self.hero_vid = hero_vid
	self.equip_pos = equip_pos or EquipmentMgr.DEFAULT_POS
	self.show_tab = NEquipmentData.GetCurEquipType(equip_pos)
	self.tab_index = tab_idx

	self:_SetTab(tab_idx)
	self:_UpdateItemsSelectStatus()
end

function EquipmentView:Over()
	self.ui:Hide()
	for _, v in pairs(self._tTabEquipView) do
		v:Over()
	end
	for _, v in pairs(self._tTabTreasureView) do
		v:Over()
	end
	for _, layout in pairs(self._tTabEquipLayout) do
		wolf.UnitUIMgr:GetInstance():RemoveUI(string.format("Data/Art/Layout/%s.layout", layout))
	end
	for _, layout in pairs(self._tTabTreasureLayout) do
		wolf.UnitUIMgr:GetInstance():RemoveUI(string.format("Data/Art/Layout/%s.layout", layout))
	end
	self._tTabEquipLayout = {}
	self._tTabTreasureLayout = {}
	self._tTabEquipView	= {}
	self._tTabTreasureView	= {}
	DoEvent.RemoveEvent(Evt.Evt_Equips_List, self.equipsID)
	DoEvent.RemoveEvent(Evt.Evt_Heros_List, self.herosID)
	if not self.isFromHero then
	end
	EquipmentMgr.T_TAB_INDEX = {Attr = 0, Strength = 1, Exchange = 2, Refine = 3, Casting = 4}
end

function EquipmentView:SetTreasureTabLock()
	if nil ~= EquipmentMgr.T_TAB_INDEX.Casting then
		if self:IsCastingLocked() then
			UnLockMgr.AddLockMark(self.tab_treasure:GetTabControl(EquipmentMgr.T_TAB_INDEX.Casting), UnLock.BWDZ, UnLockMgr.RT)
			if self.tab_treasure:GetTab() == EquipmentMgr.T_TAB_INDEX.Casting then
				self.tab_treasure:SetTab(EquipmentMgr.T_TAB_INDEX.Attr)
			end
		else
			UnLockMgr.RemoveLockMark(self.tab_treasure:GetTabControl(EquipmentMgr.T_TAB_INDEX.Casting), UnLock.BWDZ)
		end
	end
end

function EquipmentView:SetEquipmentTabLock()
	if nil ~= EquipmentMgr.E_TAB_INDEX.Gem then
		if self:IsCastingLocked() then
			UnLockMgr.AddLockMark(self.tab_equip:GetTabControl(EquipmentMgr.E_TAB_INDEX.Gem), UnLock.ZBHC, UnLockMgr.RT)
			if self.tab_equip:GetTab() == EquipmentMgr.E_TAB_INDEX.Gem then
				self.tab_equip:SetTab(EquipmentMgr.E_TAB_INDEX.Strength)
			end
		else
			UnLockMgr.RemoveLockMark(self.tab_equip:GetTabControl(EquipmentMgr.E_TAB_INDEX.Gem), UnLock.ZBHC)
		end
	end
end

function EquipmentView:IsCastingLocked()
	if VersionMgr.IsEnable(VersionMgr.FuncEnum.BWDZ) then
		local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
		if equipDef.current then
			if equipDef.current.quality < 7 then
				return true
			else
				return false
			end
		else
			return true
		end
	else
		return false
	end
end

function EquipmentView:IsGemLocked()
	local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
	print(equipDef)
	if equipDef.current then
		if equipDef.current.quality < 5 then
			return true
		else
			return false
		end
	else
		return true
	end
end

function EquipmentView:_RegistTabRp()
	local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
	if equipDef and equipDef.bagVid then
		RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.ZhuangBeiQiangHuaTab,{heroVid = self.hero_vid,bagId = equipDef.bagVid},self.tab_equip:GetTabControl(0),true)
		RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.ZhuangBeiJinglianTab, {heroVid = self.hero_vid,bagId = equipDef.bagVid},self.tab_equip:GetTabControl(1),true)
		RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.ZhuangBeiHeChengTab, {heroVid = self.hero_vid,bagId = equipDef.bagVid},self.tab_equip:GetTabControl(2),true)
		RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.BaoWuJueXingTab,     {heroVid = self.hero_vid,bagId = equipDef.bagVid},self.tab_treasure:GetTabControl(3),true)
		RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.TreasureStrongTab,   {heroVid = self.hero_vid,bagId = equipDef.bagVid},self.tab_treasure:GetTabControl(1),true)
	end
end

function EquipmentView:_RegistBWJXTab()
	local equipDef = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
	if equipDef and equipDef.bagVid then
		RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.BaoWuJueXingTab,{heroVid = self.hero_vid,bagId = equipDef.bagVid},self.tab_treasure:GetTabControl(3),true)
	end
end

function EquipmentView:_SetBoxItemFirst()
	for index, heroDef in ipairs(self.heros_array) do
		if self.hero_vid == heroDef.hero_vid then
			self.box_heros:SetFirstItem(index-1)
			self.box_switch:SetCurPage(index-1)
			break
		end
	end
end

function EquipmentView:_GetTreasureTab()
	local item = self.panel_icons:GetChildByName(self.equip_pos)
    if UIicon.GetNodeUserInBtnBottom(item, false):IsVisible() then
        return EquipmentMgr.T_TAB_INDEX.Attr
    else
        if self.tab_treasure:GetTab() == -1 then
            return EquipmentMgr.T_TAB_INDEX.Attr
        else
            return self.tab_treasure:GetTab()
        end
    end	
end

function EquipmentView:_GetEquipmentTab()
	local item = self.panel_icons:GetChildByName(self.equip_pos)
    if UIicon.GetNodeUserInBtnBottom(item, false):IsVisible() then
        return EquipmentMgr.E_TAB_INDEX.Strength
    else
        if self.tab_equip:GetTab() == -1 then
            return EquipmentMgr.E_TAB_INDEX.Strength
        else
            return self.tab_equip:GetTab()
        end
    end
end

function EquipmentView:_SetTab(tab_idx)
	self.con_tabs:SetIndex(self.show_tab) -- 设置显示宝物/装备tab
	for _, v in pairs(self._tTabEquipView) do
		v:Over()
	end
	for _, v in pairs(self._tTabTreasureView) do
		v:Over()
	end
	if self.show_tab == EquipmentMgr.SHOW_TAB.Treasure then
		tab_idx = tab_idx or self:_GetTreasureTab()
		self.tab_treasure:InitTab(tab_idx)
	else
		tab_idx = tab_idx or self:_GetEquipmentTab()
		self.tab_equip:InitTab(tab_idx)
	end
end

function EquipmentView:SwitchHero(index)
    local hero_def = self.heros_array[index+1]
    if not hero_def then return end
    self:_SelectHero(hero_def.hero_vid)
end

function EquipmentView:_SwitchEquipTabs(event)
    local index = event:GetData_int()
    if index == EquipmentMgr.E_TAB_INDEX.Gem and self:IsGemLocked() then
    	MessageInfo.ShowMsgError("gem_info_4")
	    self.tab_equip:SetTab(self.tab_equip:GetLastTab())
    	return
    end
    self.tab_index = index
	PageMgr.SetMgrStartArags("EquipmentMgr",Common.Pack(self.hero_vid, self.equip_pos, self.tab_index))
    self:UpdateEquipmentTab(index)
    --
    GuideMgr.CheckShow()
end

function EquipmentView:_SwitchTreasureTabs(event)
    local index = event:GetData_int()
    local item = self.panel_icons:GetChildByName(self.equip_pos)
    if index ~= EquipmentMgr.T_TAB_INDEX.Attr and UIicon.GetNodeUserInBtnBottom(item, false):IsVisible() then
        self.tab_treasure:SetTab(EquipmentMgr.T_TAB_INDEX.Attr)
        MessageInfo.ShowMsgError("dress_treasure_first")
        return
    elseif index == EquipmentMgr.T_TAB_INDEX.Casting then
    	if not UnLockMgr.GetUnLockState(UnLock.BWDZ) then
			MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(UnLock.BWDZ))
	        self.tab_treasure:SetTab(self.tab_treasure:GetLastTab())
	        return
    	elseif self:IsCastingLocked() then
			MessageInfo.ShowMsgError("treasure_refine_not_valid")
	        self.tab_treasure:SetTab(self.tab_treasure:GetLastTab())
	        return
        end
    end
    self.tab_index = index
	PageMgr.SetMgrStartArags("EquipmentMgr",Common.Pack(self.hero_vid, self.equip_pos, self.tab_index))
    self:UpdateTreasureTab(index)
    --
    GuideMgr.CheckShow()
end

function EquipmentView:_SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local hero_def = self.heros_array[index]
    if not hero_def then return end

    local root_node = wolf.UnitUIMgr:GetUINode(ui, "root")
    local hero_icon = wolf.UnitUIMgr:GetUINode(ui, "common_hero_72")
    local img_select = wolf.UnitUIMgr:GetUINode(ui, "img_select")
    if root_node then
	    local top_btn = UIicon.GetNodeUserInBtnTopEx(hero_icon, true)
	    top_btn:AddChild(root_node)
    end
    local top_btn_node = UIicon.GetNodeUserInBtnTopEx(hero_icon, false)

    if hero_def.army_id ~= 0 then
    	RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.YingXiongLieBiao,{heroVid = hero_def.hero_vid},hero_icon,true)
	end

    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_army_bg"):SetVisible(hero_def.army_id ~= 0)
    if hero_def.army_id ~= 0 then
	    local txt_army = string.format(Utils.GetString("hero_avatar_army"), hero_def.army_id)
	    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_army_bg/lbl_army"):SetTextStr(txt_army)
    end
    local txt_lv = string.format(Utils.GetString("hero_avatar_lv"), hero_def.lv)
    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_lv_bg/lbl_lv"):SetTextStr(txt_lv)

    if self.hero_vid == hero_def.hero_vid then
    	img_select:Show()
    else
    	img_select:Hide()
    end
    local function SelectItem()
        -- UIicon.SelectItem(hero_icon, true)
    	self.selectHero = true
        self:_SelectHero(hero_def.hero_vid)
    	self.selectHero = false
    end
    UIicon.SetItem(hero_icon, UIicon.HeroCultivateAvatar(hero_def), SelectItem)
    if self.hero_vid == hero_def.hero_vid then
        SelectItem()
    elseif self.hero_vid == HeroMgr.HERO_VID_NONE and index == 0 then
        SelectItem()
    else
        UIicon.SelectItem(hero_icon, false)
    end
end

function EquipmentView:_ClickEquipmentItem(equip_pos, equip_data)
	if self.equip_pos == equip_pos then return end
	TipsMgr.RemoveAllActions() -- 强化去除特效
	self.equip_pos = equip_pos
	PageMgr.SetMgrStartArags("EquipmentMgr",Common.Pack(self.hero_vid, self.equip_pos, self.tab_index))
	self:_UpdateItemsSelectStatus()
	self.show_tab = NEquipmentData.GetCurEquipType(equip_pos)
	self:_SetTab()
	RedPointMgr.ClearEquipRp()
	self:_RegistTabRp()
	self:UpdateEquipItems()
end

-- 选择英雄
function EquipmentView:_SelectHero(hero_vid)
	if self.hero_vid == hero_vid then return end
	self.hero_vid = hero_vid
	self:UpdateHeroLeft(hero_vid)
	RedPointMgr.RemoveAllEvent()
	local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if hero_def.army_id ~= 0 then
		self:_RegistTabRp()
	else
		RedPointMgr.ClearPageRp("EquipmentMgr")
	end

	self:GetEquipsList(function() 
		self:_SetTab() 
		self.box_heros:RefreshItem()
	end)
	PageMgr.SetMgrStartArags("EquipmentMgr",Common.Pack(self.hero_vid, self.equip_pos, self.tab_index))
	PageMgr.SetMgrStartArags("HeroMgr",Common.Pack(self.hero_vid))

	local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
	local player_fight = ValueModify.GetValue(ValueModify.type.player_fight)
    HeroMgr.hero_attr_b = {
    						["fightPower"] = player_fight,
							["att"] = hero_def.att,
							["def"] = hero_def.def,
							["maxHp"] = hero_def.hp_max
						}
	HeroMgr.hero_attr_a = {
							["fightPower"] = player_fight,
							["att"] = hero_def.att,
							["def"] = hero_def.def,
							["maxHp"] = hero_def.hp_max
						}
end

function EquipmentView:_UpdateItemsSelectStatus()
	for i = 0, self.panel_icons:GetChildNum()-1 do
		local child = self.panel_icons:GetChildAt(i)
		local equip_pos = tonumber(child:GetNodeName())
        if equip_pos == self.equip_pos then
            UIicon.SelectItem(child, true)
        else
            UIicon.SelectItem(child, false)
        end
    end
    --
    if 5 == self.equip_pos or 6 == self.equip_pos then
        self:SetTreasureTabLock()
    else
    	self:SetEquipmentTabLock()
    end
end

function EquipmentView:GetEquipsList(callback)
    -- 获取装备列表
    local function Refresh(args)
        if not args then
            print("--- server error ---")
        else    	
	    	self.equip_list = args[1]
	    	self:UpdateEquipItems(args[2])
	    	-- self:_UpdateItemsSelectStatus()
	    	if callback then callback() end
	    end
    end
    self.equipsID = DoEvent.RequestEvent(Evt.Evt_Equips_List, Refresh, self.hero_vid)
end

function EquipmentView:UpdateHeroLeft(hero_vid)	
	local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if not hero_def then return end
    local attr = {"att", "def", "maxHp"}
    for i = 0, self.p_attr_name:GetChildNum()-1 do
        local child = self.p_attr_name:GetChildByName("panel_" .. attr[i+1])
        Utils.CreateHeroAttrNode(child, attr[i+1])
    end    
    wolf.UnitUIMgr:GetUINode(self.p_attr_val, "lbl_att"):SetTextStr(hero_def.att)
    wolf.UnitUIMgr:GetUINode(self.p_attr_val, "lbl_def"):SetTextStr(hero_def.def)
    wolf.UnitUIMgr:GetUINode(self.p_attr_val, "lbl_hp"):SetTextStr(hero_def.hp_max)
    Utils.SetHeroFrameAction(self.img_hero, hero_def.pic)
    Utils.ShowStar(self.panel_star, hero_def.star, false)
    --
	local aptitude = tonumber(Config.tHERO_ID[tostring(hero_def.hero_id)].aptitude)
	local hero_name = (1 == hero_def.quality_lv) and hero_def.name or hero_def.name.."+"..hero_def.quality_lv-1
	self.lbl_name:SetTextStr(hero_name)
	self.lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(aptitude) .. "2")
	self.name_bg:SetImageInfo("common_yangcheng_wujiang_bg" .. aptitude)
	--
	local html_str = Utils.GenerateHtmlStr({"emperor_fight_num", "new_zhanli", 21}, {Utils.NumberFormat(hero_def.fight_power), "new_common", 24})
	self.rich_fp:SetTextStr(html_str)
end

function EquipmentView:UpdateEquipmentItem(equip_pos, equip_data)
	local item = self.panel_icons:GetChildByName(equip_pos)
	-- 添加加号按钮
    local panel_btn_plus = wolf.UnitUIMgr:CreateUITemplate("panel_btn_plus")
    local user_bottom = UIicon.GetNodeUserInBtnBottom(item, true)
    user_bottom:AddChild(panel_btn_plus)
    local isDressed = NEquipmentData.IsEquipmentDressed(equip_data)
    user_bottom:SetVisible(not isDressed)
    -- 添加宝物开放提示    
    if NEquipmentData.GetCurEquipType(equip_pos) == EquipmentMgr.SHOW_TAB.Treasure then
    	local rf_lv = UIicon.GetNodeUserInBtnTop(item, false):GetChildByName("refine_lv")
    	if rf_lv then
    		rf_lv:SetVisible(isDressed)
    	end
        if not UnLockMgr.GetUnLockState(UnLock.TREA) then
            local open_mask = wolf.UnitUIMgr:CreateUITemplate("open_mask")
            local txt = wolf.UnitUIMgr:GetUINode(open_mask, "txt_open")
            txt:SetTextStr(UnLockMgr.GetUnLockDesc(UnLock.TREA) or "")
            local on_btn = UIicon.GetNodeUserOnBtn(item, true)
            on_btn:AddChild(open_mask)
            open_mask:SetLocalPos(cc.p(5, 5))
        elseif isDressed then
	        local on_btn = UIicon.GetNodeUserInBtnTop(item, false)
	        local rich_rf_lv = on_btn:GetChildByName("refine_lv")
	        if not rich_rf_lv then
	        	rich_rf_lv = wolf.UnitUIMgr:CreateUITemplate("ui_richtext")
		        on_btn:AddChild(rich_rf_lv)
		        rich_rf_lv:SetLocalPos(cc.p(3, 85))
		        rich_rf_lv:SetNodeName("refine_lv")
		        rich_rf_lv:GetRichText():SetHorAligment(0)
		    end
			local str = string.format(Utils.GetString("equipment_refine_lv"), equip_data.current.star)
			rich_rf_lv:SetTextStr(Utils.GenerateHtmlStr({str, "new_jinglian", 20, 2}, {"", "new_jinglian", 20}))
        end
    else
    	if UnLockMgr.GetUnLockState(UnLock.ZBJL) then
	        local on_btn = UIicon.GetNodeUserInBtnTop(item, false)
	        local rich_rf_lv = on_btn:GetChildByName("refine_lv")
	        if not rich_rf_lv then
	        	rich_rf_lv = wolf.UnitUIMgr:CreateUITemplate("ui_richtext")
		        on_btn:AddChild(rich_rf_lv)
		        rich_rf_lv:SetLocalPos(cc.p(3, 85))
		        rich_rf_lv:SetNodeName("refine_lv")
		        rich_rf_lv:GetRichText():SetHorAligment(0)
		    end
			local str = string.format(Utils.GetString("equipment_refine_lv"), equip_data.current.jlLv)
			rich_rf_lv:SetTextStr(Utils.GenerateHtmlStr({str, "new_jinglian", 20, 2}, {"", "new_jinglian", 20}))
		end
    end
    -- 更新icon
	if not isDressed then
        if EquipmentMgr.SHOW_TAB.Treasure == NEquipmentData.GetCurEquipType(equip_pos) then
            UIicon.SetItem(item, UIicon.CultivateTreasureAddData(equip_data or {}), function()
                if not equip_data or not equip_data.canEquip then
                    MessageInfo.ShowMsgError("equip_none_treasure_add")
                else
                    --
                    HeroMgr.GetTreasureList(equip_pos, function(treasureList)
                        self:SelectTreasure(self.hero_vid, equip_pos, treasureList)
                    end)
                end
            end)
        end
	else
        if EquipmentMgr.SHOW_TAB.Treasure == NEquipmentData.GetCurEquipType(equip_pos) then
            UIicon.SetItem(item, UIicon.CultivateTreasureData(equip_data), function()
                self:_ClickEquipmentItem(equip_pos, equip_data)
            end)
        else
            UIicon.SetItem(item, UIicon.CultivateEquipmentData(equip_data), function()
                self:_ClickEquipmentItem(equip_pos, equip_data)
                GuideMgr.CheckShow(true)
            end)
        end
	end
end

function EquipmentView:SelectTreasure(hero_vid, equip_pos, treasureList)
    local function ConfirmDress(selectVids)
    	if selectVids[1] then
	        EquipmentMgr.LoadEquip(hero_vid, equip_pos, selectVids[1], function()
	            self.equip_pos = equip_pos
	            self.show_tab = NEquipmentData.GetCurEquipType(equip_pos)
	            self:_SetTab()
	            self:UpdateEquipItems(hero_vid)
	            self:UpdateTreasureTab(self:_GetTreasureTab())
	            self:_UpdateItemsSelectStatus()
	            local heroDef = EquipmentMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	            HeroMgr.GetHeroInfo(heroDef, function()
	                self:UpdateHeroLeft(hero_vid)
	            end)
	            RedPointMgr.ClearEquipRp()
	            self:_RegistTabRp()
	        end)
	    end
    end
    PageMgr.OpenView("src.app.equipment.view.TreasureSelectView", Common.Pack(
        "equip_select_treasure_add", 
        "bag_item_equip",
        treasureList,
        1,
        nil,
        ConfirmDress))
end

function EquipmentView:UpdateEquipItems()
	for i = 0, self.panel_icons:GetChildNum()-1 do
		local child = self.panel_icons:GetChildAt(i)
		local equip_pos = tonumber(child:GetNodeName())
		self:UpdateEquipmentItem(equip_pos, EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, equip_pos))
		local equip = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, equip_pos)
		if equip and equip.bagVid then
			RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.ZhuangBeiList,{heroVid = self.hero_vid,bagId = equip.bagVid},child,true)
		end
		if equip_pos == 5 then
            RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.BaoWuChuanDaiLeft,{heroVid = self.hero_vid},child,true)
        end
        if equip_pos == 6 then
            RedPointMgr.AddRdEvent("EquipmentMgr",RedPointType.BaoWuChuanDaiRight,{heroVid = self.hero_vid},child,true)
        end
	end
	self:_RegistTabRp()
	self:_UpdateItemsSelectStatus()
end

function EquipmentView:UpdateEquipmentTab(tab_idx)
	local prePath = "src.app.equipment.view."
	for i = 1, #(self._tTabEquipPanel) do
		if tab_idx+1 == i then
			if not self._tTabEquipView[i] then
				local tab_panel = self:GetTabLayout(tab_idx, self._tTabEquipLayout)
				self._tTabEquipView[i] = require(prePath .. self._tTabEquipPanel[i]).new(tab_panel)
			end
			self._tTabEquipView[i]:Start(self.hero_vid, self.equip_pos)
		else
			if self._tTabEquipView[i] then
				self._tTabEquipView[i]:Over()
			end
		end
	end
end

function EquipmentView:UpdateTreasureTab(tab_idx)
	local prePath = "src.app.equipment.view."
	for i = 1, #(self._tTabTreasurePanel) do
		if tab_idx+1 == i then
			if not self._tTabTreasureView[i] then
				local tab_panel = self:GetTabLayout(tab_idx, self._tTabTreasureLayout)
				self._tTabTreasureView[i] = require(prePath .. self._tTabTreasurePanel[i]).new(tab_panel)
			end
			self._tTabTreasureView[i]:Start(self.hero_vid, self.equip_pos)
		else
			if self._tTabTreasureView[i] then
				self._tTabTreasureView[i]:Over()
			end
		end
	end
end

function EquipmentView:GetTabLayout(tab_idx, _tLayout)
	local str_format = "Data/Art/Layout/%s.layout"
	local layout = wolf.UnitUIMgr:GetInstance():GetUI(string.format(str_format, _tLayout[tab_idx+1]))
	-- EquipmentMgr.equipTopCtrl:ToTop()
	return wolf.UnitUIMgr:GetUINode(layout, "layout/root")
end

function EquipmentView:UpdateHeroAttr(attr_add)
	local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
	if not hero_def then return end
	HeroMgr.GetHeroInfo(hero_def, function(hero_vid, add_attr)
		self:UpdateHeroLeft(hero_vid)
    	HeroMgr.hero_attr_a = {
    							["fightPower"] = ValueModify.GetValue(ValueModify.type.player_fight),
    							["att"] = hero_def.att,
    							["def"] = hero_def.def,
    							["maxHp"] = hero_def.hp_max
    						}
	end)
end

function EquipmentView:ShowMasterChn(master_type, master_lv)
	local ctrl = nil
	if master_type == EquipmentMgr.MASTER_TYPE.EquipStrength then
		ctrl = self._tTabEquipView[1]
	elseif master_type == EquipmentMgr.MASTER_TYPE.EquipRefine then
		ctrl = self._tTabEquipView[2]
	elseif master_type == EquipmentMgr.MASTER_TYPE.TreasureStrength then
		ctrl = self._tTabTreasureView[2]
	elseif master_type == EquipmentMgr.MASTER_TYPE.TreasureAwake then
		ctrl = self._tTabTreasureView[4]
	end
	if ctrl then
		ctrl:ShowMasterPromote(master_lv)
	end
end

function EquipmentView:ShowChainChn(chain_type, master_lv)
	local ctrl = nil
	if chain_type == ChainMgr.chainTypes.EQUIPMENT_QULITY then
		ctrl = self._tTabEquipView[3]
	elseif chain_type == ChainMgr.chainTypes.EQUIPMENT_AWKENING then
		ctrl = self._tTabEquipView[2]
	elseif chain_type == ChainMgr.chainTypes.TREASURE_STAR then
		ctrl = self._tTabTreasureView[4]
	elseif chain_type == ChainMgr.chainTypes.TREASURE_UPLEVEL then
		ctrl = self._tTabTreasureView[2]
	end
	if ctrl then
		ctrl:ShowChainPromote(master_lv)
	end
end

function EquipmentView:UpdateMasterView(parent, master_type, master_lv)
	local btn_master = wolf.UnitUIMgr:GetUINode(parent, "btn_master")
	local master_db  = wolf.UnitUIMgr:GetUINode(parent, "master_db")
	local lbl_lv	 = wolf.UnitUIMgr:GetUINode(btn_master, "lbl_lv")
	local master_txt = {"equip_master_strength", "equip_master_awake", "treasure_master_strength", "treasure_master_awake"}
	master_lv = master_lv or 0
	lbl_lv:SetTextStr(master_lv)
	local function Click()
		local hero_def = EquipmentMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
		EquipmentMgr.equipTopCtrl:ShowMasterView(self.hero_vid, hero_def.hero_id, self.equip_pos, master_type)
	end
	btn_master:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Click)
end

function EquipmentView:UpdateChainLv(parent, chain_type)
	local btn_chain = wolf.UnitUIMgr:GetUINode(parent, "btn_chain")
	local lbl_lv	 = wolf.UnitUIMgr:GetUINode(btn_chain, "lbl_lv")
	local function Click()
		if EquipmentMgr.IsArmyChainOpened() then
			EquipmentMgr.JumpArmyChain(chain_type)
		end
	end
	UnLockMgr.AddBtnEventLua(btn_chain, UnLock.CHAIN, Click, UnLockMgr.CR)
	local function Callback(type, chain_lv)
		if chain_type ~= type then return end
		lbl_lv:SetTextStr(chain_lv or 0)
	end
	EquipmentMgr.GetEquipChainLv(chain_type, Callback)
end

function EquipmentView:_HideBoxItem(event)
    local index = event:GetData_int() + 1
    local hero_def = self.heros_array[index]
    RedPointMgr.ReturnHeroRpById(RedPointType.YingXiongLieBiao,hero_def.hero_vid)
end

function EquipmentView:GetEquipTabBtn(index)
 	local rect = self.tabequips[index]:GetAABBRect()
 	local func = function ( ... )
        self.tab_equip:SetTab(index - 1)
    end
    return rect, func
end

function EquipmentView:GetTreasureTabBtn(index)
 	local rect = self.tabtreasures[index]:GetAABBRect()
 	local func = function ( ... )
        self.tab_treasure:SetTab(index - 1)
    end
    return rect, func
end

function EquipmentView:GetArgs()
	local hero_vid = self.hero_vid
	local bagVid = -1
	local isEquip = true
	--
	local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
	if equip_def then
		bagVid = equip_def.bagVid
	end
	isEquip = (NEquipmentData.GetCurEquipType(self.equip_pos) ~= EquipmentMgr.SHOW_TAB.Treasure)
	return hero_vid, bagVid, isEquip
end

function EquipmentView:RefreshBox()
	self.box_heros:RefreshItem()
end

return EquipmentView