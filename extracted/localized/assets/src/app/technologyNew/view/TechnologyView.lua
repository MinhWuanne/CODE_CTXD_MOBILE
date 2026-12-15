local TechnologyView = class("TechnologyView")

function TechnologyView:ctor(layout_root)
	self.layout = layout_root

	self.firshow	= true
	self.curIndex   = 1
	self.curTechId  = -1
	self.firstIndex = 0
	self._tAction 	= {}
	self._tOriginPos = {}
	self.goAction	= false -- 前半部分动画
	self.backAction = false -- 后半部分动画
	self.techs_list = {} -- 科技列表
	self.techs_icon = {} -- 科技列表
	self.techs_bar  = {} -- 科技线条

	self.techId = nil
	self.fp_listener = nil

	self.pre_fp = 0

	self.techNetID = nil

	self.ui 		 	= wolf.UnitUIMgr:GetUINode(self.layout, "layout_info/root")
	self.btn_obtain 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_tech_pt/btn_obtain")
	self.btn_reset 		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_tech_pt/btn_reset")
	self.lbl_tech_pt 	= wolf.UnitUIMgr:GetUINode(self.btn_obtain, "num")
	self.panel_info  	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
	self.panel_gears 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_gears")
	self.panel_liners 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_liners")
	self.panel_bg		= wolf.UnitUIMgr:GetUINode(self.ui, "panel_bg")
	self.panel_turn  	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_turn")

	self.panel_techs	= wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_techs")
	self.panel_bars		= wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_bars")
	self.tech_name		= wolf.UnitUIMgr:GetUINode(self.panel_info, "lbl_name")
	self.img_bg			= wolf.UnitUIMgr:GetUINode(self.panel_info, "img_bg")

    --test begin
        --self.panel_info:SetVisible(false)
    --test end  

	self.rotary_card 	= wolf.UnitUIMgr:GetUINode(self.panel_turn, "rotary")
	self.img_taiji 		= wolf.UnitUIMgr:GetUINode(self.panel_turn, "img_taiji")
	self.img_luopan		= wolf.UnitUIMgr:GetUINode(self.panel_turn, "img_luopan")

	self.rotary_card:Hide()
	self.ui:Hide()

	-- action obj
	self.img_liner_d1 = wolf.UnitUIMgr:GetUINode(self.panel_liners, "img_liner_d1")
	self.img_liner_d2 = wolf.UnitUIMgr:GetUINode(self.panel_liners, "img_liner_d2")
	self.img_liner_u1 = wolf.UnitUIMgr:GetUINode(self.panel_liners, "img_liner_u1")
	self.img_liner_u2 = wolf.UnitUIMgr:GetUINode(self.panel_liners, "img_liner_u2")
	self.img_gear_u = wolf.UnitUIMgr:GetUINode(self.panel_gears, "img_gear_u")
	self.img_gear_d = wolf.UnitUIMgr:GetUINode(self.panel_gears, "img_gear_d")
	self.img_gear_r = wolf.UnitUIMgr:GetUINode(self.panel_gears, "img_gear_r")
	self.img_liner_r1 = wolf.UnitUIMgr:GetUINode(self.panel_liners, "panel_liner_r/img_liner_r1")
	self.img_liner_r2 = wolf.UnitUIMgr:GetUINode(self.panel_liners, "panel_liner_r/img_liner_r2")
	self._tOriginPos[1] = self.panel_info:GetLocalPos()
	self._tOriginPos[2] = self.img_liner_d1:GetLocalPos()
	self._tOriginPos[3] = self.img_liner_d2:GetLocalPos()
	self._tOriginPos[4] = self.img_liner_u1:GetLocalPos()
	self._tOriginPos[5] = self.img_liner_u2:GetLocalPos()
	self._tOriginPos[6] = self.img_gear_u:GetLocalPos()
	self._tOriginPos[7] = self.img_gear_d:GetLocalPos()
	self._tOriginPos[8] = self.img_gear_r:GetLocalPos()
	self._tOriginPos[9] = self.img_liner_r1:GetLocalPos()
	self._tOriginPos[10] = self.img_liner_r2:GetLocalPos()
	self._tOriginPos[11] = self.panel_bg:GetLocalPos()

    self.rotary_card:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_C, function(evt) self:RotaryCardC(evt) end)
    self.rotary_card:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_NC, function(evt) self:RotaryCardNC(evt) end)
    self.rotary_card:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Active, function(evt) self:RotaryCardActive(evt) end)

    self.rotary_card:LockScroll()
    self.btn_obtain:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
    end)
    self.btn_reset:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
    	TechnologyMgr.TechnologyTopCtrl:ShowResetTechView(self.curIndex)
    end)

    self.funid_tech_listener = ValueModify.AddEventListen(ValueModify.type.tech, function()
    	self:SetTechPoint(ValueModify.GetValue(ValueModify.type.tech))
    end)
