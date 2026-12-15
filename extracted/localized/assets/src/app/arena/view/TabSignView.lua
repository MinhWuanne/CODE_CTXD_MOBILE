local TabSignView = class("TabSignView")

function TabSignView:ctor(ui)
	self.ui = ui

	self.isRegist = false
	self.isCross = true  -- 是否跨服擂台

	self.panel_status = wolf.UnitUIMgr:GetUINode(self.ui, "panel_status")
	self.sign_shine = wolf.UnitUIMgr:GetUINode(self.ui, "panel_status/sign/shine")
	self.race_shine = wolf.UnitUIMgr:GetUINode(self.ui, "panel_status/race/shine")
	self.finals_shine = wolf.UnitUIMgr:GetUINode(self.ui, "panel_status/finals/shine")
	self.btn_sign  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btn/btn")
	self.img_shine = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btn/img_shine")
	self.img_cross_shine = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btn/img_cross_shine")
	self.btn_rule = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
	self.img_hero = wolf.UnitUIMgr:GetUINode(self.ui, "clip/img_hero")

	self.btn_sign:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if not self.isRegist then
			self:SignRace()
		end
	end)
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = self:GetRule()
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
	end)

	self.ui:Hide()
end

function TabSignView:Start(isRegist, isCross)
	self.isRegist = isRegist and true or false
	self.isCross  = isCross or false
	self:UpdateUI()
	self.ui:Show()
end

function TabSignView:Over()
	self.ui:Hide()
end

function TabSignView:UpdateUI()
	local lbl_sign = wolf.UnitUIMgr:GetUINode(self.btn_sign, "lbl")
	if self.isRegist then
		lbl_sign:SetTextStr("arena_fight_already_signup")
	else
		lbl_sign:SetTextStr("arena_fight_click_signup")
	end
	--
	self:UpdateArenaStatus()
	self:UpdateProcess()
end

function TabSignView:UpdateArenaStatus()
	if self.isCross then
		wolf.UnitUIMgr:GetUINode(self.panel_status, "sign"):SetLocalPos(cc.p(51, 2))
		wolf.UnitUIMgr:GetUINode(self.panel_status, "race"):SetLocalPos(cc.p(247, 2))
		wolf.UnitUIMgr:GetUINode(self.panel_status, "jt1"):SetLocalPos(cc.p(230, 88))
		-- wolf.UnitUIMgr:GetUINode(self.panel_status, "sign/lbl_time"):SetTextStr("arena_kf_fight_singup_time_limit")
		-- wolf.UnitUIMgr:GetUINode(self.panel_status, "race/lbl_time"):SetTextStr("arena_kf_fight_pt_race_time_limit")
		local _t = {}
		for _, server in ipairs(ArenaMgr.serverList) do
			table.insert(_t, server.serverName)
		end
		wolf.UnitUIMgr:GetUINode(self.ui, "lbl_servers"):SetTextStr(string.format(Utils.GetString("arena_kf_join_server_list"), table.concat(_t, ",")))
		self:GetCrossArenaTime()
		--
		self.img_hero:SetImageInfo("kuafu_baoming_bg")
		self.race_shine:SetImageInfo("btn_duoyuyan_faguang1")
		self.finals_shine:SetImageInfo("btn_duoyuyan_faguang1")
		self.sign_shine:SetImageInfo("btn_duoyuyan_faguang1")
	else
		wolf.UnitUIMgr:GetUINode(self.panel_status, "sign"):SetLocalPos(cc.p(95, 2))
		wolf.UnitUIMgr:GetUINode(self.panel_status, "race"):SetLocalPos(cc.p(447, 2))
		wolf.UnitUIMgr:GetUINode(self.panel_status, "jt1"):SetLocalPos(cc.p(352, 88))
		wolf.UnitUIMgr:GetUINode(self.panel_status, "sign/lbl_time"):SetTextStr("arena_fight_singup_time_limit")
		wolf.UnitUIMgr:GetUINode(self.panel_status, "race/lbl_time"):SetTextStr("arena_fight_pt_race_time_limit")
		wolf.UnitUIMgr:GetUINode(self.ui, "lbl_servers"):SetTextStr("")
		--
		self.img_hero:SetImageInfo("leitrai_baoming_bg")
		self.race_shine:SetImageInfo("btn_duoyuyan_faguang2")
		self.finals_shine:SetImageInfo("btn_duoyuyan_faguang2")
		self.sign_shine:SetImageInfo("btn_duoyuyan_faguang2")
	end
	--
	local curState = ArenaMgr.arenaView:GetArenaState()
	self.race_shine:SetVisible(ArenaMgr.TAB_INDEX.Rank == curState)
	self.finals_shine:SetVisible(ArenaMgr.TAB_INDEX.Finals == curState)
	self.sign_shine:SetVisible(ArenaMgr.TAB_INDEX.Sign == curState)
	self.img_shine:SetVisible(not self.isRegist and not self.isCross)
	self.img_cross_shine:SetVisible(not self.isRegist and self.isCross)
	wolf.UnitUIMgr:GetUINode(self.panel_status, "jt2"):SetVisible(self.isCross)
	wolf.UnitUIMgr:GetUINode(self.panel_status, "finals"):SetVisible(self.isCross)
	wolf.UnitUIMgr:GetUINode(self.ui, "lbl_servers"):SetVisible(self.isCross)
