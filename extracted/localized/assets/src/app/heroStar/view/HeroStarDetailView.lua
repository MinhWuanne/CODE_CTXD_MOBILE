local HeroStarDetailView = class("HeroStarDetailView")

function HeroStarDetailView:ctor(ui)
	self.ui = HeroStarMgr.ui_detail--ui
	--
	self.requestID = nil
	self.requestCompID = nil
	self.section = nil
	self.lv = nil
	self.maxCnt = nil
    self.itemId = nil
	self.fp_listener = nil
	self.curSelect = nil
    self.firstShow = true
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
	self.linerList = {}
	self.compList = {}
	--
	self.barList = {}
    self.iconList = {}
	--
	self.panel_comps = wolf.UnitUIMgr:GetUINode(self.ui, "panel_comps")
	self.panel_result= wolf.UnitUIMgr:GetUINode(self.ui, "panel_result")
	self.panel_lines = wolf.UnitUIMgr:GetUINode(self.panel_comps, "panel_lines")
	self.panel_heros = wolf.UnitUIMgr:GetUINode(self.panel_comps, "panel_heros")
	self.btn_left    = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.btn_right   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
	self.box 	     = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.page        = wolf.UnitUIMgr:GetUINode(self.ui, "page")
    self.btn_close   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_close")
    self.panel_open  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_open")
    --
    self.panel_open:Hide()
    self.panel_heros:ClearChild()
	--
	self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self.iconList[self.curSelect]:SetBtnVisible(false, true)
        self.curSelect = nil
		self.box:Hide()
        self.page:Show()
        self.btn_close:Hide()
        --
        HeroStarMgr.RequestActiveAttrComp(self.section, self.lv, function(_tActive, _tUnActive)
            self:SetAttrPage(_tActive, _tUnActive)
        end)
	end)
    self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:SwitchSection("LEFT")
    end)
	self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if self.linerList.activiteCnt >= self.linerList.nextLvCount then
			self:SwitchSection("RIGHT")
        else
            MessageInfo.ShowMsgError(string.format(Utils.GetString("zhanxingtai_astrology_error_3"), self.linerList.nextLvCount))
		end
	end)
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxItem(evt)
	end)
end

function HeroStarDetailView:Start(section, lv, cnt, callback)
	self.section = section
	self.lv = lv
	self.maxCnt = cnt
	self.callback = callback
	--
	self:RequestHeroStarLiner(section, lv, cnt)
	--
	self.modal, self.btn = Utils.AddModal(self.ui, 0)
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
    --
    UITitle.SetTitle("HeroStarDetailView", "jiangxinglu.layout", 0, "title_heroStarRecord")
end

function HeroStarDetailView:Over()
    self.box:SetItemNum(0)
	self.ui:Hide()
    self:ReturnIcons()
	DoEvent.RemoveEvent(Evt.Evt_HeroStar_Detail, self.requestID)
	DoEvent.RemoveEvent(Evt.Evt_HeroStar_Composite, self.requestCompID)
	self.barList = {}
    self.curSelect = nil
    -- if HeroStarMgr.heroStarView then
    --     HeroStarMgr.heroStarView:RequestData(function()
    --     end)
    -- end
	--
	if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
	--
	Utils.RemoveModal(self.modal, true)
	self.modal = nil
end

function HeroStarDetailView:RequestHeroStarLiner(section, lv)
    local function RefreshUI(list)
    	if not list then
            print("--- server error ---")
        else
        	self.lv = lv
        	self.linerList = list
        	self:UpdateUI()
		    self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_HeroStar_Detail, RefreshUI, {section, lv})
end

