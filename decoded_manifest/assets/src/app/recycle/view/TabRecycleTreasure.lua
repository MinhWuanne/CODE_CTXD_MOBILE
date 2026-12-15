local TabRecycleTreasure = class("TabRecycleTreasure")

function TabRecycleTreasure:ctor(ui)
	self.ui = ui

	self.bagVid = nil
	self.treasureID = nil
    self.treasureRebornCost = 0
	--
	self.panel_detail 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")

	self.btn_select 	= wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_btn/btn")
	self.btn_reSelect   = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/btn")
	--
	self.btn_recycle = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/btn_recycle")
	self.btn_rule = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/btn_detail")
end

function TabRecycleTreasure:Start()
	self:SetUI(false)
	self:ConfigBtnEvent()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel/lbl_intro"):SetTextStr("recycle_treasure_return_resources")
	--
	self.ui:Show()
end

function TabRecycleTreasure:Over()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/treasure"):Hide()
	--
    DoEvent.RemoveEvent(Evt.Evt_Recycle_Treasure_List, self.treasureID)
    self.ui:Hide()
end

function TabRecycleTreasure:SetUI(isSelect)
	if not isSelect then
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure"):Hide()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/treasure"):Hide()
	else
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_no_sel/img_stove"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure"):Show()
		--
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_no_sel"):Hide()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel"):Show()
		wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/treasure"):Show()
	end
end

function TabRecycleTreasure:ConfigBtnEvent()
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

function TabRecycleTreasure:SelectTreasure()
    local function RefreshUI(cnt)
        if nil == cnt then
            -- print("--- server error ---")
        else
            self.list = RecycleMgr.treasureListCtrl:GetTreasureList()
            if 0 == #self.list then
                MessageInfo.ShowMsgError("recycle_treasure_none")
            else
                local function ConfirmSelect(selectVids)
                    self.bagVid = selectVids[1]
                    self:UpdateSelectTreasure(selectVids[1])
                    self:UpdateSelectIntro(selectVids[1])
                    self:SetUI(true)
                end
                PageMgr.OpenView("src.app.equipment.view.TreasureSelectView", Common.Pack(
                    "recycle_recycle_select_treasure", 
                    nil,
                    self.list,
                    1,
                    nil,
                    ConfirmSelect))
            end
        end
    end
    self.treasureID = DoEvent.RequestEvent(Evt.Evt_Recycle_Treasure_List, RefreshUI)
end

function TabRecycleTreasure:UpdateSelectTreasure(bagVid)
    local panel_treasure = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_normal/panel_sel/treasure")
    local lbl_name = wolf.UnitUIMgr:GetUINode(panel_treasure, "img_name/lbl_name")
    local icon_treasure = wolf.UnitUIMgr:GetUINode(panel_treasure, "icon_treasure")
    --
    local data = RecycleMgr.treasureListCtrl:GetTreasureDefByVid(bagVid)
    Utils.UpdateFontColorByQuality(lbl_name, data.quality, "new_", data.name)
    UIicon.SetIcon(icon_treasure, data.type, data.pic)
end

function TabRecycleTreasure:UpdateSelectIntro(bagVid)
	local lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/treasure/lbl_lv")
	local lbl_refine = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/treasure/lbl_refine")
	local lbl_intro = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_intro")
	--
	local data = RecycleMgr.treasureListCtrl:GetTreasureDefByVid(bagVid)
	lbl_refine:SetTextStr(string.format(Utils.GetString("equipment_refine_lv"), data.current.star))
	lbl_lv:SetTextStr(data.current.lv)
	lbl_intro:SetTextStr("recycle_treasure_return_resources")
	--
    local function CostCallback(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.treasureRebornCost = recv_data.data.treasureRebornCost
            wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_sel/lbl_coin"):SetTextStr(recv_data.data.treasureRebornCost)
        end
    end
	Network.Send_A("treasure@rebornCost", {}, CostCallback)
end

function TabRecycleTreasure:ConfirmRecycle()
	PageMgr.OpenView("src.app.recycle.view.RecyclePreview", Common.Pack(self.bagVid, RecycleMgr.SHOW_TAB.TREASURE, self.treasureRebornCost), Common.Pack(RecycleMgr.ui_preview))
end

return TabRecycleTreasure