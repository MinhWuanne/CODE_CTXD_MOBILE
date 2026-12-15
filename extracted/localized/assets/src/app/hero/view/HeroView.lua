local HeroView = class("HeroView")

function HeroView:ctor(ui)
	self.ui = ui
	self.hero_vid = HeroMgr.HERO_VID_NONE
	self.tab_index = HeroMgr.Tab_INDEX.Equip

	self.herosID = nil

	self.selectHero = false
	self.first_show = true
	self._tTabView = {}
	self._tTabPanel = {"TabHeroEquip", "TabHeroQuality", "TabHeroSuits", "TabHeroAwake", "TabHeroOfficial", "TabHeroFate", "TabHeroAttr"}
	self._tTabLayout = {"hero_equip", "hero_quality", "hero_suits", "hero_awake", "hero_official", "hero_fate", "hero_attr"}

	self.panel_tabs		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_tabs")
	self.panel_left 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_left")
	self.panel_right 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_right")
	self.btn_lookattr	= wolf.UnitUIMgr:GetUINode(self.panel_left, "btn_lookattr")
	self.box_heros		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_heros/box_heros")
	self.btn_left		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_heros/btn_left")
	self.btn_right		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_heros/btn_right")
	self.panel_name		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_hero_name") -- 名字
	self.rich_fp		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_hero_fp/rich_fp") -- 战力
	self.panel_lv		= wolf.UnitUIMgr:GetUINode(self.panel_left, "panel_lv") -- 英雄等级
	self.img_hero		= wolf.UnitUIMgr:GetUINode(self.panel_left, "clip/img_hero")
	self.box_switch		= wolf.UnitUIMgr:GetUINode(self.panel_left, "box_switch")
	self.img_awake		= wolf.UnitUIMgr:GetUINode(self.panel_left, "img_awake")
	self.con_hero		= wolf.UnitUIMgr:GetUINode(self.panel_right, "con_hero")
	self.lbl_lv 		= wolf.UnitUIMgr:GetUINode(self.panel_lv, "lbl_lv")
	self.prog_bar 		= wolf.UnitUIMgr:GetUINode(self.panel_lv, "prog_bar")
	self.lbl_exp 		= wolf.UnitUIMgr:GetUINode(self.panel_lv, "lbl_exp")
	self.btn_lv 		= wolf.UnitUIMgr:GetUINode(self.panel_lv, "btn_lv")
	self.lbl_name		= wolf.UnitUIMgr:GetUINode(self.panel_name, "lbl_name")
	self.name_bg		= wolf.UnitUIMgr:GetUINode(self.panel_name, "name_bg")

	self.btn_lookattr:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if not UnLockMgr.GetUnLockState(UnLock.WJAT) then
			MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(UnLock.WJAT))
		else
			HeroMgr.layout_root:Hide()
			local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
			PageMgr.OpenView("src.app.common.view.UIHeroInfoView", Common.Pack(hero_def.champ_id, function()
					HeroMgr.layout_root:Show()
				end, "title_yangcheng"))
		end
	end)

	self.btn_lv:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if not UnLockMgr.GetUnLockState(UnLock.WJSJ) then
			MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(UnLock.WJSJ))
		else
			HeroMgr.heroTopCtrl:ShowHeroLvUpgrade(self.hero_vid)
		end
	end)

	self.box_switch:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt)
		local idx = evt:GetData_int()
		if not self.selectHero then
			self.box_heros:SetFirstItem(idx)
		end
		self:SwitchHero(idx)
	end)
	
	self._tab_txt = {"world_ui_equip", "hero_upgrade_quality", "hero_suits", "equip_awake", "hero_upgrade_official", "soldier_fate", "equip_attr"}
	self.tabUnLock = {UnLock.ZBQH, UnLock.WJSP, UnLock.TZYC, UnLock.YXJX, UnLock.YXJS, UnLock.WJAT, UnLock.WJAT}

	-- 命格加开关
	if not VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) and HeroMgr.Tab_INDEX.Suits ~= nil then
		table.remove(self._tTabPanel, HeroMgr.Tab_INDEX.Suits+1)
		table.remove(self._tTabLayout, HeroMgr.Tab_INDEX.Suits+1)
		table.remove(self._tab_txt, HeroMgr.Tab_INDEX.Suits+1)
		table.remove(self.tabUnLock, HeroMgr.Tab_INDEX.Suits+1)

		HeroMgr.Tab_INDEX = {Equip = 0, Quality = 1, Awake = 2, Official = 3, Fate = 4, Attr = 5}
	end

	self.tabs, self.tab_items, self.page = UITab.MakeTabHor(self.panel_tabs, 712, self._tab_txt, nil, 156*#self._tab_txt)
	UnLockMgr.AddTabEventLua(self.tabs, self.tabUnLock, function(event)
		self:_SwitchTabs(event)
	end, UnLockMgr.RT)

	self.box_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:_SetBoxItem(evt)  end)
	self.box_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(evt) self:_HideBoxItem(evt) end)
	UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_heros, 123)

    local tab_btn_l = wolf.UnitUIMgr:GetUINode(self.ui, "tab_btn/btn_left")
    local tab_btn_r = wolf.UnitUIMgr:GetUINode(self.ui, "tab_btn/btn_right")
    local function OnChange(event)
        local percent = event:GetData_float()
        if 0.9 <= percent then
	        tab_btn_r:UIForbid()
	        tab_btn_l:UIActive()
        elseif 0.1 >= percent then
	        tab_btn_r:UIActive()
	        tab_btn_l:UIForbid()
	    else
	        tab_btn_r:UIActive()
	        tab_btn_l:UIActive()
        end
    end
    self.page:GetScroll():SendEvtWhenChange()
    self.page:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, OnChange)
    self.page:SetCurScroll(0)

    local function ClickScroll(idx)
    	self.page:SetCurScroll(self.page:GetCurScroll()+idx*156)
    end
    tab_btn_r:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() ClickScroll(1) end)
    tab_btn_l:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() ClickScroll(-1) end)
    --
    TouchEffect.AddTouchFunc(Touch.press, "ryd_hero_uplv", function()
    	self:HideHand()
    end)
