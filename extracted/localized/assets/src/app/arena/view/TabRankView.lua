local TabRankView = class("TabRankView")

function TabRankView:ctor(ui)
	self.ui = ui

	self.isRegist = false
	self.isCross = false
	--
	self.arenaID = nil
	self.arenaInfo = nil
	self.crossHonorListen = nil
	self.goldDaobiListen = nil
	--
	self.panel_info = wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
	self.panel_result = wolf.UnitUIMgr:GetUINode(self.ui, "panel_result")
	self.panel_shop = wolf.UnitUIMgr:GetUINode(self.ui, "panel_shop")
	self.panel_rank = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rank")
	self.prog_time  = wolf.UnitUIMgr:GetUINode(self.ui, "timer")
	self.box_rewards = wolf.UnitUIMgr:GetUINode(self.ui, "box_rewards")
	self.btn_left = wolf.UnitUIMgr:GetUINode(self.ui, "btn_left")
	self.btn_right = wolf.UnitUIMgr:GetUINode(self.ui, "btn_right")
	self.lbl_time = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time")
	self.panel_easy_win = wolf.UnitUIMgr:GetUINode(self.ui, "panel_easy_win")
	self.lbl_reward = wolf.UnitUIMgr:GetUINode(self.ui, "panel_easy_win/lbl_reward")
	self.btn_shop = wolf.UnitUIMgr:GetUINode(self.panel_shop, "panel_icon/btn")
	self.btn_rank = wolf.UnitUIMgr:GetUINode(self.panel_rank, "panel_icon/btn")
	self.btn_report = wolf.UnitUIMgr:GetUINode(self.ui, "btn_report")

	self.box_rewards:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:SetBoxItem(evt)  end)
	UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_rewards, 113)
	--
	self.btn_report:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		ArenaMgr.ShowReport(self.isCross)
	end)
	self.btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local shop_type = nil
		if self.isCross then
			shop_type = StoreMgr.GetAllStoreType().CrossServiceArena
		else
			shop_type = StoreMgr.GetAllStoreType().GloryStore
		end
		PageMgr.OpenMgr("StoreMgr", Common.Pack({shop_type}))
	end)
	self.btn_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		ArenaMgr.ShowRank(self.isCross)
	end)
	--
	self.ui:Hide()
end

function TabRankView:Start(isRegist, isCross)
	PageMgr.CloseStackViews()
	self.isRegist = isRegist and true or false
	self.isCross = isCross or false
	--
	if self.isCross then
		wolf.UnitUIMgr:GetUINode(self.btn_shop, "lbl_shop"):SetTextStr("arena_kf_fight_shop")
	else
		wolf.UnitUIMgr:GetUINode(self.btn_shop, "lbl_shop"):SetTextStr("arena_fight_shop")
	end
	--
	local function RefreshUI(arenaInfo)
		if arenaInfo then
			self.arenaInfo = ArenaMgr.arenaInfoCtrl:GetScoreInfo()
			self.rewardList = self.arenaInfo.levelRewardList
			self:UpdateUI()
			self.ui:Show()
			--
			if self.arenaInfo.isTurn and self.arenaInfo.needTurnRemind then
				self.arenaInfo.needTurnRemind = false
	            local msg_data = Common.DialogBox_Str2("arena_fight_lunkong_race_win")
	            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
	                Common.Pack("message_box_title", msg_data, nil, nil, function()
	                    PageMgr.CloseView()
						self:ShowLvNoticeUp()
	                end))
	        else	        	
				self:ShowLvNoticeUp()
			end
		end
	end
    self.arenaID = DoEvent.RequestEvent(Evt.Evt_Arena_Info, RefreshUI, self.isCross)
    --
    if self.isCross then
    	if not self.crossHonorListen then
	    	self.crossHonorListen = ValueModify.AddEventListen(ValueModify.type.duel, function()
	            self:UpdateCrossHonor()
	        end)
	    end
    	if not self.crossJuedouListen then
	    	self.crossJuedouListen = ValueModify.AddEventListen(ValueModify.type.juedou, function()
	            self:UpdateCrossJuedou()
	        end)
	    end
	else
	    if not self.goldDaobiListen then
			self.goldDaobiListen = ValueModify.AddEventListen(ValueModify.type.daobi, function()
		        self:UpdateDobi()
		    end)
		end
    end
