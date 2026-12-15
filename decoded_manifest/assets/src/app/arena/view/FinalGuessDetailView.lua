local FinalGuessDetailView = class("FinalGuessDetailView", require("src.app.common.view.UIDialogNew"))

function FinalGuessDetailView:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

	self.ui = ui

	self.finalStakeID = nil
	self.groupId = nil
	self.selectUniqueId = ""
	self.detailInfo = nil

	self.btn_left 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.btn_right 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
	self.con_status = wolf.UnitUIMgr:GetUINode(self.ui, "con_status")
	self.race_info 	= wolf.UnitUIMgr:GetUINode(self.ui, "race_info")
	self.left 		= wolf.UnitUIMgr:GetUINode(self.ui, "left")
	self.right 		= wolf.UnitUIMgr:GetUINode(self.ui, "right")
	--
	self.lbl_title 	= wolf.UnitUIMgr:GetUINode(self.race_info, "lbl_title")
	self.prog_timer = wolf.UnitUIMgr:GetUINode(self.race_info, "prog_timer")
	self.lbl_score  = wolf.UnitUIMgr:GetUINode(self.race_info, "lbl_score")
	self.lbl_dia    = wolf.UnitUIMgr:GetUINode(self.con_status, "0/lbl_dia")
	self.btn_confirm= wolf.UnitUIMgr:GetUINode(self.con_status, "0/btn_confirm")

	self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchStack("LEFT")
	end)
	self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchStack("RIGHT")
	end)
	UIbtn.MakeBtn(self.btn_confirm, "arena_kf_fight_finals_guess_confirm", function()
		self:ConfirmGuess()
	end)
end

function FinalGuessDetailView:Start(groupId, callback)
    self.super.Start(self, self.ui, "arena_kf_fight_finals_guess", true, true, false)

    self.groupId = groupId
    self.callback = callback
    --
    local function RefreshUI(finalStakeInfo)
        self.finalStakeInfo = finalStakeInfo

        self:UpdateUI()
        self:UpdateTimer()
        --
        self.ui:Show()
    end
    self.finalStakeID = DoEvent.RequestEvent(Evt.Evt_Arena_Final_Stake_Info, RefreshUI)
end

function FinalGuessDetailView:Over()
	self.selectUniqueId = ""
	self.finalStakeInfo.stakeStopLeftTime_detail = -1
    DoEvent.RemoveEvent(Evt.Evt_Arena_Final_Stake_Info, self.finalStakeID)
	UICreature.Release("FinalGuessDetailView")
    self.super.Over(self)
end

