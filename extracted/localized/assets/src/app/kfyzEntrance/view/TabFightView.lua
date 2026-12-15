local TabFightView = class("TabFightView")

function TabFightView:ctor(ui)
	self.ui = ui
	--
	self.stateInfo = nil
	self.requestId = nil
	--
	self.battle = wolf.UnitUIMgr:GetUINode(self.ui, "battle")
	self.rich_begin = wolf.UnitUIMgr:GetUINode(self.ui, "rich_begin")
	self.rich_book  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_book")
	self.panel_capital = wolf.UnitUIMgr:GetUINode(self.ui, "zhucheng")
	self.btn_prepare = wolf.UnitUIMgr:GetUINode(self.ui, "btn_prepare")
	--
	self.battle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:EnterFight()
	end)
	self.btn_prepare:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.OpenView("src.app.kfyzEntrance.view.kfyzAttPrepareView", Common.Pack(nil), Common.Pack(KfyzEntranceMgr.ui_perpare))
	end)
end

function TabFightView:Start()
    self.stateInfo = KfyzEntranceMgr.stateCtrl:GetStateInfo()
	--
	self:UpdateUI()
	self.ui:Show()
end

function TabFightView:Over()
	self.ui:Hide()
end

function TabFightView:UpdateUI()
	wolf.UnitUIMgr:GetUINode(self.battle, "img_guang"):SetVisible(self.stateInfo.yzState==4 and self.stateInfo.hasTask)
	self.battle:SetUIState(self.stateInfo.yzState==4 and self.stateInfo.hasTask)
	if not self.stateInfo.hasTask then
		self.rich_book:SetTextStr("kfyz_entrance_info_28")
		self.rich_begin:SetTextStr(Utils.GenerateHtmlStr({"", "new_common", 24}))
		--
		self.btn_prepare:SetVisible(false)
	else
		self.rich_book:SetTextStr(Utils.GenerateHtmlStr({"", "new_common", 24}))
		self.rich_begin:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_23"), os.date("%m-%d %H:%M", Utils.TimeToGMT(self.stateInfo.turn.taskStart/1000))))
		--
		local nationInfo = KfyzEntranceMgr.stateCtrl:GetNationInfo(tostring(PlayerData.serverId), tostring(PlayerData.force))
		self.btn_prepare:SetVisible(nationInfo.forceId2==7 and self.stateInfo.yzState==3)
	end
	self:UpdateCapitalInfo()
	self:UpdateIntro()
end

function TabFightView:UpdateIntro()
	local rich_intro1 = wolf.UnitUIMgr:GetUINode(self.ui, "intro_1")
	local rich_intro2 = wolf.UnitUIMgr:GetUINode(self.ui, "intro_2")
	local rich_intro3 = wolf.UnitUIMgr:GetUINode(self.ui, "intro_3")
	if not self.stateInfo.hasTask then
		rich_intro1:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_20"), Utils.GetString(Utils.GetAreaName2(PlayerData.force))))
		rich_intro2:SetTextStr(Utils.GenerateHtmlStr({"", "new_common", 24}))
		rich_intro3:SetTextStr(Utils.GenerateHtmlStr({"", "new_common", 24}))
	else
		local nationInfo = KfyzEntranceMgr.stateCtrl:GetNationInfo(tostring(PlayerData.serverId), tostring(PlayerData.force))
		rich_intro1:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_20"), self.stateInfo.myServerName .. '-' .. Utils.GetString(Utils.GetAreaName2(tonumber(nationInfo.forceId)))))
		rich_intro2:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_21"), nationInfo.fp))
		rich_intro3:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_22"), Utils.GetString(Utils.GetAreaName2(tonumber(nationInfo.forceId2)))))
	end
end

function TabFightView:UpdateCapitalInfo()
	for i = 1, 4 do
		local img_benguo = wolf.UnitUIMgr:GetUINode(self.panel_capital, string.format("%d/img_benguo", i))
		local name = wolf.UnitUIMgr:GetUINode(self.panel_capital, string.format("%d/name", i))
		local icon = wolf.UnitUIMgr:GetUINode(self.panel_capital, string.format("%d/icon", i))
		if not self.stateInfo.hasTask then
			wolf.UnitUIMgr:GetUINode(self.panel_capital, i):Hide()
		else
			wolf.UnitUIMgr:GetUINode(self.panel_capital, i):Show()
			local data = self.stateInfo.nationList[i]
			img_benguo:SetVisible(tostring(PlayerData.force) == data.forceId and tostring(PlayerData.serverId) == data.serverId)
			local force = i
			if 4 == i then
				force = 7
			end
			if self.stateInfo.yzState == 3 then
				name:SetTextStr(Utils.GenerateHtmlStr({string.format(Utils.GetString("kfyz_entrance_info_26"), Utils.GetString(Utils.GetAreaName2(force)), Utils.GetString("kfyz_entrance_info_27")), "new_ts1", 24}))
			elseif self.stateInfo.yzState == 4 then
				if data.serverName then
					name:SetTextStr(Utils.GenerateHtmlStr({string.format(Utils.GetString("kfyz_entrance_info_26"), Utils.GetString(Utils.GetAreaName2(force)), data.serverName), "new_ts1", 24}))
				else
					name:SetTextStr(Utils.GenerateHtmlStr({string.format(Utils.GetString("kfyz_entrance_info_26"), Utils.GetString(Utils.GetAreaName2(force)), Utils.GetString("kfyz_entrance_target_quality_0")), "new_ts1", 24}))
				end
			end
		end
	end
end

function TabFightView:EnterFight()
	if false == KfyzEntranceMgr.lock then
		PageMgr.EnterScene("EptScene")
	else
		KfyzEntranceMgr.lock = true
	end
end

return TabFightView