end

function TechnologyView:Start(tech_id)
	self.techId = tech_id
    local function RefreshUI(tech_cnt)
        if nil == tech_cnt then
            print("--- server error ---")
            tech_cnt = 0
        end
	    self:SetTechPoint(ValueModify.GetValue(ValueModify.type.tech))
	    if self.techId then
	    	self.firstIndex = TechnologyMgr.TechnologyDataCtrl:GetTechIndex(self.techId)
		end
		if self.firstIndex == 0 then
		    self.firstIndex = TechnologyMgr.TechnologyDataCtrl:GetTechActiveCnt()
		    -- self.firstIndex = active_cnt - 1
		end
	    self.rotary_card:SetLogicNum(tech_cnt)
	    self.rotary_card:SetActiveItemIndex(self.firstIndex, true)
	    self.layout:Show()
	    GuideMgr.CheckShow()

	    self:ConfigGearTurn(self.img_taiji, 28, false)
	    self:ConfigGearTurn(self.img_luopan, 29, true)

	    self.ui:Show()
	    self.rotary_card:Show()
    end
    self.techNetID = DoEvent.RequestEvent(Evt.Evt_Technology_List, RefreshUI)
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
end

function TechnologyView:Over()	
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
    if self.funid_tech_listener then
        ValueModify.RemoveEventListen(ValueModify.type.tech, self.funid_tech_listener)
        self.funid_tech_listener = nil
    end
    --
	self:RemoveAllActions()
	DoEvent.RemoveEvent(Evt.Evt_Technology_List, self.techNetID)
end

-- 设置技能点数
function TechnologyView:SetTechPoint(num)
	self.lbl_tech_pt:SetTextStr(num or 0)
end

-- 暂停播放齿轮动画
function TechnologyView:StopGearAction()
	for i = 0, self.panel_gears:GetChildNum()-1 do
		self.panel_gears:GetChildAt(i):BreakPlay()
	end
end

-- 播放齿轮动画
function TechnologyView:PlayGearAction()
	for i = 0, self.panel_gears:GetChildNum()-1 do
		self.panel_gears:GetChildAt(i):PlayUser(UIAct.user_0)
	end
end

function TechnologyView:ClickTech(techId, index)
	local status = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(techId, index)
	local child_info = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoByIdx(techId, index)
	--
	self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
	if child_info.type ~= TechnologyMgr.TechType.Chest then
		if TechnologyMgr.TechType.SmallTech == child_info.type then
			TechnologyMgr.TechnologyTopCtrl:ShowUpgradeTechView(child_info.type, techId, child_info.techId, status)
		else
			TechnologyMgr.TechnologyTopCtrl:ShowActiveTechView(techId, child_info.techId, status)
		end
	else
		TechnologyMgr.ShowChestReward(techId, child_info, callback)
	end
end

-- 更新科技的某个子节点
function TechnologyView:UpdateTechChildByIndex(techId, idx)
	if self.techs_bar[idx] then
		self.techs_bar[idx]:SetPercent(function()
			self.techs_icon[idx]:SetTechActivity()
			-- self:SetTechPoint(TechnologyMgr.TechnologyDataCtrl:GetTechPoint())
		end)
	else
		self.techs_icon[idx]:SetTechActivity()
	end
	-- local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus_2(techId, idx+1)
	local nextTech = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoByIdx(techId, idx+1)
	local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(techId, idx+1)
	if isActive == TechnologyMgr.TechbtnStatus.Study and self.techs_icon[idx+1] then
		if nextTech.type == TechnologyMgr.TechType.SmallTech then
			if nextTech.lv <= 0 then
				self.techs_icon[idx+1]:SetTechIconTint()
			end
		else
			self.techs_icon[idx+1]:SetTechIconTint()
		end
	end
	-- 为宝箱时继续检查下一个科技点
	if nextTech and nextTech.type == TechnologyMgr.TechType.Chest then
		local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(techId, idx+2)
		local tech_info = TechnologyMgr.TechnologyDataCtrl:GetTechChildInfoByIdx(techId, idx+2)
		if isActive == TechnologyMgr.TechbtnStatus.Study and self.techs_icon[idx+2] and tech_info.lv < 1 then
			self.techs_icon[idx+2]:SetTechIconTint()
		end
	end
