local TabTreasureExchange = class("TabTreasureExchange")

function TabTreasureExchange:ctor(ui)
	self.ui = ui
	self.ui:Hide()

	self.hero_vid 	= HeroMgr.HERO_VID_NONE
	self.equip_pos 	= EquipmentMgr.EQUIP_POS_NONE
	self.selectVid  = -1
	self.treasureID = nil
	self.costid		= nil
	self.treasure_info = nil
	self.timer 		= nil
	self.cost 		= 0
	self.funid_diamond_listener = nil
	self.action_a = nil
	self.action_b = nil

	self.panel_aft    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_aft")
	self.panel_pre    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_pre")
	self.btn_exchange = wolf.UnitUIMgr:GetUINode(self.ui, "btn_exchange")
	self.lbl_cost	  = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_cost")
	self.img_success  = wolf.UnitUIMgr:GetUINode(self.ui, "img_success")
	self.panel_sel 	  = wolf.UnitUIMgr:GetUINode(self.panel_aft, "panel_sel")
	self.btn_clear 	  = wolf.UnitUIMgr:GetUINode(self.panel_sel, "btn_clear")
	self.panel_attrs_a= wolf.UnitUIMgr:GetUINode(self.panel_sel, "panel_attrs")
	self.panel_no_sel = wolf.UnitUIMgr:GetUINode(self.panel_aft, "panel_no_sel")
	self.btn_select   = wolf.UnitUIMgr:GetUINode(self.panel_no_sel, "img_btn/btn")
	self.panel_icon_a = wolf.UnitUIMgr:GetUINode(self.panel_sel, "panel_icon")
	self.panel_icon_b = wolf.UnitUIMgr:GetUINode(self.panel_pre, "panel_icon")

	self.panel_attrs_b= wolf.UnitUIMgr:GetUINode(self.panel_pre, "panel_attrs")

	self.orignPos_a = self.panel_icon_a:GetLocalPos()
	self.orignPos_b = self.panel_icon_b:GetLocalPos()

	self:_GetActionTemplate()

	UIbtn.MakeBtn(self.btn_exchange, "treasure_exchange", function()
		self:_ExchangeAttr()
	end)
	self.btn_clear:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self.selectVid = -1
		self:_ResetView(false)
	end)
	self.btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:_SelectExchangeTreasure()
	end)
end

function TabTreasureExchange:Start(hero_vid, equip_pos)
	self.hero_vid, self.equip_pos = hero_vid, equip_pos

	self:_ShowEquipIconMove()
	self:_ResetView(false)

	local equip_def = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
	local function RefreshUI(args)
        if not args then
        	print("--- server error ---")
        else  
		    self.treasure_info = args[2]
		    self:UpdateUI(args[1])
			self:_UpdateCost()
		    self.ui:Show()
        end
	end
	self.treasureID = DoEvent.RequestEvent(Evt.Evt_Treasure_Info, RefreshUI, {hero_vid, equip_def.bagVid})

    if not self.funid_diamond_listener then
        self.funid_diamond_listener = ValueModify.AddEventListen(ValueModify.type.diamond, function()
        	self:_SetDiamondNum()
        end)
    end
end

function TabTreasureExchange:Over()
	self.ui:Hide()
	Network.Remove_B(self.costid)
	DoEvent.RemoveEvent(Evt.Evt_Treasure_Info, self.treasureID)
	if self.timer then
		wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
		self.timer = nil
	end
	if self.action_b then
		wolf.DoActionMgr:GetInstance():RemoveAction(self.action_b)
		self.action_b = nil
	end
	if self.action_a then
		wolf.DoActionMgr:GetInstance():RemoveAction(self.action_a)
		self.action_a = nil
	end
	self.panel_icon_a:SetLocalPos(self.orignPos_a)
	self.panel_icon_b:SetLocalPos(self.orignPos_b)
    if self.funid_diamond_listener then
        ValueModify.RemoveEventListen(ValueModify.type.diamond, self.funid_diamond_listener)
        self.funid_diamond_listener = nil
    end
end

function TabTreasureExchange:UpdateUI(hero_vid)
	if self.hero_vid ~= hero_vid then return end
	if 0 == #self.treasure_info.randomAttr then
		UIbtn.ForbidBtn(self.btn_exchange)
	else
		UIbtn.ActiveBtn(self.btn_exchange)
	end
	self:UpdateTreasureAttr(self.panel_pre, self.treasure_info)
	self:UpdateRandAttr(self.panel_attrs_b, self.treasure_info)
end