end

function TabRankView:Over()
	if self.arenaInfo then
		self.arenaInfo.nextMatchLeftTime = -1
	end
    if self.crossHonorListen then
        ValueModify.RemoveEventListen(ValueModify.type.duel, self.crossHonorListen)
        self.crossHonorListen = nil
    end
    if self.crossJuedouListen then
        ValueModify.RemoveEventListen(ValueModify.type.juedou, self.crossJuedouListen)
        self.crossJuedouListen = nil
    end
    if self.goldDaobiListen then
        ValueModify.RemoveEventListen(ValueModify.type.daobi, self.goldDaobiListen)
        self.goldDaobiListen = nil
    end
	DoEvent.RemoveEvent(Evt.Evt_Arena_Info, self.arenaID)
	self.ui:Hide()
end

function TabRankView:UpdateUI()
	self:UpdateScoreInfo()
	self:UpdateRaceStatus()
	self:UpdateRaceCD()
	--
	self.box_rewards:SetItemNum(#self.rewardList)
	self.box_rewards:SetFirstItem(ArenaMgr.arenaInfoCtrl:GetFirstRewardIndex())
end

function TabRankView:ShowLvNoticeUp()
	print("---------- arena preLv --------------")
	print(ArenaMgr.ARENA_LV)
	if self.arenaInfo.level > ArenaMgr.ARENA_LV then
		PageMgr.OpenView("src.app.arena.view.NoticeUpView", Common.Pack(-1, self.arenaInfo.level, ArenaMgr.ARENA_LV), Common.Pack(ArenaMgr.ui_notice_up))
		ArenaMgr.ARENA_LV = self.arenaInfo.level
	end
end

function TabRankView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local btn 		= wolf.UnitUIMgr:GetUINode(ui, "btn")
    local icon 		= wolf.UnitUIMgr:GetUINode(btn, "icon")
    local img_bg 	= wolf.UnitUIMgr:GetUINode(btn, "img_bg")
    local img_shine = wolf.UnitUIMgr:GetUINode(btn, "img_shine")
    local lbl_lv 	= wolf.UnitUIMgr:GetUINode(img_bg, "lv")
    local lbl_lq 	= wolf.UnitUIMgr:GetUINode(img_bg, "lbl_lq")

    local rewardDef = self.rewardList[index]
    --
    img_shine:SetVisible(self.arenaInfo.level >= rewardDef.level)
    lbl_lq:SetVisible(self.arenaInfo.level >= rewardDef.level and not rewardDef.isReward)
    lbl_lv:SetTextStr("Lv."..rewardDef.level)
    lbl_lv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), rewardDef.level))
    local template = "new_common_black"
    if self.arenaInfo.level >= rewardDef.level and not rewardDef.isReward then
    	template = "new_common_24"
    end
    lbl_lv:SetTextTemplate(template)
    if self.arenaInfo.level >= rewardDef.level then
    	if rewardDef.isReward then
    		img_bg:SetImageInfo("leitai_jifen_dengji_dacheng")
    	else
    		img_bg:SetImageInfo("leitai_jifen_dengji_dacheng_dangqian")
    	end
    else
		img_bg:SetImageInfo("leitai_jifen_dengji_weidacheng")
    end
    UIicon.SetItem(icon, UIicon.BagItemInfo(rewardDef.rewardList[1]))

    local function GetReward()
    	if self.arenaInfo.level < rewardDef.level then
    		MessageInfo.ShowMsgError("arena_fight_reward_not_reach")
    	elseif rewardDef.isReward then
    		MessageInfo.ShowMsgError("arena_fight_already_lingqu")
    	else
    		self:GetReward(rewardDef.level, index)
    	end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, GetReward)