end

-- 更新每个科技中的每个科技
function TechnologyView:UpdateTechsItems(index)
	local tech_info = TechnologyMgr.TechnologyDataCtrl:GetTechInfoByIndex(index)
    print( "TechnologyView:UpdateTechsItems(index)" )
    --print( index )
    --print( tech_info )


	if not tech_info then return end
	local childs_list = tech_info.child
	-- if #self.techs_icon ~= 14 then
		self.panel_techs:ClearChild()
		self.techs_icon = {}
		for i = 1, 14 do
			local child_info = childs_list[i]
			if not child_info then return end
			local icon_tech = require("src.app.technologyNew.view.TechnologyIcon").new()    --右边  每一个科技ICON
            
			-- local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus_2(tech_info.techId, i)
			local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(tech_info.techId, i)
			icon_tech:Start(child_info.type)
            --print("==============================================")
            --print( isActive )
            local pos = TechnologyConfig.GetTechPos(index)[i]
            icon_tech:GetTechIconObj():SetLocalPos(TechnologyConfig.GetTechPos(index)[i])
			icon_tech:SetItem(tech_info.techId, child_info.techId, function()
				self:ClickTech(tech_info.techId, i)
			end ,  pos)
			self.panel_techs:AddChild(icon_tech:GetTechIconObj())
            --print( "444444444444444444444444444444444444444" )
            --print( TechnologyConfig.GetTechPos(index)[i] )
			
			table.insert(self.techs_icon, icon_tech)
		end
	-- else
	-- 	for i = 1, #self.techs_icon do
	-- 		local child_info = childs_list[i]
	-- 		if not child_info then return end
	-- 		-- local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus_2(tech_info.techId, i)
	-- 		local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(tech_info.techId, i)
	-- 		self.techs_icon[i]:SetItem(tech_info.techId, child_info.techId, function()
	-- 			self:ClickTech(tech_info.techId, i)
	-- 		end)
	-- 		self.techs_icon[i]:GetTechIconObj():SetLocalPos(TechnologyConfig.GetTechPos(index)[i])
	-- 	end
	-- end
end

-- 更新每个科技中的每个进度条
function TechnologyView:UpdateTechsBars(index)
	local tech_info = TechnologyMgr.TechnologyDataCtrl:GetTechInfoByIndex(index)
    --print( "TechnologyView:UpdateTechsBars(index)" )
    --print( index )
    --print( tech_info )


	if not tech_info then return end
	local childs_list = tech_info.child
	if #self.techs_bar ~= #self.techs_icon-1 then
		self.panel_bars:ClearChild()
		for i = 1, #self.techs_icon-1 do
			local child_info = childs_list[i+1]
			local pos1 = TechnologyConfig.GetTechPos(index)[i]
			local pos2 = TechnologyConfig.GetTechPos(index)[i+1]
			if pos1 and pos2 then
				-- isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus_2(tech_info.techId, i)
				local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(tech_info.techId, i+1)
				local tech_bar = require("src.app.technologyNew.view.TechnologyLine").new()
				tech_bar:Start(pos1, pos2, isActive)
				self.panel_bars:AddChild(tech_bar:GetTechBarObj())
				tech_bar:GetTechBarObj():SetLocalPos(TechnologyConfig.GetTechPos(index)[i])
				table.insert(self.techs_bar, tech_bar)
			end
		end
	else
		for i = 1, #self.techs_bar do
			local child_info = childs_list[i+1]
			local pos1 = TechnologyConfig.GetTechPos(index)[i]
			local pos2 = TechnologyConfig.GetTechPos(index)[i+1]
			if pos1 and pos2 then
				-- isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus_2(tech_info.techId, i)
				local isActive = TechnologyMgr.TechnologyDataCtrl:GetTechChildStatus(tech_info.techId, i+1)
				self.techs_bar[i]:SetLine(pos1, pos2, isActive)
				self.techs_bar[i]:GetTechBarObj():SetLocalPos(TechnologyConfig.GetTechPos(index)[i])
			end
		end
	end
