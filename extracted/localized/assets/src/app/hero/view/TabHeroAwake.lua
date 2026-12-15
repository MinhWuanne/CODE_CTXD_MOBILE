local TabHeroAwake = class("TabHeroAwake")

function TabHeroAwake:ctor(ui)
	self.ui = ui

	self.hero_vid 	 = HeroMgr.HERO_VID_NONE
	self.awakeDef 	 = {}
	self.awakeId  	 = nil
	self.fp_listener = nil
    self.pre_fp 	 = ValueModify.GetValue(ValueModify.type.player_fight)

    self.curr_pos 	  = nil
    self.curr_section = nil
    self.awakeLv = 0

    -- test
    self.skipUpgrade = false

	self.panel_skills = wolf.UnitUIMgr:GetUINode(self.ui, "panel_skills")
	self.panel_title = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
	self.panel_bagua = wolf.UnitUIMgr:GetUINode(self.ui, "panel_bagua")
	self.panel_costs  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_costs")
	self.panel_taiji = wolf.UnitUIMgr:GetUINode(self.ui, "panel_taiji")
	self.img_awake   = wolf.UnitUIMgr:GetUINode(self.ui, "img_awake")
	self.btn_attr    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_attr")
	self.btn_skip    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_skip")

	self.lbl_lv		= wolf.UnitUIMgr:GetUINode(self.panel_title, "lbl_lv")
	self.lbl_tips	= wolf.UnitUIMgr:GetUINode(self.panel_title, "lbl_tips")

	self.panel_tj   = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "clip/panel_tj")
	self.panel_tj:Hide()

    self.btn_attr:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:ShowAttrDetail() end)
    self.btn_skip:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
    	if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
    		self.skipUpgrade = not self.skipUpgrade
    	end
    end)

    self.box_order    = wolf.UnitUIMgr:GetUINode(self.ui, "box_awake_level")
    self.box_order:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( ... )
        self:ShowAwakeLevelItem(...)
    end)

end

function TabHeroAwake:Start(hero_vid)
	self.hero_vid = hero_vid

    local function RefreshUI(hero_vid)
        if not hero_vid then
            print("--- server error ---")
        else
 			self.awakeLv = HeroMgr.heroAwakeCtrl:GetAwakeLv(self.hero_vid)
        	self:OpenTaiJi()
        	self:UpdateUI(hero_vid)
        	self.ui:Show()
        end
    end
    self.awakeId = DoEvent.RequestEvent(Evt.Evt_Heros_Awake_Info, RefreshUI, hero_vid)

    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
end

function TabHeroAwake:Over()
	self.ui:Hide()
    DoEvent.RemoveEvent(Evt.Evt_Heros_Awake_Info, self.awakeId)
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
end

function TabHeroAwake:UpdateUI(hero_vid)
	if self.hero_vid ~= hero_vid then return end
	local html_str = Utils.GenerateOtherHtmlStr(string.format(Utils.GetString("hero_upgrade_awake_tips"), self.awakeLv),
		        		{temp="new_common2", size = 20},
		        		{temp="new_zhanli", size = 20},
		        		{temp="new_common2", size = 20})
	self.lbl_tips:SetTextStr(html_str)
	--
	self:UpdateBaGua()
	self:UpdateCost(false)
	self:UpdateRightIcon()
	self:UpdateTitle()
	local order = HeroMgr.heroAwakeCtrl:GetMaxOrderLv(self.hero_vid)
	self.box_order:SetItemNum(order)
end

function TabHeroAwake:UpdateBaGua(guaPos, guaSection)
	local level = HeroMgr.heroAwakeCtrl:GetUpgradeLv(self.hero_vid)
	if level == 0 then
		guaPos = -1
		guaSection = -1
	end
	local _tBaguaInfo = HeroMgr.heroAwakeCtrl:GetBaGuaInfo(self.hero_vid)
	for i = 1, 8 do
		local bagua_item = wolf.UnitUIMgr:GetUINode(self.panel_bagua, i)
		local info = _tBaguaInfo[i]
		for j = 1, 3 do
			if not guaPos or not guaSection then
				wolf.UnitUIMgr:GetUINode(bagua_item, "gua_"..j):SetVisible((info and info[j]) and true or false)
			else
				local gua_item = wolf.UnitUIMgr:GetUINode(bagua_item, "gua_"..j)
				if i == guaPos and j == guaSection then
					DoAction.RunAction(gua_item, DoActionConfig.hero_gua_item)
				else
					wolf.UnitUIMgr:GetUINode(bagua_item, "gua_"..j):SetVisible((info and info[j]) and true or false)
				end
			end
		end
	end