end
-- 更新玩家积分信息
function TabRankView:UpdateScoreInfo()
	local lbl_lv = wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_icon/bg_lv/lv")
	local icon   = wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_icon/icon")
	local lbl_win_cnt   = wolf.UnitUIMgr:GetUINode(self.panel_info, "lbl_win_cnt")
	local lbl_pt   = wolf.UnitUIMgr:GetUINode(self.panel_info, "lbl_pt")
	local lbl_glory = wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl_val")
	local lbl_rank = wolf.UnitUIMgr:GetUINode(self.panel_rank, "lbl_val")
	local lbl_currency = wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl_currency")

	if self.isCross then
		wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl_v_val"):SetTextStr("arena_kf_fight_honor")
		wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl2"):SetTextStr("arena_kf_fight_juedou")
		self:UpdateCrossHonor()
		self:UpdateCrossJuedou()
	else
		wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl_v_val"):SetTextStr("arena_fight_honor")
		wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl2"):SetTextStr("arena_fight_gold_currency")
		lbl_glory:SetTextStr(self.arenaInfo.glory)
		self:UpdateDobi()
	end

	icon:SetImageInfo(self.arenaInfo.levelPic)
	lbl_lv:SetTextStr(string.format(Utils.GetString("arena_fight_duanwei_lv"), self.arenaInfo.level))
	lbl_pt:SetTextStr(Utils.GenerateHtmlStr({self.arenaInfo.score, "new_zhanli2", 36}, {"/"..self.arenaInfo.nextLevelScore, "new_common", 36}))
	lbl_win_cnt:SetTextStr(self.arenaInfo.winCount)
	if 0 == self.arenaInfo.myRank then
		lbl_rank:SetTextStr("feat_no_rank")
	else
		lbl_rank:SetTextStr(self.arenaInfo.myRank)
	end
end

function TabRankView:UpdateRaceCD()
	local arce_finish = ArenaMgr.arenaInfoCtrl:IsArenaRaceEnd()
	self.lbl_time:SetVisible(not arce_finish)
	self.prog_time:SetVisible(not arce_finish)
	self.panel_easy_win:SetVisible(not arce_finish)
	wolf.UnitUIMgr:GetUINode(self.ui, "lbl_auto"):SetVisible(not arce_finish)
	wolf.UnitUIMgr:GetUINode(self.ui, "arena_race_finish"):SetVisible(arce_finish)
	if self.isCross then
		if self.arenaInfo.myRank <= 16 then
			wolf.UnitUIMgr:GetUINode(self.ui, "arena_race_finish"):SetTextStr("arena_kf_fight_finals_stage_2")
		else
			wolf.UnitUIMgr:GetUINode(self.ui, "arena_race_finish"):SetTextStr("arena_kf_fight_finals_stage_1")
		end
	end
	if not arce_finish then
		self.lbl_time:SetTextStr(string.format(Utils.GetString("arena_fight_enter_next_race_cd"), self.arenaInfo.nextRound))
		self:UpdateTimer()
		self.panel_easy_win:SetVisible(self.arenaInfo.isTurn)
		if self.arenaInfo.isTurn then
			if self.isCross then
				self.lbl_reward:SetTextStr(string.format(Utils.GetString("arena_kf_fight_easy_win_reward"), self.arenaInfo.turnScore, self.arenaInfo.turnGlory))
			else
				self.lbl_reward:SetTextStr(string.format(Utils.GetString("arena_fight_easy_win_reward"), self.arenaInfo.turnScore, self.arenaInfo.turnGlory))
			end
		end
	else
		if not self.isCross then
			-- ArenaMgr.ARENA_LV = 0
		end
	end
end