end

function TechnologyView:GetTechIconByIdx(idx)
	if not self.techs_icon or not self.techs_icon[idx] then return nil end
	return self.techs_icon[idx]:GetTechIconBtnObj()
end

function TechnologyView:RotaryCardC(event)
    local item = event:GetData_object()
    local index = item:GetIndex()

    self:UpdateTechIcon(item:GetUIControl(), index+1)
end

function TechnologyView:RotaryCardNC(event)
    local item = event:GetData_object()
    local index = item:GetIndex()

    self:UpdateTechIcon(item:GetUIControl(), index+1)
end

function TechnologyView:RotaryCardActive(event)
    local index = event:GetData_object():GetIndex()
    local item = event:GetData_object():GetUIControl()
    if self.firshow and self.firstIndex == 0 then
    	self:UpdateTechInfo(index+1)
		self.firshow = false
		self.curIndex = index + 1
	elseif self.firstIndex ~= 0 then
    	self:UpdateTechInfo(index+1)
		self.firshow = false
		self.curIndex = index + 1
		if self.firstIndex == index then
			self.firstIndex = 0	
		end
	else
		self:SwitchTechAnim(index+1)
		self.curIndex = index + 1
	end
	-- self.img_bg:SetImage("Data/Art/UI_new/bg_tmp/" .. TechnologyConfig.GetTechMap(index+1) .. ".png")
	self.img_bg:SetImageInfo(TechnologyConfig.GetTechMap(index+1))
end

function TechnologyView:UpdateTechIcon(icon_tech, index)
	local btn = wolf.UnitUIMgr:GetUINode(icon_tech, "btn")
	local panel_icon = wolf.UnitUIMgr:GetUINode(icon_tech, "panel_icon")
	panel_icon:SetUIState(TechnologyMgr.TechnologyDataCtrl:IsTechOpen(index))
	wolf.UnitUIMgr:GetUINode(panel_icon, "icon_tech"):SetImageInfo(TechnologyConfig.GetTechIcon(index))
	icon_tech:SetUIState(index <= TechnologyMgr.techCnt)
    local function ClickHeroIcon()
    	-- 暂时只有3条数据
    	if index > TechnologyMgr.techCnt then
    		MessageInfo.ShowMsgError("item_access_no_open")
    		return
    	end
        self.rotary_card:SetActiveItemIndex(index-1)
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClickHeroIcon)
end

-- 更新科技详情面板
function TechnologyView:UpdateTechInfo(index)
	self:UpdateTechsItems(index)
	self:UpdateTechsBars(index)
    local techDef = TechnologyMgr.TechnologyDataCtrl:GetTechInfoByIndex(index)
    if not techDef then return end
    --print( "-------------------------------" )
    --print( techDef.name )
	self.tech_name:SetTextStr(techDef.name)
end

function TechnologyView:SwitchTechAnim(index)
	if self.curIndex == index then return end
	if self.goAction then return end
	self:RemoveAllActions()
	self:PlayGearAction()
	local function Callback1()
		self.goAction = false
		self.backAction = true
		self:StopGearAction()
		self:UpdateTechInfo(self.curIndex)
		--
		self:PlayGearAction()
	end

	local function Callback2()
		self:PlayGearAction()
		self._tAction = {}
		self.backAction = false
	end

	self.goAction = true

	local delay = 1
	self.originDelay = delay
	if self.backAction then
		delay = (1040 - self.panel_info:GetLocalPos().x)/1040*1
	end

	self._tAction[1] = self:ConfigEaseMoveAtion(self.panel_info, delay, self._tOriginPos[1], 1040, {})
	self._tAction[2] = self:ConfigEaseMoveAtion(self.img_liner_d1, delay, self._tOriginPos[2], 1040, {})
	self._tAction[3] = self:ConfigEaseMoveAtion(self.img_liner_d2, delay, self._tOriginPos[3], 1040, {})
	self._tAction[4] = self:ConfigEaseMoveAtion(self.img_liner_u1, delay, self._tOriginPos[4], 1040, {})
	self._tAction[5] = self:ConfigEaseMoveAtion(self.img_liner_u2, delay, self._tOriginPos[5], 1040, {})

	self._tAction[6] = self:ConfigGearRaMAction(self.img_gear_u, delay, self._tOriginPos[6], 1040)
	self._tAction[7] = self:ConfigGearRaMAction(self.img_gear_d, delay, self._tOriginPos[7], 1040)

	self._tAction[8] = self:ConfigGearAction(self.img_gear_r, delay)

	self._tAction[9] = self:ConfigMoveAtion(self.img_liner_r1, delay, self._tOriginPos[9], 560)
	self._tAction[10] = self:ConfigMoveAtion(self.img_liner_r2, delay, self._tOriginPos[10], -560)

	self._tAction[11] = self:ConfigEaseMoveAtion(self.panel_bg, delay, self._tOriginPos[11], 1040, {Callback1, Callback2})