end

function TabHeroAwake:UpdateCost(txt_act)
	local isJuexing  = HeroMgr.heroAwakeCtrl:IsAwake(self.hero_vid)
	if txt_act and isJuexing then
		DoAction.RunAction(self.img_awake, DoActionConfig.StarScale)
	else
		self.img_awake:SetVisible(isJuexing)
	end
	for i = 1, 2 do
		local panel_cost  = wolf.UnitUIMgr:GetUINode(self.panel_costs, i)
		local icon_cost   = wolf.UnitUIMgr:GetUINode(panel_cost, "icon_cost")
		local btn_confirm = wolf.UnitUIMgr:GetUINode(panel_cost, "btn_confirm")
		--
		panel_cost:Show()
		if (1 == i and HeroMgr.heroAwakeCtrl:IsFullLv(self.hero_vid)) or
			(2 == i and isJuexing) then
			panel_cost:Hide()
		else
			local cost_info = HeroMgr.heroAwakeCtrl:GetCostInfo(self.hero_vid, i)
			UIicon.SetItem(icon_cost, UIicon.SoliderEquipMergeData(cost_info))
			--
			UIbtn.MakeBtn(btn_confirm, "hero_upgrade_awake_btn_txt_"..i, function()
				if cost_info.num <= cost_info.hasNum then
					if 1 == i then
						self:Upgrade()
					else
						if HeroMgr.heroAwakeCtrl:CanAwake(self.hero_vid) then
							self:Awake()
						else
							MessageInfo.ShowMsgError(string.format(Utils.GetString("hero_upgrade_awake_tips_8"), self.awakeLv))
						end
					end
				else
					HeroMgr.ActiveTouch()
					PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SoliderEquipMergeData(cost_info)))
				end
			end)
		end
	end
end

function TabHeroAwake:Upgrade()
	TipsMgr.SetTipsShowStatus(false)
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
	HeroMgr.ForbidTouch()
	HeroMgr.UpgradeAwakeLv(self.hero_vid, function(hero_vid, guaPos, guaSection)
		if not hero_vid then
			HeroMgr.ActiveTouch()
			return
		end

		self.guaPos, self.guaSection = guaPos, guaSection
		if self.skipUpgrade then
			self:UpdateBaGua(guaPos, guaSection)
			self:UpdateCost(false)
			self:UpdateTitle()
			HeroMgr.heroAwakeCtrl:ResetAwakeDatas(self.hero_vid)	
			HeroMgr.ActiveTouch()
		else
			self:RunSuccessAction("hero_upgrade_awake_tips_5", function()
				self:UpdateBaGua(guaPos, guaSection)
				self:UpdateCost(false)
				self:UpdateTitle()
				HeroMgr.heroAwakeCtrl:ResetAwakeDatas(self.hero_vid)
				local order = HeroMgr.heroAwakeCtrl:GetMaxOrderLv(self.hero_vid)
				self.box_order:SetItemNum(order)
			end)
		end
	end)
end

function TabHeroAwake:Awake()
	TipsMgr.SetTipsShowStatus(false)
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    local pre_fp = hero_def.fight_power
	HeroMgr.UpgradeHeroAwake(self.hero_vid, function()
	    --
	    AudioMgr.PlaySound(AudioMgr.UISound.SoldierUpQuality)
	    HeroMgr.heroTopCtrl:ShowUpQualActView(hero_def.champ_id, function()
	        HeroMgr.heroTopCtrl:ShowHeroAwakeView(self.hero_vid, pre_fp, hero_def.fight_power, function()
	            HeroMgr.heroView:UpdateLeftCallfunc(self.hero_vid)
				self:UpdateCost(true)
				HeroMgr.heroAwakeCtrl:ResetAwakeDatas(self.hero_vid)
	        end)
	    end)
	end)
end

function TabHeroAwake:UpdateTitle()
	local isTopLv = HeroMgr.heroAwakeCtrl:IsFullLv(self.hero_vid)
	self.lbl_lv:SetTextStr(string.format(Utils.GetString("hero_upgrade_awake_lv_1"),
							HeroMgr.heroAwakeCtrl:GetOrderLv(self.hero_vid),
							HeroMgr.heroAwakeCtrl:GetUpgradeLv(self.hero_vid),
							isTopLv and Utils.GetString("hero_upgrade_awake_lv_2") or ""))
end

