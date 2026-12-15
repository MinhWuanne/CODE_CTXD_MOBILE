local TabFinalsView = class("TabFinalsView")

function TabFinalsView:ctor(ui)
	self.ui = ui

	self.finalID = nil
	self.finalInfo = nil
	self.timer = {}

	self.lbl_title 	 = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
	self.panel_dices = wolf.UnitUIMgr:GetUINode(self.ui, "panel_dices")
	self.panel_cd 	 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cd")
	self.prog_timer  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cd/prog_timer")
	self.lbl_cd  	 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cd/lbl_cd")
	self.lbl_stage   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cd/lbl_stage")
	self.lbl_rank    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_cd/lbl_rank")
	self.lbl_not_start= wolf.UnitUIMgr:GetUINode(self.ui, "panel_cd/lbl_not_start")
	self.panel_turns = wolf.UnitUIMgr:GetUINode(self.ui, "panel_turns")
	self.btn_dice 	 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/btn_dice")
	self.btn_reward  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/btn_reward")

	self.btn_dice:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		ArenaMgr.ShowGuessListView(function()
			self:UpdateDices()
			self:UpdateTurns()
		end)
	end)
	self.btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		ArenaMgr.ShowFinalRewardView()
	end)

	if ProductLine.UseNation == "Korea" then
		self.btn_dice:Hide()
		self.btn_reward:SetLocalPos(cc.p(-5, -327))
		wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/c2"):Hide()
		wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns/c1"):SetLocalPos(cc.p(-17, -335))
	end
	--
	self.ui:Hide()
end

function TabFinalsView:Start(isRegist, isCross)
	local function RefreshUI(finalInfo)
		if finalInfo then
			self.finalInfo = finalInfo
			self:UpdateUI()
		else
			print("crossArena-final-fail")
		end
		--
		self.ui:Show()
	end
    self.finalID = DoEvent.RequestEvent(Evt.Evt_Arena_Final_Info, RefreshUI)
    --
    AppUser.AddPush("push@arenaWatchStart", "TabFinalsView", function(pushData) self:PushFunc(pushData, "WATCHBATTLE") end)
    AppUser.AddPush("push@arenaGroupFinish", "TabFinalsView", function(pushData) self:PushFunc(pushData, "GROUPFINISH") end)
    AppUser.AddPush("push@arenaFinalGroupChange", "TabFinalsView", function(pushData) self:PushFunc(pushData, "GROUPCHANGE") end)
    AppUser.AddPush("push@arenaMatchState", "TabFinalsView", function(pushData) self:PushFunc(pushData, "MATCHSTATE") end)
end

function TabFinalsView:Over()
    AppUser.RemovePush("push@arenaWatchStart", "TabFinalsView")
    AppUser.RemovePush("push@arenaGroupFinish", "TabFinalsView")
    AppUser.RemovePush("push@arenaFinalGroupChange", "TabFinalsView")
    AppUser.RemovePush("push@arenaMatchState", "TabFinalsView")
    --
	self.prog_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
	DoEvent.RemoveEvent(Evt.Evt_Arena_Final_Info, self.finalID)
	for _, timer in ipairs(self.timer) do
		wolf.TimerMgr:GetInstance():RemoveTimer(timer)
	end
	self.timer = {}
	self.ui:Hide()
end

function TabFinalsView:UpdateUI()
	--
	self:UpdateTitle()
	self:UpdateTurns()
	self:UpdateDices()
	self:UpdateTimer()
end

