local TabHeroFate = class("TabHeroFate")

function TabHeroFate:ctor(ui)
	self.ui 	= ui
	self.ui:Hide()

    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    self.fp_listener = nil

	self.CONST_STATE = {
		Active = 1,  -- 已激活
		Reach  = 2,  -- 已达成
		None   = 3,	 -- 未达成
	}
	self.fateNetID = nil
	self.fateList = {}

	self.heros_data = Config.GetDataWithId("hero", "champ_id")

	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:_ShowBoxItem(evt)
	end)
end

function TabHeroFate:Start(hero_vid)
    self.hero_vid = hero_vid
    self.hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    local function RefreshUI(hero_vid)
        if nil == hero_vid then
            print("--- server error ---")
        else
        	self.fateList = HeroMgr.heroFateCtrl:GetFateListByVid(self.hero_vid)
        	if self.fateList then
        		self.box:SetItemNum(#self.fateList or 0)
            	self.ui:Show()
        	end
        end
    end
    self.fateNetID = DoEvent.RequestEvent(Evt.Evt_Heros_Fate_Info, RefreshUI, self.hero_vid)
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
end

function TabHeroFate:Over()
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    self.ui:Hide()
	DoEvent.RemoveEvent(Evt.Evt_Heros_Fate_Info, self.fateNetID)
end

function TabHeroFate:_ShowBoxItem(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    local fateDef = self.fateList[index]
    if not fateDef then return end

    local panel_heros = wolf.UnitUIMgr:GetUINode(ui, "panel_heros")
    local fate_heros  = wolf.UnitUIMgr:GetUINode(panel_heros, "fate_heros")
    local common_icon = wolf.UnitUIMgr:GetUINode(panel_heros, "icon_hero/icon")
    local icon_hero   = wolf.UnitUIMgr:GetUINode(panel_heros, "icon_hero/common_hero_90")
    local hero_name   = wolf.UnitUIMgr:GetUINode(panel_heros, "icon_hero/name_bg/name")
    local hero_name   = wolf.UnitUIMgr:GetUINode(panel_heros, "icon_hero/name_bg/name")

    local panel_title = wolf.UnitUIMgr:GetUINode(ui, "panel_title")
    local con_state	  = wolf.UnitUIMgr:GetUINode(panel_title, "con_state")
    local lbl_name 	  = wolf.UnitUIMgr:GetUINode(panel_title, "lbl_name")
    local btn_active  = wolf.UnitUIMgr:GetUINode(con_state, "btn_active")

    local clip		  = wolf.UnitUIMgr:GetUINode(ui, "clip")
    local img_lock    = wolf.UnitUIMgr:GetUINode(clip, "img_lock")
    local img_shine   = wolf.UnitUIMgr:GetUINode(clip, "img_shine")
    local img_guang   = wolf.UnitUIMgr:GetUINode(panel_heros, "img_guang")
    img_shine:Hide()
    img_guang:Hide()
    img_lock:Hide()

    -- title
    lbl_name:SetTextStr(fateDef.name)
    local cnt = #fateDef.attr > 2 and 2 or #fateDef.attr
    for i = 1, 2 do
		local lbl_attr = wolf.UnitUIMgr:GetUINode(panel_title, "lbl_attr" .. i)
    	if i <= cnt then
	    	lbl_attr:SetTextStr(fateDef.attr[i]:GetNameString() .. fateDef.attr[i]:GetValueString())
	    else
	    	lbl_attr:SetTextStr("")
	    end
    end
    if fateDef.activate == self.CONST_STATE.Active then
    	con_state:SetIndex(1)
        img_lock:Hide()
        UIHelper.RunImageDB(img_shine)
        UIHelper.RunImageDB(img_guang)
    elseif fateDef.activate == self.CONST_STATE.Reach then
    	con_state:SetIndex(0)
        img_lock:Show()
    	UIbtn.ActiveBtn(btn_active)
    	UIbtn.MakeBtn(btn_active, "hero_upgrade_fate_active", function()
    		self:_ActiveFate(fateDef.id, index)
    	end)
    elseif fateDef.activate == self.CONST_STATE.None then
    	con_state:SetIndex(0)
        img_lock:Show()
        UIbtn.MakeBtn(btn_active, "hero_upgrade_fate_active")
    	UIbtn.ForbidBtn(btn_active)
    end
    -- mine hero
    common_icon:Hide()
    hero_name:SetTextStr(self.hero_def.name)
    UIicon.SetItem(icon_hero, UIicon.HeroFateAvatar(self.hero_def))
    -- link heros
    local fate_links = HeroMgr.heroFateCtrl:GetFateLinksById(self.hero_vid, self.hero_def.champ_id, index)
    local link_cnt = (#fate_links > 4) and 4 or #fate_links
    UIHelper.SetUISize(clip, 524-(4-link_cnt)*120)
    for i = 1, 4 do
    	local child = wolf.UnitUIMgr:GetUINode(fate_heros, "hero_" .. i)
    	child:SetVisible(i<=link_cnt)
    	if i <= link_cnt then
    		local hero = wolf.UnitUIMgr:GetUINode(child, "common_hero_90")
    		local common_icon = wolf.UnitUIMgr:GetUINode(child, "icon")
    		local linkDef = fate_links[i]
    		hero:SetVisible(1 == fateDef.link_type)
    		common_icon:SetVisible(0 == fateDef.link_type)
    		wolf.UnitUIMgr:GetUINode(child, "name_bg/name"):SetTextStr(linkDef.name)
    		if 1 == fateDef.link_type then -- 英雄
	    		linkDef.quality = tonumber(self.heros_data[tostring(linkDef.champId)].aptitude)
	    		UIicon.SetItem(hero, UIicon.HeroFateAvatar(linkDef))
	    		hero:SetUIState(linkDef.has)
	    	else -- 宝物
	    		if linkDef.type == SanItemType.TYPE_EQUIPMENT then
	    			common_icon:SetImageFileInfo("Data/Art/UI_new/icon_eqUI_newpment.plist")
	    		else
	    			common_icon:SetImageFileInfo("Data/Art/UI_new/icon_treasure.plist")
	    		end
	    		common_icon:SetImageInfo(linkDef.pic)
	    		common_icon:SetUIState(linkDef.has)
	    	end
    	end
    end
end

function TabHeroFate:_ActiveFate(fate_id, index)
    TipsMgr.SetTipsShowStatus(false)
	local fateDef = HeroMgr.heroFateCtrl:GetFateByVid(self.hero_vid, index)
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
	HeroMgr.UpgradeHeroFate(self.hero_vid, fate_id, index, function()
		self.box:RefreshItem()
        HeroMgr.GetHeroInfo(self.hero_def)
		if fateDef.link_type == 1 then
            AudioMgr.PlaySound(AudioMgr.UISound.Hero_Fate)
			HeroMgr.heroTopCtrl:ShowHeroFateActive(self.hero_vid, index, function()
                HeroMgr.heroView:UpdateHeroLeft(self.hero_vid, false)
                TipsMgr.SetTipsShowStatus(true)
            end)
		end
	end)
end

function TabHeroFate:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local _t_tips = {
        title = "",
        sub_title = "",
        fightPower = cur_fp,
        fp_add = cur_fp-self.pre_fp,
        onlyfp = true,
        attrs = {
            att = -1,
            def = -1,
            maxHp = -1,
        },
        TipsType = 1,
    }
    TipsMgr.AddTips(_t_tips)
    --
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
end

function TabHeroFate:RegistTabRp()
    RedPointMgr.AddRdEvent("HeroMgr",YingXiongSuMingBtn,{heroVid = self.hero_vid},self.tabs:GetTabControl(0))
end


return TabHeroFate