local TreasureHallView = class("TreasureHallView")

function TreasureHallView:ctor(ui)
	self.ui = ui

	self.requestID = nil
	self.fp_listener = nil
	self.curPage = nil
	self.firstShow = true
	self._tFloatAction = {}
	self._tItemsAction = {}
	self.attrAction = nil
	self.goAction	= false -- 前半部分动画
	self.backAction = false -- 后半部分动画
	self._tOriginPos = {cc.p(-481, -225), cc.p(-153, -31), cc.p(190, -225), }
	self.moveDistance = 600

	self.panel_attr  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attr")
	self.panel_items = wolf.UnitUIMgr:GetUINode(self.ui, "panel_items")
	self.box 		 = wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.btn_prev 	 = wolf.UnitUIMgr:GetUINode(self.ui, "btn_prev")
	self.btn_next 	 = wolf.UnitUIMgr:GetUINode(self.ui, "btn_next")
	self.btn_obtain  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_obtain")
	self.btn_attr    = wolf.UnitUIMgr:GetUINode(self.panel_attr, "btn")
	self.con_arrow   = wolf.UnitUIMgr:GetUINode(self.panel_attr, "con_arrow")
	self.page_attr   = wolf.UnitUIMgr:GetUINode(self.panel_attr, "page")
	--
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetBoxItem(evt) end)
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt) self:BoxActive(evt) end)
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Page_UnActive, function(evt) self:BoxUnActive(evt) end)
	--
	self.btn_attr:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:RunAttrAction(self.con_arrow:GetIndex() == 0 and "Open" or "Close")
		TreasureHallMgr.GetAttrRewards(false, function(list) self:UpdateAttrActivate(list) end)
	end)
	self.btn_obtain:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.OpenMgr("BoundlessDungeonMgr")
	end)
	UIHelper.SetBoxLRBtnActive(self.btn_prev, self.btn_next, self.box, 352)
end

function TreasureHallView:Start()
    local function RefreshUI(cnt)
    	if not cnt then
            print("--- server error ---")
        else
        	local idx, _ = TreasureHallMgr.hallInfoCtrl:GetFirstUnActivePage()
        	self.curPage = idx
		    self.box:SetItemNum(cnt)
		    self.box:SetCurPage(self.curPage-1)
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Treasure_Hall_Info, RefreshUI)
    --
    if not self.fp_listener then
        self.fp_listener = ValueModify.AddEventListen(ValueModify.type.player_fight, function()
            self:_DoFpTips()
        end)
    end
end

function TreasureHallView:Over()
	for _, action in ipairs(self._tFloatAction) do
		wolf.DoActionMgr:GetInstance():RemoveAction(action)
		action = nil
	end
	self._tFloatAction = {}
	self:RemoveItemsAllActions()
	if self.attrAction then
		wolf.DoActionMgr:GetInstance():RemoveAction(self.attrAction)
		self.attrAction = nil
	end
    if self.fp_listener then
        ValueModify.RemoveEventListen(ValueModify.type.player_fight, self.fp_listener)
        self.fp_listener = nil
    end
	--
	DoEvent.RemoveEvent(Evt.Evt_Treasure_Hall_Info, self.requestID)
	self.requestID = nil
end

function TreasureHallView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local page = item:GetIndex() + 1

	local info = TreasureHallMgr.hallInfoCtrl:GetInfoByPage(page)
    for i = 1, 3 do
    	local icon = wolf.UnitUIMgr:GetUINode(ui, tostring(i))
    	UIicon.SetItem(icon, UIicon.TreasureHallItemInfo(info[i]))
		icon:SetUIState(info[i].isActivated)
    end
    --
    if self.firstShow then
    	-- self.curPage = page
    	self:UpdateTreasureItems(self.curPage)
    	self.firstShow = false
    end
end

function TreasureHallView:BoxActive(event)
	local page = event:GetData_int()+1
	self:RunTreasureItemsAction(page)
	self.curPage = page
end

function TreasureHallView:BoxUnActive(event)
	local page = event:GetData_int()+1
end

function TreasureHallView:UpdateTreasureItems(page)
	local info = TreasureHallMgr.hallInfoCtrl:GetInfoByPage(page)
	for i = 1, 3 do
		self:UpdateTreasureItem(i, info[i])
	end
end