end

function HeroView:Start(hero_vid, tab, champId)
	self.hero_vid = hero_vid
	if not tab then
		if not UnLockMgr.GetUnLockState(UnLock.ZBQH) and UnLockMgr.GetUnLockState(UnLock.WJSP) then
			self.tab_index = HeroMgr.Tab_INDEX.Quality
		elseif not UnLockMgr.GetUnLockState(UnLock.WJSP) then
			self.tab_index = HeroMgr.Tab_INDEX.Attr
		else
			self.tab_index = HeroMgr.Tab_INDEX.Equip
		end 
	else
		if not UnLockMgr.GetUnLockState(self.tabUnLock[tab+1]) then
			MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(self.tabUnLock[tab+1]))
			if not UnLockMgr.GetUnLockState(UnLock.ZBQH) then
				self.tab_index = HeroMgr.Tab_INDEX.Quality
			elseif not UnLockMgr.GetUnLockState(UnLock.WJSP) then
				self.tab_index = HeroMgr.Tab_INDEX.Attr
			else
				self.tab_index = tab
			end
		else
			self.tab_index = tab
		end
	end
	self.page:SetCurScroll(self.tab_index/#self._tab_txt*156)

    local function RefreshUI(heros_cnt)
    	if 0 == heros_cnt then
            print("--- server error ---")
        else
            self.heros_array = HeroMgr.heroCtrl:GetHerosList()
            if champId then
            	self.hero_vid = HeroMgr.heroCtrl:GetVidByChampId(champId)
            else
	        end
            if not self.hero_vid then
        	    self.hero_vid = self.heros_array[1].hero_vid
            end
            self.tabs:InitTab(self.tab_index)
            self.box_heros:SetItemNum(heros_cnt)
            self.box_switch:SetItemNum(heros_cnt)
            self:_SetBoxItemFirst()
            self.ui:Show()
            self:RegistTabRp()
        end
    end
    self.herosID = DoEvent.RequestEvent(Evt.Evt_Heros_List, RefreshUI)
end

function HeroView:SetFirstTab(tab_idx)
	self.page:SetCurScroll(156*tab_idx)
end

function HeroView:RegistTabRp()
	local idx = VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE) and 0 or -1
	RedPointMgr.AddRdEvent("HeroMgr",RedPointType.ZhuangBeiTab,{heroVid = self.hero_vid},self.tabs:GetTabControl(0),true)
	RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongShenPinTab,{heroVid = self.hero_vid},self.tabs:GetTabControl(1),true)
	RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongJueXingTab,{heroVid = self.hero_vid},self.tabs:GetTabControl(3+idx),true)
	RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongJinShengTab,{heroVid = self.hero_vid},self.tabs:GetTabControl(4+idx),true)
	RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongSuMingTab,{heroVid = self.hero_vid},self.tabs:GetTabControl(5+idx),true)

	local heros_array = HeroMgr.heroCtrl:GetHerosList()
	for k,herodef in pairs(heros_array) do
		if herodef.army_id ~= 0 then
			RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongShengJi,{heroVid = herodef.hero_vid},self.btn_lv,true)
		end
	end
	RedPointMgr.SelectHeroLv(self.hero_vid)
