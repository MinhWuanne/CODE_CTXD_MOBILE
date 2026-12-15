local TabHeroOfficial = class("TabHeroOfficial")

function TabHeroOfficial:ctor(ui)
	self.ui = ui

	self.hero_vid 	 = HeroMgr.HERO_VID_NONE
	self.officialDef = {}
	self.use_num     = 1

	self.officialId  = nil
	self.fp_listener = nil
	self.netDataBack = true
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)

	self.panel_jg 		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_jg")
	self.panel_cost 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_cost")
	self.clip_yx 		= wolf.UnitUIMgr:GetUINode(self.ui, "clip")
	self.img_yx 		= wolf.UnitUIMgr:GetUINode(self.ui, "img_yx")
	self.icon_jg 		= wolf.UnitUIMgr:GetUINode(self.ui, "icon_jg")
	self.lbl_use 		= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_use")
	self.rich_rate 		= wolf.UnitUIMgr:GetUINode(self.ui, "rich_rate")
	self.panel_top 		= wolf.UnitUIMgr:GetUINode(self.ui, "top")
	self.panel_curr 	= wolf.UnitUIMgr:GetUINode(self.ui, "curr")
	self.panel_next 	= wolf.UnitUIMgr:GetUINode(self.ui, "next")
	self.panel_top 		= wolf.UnitUIMgr:GetUINode(self.ui, "top")
	self.hero_name		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/rich_name")
	self.icon_arms		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/icon_arms")
    self.btn_arms_tips  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title/btn_arms_tips")
    self.panel_master   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_master")
    self.btn_chain      = wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain")
    self.lbl_lv         = wolf.UnitUIMgr:GetUINode(self.btn_chain, "lbl_lv")
    self.panel_chain_limit = wolf.UnitUIMgr:GetUINode(self.ui, "panel_chain_limit")
    --
    self.img_shine  	= wolf.UnitUIMgr:GetUINode(self.ui, "img_shine")
    self.img_particle 	= wolf.UnitUIMgr:GetUINode(self.ui, "img_particle")

	self.ui:Hide()
	self.img_yx:SetUIState(false)

    self.btn_arms_tips:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
        if not heroDef then return end
        MessageInfo.ShowMsgError("new_hero_type_" .. Utils.GetRoleType(heroDef.role))               
    end)

    UnLockMgr.AddBtnEventLua(self.btn_chain, UnLock.CHAIN, function()
        if HeroMgr.IsArmyChainOpened() then
            EquipmentMgr.JumpArmyChain(ChainMgr.chainTypes.OFFICIAL_LEVEL)
        end
    end, UnLockMgr.CR)
end

function TabHeroOfficial:Start(hero_vid)
	self.hero_vid = hero_vid
	self.netDataBack = true
    self.active = true

    local function RefreshUI(hero_vid)
        if not hero_vid then
            print("--- server error ---")
        else
        	self:UpdateUI(hero_vid)
        	self.ui:Show()
        end
    end
    self.officialId = DoEvent.RequestEvent(Evt.Evt_Heros_Official_Info, RefreshUI, hero_vid)

    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:DoFpTips()
        end)
    end
    --
    AppUser.AddPush("push@armyChain", "TabHeroOfficial", function(pushData) self:_RecvArmyChain(pushData) end)
end

function TabHeroOfficial:Over()
	self.netDataBack = true
    self.active = false
	self.ui:Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_master, "btn_chain/panel_chn"):ClearChild()
    AppUser.RemovePush("push@armyChain", "TabHeroOfficial")
    DoEvent.RemoveEvent(Evt.Evt_Heros_Official_Info, self.officialId)
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    UIMeteor.Close()
end