function HeroStarDetailView:RequestComposite(section, lv, itemId)
    local function RefreshUI(list)
    	if not list then
            print("--- server error ---")
        else
        	self.compList = list
            self.itemId = itemId
        	self.box:SetItemNum(#self.compList)
            --
            self.box:Show()
            self.page:Hide()
            self.btn_close:Show()
        end
    end
    self.requestCompID = DoEvent.RequestEvent(Evt.Evt_HeroStar_Composite, RefreshUI, {section, lv, itemId})
end

function HeroStarDetailView:UpdateUI()
	self.btn_left:SetUIState(self.lv>1)
	self.btn_right:SetUIState(self.lv<self.maxCnt)
	--
    -- if self.curSelect == nil then
        HeroStarMgr.ActiveAttrInfo = nil
        HeroStarMgr.RequestActiveAttrComp(self.section, self.lv, function(_tActive, _tUnActive)
            self:SetAttrPage(_tActive, _tUnActive)
        end)
    -- end
    self.btn_close:Hide()
    self.box:Hide()
    self.page:Show()
    --
	self:UpdateResult()
	self:UpdateHeros()
	self:UpdateAllLines()
	self:SetNextLvLock(true)
end

function HeroStarDetailView:ReturnIcons()
    for _, icon in pairs(self.iconList) do
        HeroStarMgr.heroStarIconCtrl:ReturnIcon(icon:GetIconType(), icon)        
    end
    self.iconList = {}
    --
    for _, line in pairs(self.barList) do
        HeroStarMgr.heroStarLineCtrl:ReturnLine(line) 
    end
    self.barList = {}
end

function HeroStarDetailView:UpdateHeros()
    --
    self:ReturnIcons()
    self.configInfo = HeroStarConfig.GetConfig(self.section, self.lv)
    for i, info in ipairs(self.linerList.positionInfo) do
        self:UpdateOneHero(i)
    end
end

function HeroStarDetailView:UpdateOneHero(idx)
    local info = self.configInfo[idx]
    local iconType = info.iconType
    local pos = info.pos
    local line = info.line
    --
    local data = self.linerList.positionInfo[idx]
    if not self.iconList[idx] then
        local iconObj = HeroStarMgr.heroStarIconCtrl:BorrowIcon(info.iconType)
        self.iconList[idx] = iconObj
    end
    local iconObj = self.iconList[idx]
    --
    local function SelectItem()
        if self.curSelect == idx then return end
        if self.curSelect then
            self.iconList[self.curSelect]:SetSelectVisible(false)
            self.iconList[self.curSelect]:SetBtnVisible(false)
        end
        if data.isActivate then
            iconObj:SetSelectVisible(true)
        else
            iconObj:SetSelectVisible(false)
            iconObj:SetBtnVisible(true)
        end
        --
        self.curSelect = idx
        --
        self:RequestComposite(self.section, self.lv, data.itemId)
    end
    --
    iconObj:SetItem(data, SelectItem, function()
        self:ActiveHeroStar(idx, self.section, self.lv, data)
    end)
    iconObj:SetParent(self.panel_heros)
    iconObj:SetPos(info.pos)
end

function HeroStarDetailView:UpdateResult()
	wolf.UnitUIMgr:GetUINode(self.panel_result, "lbl_name"):SetTextStr(self.linerList.name)
    wolf.UnitUIMgr:GetUINode(self.panel_result, "lbl_cnt"):SetTextStr(string.format(Utils.GetString("jiangxinglu_activity_result_3"), self.linerList.activiteCnt))
    for k = 1, 3 do
		local lbl_eff 	 = wolf.UnitUIMgr:GetUINode(self.panel_result, string.format("result_%d/lbl_eff", k))
		local lbl_result = wolf.UnitUIMgr:GetUINode(self.panel_result, string.format("result_%d/lbl_result", k))
        local info = self.linerList.result_str[k]
        wolf.UnitUIMgr:GetUINode(self.panel_result, "result_3"):SetVisible(info~=nil)
        if info then
            lbl_eff:SetTextStr(info.rewardStr)
            if self.linerList.activiteCnt >= info.count then
                lbl_result:SetTextStr(string.format(Utils.GetString("jiangxinglu_activity_result_1"), "new_ts1", "new_ts1", info.count, "new_ts1"))
                lbl_eff:SetTextTemplate("new_ts1")
            else
                lbl_result:SetTextStr(string.format(Utils.GetString("jiangxinglu_activity_result_1"), "new_touxiang_caozuo", "new_zhanli", info.count, "new_touxiang_caozuo"))
                lbl_eff:SetTextTemplate("new_touxiang_caozuo")
            end
        end
	end
end

function HeroStarDetailView:SetBtnVisible(idx, visible, immediately)
	local btn = wolf.UnitUIMgr:GetUINode(self.panel_heros, string.format("%d/btn_active", idx))
	if not immediately then
		if visible then
			btn:PlayShow()
		else
			btn:PlayHide()
		end
	else
		btn:SetVisible(visible)
	end
end

function HeroStarDetailView:SetNextLvLock(immediately)
    local img_db = wolf.UnitUIMgr:GetUINode(self.btn_right, "img_db")
    local img_lock = wolf.UnitUIMgr:GetUINode(self.btn_right, "lock")
    -- local img_open = wolf.UnitUIMgr:GetUINode(self.ui, "img_open")
    local lbl_title = wolf.UnitUIMgr:GetUINode(self.panel_open, "lbl_title")
    local bg = wolf.UnitUIMgr:GetUINode(self.panel_open, "bg")

    if immediately then
        img_lock:SetVisible(self.linerList.activiteCnt < self.linerList.nextLvCount and self.lv < self.maxCnt)
    else
        if self.linerList.activiteCnt < self.linerList.nextLvCount then
            img_lock:SetVisible(self.lv < self.maxCnt)
        else
            if self.lv < self.maxCnt then
                if self.linerList.activiteCnt == self.linerList.nextLvCount then
                    img_lock:SetVisible(true)
                    local function Callback()
                        img_lock:SetVisible(false)
                        -- UIHelper.RunImageAction(img_open)
                        local function ActionOver()
                            self.panel_open:Hide()
                        end
                        lbl_title:AddEventLua(Evt.Evt_Core_UI_Show_Over, ActionOver)
                        self.panel_open:Show()
                        lbl_title:Hide()
                        bg:Hide()
                        lbl_title:PlayShow()
                        bg:PlayShow()
                    end
                    UIHelper.RunImageDB(img_db, Callback)
                else
                    img_lock:SetVisible(false)
                end
            else
                img_lock:SetVisible(false)
            end
        end
    end
end

function HeroStarDetailView:UpdateAllLines()
    for idx, info in ipairs(self.linerList.positionInfo) do
		self:UpdateOnePtLines(idx)
	end
end

function HeroStarDetailView:UpdateOnePtLines(idx1)
	local pos1 = HeroStarConfig.GetPos(self.section, self.lv, idx1)
	local _tIdx = HeroStarConfig.GetLine(self.section, self.lv, idx1)
	for _, idx2 in ipairs(_tIdx) do
		if not self.barList[math.min(idx1, idx2).."-"..math.max(idx1, idx2)] then
			local pos2 = HeroStarConfig.GetPos(self.section, self.lv, idx2)
			local isActive = HeroStarMgr.heroStarDetailCtrl:IsCompLiner(self.section, self.lv, idx1, idx2)
			-- local line = require("src.app.technologyNew.view.TechnologyLine").new()
			-- line:SetTechBarImg("jiangxinglu_jihuo_guangzhu_bg1", "jiangxinglu_jihuo_guangzhu_bg2")
            if not self.barList[math.min(idx1, idx2).."-"..math.max(idx1, idx2)] then
                local line = HeroStarMgr.heroStarLineCtrl:BorrowLine()
                self.barList[math.min(idx1, idx2).."-"..math.max(idx1, idx2)] = line
            end
            local line = self.barList[math.min(idx1, idx2).."-"..math.max(idx1, idx2)]
			line:Start(pos1, pos2, isActive)
			self.panel_lines:AddChild(line:GetTechBarObj())
			line:GetTechBarObj():SetLocalPos(pos1)
            -- self.barList[math.min(idx1, idx2).."-"..math.max(idx1, idx2)] = line
		else
			local isActive = HeroStarMgr.heroStarDetailCtrl:IsCompLiner(self.section, self.lv, idx1, idx2)
            local bar = self.barList[math.min(idx1, idx2).."-"..math.max(idx1, idx2)]
            bar:SetBarActive(isActive)
            local pos2 = HeroStarConfig.GetPos(self.section, self.lv, idx2)
            -- bar:SetLine(pos1, pos2, isActive)
		end
	end
end

function HeroStarDetailView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.compList[index]
    --
    local panel_heros = wolf.UnitUIMgr:GetUINode(ui, "panel_heros")
    local lbl_eff 	  = wolf.UnitUIMgr:GetUINode(ui, "panel_title/lbl_eff")
    local lbl_status  = wolf.UnitUIMgr:GetUINode(ui, "panel_title/lbl_status")
    local clip		  = wolf.UnitUIMgr:GetUINode(ui, "clip")
    local img_shine   = wolf.UnitUIMgr:GetUINode(ui, "clip/img_shine")
    local img_line    = wolf.UnitUIMgr:GetUINode(ui, "img_line")
    --
    wolf.UnitUIMgr:GetUINode(ui, "panel_title/img_shine"):SetVisible(HeroStarMgr.heroStarCompCtrl:IsOwnUnActivate(self.section, self.lv, self.itemId, index))
    for i = 1, 4 do
    	local hero = wolf.UnitUIMgr:GetUINode(panel_heros, "hero_"..i)
    	local icon_hero = wolf.UnitUIMgr:GetUINode(hero, "icon")
    	local name = wolf.UnitUIMgr:GetUINode(hero, "name")
    	local info = data.info[i]
    	hero:SetVisible(info~=nil)
    	if info then
    		UIicon.SetItem(icon_hero, UIicon.JiangxingData(info))
    		icon_hero:SetUIState(info.isActivated)
    		name:SetTextStr(info.name)
    	end
    end
    lbl_status:SetTextStr("jiangxinglu_composite_status_"..data.isActivated)
    lbl_status:SetTextTemplate(data.isActivated==0 and "new_ts4" or "new_ts2")
    lbl_eff:SetTextStr(Utils.GetString("san_slg_all_army")..data.attributeDef:GetNameString()..data.attributeDef:GetValueString())
    img_shine:SetVisible(data.isActivated==1)
    --
    local line_size = 334
    UIHelper.SetUISize(img_line, line_size/3*(#data.info-1))
    UIHelper.SetUISize(clip, line_size/3*(#data.info-1))
end

function HeroStarDetailView:SetAttrPage(_tActive, _tUnActive)
    self.page:ClearPage()
    local node1 = self:SetAttrComp(_tUnActive, "jiangxinglu_composite_attr_status_0", "tanchuang_xinxi_title_bg2", false)
    self.page:AddPage(node1)
    self.page:AddPage(20)
    local node2 = self:SetAttrComp(_tActive, "jiangxinglu_composite_attr_status_1", "jiangxinglu_jihuo_title_bg", true)
    self.page:AddPage(node2)
end

function HeroStarDetailView:SetAttrComp(attrs, title, bg, isActive)
    local node = wolf.UnitUIMgr:CreateUITemplate("panel_jxl_comp_attr_item")
    local bg_title = wolf.UnitUIMgr:GetUINode(node, "bg_title")
    local lbl_title = wolf.UnitUIMgr:GetUINode(bg_title, "lbl_title")
    --
    local height = node:GetSize().y
    --
    bg_title:SetImageInfo(bg)
    lbl_title:SetTextStr(title)
    local _tNode = {}
    for i, attr in ipairs(attrs) do
        local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
        attrDef:SetData(attr)
        local html_str = Utils.GenerateHtmlStr({attrDef:GetNameString(), "new_common2", 18}, {attrDef:GetValueString(), isActive and "new_common" or "new_common2", 18})
        local richText = UIHelper.CreateRichText(html_str, 340, 32)
        richText:SetHorAligment(0)
        richText:SetLocalPos(cc.p(5, 32*(#attrs-i)+6*(#attrs-i-1)))
        node:AddChild(richText)
        height = height + richText:GetSize().y
    end
    --
    UIHelper.SetUISize(node, nil, height+10)
    bg_title:SetLocalPos(cc.p(0, height-51+10))
    for i, node in ipairs(_tNode) do
        height = height-node:GetSize().y-((i==1) and 10 or 0)
        node:SetLocalPos(cc.p(5, height))
    end
    return node
end

function HeroStarDetailView:SwitchSection(tag)
	local tmp_lv = self.lv
	if "LEFT" == tag then
		if tmp_lv > 1 then
			tmp_lv = tmp_lv - 1
            self.curSelect = nil
            PageMgr.SetViewStartArags("HeroStarDetailView", Common.Pack(self.section, tmp_lv, self.maxCnt))
		end
	elseif "RIGHT" == tag then
		if tmp_lv < self.maxCnt then
			tmp_lv = tmp_lv + 1
            self.curSelect = nil
            PageMgr.SetViewStartArags("HeroStarDetailView", Common.Pack(self.section, tmp_lv, self.maxCnt))
		end
	end
	--
	self:RequestHeroStarLiner(self.section, tmp_lv)
end

function HeroStarDetailView:ActiveHeroStar(idx, sectionId, lv, info)
    if info.hasItem.num < HeroStarMgr.CONST_COST then
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.RecycleJiangxingData(info.hasItem)))
    else
    	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
        local itemId = info.itemId
    	HeroStarMgr.ActiveStar(sectionId, lv, itemId, function()
            HeroStarMgr.ActiveAttrInfo = nil
            --
    		self.compList = HeroStarMgr.heroStarCompCtrl:GetCompList(sectionId, lv, itemId)
            self.rewardStr = HeroStarMgr.heroStarCompCtrl:GetAllCompRewards(sectionId, lv, itemId)
    		self:UpdateOnePtLines(idx)
    		self:UpdateOneHero(idx)
    		self:SetNextLvLock(false)
            self:UpdateResult()
    		self.box:RefreshItem()
    	end)
    end
end

function HeroStarDetailView:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local _, tAttr = UIHelper.MergeAttribute(self.rewardStr)
    self.rewardStr = ""
    if cur_fp - self.pre_fp > 0 then
	    local _t_tips = {
	        title = "jiangxinglu_hero_activate",
	        sub_title = "",
	        fightPower = cur_fp,
	        fp_add = cur_fp-self.pre_fp,
	        onlyfp = false,
	        attrs = tAttr,
            attr_pos = "attr_mid_pt",
	        fp_pos  = "fp_mid_pt",
	        TipsType = 1,
            prefix_attr = "san_slg_all_army",
	    }
	    TipsMgr.AddTips(_t_tips)
	    --
	    self.pre_fp = cur_fp
	end
end

return HeroStarDetailView