function TabTreasureExchange:UpdateTreasureAttr(parent, treasure_info)
	local panel_icon = wolf.UnitUIMgr:GetUINode(parent, "panel_icon")
	local icon_equip = wolf.UnitUIMgr:GetUINode(parent, "panel_icon/icon_equip")
	-- local panel_star = wolf.UnitUIMgr:GetUINode(parent, "panel_star")
	local lbl_name   = wolf.UnitUIMgr:GetUINode(parent, "lbl_name")

	-- Utils.ShowStar(panel_star, treasure_info.current.star, false)
	UIicon.SetIcon(icon_equip, treasure_info.current.type, treasure_info.current.pic)
	lbl_name:SetTextStr(treasure_info.current.name)
	Utils.UpdateFontColorByQuality(lbl_name, treasure_info.current.quality, "new_")
end

function TabTreasureExchange:UpdateRandAttr(parent, treasure_info)
	for i = 1, 4 do
        local attr = wolf.UnitUIMgr:GetUINode(parent, "attr_"..i)
        attr:SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 20}))
	end
    wolf.UnitUIMgr:GetUINode(self.panel_pre, "lbl_intro"):SetVisible(#treasure_info.randomAttr == 0)
    if #treasure_info.randomAttr == 0 then
    else
        local str_format = wolf.TranslateMgr:GetInstance():GetText("equip_refine_random_attr")
        for i, v in ipairs(treasure_info.randomAttr) do
            local r_attr = wolf.UnitUIMgr:GetUINode(parent, "attr_" .. i)

            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(v.effect)
            local attr_name = attribute_def:GetNameString()
            local attr_value = attribute_def:GetValueString()
            local quality = v.quality
            
            local name_font_template = "new_" .. Utils.GetColorByAptitude(quality+1)
            local star_activation = nil
            if v.star > treasure_info.current.star then
                star_activation = "new_common2"
            else
                star_activation = name_font_template
            end

            local str = Utils.GenerateHtmlStr( 
                    {string.format(str_format, v.star), star_activation, 20},
                    {" " .. attr_name, name_font_template, 20},
                    {attr_value, name_font_template, 20})
            r_attr:SetTextStr(str)
        end
    end
end

function TabTreasureExchange:_UpdateCost()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local cost = recv_data.data.treasureExchangeCost
            self.cost = cost
            self.lbl_cost:SetTextStr(cost or 0)
            if cost > ValueModify.GetValue(ValueModify.type.diamond) then
            	self.lbl_cost:SetTextTemplate("new_red")
            else
            	self.lbl_cost:SetTextTemplate("new_common_24")
            end
        end
    end
    self.costid = Network.Send_B("treasure@exchangeCost", {}, Recv, function() end)
end

function TabTreasureExchange:_ResetView(isExchange)
	isExchange = isExchange or false
	self.panel_sel:SetVisible(isExchange)
	self.panel_no_sel:SetVisible(not isExchange)
	wolf.UnitUIMgr:GetUINode(self.panel_sel, "img_arrow1"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_sel, "img_arrow2"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_aft, "arrow_1"):Show()
	wolf.UnitUIMgr:GetUINode(self.panel_aft, "arrow_2"):Show()
end

function TabTreasureExchange:_SelectExchangeTreasure()
	EquipmentMgr.GetTreasureExchangeList(self.hero_vid, self.equip_pos, function(selectVids)
		self.selectVid = selectVids[1]
		self:UpdateTreasureAttr(self.panel_sel, EquipmentMgr.exchange_list[selectVids[1]])
		self:UpdateRandAttr(self.panel_attrs_a, EquipmentMgr.exchange_list[selectVids[1]])
		self:_ResetView(true)
	end)
end

function TabTreasureExchange:_ExchangeAttr()
	if self.selectVid == -1 then
		MessageInfo.ShowMsgError("treasure_exchange_select_first")
	else
		local equip_def   = EquipmentMgr.equipCtrl:GetEquipDefByVid(self.hero_vid, self.equip_pos)
		local preDef = EquipmentMgr.treasureInfoCtrl:GetTreasureDefByVid(equip_def.bagVid)
		local aftDef = EquipmentMgr.exchange_list[self.selectVid]
		self:UpdateRandAttr(self.rand_attr_b, preDef)
		self:UpdateRandAttr(self.rand_attr_a, aftDef)

		local function ConfirmExchange()
			local function Callback()
				local tDef = preDef.randomAttr
				preDef.randomAttr = aftDef.randomAttr
				aftDef.randomAttr = tDef
				self:UpdateRandAttr(self.panel_attrs_b, preDef)
				self:UpdateRandAttr(self.panel_attrs_a, aftDef)
			end
			EquipmentMgr.TreasureExchange(self.hero_vid, equip_def.bagVid, self.selectVid, function()
		        self:_DoSuccessAction(Callback)
			end)
		end

		if self.cost > ValueModify.GetValue(ValueModify.type.diamond) then
            local msg_data = Common.DialogBox_Str("sacrifice_tip_charge")
            PageMgr.OpenView("src.app.common.view.UIDialogBox",
                Common.Pack("message_box_title", msg_data, nil, nil, function()
                    PageMgr.CloseStackViews()
                    PageMgr.OpenMgr("ChargeMgr", Common.Pack(ChargeMgr.types.Charge))
                end))
		else
			-- local msg_data = Common.DialogBox_Str(
		 --                    "treasure_exchange_confirm", 
		 --                    Common.DialogBox_pic(12, self.cost))
		 --    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
		 --        Common.Pack("message_box_title", msg_data, "", nil, function()
		 --            ConfirmExchange()
		 --        end))
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.TreasureExchangeAttribute, self.cost, function()
                ConfirmExchange()
            end)
		end

	end