function TabHeroOfficial:UpdateUI(hero_vid)
	if self.hero_vid ~= hero_vid then return end
	self.netDataBack = true
	local isTop = HeroMgr.heroOfficialCtrl:IsTopLevel(self.hero_vid)
	self.panel_top:SetVisible(isTop)
	self.panel_curr:SetVisible(not isTop)
	self.panel_next:SetVisible(not isTop)
	self.panel_cost:SetVisible(not isTop)
	self.rich_rate:SetVisible(not isTop)
	--
	self.officialDef = HeroMgr.heroOfficialCtrl:GetOfficialDefByVid(self.hero_vid)
	self.hasNum = HeroMgr.heroOfficialCtrl:GetJGCnt()
	--
	local isShowEff = HeroMgr.heroOfficialCtrl:IsShowEffect(self.hero_vid)
	self.img_shine:SetVisible(isShowEff)
	self.img_particle:SetVisible(isShowEff)
	self.img_yx:SetImageInfo(self.officialDef.pic)
	wolf.UnitUIMgr:GetUINode(self.clip_yx, "img_yx"):SetImageInfo(self.officialDef.pic)
	--
	self:UpdateTitle()
	self:UpdateProg()
	self:UpdateCost()
	self:UpdateAttr()
	self:UpdateCostItem()
    --
    HeroMgr.GetEquipChainLv(ChainMgr.chainTypes.OFFICIAL_LEVEL, function(chain_type, chain_lv)
        if chain_type ~= ChainMgr.chainTypes.OFFICIAL_LEVEL then return end
        self.lbl_lv:SetTextStr(chain_lv or 0)
    end)
end

function TabHeroOfficial:UpdateTitle()
	local heroDef = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
    local hero_name = heroDef.quality_lv-1 == 0 and heroDef.name or heroDef.name .. "+" .. heroDef.quality_lv-1
    local lv_str = "   " .. Utils.GetString("san_slg_common_lv") .. " "    
    local html_str = Utils.GenerateHtmlStr({hero_name, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24}, 
                                           {"", "new_common", 24}, 
                                           {lv_str .. heroDef.lv, "new_" .. Utils.GetColorByAptitude(heroDef.aptitude), 24, 2})
    self.hero_name:SetTextStr(html_str)
    --
    self.icon_arms:SetImageInfo(Utils.GetHeroArms(heroDef.role, "icon_bingzhong_"))
end

function TabHeroOfficial:UpdateProg()
	local percent = (self.officialDef.currProcess/self.officialDef.sumProcess)*(self.img_yx:GetSize().y)
	UIHelper.SetUISize(self.clip_yx, nil, percent)
end

function TabHeroOfficial:UpdateCost()
	local costItem = self.officialDef.costs
	wolf.UnitUIMgr:GetUINode(self.panel_cost, "lbl_cost"):SetTextStr(string.format(Utils.GetString("hero_upgrade_official_zhangong_cnt"), 
		self.officialDef.currProcess .. '/' .. self.officialDef.sumProcess))
	wolf.UnitUIMgr:GetUINode(self.panel_jg, "lbl_num"):SetTextStr(self.hasNum)
	local icon_jg = wolf.UnitUIMgr:GetUINode(self.panel_jg, "icon_jg")
	UIicon.SetIcon(icon_jg, costItem.type, costItem.pic)
	local template = "new_zhanli"
	if self.hasNum < self.officialDef.eachCost then
		template = "new_liansha"
	end
	local str = Utils.GenerateOtherHtmlStr(string.format(Utils.GetString("hero_upgrade_official_use_num"), self.officialDef.eachCost), 
											{temp = "new_zhanli", size = 22},
											{temp = template, size = 22},
											{temp = "new_zhanli", size = 22})
	self.lbl_use:SetTextStr(str)
	self.rich_rate:SetTextStr(self.officialDef.upLvTips)
end

function TabHeroOfficial:UpdateAttr()
	local isTop = HeroMgr.heroOfficialCtrl:IsTopLevel(self.hero_vid)
    local canUp = HeroMgr.heroOfficialCtrl:CanUpOfficial(self.hero_vid)
	local curr_attr = Utils.ReverseTable(clone(HeroMgr.heroOfficialCtrl:GetCurrAttrs(self.hero_vid)))
	local next_attr = Utils.ReverseTable(clone(HeroMgr.heroOfficialCtrl:GetNextAttrs(self.hero_vid)))
	if isTop then
		local lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_top, "lbl_lv")
		self:SetAttrUI(curr_attr, self.panel_top, false)
		lbl_lv:SetTextStr(HeroMgr.heroOfficialCtrl:GetCurrOfficialName(self.hero_vid))
		lbl_lv:SetTextTemplate(HeroMgr.heroOfficialCtrl:GetCurrColorOfficial(self.hero_vid))
        --
        self.panel_chain_limit:Hide()
	else
		local lbl_lv1 = wolf.UnitUIMgr:GetUINode(self.panel_curr, "lbl_lv")
		self:SetAttrUI(curr_attr, self.panel_curr, false)
		lbl_lv1:SetTextStr(HeroMgr.heroOfficialCtrl:GetCurrOfficialName(self.hero_vid))
		lbl_lv1:SetTextTemplate(HeroMgr.heroOfficialCtrl:GetCurrColorOfficial(self.hero_vid))

		local lbl_lv2 = wolf.UnitUIMgr:GetUINode(self.panel_next, "lbl_lv")
		self:SetAttrUI(next_attr, self.panel_next, true)
		lbl_lv2:SetTextStr(HeroMgr.heroOfficialCtrl:GetNextOfficialName(self.hero_vid))
		lbl_lv2:SetTextTemplate(HeroMgr.heroOfficialCtrl:GetNextColorOfficial(self.hero_vid))
        --
        self.panel_chain_limit:SetVisible(not canUp)
	end
