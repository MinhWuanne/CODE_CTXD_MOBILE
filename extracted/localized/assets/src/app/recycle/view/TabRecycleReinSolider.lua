local TabRecycleReinSolider = class("TabRecycleReinSolider")

function TabRecycleReinSolider:ctor(ui,root)
	self.ui = ui

	self.hero_vid = nil
	self.herosID = nil
	self.equipsID = nil

	self.panel_reincarnation = wolf.UnitUIMgr:GetUINode(root, "panel_reincarnation")
	self.panel_rule 	= wolf.UnitUIMgr:GetUINode(self.panel_reincarnation, "panel_rule")
	self.panel_no_sel1 	= wolf.UnitUIMgr:GetUINode(self.panel_reincarnation, "panel_no_sel1")
	self.panel_no_sel2 	= wolf.UnitUIMgr:GetUINode(self.panel_reincarnation, "panel_no_sel2")
	self.hero1			= wolf.UnitUIMgr:GetUINode(self.panel_reincarnation, "hero1")
	self.hero2			= wolf.UnitUIMgr:GetUINode(self.panel_reincarnation, "hero2")
	self.panel_detail 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")

	self.panel_no_sel_rein 	= wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel_rein")
	local btn_detail = wolf.UnitUIMgr:GetUINode(self.panel_no_sel_rein, "btn_detail")
	btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		self:ShowRule()
	end)
	self.panel_sel_rein 	= wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel_rein")
	btn_detail = wolf.UnitUIMgr:GetUINode(self.panel_sel_rein, "btn_detail")
	btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
		self:ShowRule()
	end)
	local btn_comfirm = wolf.UnitUIMgr:GetUINode(self.panel_sel_rein, "btn_comfirm")
	UIbtn.MakeBtn(btn_comfirm, "recycle_btn_rein", function()
		self:ConfirmRecycle()
	end)

	self.btn_select 	= wolf.UnitUIMgr:GetUINode(self.panel_no_sel1, "img_btn/btn")
	self.btn_reSelect   = wolf.UnitUIMgr:GetUINode(self.panel_no_sel2, "img_btn/btn")
	--
	self.btn_recycle = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/btn_recycle")
	self.btn_rule = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/btn_detail")
	self.panel_reincarnation:Hide()
	self.hero_id = -1
	self.target_id = -1
end

function TabRecycleReinSolider:Start()
	self:SetUI(false)
	self:ConfigBtnEvent()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_soldier_return_resources")
	--
	self.panel_no_sel1:Show()
	self.panel_no_sel2:Show()
	self.hero1:Hide()
	self.hero2:Hide()
	self.ui:Show()
	self.panel_reincarnation:Show()
	self:RequestReinInfo()
	self.hero_id = -1
	self.target_id = -1
end

function TabRecycleReinSolider:Over()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_hero"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/hero"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero"):Hide()
	--
	self.panel_no_sel1:Hide()
	self.panel_no_sel2:Hide()
	self.panel_sel_rein:Hide()
	self.panel_no_sel_rein:Hide()
	self.hero1:Hide()
	self.hero2:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Rein_List, self.herosID)
    DoEvent.RemoveEvent(Evt.Evt_Equips_List, self.equipsID)
    self.panel_reincarnation:Hide()
    self:ClearTimer()
end

function TabRecycleReinSolider:SetUI(isSelect,idx)
	print("____________________________________setUI_____________________________________________-")
	print(self.target_id)
	print(self.hero_id)
	print(isSelect)
	if not isSelect then
		if idx then
			if idx == 1 then
				self.hero1:Hide()
				self.panel_no_sel1:Show()
			else
				self.hero2:Hide()
				self.panel_no_sel2:Show()
			end
		end
		if self.target_id == -1 and self.hero_id == -1 then
			self.panel_sel_rein:Hide()
			self.panel_no_sel_rein:Show()
		end 
		self.panel_sel_rein:Hide()
		self.panel_no_sel_rein:Show()
	else
		if idx then
			if idx == 1 then
				self.hero1:Show()
				self.panel_no_sel1:Hide()
			else
				self.hero2:Show()
				self.panel_no_sel2:Hide()
			end
		end

		self.panel_sel_rein:Show()
		self.panel_no_sel_rein:Hide()
	end