function TabRankView:UpdateTimer()
	if self.arenaInfo.nextMatchLeftTime ~= -1 then
		local leftTime = self.arenaInfo.nextMatchLeftTime
	    if leftTime > 0 then
	        self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
	        self.prog_time:SetProgressTime(3600*24)
	        self.prog_time:SetMaxNum(3600*24*1000)
	        self.prog_time:SetCurNum(leftTime, true)
	        self.prog_time:SetCurNum(0, false)
	        --
	        local function TimerOver()
	        	-- 重置战斗准备阵容数据（如果一轮轮空，下轮数据脏数据没有置空）
	        	BattleUIMgr.battle_preview_data = nil
	        	local function Callback(previewBattleData)
	        		if previewBattleData.isTurn then
	        			ArenaMgr.arenaInfoCtrl:ResetArenaInfo()
	        			self:Start(self.isRegist, self.isCross)
	        		else
	        			if not previewBattleData.fightInfoDto then
	        				print("###########################")
	        				print("战斗准备阵营预览-数据缺失")
	        				print("###########################")
		        			ArenaMgr.arenaInfoCtrl:ResetArenaInfo()
		        			self:Start()
	        			else
			        		local battleArrayData = {}
			        		battleArrayData.battleType = BattleConstants.BattleType.Arena
			        		PageMgr.CloseStackViews()
							PageMgr.OpenMgr("BattleUIMgr", Common.Pack(battleArrayData, nil, previewBattleData))
						end
					end
	        	end
	        	if not self.isCross then
	        		BattleUIMgr.PreviewBattle(BattleConstants.BattleType.Arena, nil, Callback)
	        	else
	        		-- BattleUIMgr.PreviewBattle(BattleConstants.BattleType.CrossArena, nil, Callback)
	        	end
	        end
	        self.prog_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
	    end
	    self.arenaInfo.nextMatchLeftTime = -1
	end
end

function TabRankView:UpdateRaceStatus()
	local recordList = self.arenaInfo.recordList

	for day, _tRecord in ipairs(recordList) do
		local panel_day = wolf.UnitUIMgr:GetUINode(self.panel_result, tostring(day))
		if not ArenaMgr.arenaInfoCtrl:IsJoinRace(day) then  -- 未报名参加
			for i = 1, 5 do
				local img_record = wolf.UnitUIMgr:GetUINode(panel_day, tostring(i))
				img_record:SetImageInfo("arena_4")
			end
		else
			for i, record in ipairs(_tRecord) do
				local img_record = wolf.UnitUIMgr:GetUINode(panel_day, tostring(i))
				img_record:SetImageInfo(record.result == 0 and "arena_1" or "arena_2")
			end
		end	
	end
	-- 当前正在进行的擂台战
	if not ArenaMgr.arenaInfoCtrl:IsArenaRaceEnd() then
		local day, turn =  ArenaMgr.arenaInfoCtrl:GetCurrTurn()
		wolf.UnitUIMgr:GetUINode(self.panel_result, day.."/"..turn):SetImageInfo("arena_3")
	end

	for i = 1, 3 do
		local lbl_day = wolf.UnitUIMgr:GetUINode(self.panel_result, i.."/lbl_day")
		lbl_day:SetTextStr(string.format(Utils.GetString("arena_fight_race_day"), tonumber(i)))
	end
end

function TabRankView:UpdateCrossHonor()
	print("HN:TabRankView:UpdateCrossHonor ----------------->")
	print(ValueModify.GetValue(ValueModify.type.duel))
	print("HN:TabRankView:UpdateCrossHonor ----------------->")
	wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl_val"):SetTextStr(ValueModify.GetValue(ValueModify.type.duel))
end

function TabRankView:UpdateDobi()
	print("HN:TabRankView:UpdateDobi ----------------->")
	print(ValueModify.GetValue(ValueModify.type.daobi))
	print("HN:TabRankView:UpdateDobi ----------------->")
	wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl_currency"):SetTextStr(ValueModify.GetValue(ValueModify.type.daobi) or 0)
end

function TabRankView:UpdateCrossJuedou()
	print("HN:TabRankView:UpdateCrossJuedou ----------------->")
	print(ValueModify.GetValue(ValueModify.type.juedou))
	print("HN:TabRankView:UpdateCrossJuedou ----------------->")
	wolf.UnitUIMgr:GetUINode(self.panel_shop, "lbl_currency"):SetTextStr(ValueModify.GetValue(ValueModify.type.juedou) or 0)
end

function TabRankView:GetReward(lv, idx)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
    		ArenaMgr.arenaInfoCtrl:SetRewardStatus(idx)
			self.arenaInfo = ArenaMgr.arenaInfoCtrl:GetScoreInfo()
			self.rewardList = self.arenaInfo.levelRewardList
			self.box_rewards:RefreshItem()
    		Utils.ShowRewards(self.rewardList[lv].rewardList)
        end
	end
	if not self.isCross then
		Network.Send_A("getArenaLevelReward", {level = lv}, Recv)
	else
		Network.Send_A("cross@getArenaLevelReward", {level = lv}, Recv)
	end
end

return TabRankView