function TreasureHallView:UpdateTreasureItem(idx, info)
	local item = wolf.UnitUIMgr:GetUINode(self.panel_items, tostring(idx))
	local lbl_name 		= wolf.UnitUIMgr:GetUINode(item, "lbl_name")
	local btn 			= wolf.UnitUIMgr:GetUINode(item, "btn")
	local img_action 	= wolf.UnitUIMgr:GetUINode(item, "img_action")
	local img_shine 	= wolf.UnitUIMgr:GetUINode(item, "img_shine")
	local icon 			= wolf.UnitUIMgr:GetUINode(item, "btn/icon")
	local lbl_effect 	= wolf.UnitUIMgr:GetUINode(item, "bg_effect/lbl_effect")
	local lbl_condition = wolf.UnitUIMgr:GetUINode(item, "bg_condition/lbl_condition")

	lbl_name:SetTextStr(info.name)
	lbl_name:SetTextTemplate("new_"..Utils.GetQuality(info.iconQuality))
	lbl_effect:SetTextStr(info.intro)
	wolf.UnitUIMgr:GetUINode(item, "bg_condition"):SetVisible(not info.opened)
	if not info.opened then
		lbl_condition:SetTextStr(info.notOpenedReason)
	end
	UIicon.SetIcon(icon, info.iconType, info.icon)
	icon:SetUIState(info.isActivated)
	img_shine:SetVisible(info.isHas and info.opened and not info.isActivated)
	--
	if not info.isHas then
		--
	end
	--
	btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if not info.isHas then
			MessageInfo.ShowMsgError("treasure_hall_info_3")
		elseif not info.opened then
			MessageInfo.ShowMsgError(info.notOpenedReason)
		elseif info.isActivated then
			MessageInfo.ShowMsgError("hero_upgrade_quality_already_active")
		else
			self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
			TreasureHallMgr.ActivateTreaure(info.group, info.id, function()
				local info = TreasureHallMgr.hallInfoCtrl:GetInfoByPage(self.curPage)
				self:UpdateTreasureItem(idx, info[idx])
				self.box:RefreshItem()
	    		UIHelper.RunImageAction(img_action)
				TreasureHallMgr.GetAttrRewards(true, function(list) self:UpdateAttrActivate(list) end)
			end)
		end
	end)
	if not self._tFloatAction[idx] then
		self._tFloatAction[idx] = UIHelper.FloatUpAndDown(icon, 10, 1)
	end
end

function TreasureHallView:UpdateAttrActivate(list)
	self.page_attr:ClearPage()
	local thtml_str = {}
	for _, str in ipairs(list) do
		local html_str = Utils.GenerateHtmlStr({str, "new_common", 24})
		table.insert(thtml_str, html_str)
	end
    local rule = require("src.app.hero.view.CommonRuleIntro").new()
    rule:SetParams(nil, nil, "Center")
    rule:Start(700, thtml_str)
    local node = rule:GetNode()
    self.page_attr:AddPage(node)
end

function TreasureHallView:RunTreasureItemsAction(page)
	if self.curPage == page then return end
	if self.goAction then return end
	self:RemoveItemsAllActions()
	--
	for i = 1, 3 do
		local item = wolf.UnitUIMgr:GetUINode(self.panel_items, tostring(i))
		local function Callback1()
			self.goAction = false
			self.backAction = true
			local info = TreasureHallMgr.hallInfoCtrl:GetInfoByPage(self.curPage)
			self:UpdateTreasureItem(i, info[i])
		end
		local function Callback2()
			self._tItemsAction[i] = nil
			self.backAction = false
		end
		self.goAction = true
		local delay = 0.5
		self.originDelay = delay
		if self.backAction then
			delay = (self.moveDistance - item:GetLocalPos().y)/self.moveDistance*1
		end
		self._tItemsAction[i] = self:ConfigEaseMoveAtion(item, delay, self._tOriginPos[i], self.moveDistance, {Callback1, Callback2})
	end
end

function TreasureHallView:RunAttrAction(tag)
	local dis = 289
	local delay = 0.5
	local dir = "Open" == tag and 1 or -1
	local move = wolf.DoMoveBy:Create(delay, cc.p(0, dir*dis))
	local callback = wolf.DoCallFunc:Create(function()
		self.con_arrow:SetIndex(1==dir and 1 or 0)
		self.attrAction = nil
	end)
	local sq = wolf.DoSequence:Create(move, callback)
	self.attrAction = self.panel_attr:RunAction(sq)
end

-- 位移（加回弹）
function TreasureHallView:ConfigEaseMoveAtion(node, delay, pos, addval, _tCallfunc)
	local delay1 = wolf.DoDelayTime:Create(math.random(1, 10)/60)
    local move1 = wolf.DoMoveTo:Create(delay, cc.p(pos.x, pos.y+addval))
    local ease1 = wolf.DoEaseBackOut:Create(move1)
    local callback1 = wolf.DoCallFunc:Create(function() if _tCallfunc[1] then _tCallfunc[1]() end end)
    local move2 = wolf.DoMoveTo:Create(self.originDelay, pos)
    local ease2 = wolf.DoEaseBackOut:Create(move2)
    local callback2 = wolf.DoCallFunc:Create(function() if _tCallfunc[2] then _tCallfunc[2]() end end)
    local sq = wolf.DoSequence:Create(delay1, ease1, callback1, ease2, callback2)
    local action = node:RunAction(sq)
    return action
end

function TreasureHallView:RemoveItemsAllActions()
	for _, action in ipairs(self._tItemsAction) do
		wolf.DoActionMgr:GetInstance():RemoveAction(action)
		action = nil
	end
	self._tItemsAction = {}
end

function TreasureHallView:_DoFpTips()
    local cur_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    local fp_add = cur_fp-self.pre_fp
    self.pre_fp = ValueModify.GetValue(ValueModify.type.player_fight)
    if fp_add > 0 then
        local _t_tips = {
            title = "",
            sub_title = "",
            fightPower = cur_fp,
            fp_add = fp_add,
            onlyfp = true,
            fp_pos = "fp_mid_pt",
            attrs = {
            },
            TipsType = 1,
        }
        TipsMgr.AddTips(_t_tips)
    end
end

return TreasureHallView