end

function TabHeroOfficial:SetAttrUI(attrs, node, show_arrow)
	local lbl_lv 	= wolf.UnitUIMgr:GetUINode(node, "lbl_lv")
	local img_bg 	= wolf.UnitUIMgr:GetUINode(node, "bg")
	local attr_node = wolf.UnitUIMgr:GetUINode(node, "attrs")
	attr_node:ClearChild()
	local _tNode = self:CreateAttrTemplates(attrs, show_arrow)
	--
	local offX = (attr_node:GetSize().x-_tNode[1]:GetSize().x)/2
	local offY = 0
	local disY = 0
	local height = _tNode[1]:GetSize().y
	local total_h = height*#_tNode + disY*(#_tNode-1) + offY
	for i, obj in ipairs(_tNode) do
		obj:SetLocalPos(cc.p(offX, (i-1)*(height+disY)+offY))
		attr_node:AddChild(obj)
	end
	local pre_h = attr_node:GetSize().y
	UIHelper.SetUISize(attr_node, nil, total_h)
	local add_h = total_h - pre_h
	--
	lbl_lv:SetLocalPos(cc.p(lbl_lv:GetLocalPos().x, lbl_lv:GetLocalPos().y+add_h))
	UIHelper.SetUISize(img_bg, nil, img_bg:GetSize().y+add_h)
	UIHelper.SetUISize(node, nil, node:GetSize().y+add_h)
	node:SetLocalPos(cc.p(node:GetLocalPos().x, node:GetLocalPos().y-add_h))
end

function TabHeroOfficial:CreateAttrTemplates(attrs, show_arrow)
	local _tNode = {}
	for _, attr in ipairs(attrs) do
		local node = wolf.UnitUIMgr:CreateUITemplate("panel_official_attr")
		local lbl_attr = wolf.UnitUIMgr:GetUINode(node, "lbl_attr")
		local panel_arrow = wolf.UnitUIMgr:GetUINode(node, "panel_arrow")
		panel_arrow:SetVisible(show_arrow)
		lbl_attr:SetTextStr(attr:GetNameString() .. attr:GetValueString())
		table.insert(_tNode, node)
	end
	return _tNode
end

function TabHeroOfficial:UpdateCostItem()
	local costItem = self.officialDef.costs
    local btn_top = UIicon.GetNodeUserInBtnTop(self.icon_jg, true)
    local plusNode = wolf.UnitUIMgr:CreateUITemplate("panel_btn_plus", true)
    btn_top:AddChild(plusNode)
        
    local function StartUse()
        self:StartUseMaterial(costItem, self.icon_jg)
    end
    local function AddPressListener()
        self:AddTouchEventListen(self.icon_jg, costItem, StartUse, "press")
    end
    self:AddTouchEventListen(self.icon_jg, costItem, AddPressListener, "click")
    AddPressListener()
end

function TabHeroOfficial:AddTouchEventListen(item, costItem, callback, event_type)
    UIicon.GetNodeUserInBtnTop(item, false):SetVisible(self.hasNum <= 0)
    costItem.num = self.hasNum
    if "click" == event_type then
        UIicon.SetItem(item, UIicon.HeroOfficialItem(costItem), callback, 1, 1, 1)
    elseif "hold" == event_type then
        UIicon.SetItem(item, UIicon.HeroOfficialItem(costItem), 1, callback, 1, 1)
    elseif "press" == event_type then
        UIicon.SetItem(item, UIicon.HeroOfficialItem(costItem), 1, 1, callback, 1)
    elseif "release" == event_type then
        UIicon.SetItem(item, UIicon.HeroOfficialItem(costItem), 1, 1, 1, callback)
    end
end

