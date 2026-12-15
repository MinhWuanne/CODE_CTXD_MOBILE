local TabRecycleChariot = class("TabRecycleChariot")

function TabRecycleChariot:ctor(ui)
	self.ui = ui

	self.bagVid = nil
	self.chariotID = nil
	self.sel_chariotVid = -1
    self.chariotRebornCost = 0
	--
	self.panel_detail 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")

	self.btn_select 	= wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_btn/btn")
	self.btn_reSelect   = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/btn")
	--
	self.btn_recycle = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/btn_recycle")
	self.btn_rule = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/btn_detail")
	self.ctrl = RecycleMgr.chariotCtrl
	self.bagVid = -1
end

function TabRecycleChariot:Start()
	self:SetUI(self.bagVid ~= -1)
	self:ConfigBtnEvent()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_chariot_return_resources")
    wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_intro"):SetTextStr("recycle_chariot_return_resources")
	--
	self.ui:Show()
	self.ctrl:Start()
end

function TabRecycleChariot:Over()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/chariot"):Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/chariot"):Hide()
	--
    DoEvent.RemoveEvent(Evt.Evt_Chariot_List, self.chariotID)
    self.ui:Hide()
    self.ctrl:Over()
end

function TabRecycleChariot:SetUI(isSelect)
	if not isSelect then
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/chariot"):Hide()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/chariot"):Hide()
	else
		local chariot = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/chariot")

		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/chariot"):Show()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Show()
		chariot:Show()
	end
end

function TabRecycleChariot:ConfigBtnEvent()
	self.btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectTreasure()
	end)
	self.btn_reSelect:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SelectTreasure()
	end)
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		RecycleMgr.ShowRule(RecycleMgr.SHOW_TAB.TREASURE)
	end)
	UIbtn.MakeBtn(self.btn_recycle, "recycle_btn_recycle", function()
		self:ConfirmRecycle()
	end)
end

function TabRecycleChariot:SelectTreasure()
    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
        else
            if 0 == cnt then
                MessageInfo.ShowMsgError("recycle_chariot_none")
            else
                local function Refresh(vids)
                    self:UpdateSelectTreasure(vids[2][1])
                    self.bagVid = vids[2][1]
                    self:SetUI(vids[2][1] ~= -1)
                end
                local vids = {
                        {-1, -1, -1, -1, -1, -1},
                        {self.sel_chariotVid, -1, -1, -1, -1, -1}
                }
                RecycleMgr.ShowSelectChariotView(i, vids, 1, Refresh, "recycle_chariot_select", 1)
            end
        end
    end
    -- RecycleMgr.chariotCtrl:AddListener()
    local params = {func = function()end, id = 2}
    self.chariotID = DoEvent.RequestEvent(Evt.Evt_Chariot_List, RefreshUI, params)
end

function TabRecycleChariot:UpdateSelectTreasure(vid)
    local panel_chariot = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/chariot/panel_chariot")
    local lbl_name = wolf.UnitUIMgr:GetUINode(panel_chariot, "panel_name/label")
    local panel_tip = wolf.UnitUIMgr:GetUINode(panel_chariot, "panel_tip")
    local img_seq = wolf.UnitUIMgr:GetUINode(panel_chariot, "img_seq")
    local chariot_def = self.ctrl:GetChariotDefByVid(vid)
    local img_chariot = wolf.UnitUIMgr:GetUINode(panel_chariot, "img_chariot")
    Utils.SetChariotBigModeByName( img_chariot,chariot_def.chariotInfo.pic )
    local max = 10
    if SanChariotStarLimit < 10 or chariot_def.chariotInfo.quality < 6 then
        max = 6
    end

    local panel_star = wolf.UnitUIMgr:GetUINode(panel_chariot, "panel_star")
    for i=1,10 do
        local img_star = wolf.UnitUIMgr:GetUINode(panel_star, "img_star"..i)
        img_star:Show()
        local name = nil
        if i <= chariot_def.chariotInfo.star then
            name = "common_xing1"
        elseif i > max then
            img_star:Hide()
        else
            name = "common_xing2"
        end
        img_star:SetImageInfo(name)
    end
    --
    panel_tip:Hide()
    img_seq:Hide()
    panel_chariot:Show()

    
    --
    
    if chariot_def.chariotInfo.lv == 0 then
        lbl_name:SetTextStr(chariot_def.chariotInfo.name)
    else
        lbl_name:SetTextStr(chariot_def.chariotInfo.name .. "+" .. chariot_def.chariotInfo.lv)
    end
    lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariot_def.chariotInfo.quality))

    local chariot = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/chariot")
	local lbl_name = wolf.UnitUIMgr:GetUINode(chariot, "lbl_name")
    if chariot_def.chariotInfo.lv == 0 then
        lbl_name:SetTextStr(chariot_def.chariotInfo.name)
    else
        lbl_name:SetTextStr(chariot_def.chariotInfo.name .. "+" .. chariot_def.chariotInfo.lv)
    end
    lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariot_def.chariotInfo.quality))
    
    local panel_star = wolf.UnitUIMgr:GetUINode(chariot, "panel_star")
    for i=1,7 do
    	local img_star = wolf.UnitUIMgr:GetUINode(panel_star, "img_star"..i)
    	local name = nil
    	if i <= chariot_def.chariotInfo.star then
    		name = "common_xing1"
    	else
    		name = "common_xing2"
    	end
    	img_star:SetImageInfo(name)
    end

    local function CostCallback(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.chariotRebornCost = recv_data.data.chariotRebornCost
            wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_coin"):SetTextStr(recv_data.data.chariotRebornCost)
        end
    end
	Network.Send_A("chariot@rebornCost", {}, CostCallback)

end

function TabRecycleChariot:ConfirmRecycle()
	PageMgr.OpenView("src.app.recycle.view.RecyclePreview", Common.Pack(self.bagVid, RecycleMgr.SHOW_TAB.CHARIOT, self.chariotRebornCost), Common.Pack(RecycleMgr.ui_preview))
end

return TabRecycleChariot