function TabFinalsView:UpdateTitle()
	self.lbl_not_start:SetVisible(0==self.finalInfo.stage)
	self.lbl_cd:SetVisible(0~=self.finalInfo.stage)
	self.prog_timer:SetVisible(0~=self.finalInfo.stage)
	--
	if self.finalInfo.stage == 0 then
		-- 当前处在积分赛阶段
		self.lbl_stage:SetTextStr("")
	else
		if self.finalInfo.stage == 1 then			
			if not self.finalInfo.isStopStake then
				if self.finalInfo.myStage == 0 then
					self.lbl_stage:SetTextStr("arena_kf_fight_finals_stage_1")
				else
					self.lbl_stage:SetTextStr("arena_kf_fight_finals_stage_2")
				end
			else
				if self.finalInfo.isFinish then
					self.lbl_stage:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage)..Utils.GetString("arena_kf_fight_finals_stage_4"))
				else
					self.lbl_stage:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage)..Utils.GetString("arena_kf_fight_finals_stage_3"))
				end
			end
		else
			if not self.finalInfo.isStopStake then
				self.lbl_stage:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage-1)..Utils.GetString("arena_kf_fight_finals_stage_6"))
			else
				if self.finalInfo.isFinish then
					if self.finalInfo.stage < 4 then
						if self.finalInfo.stage > self.finalInfo.myStage then
							-- 未晋级
							self.lbl_stage:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage-1)..Utils.GetString("arena_kf_fight_finals_stage_6"))
						else
							-- 晋级
							self.lbl_stage:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage-1)..Utils.GetString("arena_kf_fight_finals_stage_5"))
						end
					else
						self.lbl_stage:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage)..Utils.GetString("arena_kf_fight_finals_stage_4"))
					end
				else
					self.lbl_stage:SetTextStr(Utils.GetString("arena_kf_fight_finals_race_"..self.finalInfo.stage)..Utils.GetString("arena_kf_fight_finals_stage_3"))
				end
			end
		end
	end
	--
	if self.finalInfo.myFinalRank > 0 then
		self.lbl_rank:SetTextStr(string.format(Utils.GetString("arena_kf_fight_finals_rank"), self.finalInfo.myFinalRank))
		self.lbl_not_start:SetVisible(false)
		self.lbl_cd:SetVisible(false)
		self.prog_timer:SetVisible(false)
	elseif 4==self.finalInfo.stage and 0==self.finalInfo.myStage and self.finalInfo.isFinish then
		self.lbl_not_start:SetVisible(false)
		self.lbl_cd:SetVisible(false)
		self.prog_timer:SetVisible(false)
	else
	end
end

-- 每轮对战
function TabFinalsView:UpdateTurns()
	local groupList = ArenaMgr.finalInfoCtrl:GetGroupList()
	for i=1, 15 do
		self:UpdateTurnItem(i, groupList[i])
	end
end

function TabFinalsView:UpdateTurnItem(index, info)
	--
	local turnItem 	   = wolf.UnitUIMgr:GetUINode(self.panel_turns, tostring(index))
	local btn 		   = wolf.UnitUIMgr:GetUINode(turnItem, "btn")
	local shine 	   = wolf.UnitUIMgr:GetUINode(turnItem, "shine")
	local panel_status = wolf.UnitUIMgr:GetUINode(turnItem, "panel_status")
	local bg 		   = wolf.UnitUIMgr:GetUINode(turnItem, "bg")
	--
	if index >= 1 and index <= 12 then 
		bg:SetImageInfo("kuafu_bisai_bg1")
	elseif index >= 13 and index <= 14 then
		bg:SetImageInfo("kuafu_bisai_bg2")
	else
		bg:SetImageInfo("kuafu_bisai_bg3")
	end
	--
	if info then
		--
		for _, v in ipairs({"att", "def"}) do
			local name = wolf.UnitUIMgr:GetUINode(turnItem, "name_"..v)
			local pt = wolf.UnitUIMgr:GetUINode(turnItem, "pt_"..v)
			local stake = wolf.UnitUIMgr:GetUINode(turnItem, "stake_"..v)
			name:SetTextStr(info[v.."Name"])
			pt:SetTextStr(info[v.."WinCount"])
			name:SetTextTemplate(info[v.."Win"] and "new_biwu2" or "new_biwu3")
			pt:SetTextTemplate(info[v.."Win"] and "new_biwu2" or "new_biwu3")
			stake:SetVisible(info.myStakeUniqueId == info[v.."UniqueId"])
			--
			if PlayerData.uniqueId == info[v.."UniqueId"] and info.stage == self.finalInfo.myStage then
				name:SetTextTemplate("new_zhanli2")
			end
		end
		shine:SetVisible(info.stage>=self.finalInfo.stage)
		--
		local icon 		 = wolf.UnitUIMgr:GetUINode(panel_status, "icon")
		local lbl_status = wolf.UnitUIMgr:GetUINode(panel_status, "lbl_status")
		if info.previewBattle then
			panel_status:Show()
			icon:SetImageInfo("kuafu_bisai_icon_zhandou")
			lbl_status:SetTextStr("arena_kf_fight_finals_status_2")
		elseif info.canWatch then
			panel_status:Show()
			icon:SetImageInfo("kuafu_bisai_icon_chakan")
			lbl_status:SetTextStr("arena_kf_fight_finals_status_1")
		else
			panel_status:Hide()
		end
	end
	--
	btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if info then
			if info and info.canWatch then
				PageMgr.EnterScene("BattleScene", Common.Pack(info.battleId, nil, nil, BattleConstants.BattleType.CrossArenaReplay))
			elseif info and info.stage < self.finalInfo.stage then
				if ProductLine.UseNation ~= "Korea" then
					ArenaMgr.ShowGuessDetailView(info.groupId, function()
						self:UpdateDices()
						self:UpdateTurns()
					end)
				end
			else
				if info and info.previewBattle then
					MessageInfo.ShowMsgError("arena_kf_fight_race_prepare")
				elseif info and info.stage > self.finalInfo.stage then
					MessageInfo.ShowMsgError("arena_kf_fight_cannot_group")
				elseif info and info.stage >= 4 and info.isFinish then
					local tips = Utils.GetString("arena_kf_fight_finals_race_4")..Utils.GetString("arena_kf_fight_finals_stage_4")
					MessageInfo.ShowMsgError(tips)
				else
					MessageInfo.ShowMsgError("arena_kf_fight_cannot_watch")
				end
			end
		else
			MessageInfo.ShowMsgError("arena_kf_fight_cannot_group")
		end
	end)