end

function TabRecycleReinSolider:ConfigBtnEvent()
	self.btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectSolider(1)
	end)

	local btn = wolf.UnitUIMgr:GetUINode(self.hero1 , "btn")
	btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectSolider(1)
	end)

	self.btn_reSelect:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectSolider(2)
	end)
	local btn = wolf.UnitUIMgr:GetUINode(self.hero2 , "btn")
	btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectSolider(2)
	end)
	-- self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
	-- 	RecycleMgr.ShowRule(RecycleMgr.SHOW_TAB.SOLIDER)
	-- end)
	-- UIbtn.MakeBtn(self.btn_recycle, "recycle_btn_recycle", function()
	-- 	self:ConfirmRecycle()
	-- end)
end

function TabRecycleReinSolider:SelectSolider(idx)
    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
        else
            self.heros_array = RecycleMgr.reinListCtrl:GetHerosList()
            if 0 == #self.heros_array and idx ~= 2 then
                MessageInfo.ShowMsgError("recycle_rein_soldier_none")
            else
                RecycleMgr.ShowSelectReinSolider(self.heros_array, function(hero_vid)
                	if idx == 1 then
                		self.hero_id = hero_vid
 						if self.hero_id == nil or self.hero_id == -1 then
 							self.target_id = -1
 							self:UpdateSelectSolider(nil,2)
		                	self:UpdateSelectIntro(nil)
		                	self:SetUI(false,2)
 						end
                	else
                		self.target_id = hero_vid
                	end
                	self:UpdateSelectSolider(hero_vid,idx)
                	self:UpdateSelectIntro(hero_vid)
                	self:SetUI(hero_vid ~= -1,idx)
                	self:UpdateCost()
                end,idx)
            end
        end
    end
    local args = {idx}
    if idx == 2 then
    	args[2] = self.hero_id
    end
    self.herosID = DoEvent.RequestEvent(Evt.Evt_Recycle_Rein_List, RefreshUI,args)
end

function TabRecycleReinSolider:UpdateSelectSolider(hero_vid,idx)
	local panel_hero = nil

	if idx == 1 then
		panel_hero = self.hero1
	else
		panel_hero = self.hero2
	end

	if not hero_vid or hero_vid == -1 then
		return
	end
	local hero_def = RecycleMgr.reinListCtrl:GetHeroDefByVid(hero_vid)
	local img_hero = wolf.UnitUIMgr:GetUINode(panel_hero, "img_hero")
	local lbl_name = wolf.UnitUIMgr:GetUINode(panel_hero, "name/name")
	local name_bg = wolf.UnitUIMgr:GetUINode(panel_hero, "name/bg")
	name_bg:SetImageInfo("zhandou_wujiang_name_bg_" .. Utils.GetColorByAptitude(hero_def.aptitude))
	lbl_name:SetTextStr(hero_def.name)
	lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(hero_def.aptitude) .. "_zhandou")
	Utils.SetHeroFrameAction(img_hero, hero_def.pic)
	--
    -- local function Callback(args)
    --     if args then
		  --   local hero_def = RecycleMgr.reinListCtrl:GetHeroDefByVid(hero_vid)
		  --   Utils.SetHeroFrameAction(img_hero, hero_def.pic)
		  --   lbl_name:SetTextStr(hero_def.name)
		  --   icon_camp:SetImageInfo(Utils.GetNationIcon(hero_def.nation))
		  --   name_bg:SetImageInfo(Utils.GetNationIcon(hero_def.nation) .. "2")
		  --   for i = 1, 4 do
		  --       local child = panel_equips:GetChildByName(tostring(i))
		  --       local equip_def = RecycleMgr.equipCtrl:GetEquipDefByVid(hero_vid, i)
		  --       local data = UIicon.RecycleEquipmentData(equip_def)
		  --       data.id = equip_def.itemId
		  --       data.type = equip_def.type
		  --       UIicon.SetItem(child, data)
		  --   end
    --     end
    -- end
    -- self.equipsID = DoEvent.RequestEvent(Evt.Evt_Equips_List, Callback, hero_vid)