function FinalGuessDetailView:UpdateUI()
	local info, idx, cnt = ArenaMgr.finalStackInfoCtrl:GetStakeByGroupId(self.groupId)
	if not info then return end

	self.detailInfo = info

	if idx <= 1 then
		self.btn_left:SetUIState(false)
		self.btn_right:SetUIState(cnt>1)
	elseif idx >= cnt then
		self.btn_right:SetUIState(false)
		self.btn_left:SetUIState(cnt>1)
	else
		self.btn_right:SetUIState(true)
		self.btn_left:SetUIState(true)
	end

	self.lbl_title:SetTextStr("arena_kf_fight_finals_race_"..info.stage)
	self.lbl_dia:SetTextStr(self.finalStakeInfo.stakeAmount)
	self.lbl_score:SetTextStr(info.attWinCount .. ":" .. info.defWinCount)
	--
	self.con_status:Show()
	-- if info.myStakeUniqueId ~= "" or not info.myStakeUniqueId then
		if info.stakeState == -1 then
			self.con_status:SetIndex(0)
		elseif info.stakeState == 0 then
			self.con_status:SetIndex(3)
		elseif info.stakeState == 1 then
			self.con_status:SetIndex(1)
		elseif info.stakeState == 2 then
			self.con_status:SetIndex(2)
		elseif info.stakeState == -2 then
			self.con_status:SetIndex(4)
		end
	-- else
	-- 	self.con_status:SetIndex(0)
	-- end
	self.prog_timer:SetVisible(info.stakeState == -1)
	wolf.UnitUIMgr:GetUINode(self.race_info, "lbl_time"):SetVisible(info.stakeState == -1)

	for _, v in ipairs({"att", "def"}) do
		local child = wolf.UnitUIMgr:GetUINode(self.ui, v)
		local btn_detail = wolf.UnitUIMgr:GetUINode(child, "btn_detail")
		local img_hero = wolf.UnitUIMgr:GetUINode(child, "img_hero")
		local img_select = wolf.UnitUIMgr:GetUINode(child, "img_select")
		local lbl_win = wolf.UnitUIMgr:GetUINode(child, "info_bg/lbl_win")
		local lbl_name = wolf.UnitUIMgr:GetUINode(child, "info_bg/lbl_name")
		local lbl_lv = wolf.UnitUIMgr:GetUINode(child, "info_bg/lbl_lv")
		local lbl_fp = wolf.UnitUIMgr:GetUINode(child, "info_bg/lbl_fp")
		local btn_select = wolf.UnitUIMgr:GetUINode(child, "info_bg/btn_select")
		local img_gou = wolf.UnitUIMgr:GetUINode(child, "info_bg/btn_select/img_gou")

		lbl_name:SetTextStr(info[v.."PlayerName"])
		lbl_lv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), info[v.."Lv"]))
		lbl_fp:SetTextStr(string.format(Utils.GetString("battle_army_fightPower"), Utils.NumberFormat(info[v.."FightPower"])))
		--
		btn_select:SetVisible(info.myStakeUniqueId=="")
		lbl_win:SetVisible(info.myStakeUniqueId=="")
		img_gou:SetVisible(info.myStakeUniqueId~="")
		img_select:SetVisible(info.myStakeUniqueId and info.myStakeUniqueId == info[v.."UniqueId"])
		if  info.myStakeUniqueId~=nil and info.myStakeUniqueId~="" then
			self.selectUniqueId = info.myStakeUniqueId
		end
		--
		local champ_id = HeroConfig.GetHeroInfoByName(info[v.."HeroPic"])
		UICreature.Set("FinalGuessDetailView", img_hero, false, champ_id, HeroConfig.TARGET.Card, "att"==v, cc.p(0, 0), false)
		img_hero:SetLocalScale(0.56)

		btn_detail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
	        UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.CROSS_ARENA, info[v.."UniqueId"], info[v.."ServerId"])
		end)
	end
	--
	local btn_select1 = wolf.UnitUIMgr:GetUINode(self.ui, "att/info_bg/btn_select")
	local btn_select2 = wolf.UnitUIMgr:GetUINode(self.ui, "def/info_bg/btn_select")
	local img_gou1 = wolf.UnitUIMgr:GetUINode(btn_select1, "img_gou")
	local img_gou2 = wolf.UnitUIMgr:GetUINode(btn_select2, "img_gou")
	btn_select1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if info.stakeState == -1 then
			if not img_gou1:IsVisible() then
				img_gou1:SetVisible(true)
				img_gou2:SetVisible(false)
			end
			self.selectUniqueId = info.attUniqueId
		end
	end)
	btn_select2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if info.stakeState == -1 then
			if not img_gou2:IsVisible() then
				img_gou2:SetVisible(true)
				img_gou1:SetVisible(false)
			end
			self.selectUniqueId = info.defUniqueId
		end
	end)
end

function FinalGuessDetailView:UpdateTimer()
    if self.finalStakeInfo.stakeStopLeftTime_detail ~= -1 then
        local leftTime = self.finalStakeInfo.stakeStopLeftTime_detail
        if leftTime >= 0 then
            self.prog_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.prog_timer:SetProgressTime(3600*24)
            self.prog_timer:SetMaxNum(3600*24*1000)
            self.prog_timer:SetCurNum(leftTime, true)
            self.prog_timer:SetCurNum(0, false)
            --
            local function TimerOver()
                self.canStake = false
            end
            self.prog_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
        end
        self.finalStakeInfo.stakeStopLeftTime_detail = -1
    end 
end

function FinalGuessDetailView:SwitchStack(dir)
	local _, idx, cnt = ArenaMgr.finalStackInfoCtrl:GetStakeByGroupId(self.groupId)
	if "LEFT" == dir then
		if idx > 1 then
			self.selectUniqueId = ""
			idx = idx - 1
			self.groupId = ArenaMgr.finalStackInfoCtrl:GetStakeByIdx(idx).groupId
		end
	elseif "RIGHT" == dir then
		if idx < cnt then
			self.selectUniqueId = ""
			idx = idx + 1
			self.groupId = ArenaMgr.finalStackInfoCtrl:GetStakeByIdx(idx).groupId
		end
	end
	self:UpdateUI()
end

function FinalGuessDetailView:ConfirmGuess()
	if self.groupId and self.selectUniqueId ~= "" then
		local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	ArenaMgr.finalStackInfoCtrl:SetUniqueIdByGroupId(self.groupId, self.selectUniqueId)
	        	ArenaMgr.finalInfoCtrl:SetStakeState(self.groupId, self.selectUniqueId)
	        	self:UpdateUI()
				if self.callback then
					self.callback()
				end
	        	--
				TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.CrossArenaGuess)
	        end
		end
		Network.Send_A("cross@arenaDoStake", {groupId = self.groupId, winPlayerUniqueId = self.selectUniqueId, stage = self.detailInfo.stage}, Recv)
	else
		MessageInfo.ShowMsgError("arena_kf_fight_select_player")
	end
end

return FinalGuessDetailView