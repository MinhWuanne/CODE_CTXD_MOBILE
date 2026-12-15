local TabRecycleSolider = class("TabRecycleSolider")

function TabRecycleSolider:ctor(ui)
	self.ui = ui

	self.hero_vid = nil
	self.herosID = nil
	self.equipsID = nil
    self.heroRebornCost = 0
	--
	self.panel_detail 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")

	self.btn_select 	= wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_btn/btn")
	self.btn_reSelect   = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/btn")
	--
	self.btn_recycle = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/btn_recycle")
	self.btn_rule = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/btn_detail")
end

function TabRecycleSolider:Start()
	self:SetUI(false)
	self:ConfigBtnEvent()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_soldier_return_resources")
	--
	self.ui:Show()
end

function TabRecycleSolider:Over()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_hero"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/hero"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero"):Hide()
	--
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Hero_List, self.herosID)
    DoEvent.RemoveEvent(Evt.Evt_Equips_List, self.equipsID)
    self.ui:Hide()
end

function TabRecycleSolider:SetUI(isSelect)
	if not isSelect then
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_hero"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/hero"):Hide()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero"):Hide()
	else
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_hero"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/hero"):Show()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero"):Show()
	end
end

function TabRecycleSolider:ConfigBtnEvent()
	self.btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectSolider()
	end)
	self.btn_reSelect:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectSolider()
	end)
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		RecycleMgr.ShowRule(RecycleMgr.SHOW_TAB.SOLIDER)
	end)
	UIbtn.MakeBtn(self.btn_recycle, "recycle_btn_recycle", function()
		self:ConfirmRecycle()
	end)
end

function TabRecycleSolider:SelectSolider()
    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
        else
            self.heros_array = RecycleMgr.heroCtrl:GetHerosList()
            if 0 == #self.heros_array then
                MessageInfo.ShowMsgError("recycle_soldier_none")
            else
                RecycleMgr.ShowSelectSolider(self.heros_array, function(hero_vid)
                	self.hero_vid = hero_vid
                	self:UpdateSelectSolider(hero_vid)
                	self:UpdateSelectIntro(hero_vid)
                	self:SetUI(true)
                end)
            end
        end
    end
    self.herosID = DoEvent.RequestEvent(Evt.Evt_Recycle_Hero_List, RefreshUI)
end

function TabRecycleSolider:UpdateSelectSolider(hero_vid)
	local panel_hero = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/hero")
	local panel_equips = wolf.UnitUIMgr:GetUINode(panel_hero, "panel_equips")
	local img_hero = wolf.UnitUIMgr:GetUINode(panel_hero, "img_hero")
	local lbl_name = wolf.UnitUIMgr:GetUINode(panel_hero, "name/lbl_name")
	local icon_camp = wolf.UnitUIMgr:GetUINode(panel_hero, "name/icon_camp")
	local name_bg = wolf.UnitUIMgr:GetUINode(panel_hero, "name/bg")
	--
    local function Callback(args)
        if args then
		    local hero_def = RecycleMgr.heroCtrl:GetHeroDefByVid(hero_vid)
		    Utils.SetHeroFrameAction(img_hero, hero_def.pic)
		    lbl_name:SetTextStr(hero_def.name)
		    icon_camp:SetImageInfo(Utils.GetNationIconHW(hero_def.nation))
		    name_bg:SetImageInfo(Utils.GetNationIcon(hero_def.nation) .. "2")
		    for i = 1, 4 do
		        local child = panel_equips:GetChildByName(tostring(i))
		        local equip_def = RecycleMgr.equipCtrl:GetEquipDefByVid(hero_vid, i)
		        local data = UIicon.RecycleEquipmentData(equip_def)
		        data.id = equip_def.itemId
		        data.type = equip_def.type
		        UIicon.SetItem(child, data)
		    end
        end
    end
    self.equipsID = DoEvent.RequestEvent(Evt.Evt_Equips_List, Callback, hero_vid)
end

function TabRecycleSolider:UpdateSelectIntro(hero_vid)
	local lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero/lbl_lv")
	local lbl_fp = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero/lbl_fp")
	local lbl_intro = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_intro")
	--
	local hero_def = RecycleMgr.heroCtrl:GetHeroDefByVid(hero_vid)
	lbl_lv:SetTextStr(hero_def.lv)
	lbl_fp:SetTextStr(hero_def.fight_power)
	lbl_intro:SetTextStr("recycle_soldier_return_resources")
	--
    local function CostCallback(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.heroRebornCost = recv_data.data.heroRebornCost
            wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_coin"):SetTextStr(recv_data.data.heroRebornCost)
        end
    end
	Network.Send_A("hero@heroRebornCost", {heroId = hero_def.hero_id}, CostCallback)
end

function TabRecycleSolider:ConfirmRecycle()
	PageMgr.OpenView("src.app.recycle.view.RecyclePreview", Common.Pack(self.hero_vid, RecycleMgr.SHOW_TAB.SOLIDER, self.heroRebornCost), Common.Pack(RecycleMgr.ui_preview))
end

return TabRecycleSolider