end

function HeroView:RegistZBTabRp()
	RedPointMgr.AddRdEvent("HeroMgr",RedPointType.ZhuangBeiTab,{heroVid = self.hero_vid},self.tabs:GetTabControl(0),true)
	self.box_heros:RefreshItem()
end

function HeroView:Over()
	for _, tab_view in pairs(self._tTabView) do
		tab_view:Over()
	end
	self._tTabView = {}
	self._tTabPanel = {}
	if self.ui then
		self.ui:Hide()
		self.ui = nil
	end
	for _, layout in ipairs(self._tTabLayout) do
		wolf.UnitUIMgr:GetInstance():RemoveUI(string.format("Data/Art/Layout/%s.layout", layout))
	end
	self._tTabLayout = {}
	UICreature.Release("HeroView")
	HeroConfig.ResetHeroConfig()
	TouchEffect.RemoveTouchFunc(Touch.press, "ryd_hero_uplv")
	DoEvent.RemoveEvent(Evt.Evt_Heros_List, self.herosID)
end

function HeroView:_SetBoxItemFirst()
	for index, heroDef in ipairs(self.heros_array) do
		if self.hero_vid == heroDef.hero_vid then
			self.box_heros:SetFirstItem(index-1)
			self.box_switch:SetCurPage(index-1)
			break
		end
	end
end

function HeroView:_SwitchTabs(event)
    local index = event:GetData_int()
	if index == HeroMgr.Tab_INDEX.Awake and self:IsLowQualityHero(self.hero_vid) then
		MessageInfo.ShowMsgError("hero_upgrade_awake_limit")
		local lastTab = self.tabs:GetLastTab()
		self.tabs:SetTab(lastTab==-1 and HeroMgr.Tab_INDEX.Equip or lastTab)
		return
	end
    self.tab_index = index
    -- self.con_hero:SetIndex(index)
    self:UpdateHeroTab(index)
    PageMgr.SetMgrStartArags("HeroMgr",Common.Pack(self.hero_vid, index))
    GuideMgr.CheckShow()
end

function HeroView:SwitchHero(index)
    local hero_def = self.heros_array[index+1]
    if not hero_def then return end
    self:_SelectHero(hero_def.hero_vid)
end