function TabHeroAwake:OpenTaiJi()
	local panel_gai  = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "clip/panel_gai")
	local left  	 = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "clip/panel_gai/img_left")
	local right 	 = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "clip/panel_gai/img_right")
	panel_gai:Hide()
    left:Hide()
    right:Hide()
    --
    local cost_info = HeroMgr.heroAwakeCtrl:GetCostInfo(self.hero_vid, 1)
    if not HeroMgr.heroAwakeCtrl:IsAwake(self.hero_vid) and
    	not HeroMgr.heroAwakeCtrl:CanAwake(self.hero_vid) and
    	cost_info.num <= cost_info.hasNum then
	    panel_gai:PlayShow()
	    left:PlayShow()
	    right:PlayShow()
	    local function OnShowOver()
	    	panel_gai:PlayHide()
	        left:PlayHide()
	    	right:PlayHide()
	    end
	    left:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
	elseif not HeroMgr.heroAwakeCtrl:IsAwake(self.hero_vid) then
	    panel_gai:PlayShow()
	    left:PlayShow()
	    right:PlayShow()
	    local function OnShowOver()
	    	panel_gai:PlayHide()
	        left:PlayHide()
	    	right:PlayHide()
	    end
	    left:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
	else
		panel_gai:Hide()
	    left:Hide()
	    right:Hide()
	end
end

function TabHeroAwake:UpdateRightIcon()
	local pre_skill = wolf.UnitUIMgr:GetUINode(self.panel_skills, "pre_skill")
	local aft_skill  = wolf.UnitUIMgr:GetUINode(self.panel_skills, "aft_skill")
	local img_skill  = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "clip/img_skill")

	local curr_skill, next_skill = HeroMgr.heroAwakeCtrl:GetHeroSkill(self.hero_vid)
	local awakeCost = HeroMgr.heroAwakeCtrl:GetAwakeCost(self.hero_vid)
    local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
	curr_skill.champ_id = hero_def.champ_id
	next_skill.champ_id = hero_def.champ_id
	UIicon.SetItem(pre_skill, UIicon.HeroAwakeSkillData(curr_skill))
	UIicon.SetItem(aft_skill, UIicon.HeroAwakeSkillData(next_skill))
	UIicon.SetIcon(img_skill, 200, curr_skill.pic)
end

function TabHeroAwake:ShowAttrDetail()
	local function Callback(data)
		HeroMgr.heroTopCtrl:ShowHeroAwakeAttr(data)
	end
	HeroMgr.GetHeroAwakeIntro(self.hero_vid, Callback)
end

function TabHeroAwake:RunSuccessAction(showtips, callback)
	local left  	 = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "clip/panel_tj/left_taiji")
	local right 	 = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "clip/panel_tj/right_taiji")
	local img_bomb 	 = wolf.UnitUIMgr:GetUINode(self.panel_taiji, "img_bomb")
	--
	local left_pos  = left:GetLocalPos()
	local right_pos = right:GetLocalPos()
	local function OnShowImgDB()
    	UIHelper.RunImageDB(img_bomb, callback)
	end
    local function OnShowOver()
		HeroMgr.ActiveTouch()
		MessageInfo.ShowMsgNormal(showtips)
    end
    local function ActionOver()
		TipsMgr.SetTipsShowStatus(true)
    end
	DoAction.RunAction(self.panel_tj, DoActionConfig.hero_awake_taiji, {}, {OnShowImgDB, OnShowOver, ActionOver})
end

function TabHeroAwake:DoFpTips(showtips)
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local rewards = HeroMgr.heroAwakeCtrl:GetOriginRewards(self.hero_vid)
    print("----- DoFpTips -----")
    print(tostring(rewards))
    print("--------------------")
    if not rewards then return end
	local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
	attrDef:SetData(rewards)
    local _tAttr = string.split(rewards, ",")
    local fp_add = cur_fp-self.pre_fp
    -- if fp_add > 0 then
        local _t_tips = {
            title = "up_lv_success",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = false,
            attrs = {
                [tostring(_tAttr[1])] = attrDef:GetValueString(true),
            },
            TipsType = 1,
            fp_pos  = "hero_attr_fp_pt",
        }
        TipsMgr.AddTips(_t_tips)
	    --
	    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    -- end
end

function TabHeroAwake:ShowAwakeLevelItem( evt )
    local item = evt:GetData_object()
    local idx = item:GetIndex()
    local ui = item:GetUIControl()
    local cur_order = HeroMgr.heroAwakeCtrl:GetOrderLv(self.hero_vid)
    if idx + 1 > cur_order then
        ui:SetUIState(false)
    else
        ui:SetUIState(true)
    end
end


return TabHeroAwake