end

-- 骰子
function TabFinalsView:UpdateDices()
	local groupList = ArenaMgr.finalInfoCtrl:GetGroupList()
	for i = 1, 15 do
		self:UpdateDiceItem(i, groupList[i])
	end
end

function TabFinalsView:UpdateDiceItem(idx, info)
	local dice = wolf.UnitUIMgr:GetUINode(self.panel_dices, tostring(idx))
	local btn = wolf.UnitUIMgr:GetUINode(dice, "btn")
	local img_dice = wolf.UnitUIMgr:GetUINode(dice, "btn/dice")
	--
	if not info or info.stage ~= self.finalInfo.stage then
		dice:SetVisible(false)
	else
		if info.stakeState then
			img_dice:SetImageFileInfo("Data/Art/UI_new/ui_arena.plist")
			img_dice:SetImageInfo("kuafu_bisai_icon_tuozi")
		end
	end
	dice:SetVisible(info~=nil and not info.isStopStake and ProductLine.UseNation ~= "Korea")
	btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		ArenaMgr.ShowGuessDetailView(info.groupId, function()
			self:UpdateDices()
			self:UpdateTurns()
		end)
	end)
	--
	-- dice:SetVisible(ProductLine.UseNation ~= "Korea")
end

function TabFinalsView:UpdateTimer()
	if self.finalInfo.nextMatchLeftTime ~= -1 and self.finalInfo.stage > 0 then
		local leftTime = self.finalInfo.nextMatchLeftTime
	    if leftTime > 0 then
	        self.prog_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
	        self.prog_timer:SetProgressTime(3600*24)
	        self.prog_timer:SetMaxNum(3600*24*1000)
	        self.prog_timer:SetCurNum(leftTime, true)
	        self.prog_timer:SetCurNum(0, false)
	        --
	        local function TimerOver()
	        	-- local groupList = ArenaMgr.finalInfoCtrl:GetGroupListByStage(self.finalInfo.stage)
	        	-- for _, info in ipairs(groupList) do
	        	-- 	info.previewBattle = true
	        	-- end
	        	-- self:UpdateTurns()
	        	-- 倒计时结束后时间需要重置
	        	-- ArenaMgr.finalInfoCtrl:ResetFinalInfo()
	        	-- self:Start()
	        end
	        self.prog_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
	    end
	    self.finalInfo.nextMatchLeftTime = -1
	end	
end

function TabFinalsView:PushFunc(pushData, tag)
	local function Callback()
		if tag == "WATCHBATTLE" or tag == "GROUPCHANGE" then
			local info, idx = ArenaMgr.finalInfoCtrl:GetGroupInfoById(pushData.data.groupId)
			self:UpdateTurnItem(idx, info)
			self:UpdateDiceItem(idx, info)
			self:UpdateTitle()
		elseif tag == "GROUPFINISH" then
			self:Start()
		elseif tag == "MATCHSTATE" then
			ArenaMgr.finalInfoCtrl:SetNextMatchTime(pushData.data.nextMatchLeftTime)
			self:UpdateTimer()
		end
		local timer = table.remove(self.timer, 1)
		timer = nil
	end
	self.timer[#self.timer+1] = Utils.Delay(Callback, 0.03)
end

return TabFinalsView