end

-- 位移（加回弹）
function TechnologyView:ConfigEaseMoveAtion(node, delay, pos, addval, _tCallfunc)
    local move1 = wolf.DoMoveTo:Create(delay, cc.p(pos.x+addval, pos.y))
    local ease1 = wolf.DoEaseBackOut:Create(move1)
    local callback1 = wolf.DoCallFunc:Create(function() if _tCallfunc[1] then _tCallfunc[1]() end end)
    local move2 = wolf.DoMoveTo:Create(self.originDelay, pos)
    local ease2 = wolf.DoEaseBackOut:Create(move2)
    local callback2 = wolf.DoCallFunc:Create(function() if _tCallfunc[2] then _tCallfunc[2]() end end)
    local sq = wolf.DoSequence:Create(ease1, callback1, ease2, callback2)
    local action = node:RunAction(sq)
    return action
end

-- 位移
function TechnologyView:ConfigMoveAtion(node, delay, pos, addval)
    local move1 = wolf.DoMoveTo:Create(delay, cc.p(pos.x+addval, pos.y))
    local move2 = wolf.DoMoveTo:Create(self.originDelay, pos)
    local sq = wolf.DoSequence:Create(move1, move2)
    local action = node:RunAction(sq)
    return action
end

-- 齿轮旋转(只旋转)
function TechnologyView:ConfigGearTurn(node, delay, isAnti)
	local anti = isAnti and -1 or 1
    local rotate = wolf.DoRotateBy:Create(delay, 360*anti)
    local rf = wolf.DoRepeatForever:Create(rotate)
    local action = node:RunAction(rf)
    return action
end

-- 齿轮旋转
function TechnologyView:ConfigGearAction(node, delay)
    local rotate1 = wolf.DoRotateBy:Create(delay, 360)
    local rotate2 = wolf.DoRotateBy:Create(self.originDelay, -360)
    local sq = wolf.DoSequence:Create(rotate1, rotate2)
    local action = node:RunAction(sq)
    return action
end

-- 齿轮旋转加位移
function TechnologyView:ConfigGearRaMAction(node, delay, pos, addval)
    local rotate1 = wolf.DoRotateBy:Create(delay, 360)
    local move1 = wolf.DoMoveTo:Create(delay, cc.p(pos.x+addval, pos.y))
    local ease1 = wolf.DoEaseBackOut:Create(move1)
    local sp1 = wolf.DoSpawn:Create(rotate1, ease1)
    local rotate2 = wolf.DoRotateBy:Create(self.originDelay, -360)
    local move2 = wolf.DoMoveTo:Create(self.originDelay, pos)
    local ease2 = wolf.DoEaseBackOut:Create(move2)
    local sp2 = wolf.DoSpawn:Create(rotate2, ease2)
    local sq = wolf.DoSequence:Create(sp1, sp2)
    local action = node:RunAction(sq)
    return action
end

function TechnologyView:RemoveAllActions()
	for _, action in ipairs(self._tAction) do
		wolf.DoActionMgr:GetInstance():RemoveAction(action)
		action = nil
	end
	self._tAction = {}
end

function TechnologyView:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    if cur_fp - self.pre_fp > 0 then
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
	        fp_pos  = "fp_mid_pt",
	        TipsType = 1,
	    }
	    TipsMgr.AddTips(_t_tips)
	    --
	    self.pre_fp = cur_fp
	end
end

return TechnologyView