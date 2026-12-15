local TabBookView = class("TabBookView")

function TabBookView:ctor(ui)
	self.ui = ui
	--
	self.status = nil
	self.requestId = nil
	self.stateInfo = nil
	self.timer = nil
	self.delay = 30
	self.targetQuality = {
		[0] = "new_white2",
		[1] = "new_green2",
		[2] = "new_blue2",
		[3] = "new_purple2",
		[4] = "new_red2"
	}
	--
	self.lbl_fp 	= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_fp")
	self.lbl_intro1 = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_intro1")
	self.lbl_intro2 = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_intro2")
	self.btn_change = wolf.UnitUIMgr:GetUINode(self.ui, "stage4/btn_change")
	--
	UIbtn.MakeBtn(self.btn_change, "kfyz_entrance_info_16", function()
		self:RefreshServers()
	end)
end

function TabBookView:Start()
    self.stateInfo = KfyzEntranceMgr.stateCtrl:GetStateInfo()
	self.currStage = self.stateInfo.yzState-1
	--
	if self.timer then
		UIbtn.ActiveBtn(self.btn_change)
		wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
		self.timer = nil
	end
	--
	self:UpdateBookStage()
	self.ui:Show()
end

function TabBookView:Over()
	self.ui:Hide()
	if self.timer then
		wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
		self.timer = nil
	end
end

function TabBookView:UpdateBookStage()
	for i = 1, 5 do
		local panel_stage = wolf.UnitUIMgr:GetUINode(self.ui, "stage"..(i-1))
		panel_stage:SetVisible(false)
	end
	self.lbl_fp:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_31"), self.stateInfo.myPower))
	--
	if 1 == self.stateInfo.yzState then
		if 1 == self.stateInfo.nation then
			self.lbl_intro1:SetTextStr("kfyz_entrance_info_1")
			if false == self.stateInfo.hasTask then
				-- 阶段1优先国未选
				self:UpdateServerList()
				self.lbl_intro2:SetTextStr("kfyz_entrance_info_3")
				wolf.UnitUIMgr:GetUINode(self.ui, "stage4"):Show()
			else
				-- 阶段1优先国已选
				local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage3/prog_timer")
				self.lbl_intro2:SetTextStr("")
				wolf.UnitUIMgr:GetUINode(self.ui, "stage3/img_nation"):SetImageInfo("img_force_"..PlayerData.force)
				self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
				wolf.UnitUIMgr:GetUINode(self.ui, "stage3"):Show()
			end
		elseif 2 == self.stateInfo.nation then
			self.lbl_intro1:SetTextStr("kfyz_entrance_info_1")
			self.lbl_intro2:SetTextStr("")
			if false == self.stateInfo.hasTask then
				-- 阶段1非优先国未选
				wolf.UnitUIMgr:GetUINode(self.ui, "stage1"):Show()
				local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage1/prog_timer")
				wolf.UnitUIMgr:GetUINode(self.ui, "stage1/lbl3"):SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_8"), self.stateInfo.yzState))
				self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSub2)
			else
				-- 阶段1非优先国已被选
				local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage2/prog_timer")
				self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
				wolf.UnitUIMgr:GetUINode(self.ui, "stage2"):Show()
			end
		elseif 0 == self.stateInfo.nation then
			self.lbl_intro1:SetTextStr("kfyz_entrance_info_29")
			self.lbl_intro2:SetTextStr("kfyz_entrance_info_30")
			if false == self.stateInfo.hasTask then
				-- 阶段1无资格国未选
				wolf.UnitUIMgr:GetUINode(self.ui, "stage0"):Show()
			else
				-- 阶段1无资格国已被选
				local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage2/prog_timer")
				self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
				wolf.UnitUIMgr:GetUINode(self.ui, "stage2"):Show()
			end
		end
	elseif 2 == self.stateInfo.yzState then
		if 1 == self.stateInfo.nation then
			self.lbl_intro1:SetTextStr("kfyz_entrance_info_2")
			if false == self.stateInfo.hasTask then
				-- 阶段2优先国未选
				self.lbl_intro2:SetTextStr("kfyz_entrance_info_15")
				wolf.UnitUIMgr:GetUINode(self.ui, "stage4"):Show()
				self:UpdateServerList()
			else
				-- 阶段2优先国已选
				self.lbl_intro2:SetTextStr("")
				if false == self.stateInfo.isAtt then
					-- 被选
					local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage2/prog_timer")
					self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
					wolf.UnitUIMgr:GetUINode(self.ui, "stage2"):Show()
				else
					-- 主动选
					local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage3/prog_timer")
					wolf.UnitUIMgr:GetUINode(self.ui, "stage3/img_nation"):SetImageInfo("img_force_"..PlayerData.force)
					self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
					wolf.UnitUIMgr:GetUINode(self.ui, "stage3"):Show()
				end
			end
		elseif 2 == self.stateInfo.nation then
			self.lbl_intro1:SetTextStr("kfyz_entrance_info_2")
			if false == self.stateInfo.hasTask then
				-- 阶段2非优先国未选
				self.lbl_intro2:SetTextStr("kfyz_entrance_info_15")
				wolf.UnitUIMgr:GetUINode(self.ui, "stage4"):Show()
				self:UpdateServerList()
			else
				-- 阶段2非优先国已选
				self.lbl_intro2:SetTextStr("")
				if false == self.stateInfo.isAtt then
					-- 被选
					local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage2/prog_timer")
					self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
					wolf.UnitUIMgr:GetUINode(self.ui, "stage2"):Show()
				else
					-- 主动选
					local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage3/prog_timer")
					wolf.UnitUIMgr:GetUINode(self.ui, "stage3/img_nation"):SetImageInfo("img_force_"..PlayerData.force)
					self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
					wolf.UnitUIMgr:GetUINode(self.ui, "stage3"):Show()
				end
			end
		elseif 0 == self.stateInfo.nation then
			self.lbl_intro1:SetTextStr("kfyz_entrance_info_29")
			self.lbl_intro2:SetTextStr("kfyz_entrance_info_30")
			if false == self.stateInfo.hasTask then
				-- 阶段2无资格国未选
				wolf.UnitUIMgr:GetUINode(self.ui, "stage0"):Show()
			else
				-- 阶段2无资格国已被选
				local prog_timer = wolf.UnitUIMgr:GetUINode(self.ui, "stage2/prog_timer")
				self:UpdateProgTimer(prog_timer, self.stateInfo.timeToSubEnd)
				wolf.UnitUIMgr:GetUINode(self.ui, "stage2"):Show()
			end
		end
	end