end

function TabRecycleReinSolider:ClearTimer( )
	if self.timer then
		self.timer:TimerOver()
	end
	self.timer = nil
end

function TabRecycleReinSolider:UpdateSelectIntro(hero_vid)
	-- local lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero/lbl_lv")
	-- local lbl_fp = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/hero/lbl_fp")
	-- local lbl_intro = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_intro")
	-- --
	-- local hero_def = RecycleMgr.reinListCtrl:GetHeroDefByVid(hero_vid)
	-- lbl_lv:SetTextStr(hero_def.lv)
	-- lbl_fp:SetTextStr(hero_def.fight_power)
	-- lbl_intro:SetTextStr("recycle_soldier_return_resources")
	-- --
 --    local function CostCallback(evt_data)
 --        local recv_data = Network.RecvEvt(evt_data)
 --        if UserDefine.MsgRecvOK == recv_data.state then
 --            wolf.UnitUIMgr:GetUINode(self.panel_reincarnation, "panel_sel/lbl_coin"):SetTextStr(recv_data.data.heroRebornCost)
 --        end
 --    end
	-- Network.Send_A("hero@heroRebornCost", {}, CostCallback)
end

function TabRecycleReinSolider:RequestReinInfo(  )
	self:ClearTimer()
	local function CostCallback(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local data =  recv_data.data
            local countTime = data.countTime
            local label_time = wolf.UnitUIMgr:GetUINode(self.panel_reincarnation, "label_time")
            if countTime > 0 then
            	self.timer = Utils.SetTextTimerUI( label_time,countTime,function ( ... )
            		self:ClearTimer()
            		self:RequestReinInfo()
            	end,nil,"recycle_rein_time")
            	label_time:SetTextTemplate("new_ts4")
            else
            	label_time:SetTextStr("recycle_btn_rein_time")
            	label_time:SetTextTemplate("new_ts2")
            end
            -- self:UpdateCost(data.cost)
            self.view_info = data
        end
    end
	Network.Send_A("hero@enterLunhui", {}, CostCallback)
end

function TabRecycleReinSolider:UpdateCost( )
	local cost_info = nil
	if self.hero_id and self.hero_id ~= - 1 then
		local hero_def = RecycleMgr.reinListCtrl:GetHeroDefByVid(self.hero_id)
		if hero_def then
			cost_info = RecycleMgr.reinListCtrl:GetCostInfo(hero_def.quality)
		end
	end
	if not cost_info then
		return
	end
	local label = wolf.UnitUIMgr:GetUINode(self.panel_sel_rein, "label")
	label:SetTextStr(cost_info[1].num)
	self.cost = cost_info[1].num
	local item = wolf.UnitUIMgr:GetUINode(self.panel_sel_rein, "item")
	local data = UIicon.ChariotDevelopImproveItemData(cost_info[2])
	data.num = cost_info[2].has_num
	data.need = data.need
	UIicon.SetItem(item, data)
end

function TabRecycleReinSolider:ConfirmRecycle()
	if not self.hero_id or not self.target_id or self.hero_id == -1 or self.target_id == -1 then
		return
	end
	local confirm = function ( ... )
		local function CostCallback(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	            local data = recv_data.data.itemList
	      		Utils.ShowRewards(data)
	      		self:Start()
	        end
	    end
		Network.Send_A("hero@heroLunhui", {sHeroId = self.hero_id,tHeroId = self.target_id}, CostCallback)
	end

	CostLimitMgr.CostDiamond(CostLimitMgr.Type.HeroReplaceAnother, self.cost, confirm)
end

function TabRecycleReinSolider:ShowRule(  )
	PageMgr.OpenView("src.app.recycle.view.RecycleReinSoliderRule", nil,Common.Pack(self.panel_rule))
end


return TabRecycleReinSolider