function HeroView:JudgeLockStatus(hero_vid)
	if self:IsLowQualityHero(hero_vid) then
		UnLockMgr.AddLockMark(self.tabs:GetTabControl(HeroMgr.Tab_INDEX.Awake), UnLock.YXJX, UnLockMgr.RT)
		if self.tabs:GetTab() == HeroMgr.Tab_INDEX.Awake then
			self.tabs:SetTab(HeroMgr.Tab_INDEX.Equip)
		end
	else
		UnLockMgr.RemoveLockMark(self.tabs:GetTabControl(HeroMgr.Tab_INDEX.Awake), UnLock.YXJX)
	end
end

function HeroView:IsLowQualityHero(hero_vid)
	local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if hero_def then
		return tonumber(Config.tCHAMP_ID[tostring(hero_def.champ_id)].aptitude) < 5
	else
		return true
	end
end

function HeroView:_SetBoxItem(event)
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
    	self.selectHero = true
        self:_SelectHero(hero_def.hero_vid)
		self.box_switch:SetCurPage(index-1)
    	self.selectHero = false
    end
    UIicon.SetItem(hero_icon, UIicon.HeroCultivateAvatar(hero_def), SelectItem)
    if self.hero_vid == hero_def.hero_vid then
    	local playSound = true
    	if not self.first_show then
    		playSound = false
    	end
    	self.first_show = false
		self:UpdateHeroLeft(hero_def.hero_vid, playSound)
		self:JudgeLockStatus(hero_def.hero_vid)
        SelectItem()
    elseif self.hero_vid == HeroMgr.HERO_VID_NONE and index == 0 then
        SelectItem()
    else
        UIicon.SelectItem(hero_icon, false)
    end
    if hero_def.army_id ~= 0 then
    	RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongLieBiao,{heroVid = hero_def.hero_vid},hero_icon,true)
	end
end

-- 选择英雄
function HeroView:_SelectHero(hero_vid)
	if self.hero_vid == hero_vid then return end
	RedPointMgr.ClearPageRp("HeroMgr")
	self.hero_vid = hero_vid
	self:JudgeLockStatus(hero_vid)
	self:UpdateHeroLeft(hero_vid, true)
	-- self:UpdateHeroTab(self.tab_index)
	-- self.box_heros:RefreshItem()
    PageMgr.SetMgrStartArags("HeroMgr",Common.Pack(self.hero_vid, self.tab_index))
    self:UpdateHeroRp(hero_vid)
end

function HeroView:UpdateHeroRp()
	RedPointMgr.ClearPageRp("HeroMgr")
	local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
	if hero_def.army_id ~= 0 then
		self:RegistTabRp()
	end
	self:UpdateHeroTab(self.tab_index)
	self.box_heros:RefreshItem()
end

function HeroView:SetTab(idx)
	self.tabs:SetTab(idx)
end

-- 更新英雄面板左侧信息
function HeroView:UpdateHeroLeft(hero_vid, playSound)
	playSound = playSound == nil and false or playSound
	local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if not hero_def then return end
	self:UpdateHeroLv(hero_vid)
	-- UIPic.CreatePicMult(self.img_hero, PicType.card, hero_def.pic)
	UICreature.Set("HeroView", self.img_hero, false, hero_def.champ_id, HeroConfig.TARGET.Card, true, cc.p(0, 158), false)
	if playSound then
		HeroConfig.PlayHeroTalk(hero_def.champ_id)
	end
	local hero_name = (1 == hero_def.quality_lv) and hero_def.name or hero_def.name.."+"..hero_def.quality_lv-1
	self.lbl_name:SetTextStr(hero_name)
	local aptitude = tonumber(Config.tHERO_ID[tostring(hero_def.hero_id)].aptitude)
	self.lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(aptitude) .. "2")
	--
	if not playSound and hero_def.isJuexing~=0 and self.tab_index == HeroMgr.Tab_INDEX.Awake then
		DoAction.RunAction(self.img_awake, DoActionConfig.hero_gua_item)
	else
		self.img_awake:SetVisible(hero_def.isJuexing~=0)
	end
	self.name_bg:SetImageInfo("common_yangcheng_wujiang_bg" .. aptitude)
