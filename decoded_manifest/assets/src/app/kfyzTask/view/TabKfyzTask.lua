local TabKfyzTask = class("TabKfyzTask")

function TabKfyzTask:ctor(ui)
	self.ui = ui
	--
	self.requestId = nil
	self.taskInfo = nil
	self.taskList = nil
	self.rewardList = nil
	self.isExped = false

	self.lbl_target 	= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_target")
	self.lbl_rate 		= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_rate")
	self.lbl_title 		= wolf.UnitUIMgr:GetUINode(self.ui, "lbl_title")
	self.prog_timer 	= wolf.UnitUIMgr:GetUINode(self.ui, "prog_timer")
	self.panel_info 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
	self.panel_rewards 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_rewards")
	self.btn_rule1 		= wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule1")
	self.btn_rule2 		= wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule2")
	--
	self.btn_rule1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = UIHelper.GetRule("kfyz_result_rule_", 4)
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
	end)
	--
	self.btn_rule2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = UIHelper.GetRule("kfyz_result_task_rule_", 4)
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
	end)
	--
	self.ui:Hide()
end

function TabKfyzTask:Start()
    local function RefreshUI(taskInfo)
    	if not taskInfo then
            print("--- server error ---")
        else
        	self.taskInfo = taskInfo
			self.taskList = self.taskInfo.taskList
			self.rewardList = self.taskInfo.rewardList
			self.isExped = self.taskInfo.isExped
			--
			self:UpdateUI()
			self.ui:Show()
        end
    end
    self.requestId = DoEvent.RequestEvent(Evt.Evt_Kfyz_Task_Info, RefreshUI)
end

function TabKfyzTask:Over()
	DoEvent.RemoveEvent(Evt.Evt_Kfyz_Task_Info, self.requestId)
	self.ui:Hide()
end

function TabKfyzTask:UpdateUI()
    self:UpdateTitle()
	self:UpdateTaskInfo()
	self:UpdateRewards()
	--
	self.lbl_rate:SetTextStr(string.format(Utils.GetString("kfyz_result_info_28"), KfyzTaskMgr.yzInfoCtrl:GetRewardRatio()))
	self.lbl_target:SetTextStr(KfyzTaskMgr.yzInfoCtrl:GetTargetIntro())
end

function TabKfyzTask:UpdateTitle()
	self.lbl_title:SetTextStr(self.taskInfo.taskName)
    if self.taskInfo.leftMilsec>0 then
        self.prog_timer:SetProgressTime(self.taskInfo.leftMilsec/1000)
		self.prog_timer:SetMaxNum(self.taskInfo.leftMilsec)
		self.prog_timer:SetCurNum(self.taskInfo.leftMilsec, true)
		self.prog_timer:SetCurNum(0, false)
	else
		self.prog_timer:SetPercentage(0, true)
    end
end

function TabKfyzTask:UpdateTaskInfo()
	for i = 1, 3 do
		self:UpdateNationInfo(i)
	end
	self:UpdateYzArmyInfo()
end