function TabHeroOfficial:StartUseMaterial(costItem, item)
    if self.hasNum <= 0 then
        self:AddTouchEventListen(item, costItem, nil, "press")
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.BagItemInfo(costItem)))
    else    
        local function DoUse(start_timer)
        	if start_timer then
	        	if not self.consume_timer then
		        	self:AddTouchEventListen(item, costItem, nil, "hold")
		        	self:ShowLx(false)
		        	self.consume_timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
		    			self:DoUseMaterial(costItem, item)
		        	end, 0.03, false)
		        end
		    end
		    self:DoUseMaterial(costItem, item)
		    if not self.consume_timer then
		    	self:ShowLx(true)
		    end
        end
        local function EndUse()
            self:EndUseMaterial(costItem, item)
        end
        DoUse(false)
        self:AddTouchEventListen(item, costItem, function() DoUse(true) end, "hold")
        self:AddTouchEventListen(item, costItem, EndUse, "release")
    end
end

function TabHeroOfficial:ShowLx(once)
    local canUp = HeroMgr.heroOfficialCtrl:CanUpOfficial(self.hero_vid)
	if not HeroMgr.heroOfficialCtrl:IsTopLevel(self.hero_vid) and self.hasNum >= self.officialDef.eachCost and canUp then
		UIMeteor.Show(self.ui, cc.p(342, 23), 100, 200, 0.3, 0.8, 0.8, 1, "trail036", 10, once)
	end
end

function TabHeroOfficial:DoUseMaterial(costItem, item)
    if self.hasNum > 0 and self.netDataBack then
        if HeroMgr.heroOfficialCtrl:IsTopLevel(self.hero_vid) then
            MessageInfo.ShowMsgError("equip_refine_top_lv")
            self:EndUseMaterial(costItem, item)
        else
            local canUp = HeroMgr.heroOfficialCtrl:CanUpOfficial(self.hero_vid)
            if canUp then
    	        local use_num = self.officialDef.eachCost
    	        if self.hasNum < use_num then
    	        	if self.consume_timer then
    	        		MessageInfo.ShowMsgError("hero_official_resource_shortage")
    	        	else
                		PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.BagItemInfo(costItem)))
                	end
                	self:EndUseMaterial(costItem, item)
    	        else
            		self.netDataBack = false
    		        self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    	        	HeroMgr.UpgradeOfficial(self.hero_vid, function(hero_vid, isUp)
    	        		self:UpdateUI(hero_vid)
    	        		if isUp then
    	        			self:EndUseMaterial(costItem, item)
            				TipsMgr.SetTipsShowStatus(false)
    	        			HeroMgr.heroTopCtrl:ShowHeroOfficialView(hero_vid)
    	        		end
    	        	end)
    	        end
            else
                MessageInfo.ShowMsgError("equipment_chain_top_tips")
            end
        end
    elseif self.hasNum <= 0 then
    	self:EndUseMaterial(costItem, item)
    end  
end

function TabHeroOfficial:EndUseMaterial(costItem, item)
    self:AddTouchEventListen(item, costItem, nil, "press")
    self:AddTouchEventListen(item, costItem, nil, "hold")
    self:AddTouchEventListen(item, costItem, nil, "release")
    --
    if self.consume_timer then
		UIMeteor.SetOnceFlag(true)
        wolf.TimerMgr:GetInstance():RemoveTimer(self.consume_timer)
        self.consume_timer = nil
    end
end

function TabHeroOfficial:ShowChainPromote(lv)
    if not self.active then return end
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

function TabHeroOfficial:_RecvArmyChain(pushData)
    local chainInfo = pushData.data
    local current = chainInfo.achieve[1]
    local chainType = current.type
    if chainType == ChainMgr.chainTypes.OFFICIAL_LEVEL then
        local _t_tips = {
            title = "hero_armys_chain_official_achive",
            sub_title = Utils.GenerateHtmlStr({"hero_armys_chain", "new_common", 30}, {current.lv, "new_ts2", 30}),
            fightPower = chainInfo.fightPower,
            fp_add = chainInfo.fightPower - self.pre_fp,
            attrs = current.attr,
            TipsType = 2,
            sp_disapear = function() return self.active end,
            sp_target_pos = cc.p(1260, 700),
            callback = function()
                self:ShowChainPromote(current.lv)
                self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            end
        }
        TipsMgr.AddTips(_t_tips)
    end
    --
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
end

function TabHeroOfficial:DoFpTips()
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
            fp_pos  = "fp_mid_pt",
            callback = function()
			    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
            end
        }
        TipsMgr.AddTips(_t_tips)
    end
end

return TabHeroOfficial