end

-- 英雄等级信息
function HeroView:UpdateHeroLv(hero_vid)
	if self.hero_vid ~= hero_vid then return end
	local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	if not hero_def then return end
	self.lbl_lv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), hero_def.lv))
	self.prog_bar:SetPercentage(hero_def.exp/hero_def.exp_max, true)
	self.lbl_exp:SetTextStr(hero_def.exp .. "/" .. hero_def.exp_max)
	local html_str = Utils.GenerateHtmlStr({"emperor_fight_num", "new_zhanli", 21}, {Utils.NumberFormat(hero_def.fight_power), "new_touxiang_caozuo", 24})
	self.rich_fp:SetTextStr(html_str)
end

function HeroView:UpdateHeroTab(tab_idx)
	-- local tab_panel = self.con_hero:GetControlByIndex(tab_idx)
	local bg_title = wolf.UnitUIMgr:GetUINode(self.panel_right, "img_bg1")
	local prePath = "src.app.hero.view."
	for i = 1, #self._tTabPanel do
		if i == tab_idx+1 then
			if not self._tTabView[i] then
				local tab_panel = self:GetTabLayout(tab_idx)
				local tab_view = require(prePath .. self._tTabPanel[i]).new(tab_panel)
				self._tTabView[i] = tab_view
			end
			if i ~= HeroMgr.Tab_INDEX.Attr+1 then
				self._tTabView[i]:Start(self.hero_vid)
				bg_title:Show()
			else
				local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
				if not hero_def then return end
				self._tTabView[i]:Start(hero_def.champ_id)
				bg_title:Hide()
			end
		else
			if self._tTabView[i] then
				self._tTabView[i]:Over()
			end
		end
	end
end

function HeroView:GetTabLayout(tab_idx)
	local str_format = "Data/Art/Layout/%s.layout"
	local layout = wolf.UnitUIMgr:GetInstance():GetUI(string.format(str_format, self._tTabLayout[tab_idx+1]))
	HeroMgr.heroTopCtrl:ToTop()
	return wolf.UnitUIMgr:GetUINode(layout, "layout/root")
end

-- 升级回调
function HeroView:UpdateLeftCallfunc(hero_vid, up_tab--[[false]])
	if self.hero_vid ~= hero_vid then return end
	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	self:UpdateHeroLv(hero_vid)
	self.box_heros:RefreshItem()
	if up_tab then
		if self.tab_index ~= HeroMgr.Tab_INDEX.Attr then
			self._tTabView[self.tab_index+1]:Start(hero_vid, true)
		else
			self._tTabView[self.tab_index+1]:Start(heroDef.champ_id)
		end
	end
end

function HeroView:ShowHand(msg)
    HeroMgr.rydCtrl:ShowHandRyd("ryd_hero_uplv", self.btn_lv, msg)
end

function HeroView:HideHand()
    HeroMgr.rydCtrl:HideHandRyd("ryd_hero_uplv")
end

function HeroView:SetHeroPic(pic)
	UIPic.SetPic(self.img_hero, PicType.card, pic)
end

function HeroView:_HideBoxItem(event)
    local index = event:GetData_int() + 1
    local hero_def = self.heros_array[index]
    RedPointMgr.ReturnHeroRpById(RedPointType.YingXiongLieBiao,hero_def.hero_vid)
end

function HeroView:GetArgs()
	return self.hero_vid
end

function HeroView:GetHeroTabBtn(index)
 	local rect = self.tab_items[index]:GetAABBRect()
 	local func = function ( ... )
        self.tabs:SetTab(index - 1)
    end
    return rect, func
end

return HeroView