function TabKfyzTask:UpdateNationInfo(forceId)
	local panel_force = wolf.UnitUIMgr:GetUINode(self.panel_info, Utils.GetForceName(forceId))
	local particle 	  = wolf.UnitUIMgr:GetUINode(panel_force, "particle")
	local btn_recv 	  = wolf.UnitUIMgr:GetUINode(panel_force, "btn_recv")
	local achive 	  = wolf.UnitUIMgr:GetUINode(panel_force, "achive")
	local fail 	  	  = wolf.UnitUIMgr:GetUINode(panel_force, "fail")
	local bar 	  	  = wolf.UnitUIMgr:GetUINode(panel_force, "bar")
	local prog_bar 	  = wolf.UnitUIMgr:GetUINode(panel_force, "bar/prog_bar")
	local lbl_die 	  = wolf.UnitUIMgr:GetUINode(panel_force, "lbl_die")
	local lbl_capital = wolf.UnitUIMgr:GetUINode(panel_force, "lbl_capital")
	local lbl_nation  = wolf.UnitUIMgr:GetUINode(panel_force, "lbl_nation")
	local img_bg 	  = wolf.UnitUIMgr:GetUINode(panel_force, "img_bg")
	local lbl_reward  = wolf.UnitUIMgr:GetUINode(btn_recv, "lbl_reward")
	local open  	  = wolf.UnitUIMgr:GetUINode(btn_recv, "open")
	local close  	  = wolf.UnitUIMgr:GetUINode(btn_recv, "close")
	--
	local data = nil
	--
	if self.isExped then -- 是否同盟軍
		data = self.taskList.yz[forceId+1]
		achive:SetVisible(false)
		fail:SetVisible(not data.completed and self.taskInfo.taskState == WNTaskMgr.STATE.OVER)
		lbl_reward:SetTextStr("kfyz_result_info_7")
	else
		data = self.taskList.sc[forceId+1]
		fail:SetVisible(false)
		achive:SetVisible(data.completed and self.taskInfo.taskState == WNTaskMgr.STATE.OVER)
		lbl_reward:SetTextStr("kfyz_result_info_5")
	end
	--
	if not data then return end
	--
	lbl_die:SetVisible(0==data.currVal)
	bar:SetVisible(0~=data.currVal)
	lbl_capital:SetVisible(0~=data.currVal)
	if 0==data.currVal then
		lbl_die:SetTextStr(string.format(Utils.GetString("kfyz_result_info_6"), Utils.GetString(Utils.GetNationCapital(forceId))))
	else
		prog_bar:SetPercentage(data.currVal/data.needVal, true)
		lbl_capital:SetTextStr(Utils.GetNationCapital(forceId))
	end
	lbl_nation:SetTextStr(Utils.GetAreaName2(forceId))
	img_bg:SetImageInfo("guojiarenwu_xiangrui_guojia_bg"..forceId)
	--
	open:SetVisible(2==data.rewardState)
	close:SetVisible(2~=data.rewardState)
	particle:SetVisible(-1==data.rewardState)
	local function RecvReward()
		self:ShowRewardBox(data.requestId, data.rewardState, data.rewards, function()
			data.rewardState = 2
			open:SetVisible(2==data.rewardState)
			close:SetVisible(2~=data.rewardState)
			particle:SetVisible(-1==data.rewardState)
		end)
	end
	btn_recv:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, RecvReward)
end

function TabKfyzTask:UpdateYzArmyInfo()
	local panel_exped = wolf.UnitUIMgr:GetUINode(self.panel_info, "panel_exped")
	local particle    = wolf.UnitUIMgr:GetUINode(panel_exped, "particle")
	local btn_reward  = wolf.UnitUIMgr:GetUINode(panel_exped, "btn_reward")
	local lbl_reward  = wolf.UnitUIMgr:GetUINode(btn_reward, "lbl_reward")
	local prog_bar 	  = wolf.UnitUIMgr:GetUINode(panel_exped, "bar/prog_bar")
	--
	local data = nil
	if self.isExped then -- 是否同盟軍
		data = self.taskList.yz[1]
		lbl_reward:SetTextStr("kfyz_result_info_5")
	else
		data = self.taskList.sc[1]
		lbl_reward:SetTextStr("kfyz_result_info_18")
	end
	--
	prog_bar:SetPercentage(data.currVal/data.needVal, true)
	--
	particle:SetVisible(data.rewardState==-1)
	local function RecvReward()
		self:ShowRewardBox(data.requestId, data.rewardState, data.rewards, function()
			data.rewardState = 2
			particle:SetVisible(data.rewardState==-1)
		end)
	end
	btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, RecvReward)
end

function TabKfyzTask:UpdateRewards()
	local lbl_force = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "lbl_force")
	if self.isExped then
		lbl_force:SetTextStr("kfyz_result_info_2")
	else
		lbl_force:SetTextStr(string.format(Utils.GetString("kfyz_result_info_21"), Utils.GetString(Utils.GetAreaName(PlayerData.force))))
	end
	--
	self:UpdateBaseRewards()
	self:UpdateExtraRewards()
end