end

function TabTreasureExchange:_GetActionTemplate()
	self.rand_attr_b = wolf.UnitUIMgr:CreateUITemplate("panel_random_attrs")
	self.rand_attr_a = wolf.UnitUIMgr:CreateUITemplate("panel_random_attrs")
	self.panel_pre:AddChild(self.rand_attr_b)
	self.panel_aft:AddChild(self.rand_attr_a)
	self.rand_attr_b:SetLocalPos(self.panel_attrs_b:GetLocalPos())
	self.rand_attr_a:SetLocalPos(self.panel_attrs_a:GetLocalPos())
	self.rand_attr_b:Hide()
	self.rand_attr_a:Hide()
end

function TabTreasureExchange:_DoSuccessAction(callback)
	wolf.UnitUIMgr:GetUINode(self.panel_aft, "arrow_1"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_aft, "arrow_2"):Hide()
	local arr1 = wolf.UnitUIMgr:GetUINode(self.panel_sel, "img_arrow1"):Hide()
	local arr2 = wolf.UnitUIMgr:GetUINode(self.panel_sel, "img_arrow2"):Hide()
	local prePos = arr1:GetLocalPos()
	local aftPos = arr2:GetLocalPos()
	arr1:SetLocalPos(cc.p(prePos.x-40, prePos.y))
	arr2:SetLocalPos(cc.p(aftPos.x+40, aftPos.y))
	local function TextScale()
		self.img_success:SetLocalScale(3)
		self.img_success:Show()
		local small = wolf.DoScaleTo:Create(0.12, 0.7)
		local big = wolf.DoScaleTo:Create(0.07, 1)
		local delay = wolf.DoDelayTime:Create(1.5)
		local hide = wolf.DoHide:Create()
		local sq = wolf.DoSequence:Create(small, big, delay, hide)
		self.img_success:RunAction(sq)
	end
	local function Move(node, pos, callback)
		local show = wolf.DoShow:Create()
		local move = wolf.DoMoveTo:Create(0.5, pos)
		local func = wolf.DoCallFunc:Create(function()
			if callback then callback() end
		end)
		local sq = wolf.DoSequence:Create(show, move, func)
		node:RunAction(sq)
	end
	local function Exchange(node, to, ctrol1, ctrol2, callback)
		local bezier  = wolf.DoBezierTo:Create(1, to, ctrol1, ctrol2)
		local func 	  = wolf.DoCallFunc:Create(function()
			if callback then callback() end
			TextScale()
			self.rand_attr_b:Hide()
			self.rand_attr_a:Hide()
			self.rand_attr_b:SetLocalPos(self.panel_attrs_b:GetLocalPos())
			self.rand_attr_a:SetLocalPos(self.panel_attrs_a:GetLocalPos())
		end)
		local sq = wolf.DoSequence:Create(bezier, func)
		node:RunAction(sq)
	end
	local to_pos_b = self.rand_attr_a:GetLocalPos()
	local to_pos_a = self.rand_attr_b:GetLocalPos()
	local mid = cc.pMidpoint(to_pos_a, to_pos_b)
	Move(arr1, cc.p(prePos.x, prePos.y), function()
		self.rand_attr_b:Show()
		Exchange(self.rand_attr_b, to_pos_b, cc.p(mid.x, mid.y+50), cc.p(mid.x, mid.y+50))
	end)
	Move(arr2, cc.p(aftPos.x, aftPos.y), function()
		self.rand_attr_a:Show()
		Exchange(self.rand_attr_a, to_pos_a, cc.p(mid.x, mid.y-50), cc.p(mid.x, mid.y-50), callback)
	end)
end

function TabTreasureExchange:_ShowEquipIconMove()
	local panel_icon_a = wolf.UnitUIMgr:GetUINode(self.panel_sel, "panel_icon")
	local panel_icon_b = wolf.UnitUIMgr:GetUINode(self.panel_pre, "panel_icon")
	
	if not self.action_b then
		self.action_a = UIHelper.FloatUpAndDown(panel_icon_a, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
		self.action_b = UIHelper.FloatUpAndDown(panel_icon_b, EquipmentMgr.FLOAT_DIS, EquipmentMgr.FLOAT_DELAY)
	end
end

function TabTreasureExchange:_SetDiamondNum()
	self:_UpdateCost()
end

return TabTreasureExchange