end

function TabSignView:UpdateProcess()
	for i = 1, 3 do
		local process  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_process/process"..i)
		local lbl_prog = wolf.UnitUIMgr:GetUINode(process, "lbl_prog")
		local bg 	   = wolf.UnitUIMgr:GetUINode(process, "bg")
		local jt 	   = wolf.UnitUIMgr:GetUINode(process, "jt/jt")
		if self.isCross then
			lbl_prog:SetTextStr("arena_kf_fight_process_"..i)
			bg:SetImageInfo("guojiarenwu_xiangrui_guojia_bg2")
			if jt then
				jt:SetImageInfo("kuafu_jiantou")
			end
		else
			lbl_prog:SetTextStr("arena_fight_process_"..i)
			bg:SetImageInfo("guojiarenwu_xiangrui_guojia_bg4")
			if jt then
				jt:SetImageInfo("common_leitai_jiantou")
			end
		end
	end
end

function TabSignView:GetCrossArenaTime()
	if ArenaMgr.openDate then
		self.openDate = ArenaMgr.openDate
		self.singDate = (self.openDate+2*24*3600*1000)/1000
		self.race_begin = (self.openDate)/1000
		self.race_end = (self.openDate+2*24*3600*1000)/1000
		self.final_begin = (self.openDate+3*24*3600*1000)/1000
		self.final_end = (self.openDate+4*24*3600*1000)/1000
		--
		wolf.UnitUIMgr:GetUINode(self.panel_status, "sign/lbl_time"):SetTextStr(
			string.format(Utils.GetString("arena_kf_fight_singup_time_limit"), os.date("%m", self.singDate), os.date("%d", self.singDate)))
		wolf.UnitUIMgr:GetUINode(self.panel_status, "race/lbl_time"):SetTextStr(
			string.format(Utils.GetString("arena_kf_fight_pt_race_time_limit"), os.date("%m", self.race_begin), os.date("%d", self.race_begin), os.date("%m", self.race_end), os.date("%d", self.race_end)))
		wolf.UnitUIMgr:GetUINode(self.panel_status, "finals/lbl_time"):SetTextStr(
			string.format(Utils.GetString("arena_kf_fight_finials_race_time_limit"), os.date("%m", self.final_begin), os.date("%d", self.final_begin), os.date("%m", self.final_end), os.date("%d", self.final_end)))
	else
	end
end

function TabSignView:GetRule()
	local firstSection = {}
	local secondSection = {}
	local pre_fix = "arena_fight_rule_"
	local rule_cnt = 11
	if self.isCross then
		pre_fix = "arena_kf_fight_rule_"
		rule_cnt = 11
	end
	for i = 1, rule_cnt do	
		local str_rule = Utils.GetString(pre_fix .. i)	
		local first = Utils.GenerateHtmlStr({string.format(Utils.GetString("common_rule_string_format"), i, ""), "new_common_24", 24})
		local second = Utils.GenerateHtmlStr({str_rule, "new_common_24", 24})
		table.insert(firstSection, first)
		table.insert(secondSection, second)
	end
	return firstSection, secondSection
end

function TabSignView:SignRace()
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	ArenaMgr.isRegist = true
        	self.isRegist = true
        	self:UpdateUI()
        	ArenaMgr.arenaView:UnLockMark()
        	--
			TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ArenaRegist)
        end
	end
	if not self.isCross then
		Network.Send_A("arenaRegist", {}, Recv)
	else
		Network.Send_A("cross@arenaRegist", {}, Recv)
	end
end

return TabSignView