function TabKfyzTask:UpdateBaseRewards()
	for i = 1, 2 do
		local icon_reward = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "base_reward/reward_"..i)
		local reward = self.taskInfo.rewardList.basic[1].rewards[i]
		icon_reward:SetVisible(nil~=reward)
		if reward then
			UIicon.SetItem(icon_reward, UIicon.ItemDataWithTips(reward))
		end
	end
	--
	local img_recv = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "base_reward/img_recv")
	local btn_recv = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "base_reward/btn_recv")
	local function RecvReward()
		KfyzTaskMgr.GetNationTaskReward(self.taskInfo.rewardList.basic[1].requestId, function()
			self.taskInfo.rewardList.basic[1].rewardState = 2
			img_recv:SetVisible(true)
			btn_recv:SetVisible(false)
		end)
	end
	UIbtn.MakeBtn(btn_recv, "san_slg_ui_btn_lingqu", RecvReward)
	if -1 == self.taskInfo.rewardList.basic[1].rewardState then
		UIbtn.ActiveBtn(btn_recv)
	else
		UIbtn.ForbidBtn(btn_recv)
	end
	img_recv:SetVisible(2 == self.taskInfo.rewardList.basic[1].rewardState)
	btn_recv:SetVisible(2 ~= self.taskInfo.rewardList.basic[1].rewardState)
end

function TabKfyzTask:UpdateExtraRewards()
	for i = 1, 2 do
		local icon_reward = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "extra_reward/reward_"..i)
		local reward = self.taskInfo.rewardList.extra[1].rewards[i]
		icon_reward:SetVisible(nil~=reward)
		if reward then
			UIicon.SetItem(icon_reward, UIicon.ItemDataWithTips(reward))
		end
	end
	--
	local img_recv = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "extra_reward/img_recv")
	local btn_recv = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "extra_reward/btn_recv")
	local lbl_extra = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "extra_reward/lbl_extra")
	local lbl_extra_tip = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "extra_reward/lbl_extra_tip")
	local lbl_prog = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "extra_reward/lbl_prog")
	--
	local function RecvReward()
		KfyzTaskMgr.GetNationTaskReward(self.taskInfo.rewardList.extra[1].requestId, function()
			self.taskInfo.rewardList.extra[1].rewardState = 2
			img_recv:SetVisible(true)
			btn_recv:SetVisible(false)
		end)
	end
	UIbtn.MakeBtn(btn_recv, "san_slg_ui_btn_lingqu", RecvReward)
	--
	if not self.isExped then
		lbl_extra:SetTextStr("kfyz_result_info_19")
		lbl_extra_tip:SetTextStr("kfyz_result_info_17")
		lbl_prog:SetTextStr(self.taskInfo.rewardList.extra[1].completed and "kfyz_result_info_20" or "")
		lbl_prog:SetTextTemplate("new_ts2")
	else
		lbl_extra:SetTextStr("kfyz_result_info_13")
		lbl_extra_tip:SetTextStr("kfyz_result_info_15")
		lbl_prog:SetTextStr(string.format(Utils.GetString("kfyz_result_info_14"), self.taskInfo.rewardList.extra[1].currVal.."/"..self.taskInfo.rewardList.extra[1].needVal))
		lbl_prog:SetTextTemplate("new_ts4")
	end
	--
	if -1 == self.taskInfo.rewardList.extra[1].rewardState then
		UIbtn.ActiveBtn(btn_recv)
	else
		UIbtn.ForbidBtn(btn_recv)
	end
	img_recv:SetVisible(2 == self.taskInfo.rewardList.extra[1].rewardState)
	btn_recv:SetVisible(2 ~= self.taskInfo.rewardList.extra[1].rewardState)
end

function TabKfyzTask:ShowRewardBox(id, rewardState, rewardList, callback)
    if 1 == rewardState or 0 == rewardState then
		PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.unavailable, "mission_reward_chest", "", DialogSign.none))
	elseif 2 == rewardState then
		PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.received, "mission_reward_chest", "", DialogSign.none))
    elseif -1 == rewardState then
    	KfyzTaskMgr.GetNationTaskReward(id, callback)
    end
end

return TabKfyzTask