end

function TabBookView:UpdateServerList()
	for i = 1, 4 do
		self:UpdateOneServer(i)
	end
end

function TabBookView:UpdateOneServer(idx)
	local item = wolf.UnitUIMgr:GetUINode(self.ui, string.format("stage4/panel_servers/%d", idx))
	local btn 		 = wolf.UnitUIMgr:GetUINode(item, "btn")
	local lbl_double = wolf.UnitUIMgr:GetUINode(item, "lbl_double")
	local lbl_fp 	 = wolf.UnitUIMgr:GetUINode(item, "lbl_fp")
	local lbl_name 	 = wolf.UnitUIMgr:GetUINode(item, "lbl_name")
	--
	local info = self.stateInfo.serverList[idx]
	item:SetVisible(nil ~= info)
	--
	if 4 == idx then
		item:SetVisible(true)
		wolf.UnitUIMgr:GetUINode(item, "img_select"):SetVisible(true)
		lbl_double:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_24"), self.stateInfo.npcRewardRatio))
		lbl_fp:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_25"), self.stateInfo.npcPower))
		lbl_name:SetTextStr("kfyz_entrance_target_quality_".."0")
		lbl_name:SetTextTemplate(self.targetQuality[tonumber("0")])
	else
		if info then
			lbl_double:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_24"), info.attRewardRatio))
			lbl_fp:SetTextStr(string.format(Utils.GetString("kfyz_entrance_info_25"), info.sumFp))
			lbl_name:SetTextStr("kfyz_entrance_target_quality_"..info.attRewardId)
			lbl_name:SetTextTemplate(self.targetQuality[tonumber(info.attRewardId)])
		end
	end
	--
	local function LookServerDetail()
		if 4 ~= idx then
			PageMgr.OpenView("src.app.kfyzEntrance.view.BookDetailView", Common.Pack(info.serverId, #self.stateInfo.serverList), Common.Pack(KfyzEntranceMgr.ui_book))
		else
			local img_select = wolf.UnitUIMgr:GetUINode(item, "img_select")
			img_select:SetVisible(not img_select:IsVisible())
		end
	end
	btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, LookServerDetail)
end

function TabBookView:UpdateProgTimer(prog_timer, leftTime)
    if leftTime> 0 then
        prog_timer:SetProgressTime(leftTime/1000)
    end
    prog_timer:SetMaxNum(leftTime)
    prog_timer:SetCurNum(leftTime, true)
    prog_timer:SetCurNum(0, false)
end

function TabBookView:RefreshServers()
	local function Callback()
	    self.stateInfo = KfyzEntranceMgr.stateCtrl:GetStateInfo()
		self.status    = self.stateInfo.status
		--
		self:UpdateServerList()
		--
		UIbtn.ForbidBtn(self.btn_change)
		if not self.timer then
			self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
				UIbtn.ActiveBtn(self.btn_change)
				if self.timer then
					wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
					self.timer = nil
				end
			end, self.delay, true)
		end
	end
	KfyzEntranceMgr.RefreshServers(Callback)
end

return TabBookView