local TabRuleIntro = class("TabRuleIntro")

function TabRuleIntro:ctor(ui)
	self.ui = ui

	self.requestID = nil
	self.div_reward = nil
	self.chest_w   = 205
	self.cur_len = 0
	self.max_len = 0
	self.canFight = false
	self.timer = nil
    self.CHEST_STATE = {UNREACH = 0, REACH = 1, OPEN = 2}
	--
	self.ruleInfo = nil
	-- self.divisions = nil

	self.icon_dw 	  = wolf.UnitUIMgr:GetUINode(self.ui, "img_flag/icon_dw")
	self.panel_intro  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")
	self.panel_status = wolf.UnitUIMgr:GetUINode(self.ui, "panel_status")
	self.panel_pro 	  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_pro")
	self.panel_map 	  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_map")
	self.panel_result = wolf.UnitUIMgr:GetUINode(self.ui, "panel_result")
	self.btn_rule 	  = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
	self.btn_reward   = wolf.UnitUIMgr:GetUINode(self.ui, "btn_reward")
	self.btn_enter    = wolf.UnitUIMgr:GetUINode(self.ui, "battle")
	self.btn_shop     = wolf.UnitUIMgr:GetUINode(self.ui, "btn_shop")

	self.cd1	  	  = wolf.UnitUIMgr:GetUINode(self.panel_status, "cd1")
	self.cd2	  	  = wolf.UnitUIMgr:GetUINode(self.panel_status, "cd2")

	self.btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().CrossServiceNationTask}))
	end)
	self.btn_enter:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if self.ruleInfo.action == "taskStart" or self.ruleInfo.action == "taskEnd" then
			PageMgr.EnterScene("CrossScene")
		else
			MessageInfo.ShowMsgError("world_kfgz_not_opened")
		end
	end)
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = UIHelper.GetRule("world_kfgz_rule_", 7)
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
	end)
	self.btn_reward:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenView("src.app.kfgzEntrance.view.KFDivisionView", Common.Pack(self.ruleInfo.forceDivList), Common.Pack(KFGZEntranceMgr.ui_div))
	end)
	--
	self.ui:Hide()
end

function TabRuleIntro:Start()
    local function RefreshUI(ruleInfo)
    	if not ruleInfo then
            print("--- server error ---")
        else
        	self.ruleInfo = KFGZEntranceMgr.ruleCtrl:GetKFRuleInfo()
        	-- self.divisions = KFGZEntranceMgr.ruleCtrl:GetDivisonsByDiv(self.ruleInfo.div)
			--
			self:UpdateUI()
			self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_CrossFight_Rule, RefreshUI)
	--
	AppUser.AddPush("push@cross", "TabRuleIntro", function(pushInfo) self:PushFunc(pushInfo) end)
end

function TabRuleIntro:Over()
	if self.ruleInfo then
		self.ruleInfo.cd = -1
	end
	--
	DoEvent.RemoveEvent(Evt.Evt_CrossFight_Rule, self.requestID)
	--
	AppUser.RemovePush("push@cross", "TabRuleIntro")
	if self.div_reward then
		Network.Remove_B(self.div_reward)
	end
	if self.timer then
		wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
		self.timer = nil
	end
	self.div_reward = nil
	self.requestID = nil
	self.ui:Hide()
end

function TabRuleIntro:UpdateUI()
	self:UpdateIntro()
	self:SetFightStatus()
	self:UpdateEnterStatus()
	self:UpdateForceDis()
	-- self:UpdateDivRewardRed()
	--
	-- wolf.UnitUIMgr:GetUINode(self.panel_pro, "lbl_div"):SetTextStr(self.ruleInfo.myDivName)
	self.icon_dw:SetImageInfo(KFGZEntranceMgr.GetImageByLevel(self.ruleInfo.div))
end

function TabRuleIntro:UpdateEnterStatus()
	-- self.btn_enter:SetUIState(self.ruleInfo.action == "taskStart" or self.ruleInfo.action == "taskEnd")
	wolf.UnitUIMgr:GetUINode(self.btn_enter, "img_guang"):SetVisible(self.ruleInfo.action == "taskStart" or self.ruleInfo.action == "taskEnd")
end

function TabRuleIntro:UpdateIntro()
    wolf.UnitUIMgr:GetUINode(self.panel_intro, "intro_1"):SetTextStr(string.format(Utils.GetString("world_kfgz_intro_1"), self.ruleInfo.score))
    wolf.UnitUIMgr:GetUINode(self.panel_intro, "intro_2"):SetTextStr(string.format(Utils.GetString("world_kfgz_intro_2"), self.ruleInfo.divName))
    if self.ruleInfo.toNextDivScore <= 0 then
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "intro_3"):SetTextStr(string.format(Utils.GetString("world_kfgz_intro_5"), self.ruleInfo.nextDivName))
    else
        wolf.UnitUIMgr:GetUINode(self.panel_intro, "intro_3"):SetTextStr(string.format(Utils.GetString("world_kfgz_intro_3"), self.ruleInfo.toNextDivScore, self.ruleInfo.nextDivName))
    end    
end
-- 势力分配
function TabRuleIntro:UpdateForceDis()
	for forceId, force in ipairs({"a", "b", "c"}) do
		local name = wolf.UnitUIMgr:GetUINode(self.ui, string.format("zhucheng/%s/name", forceId))
		local img_benguo = wolf.UnitUIMgr:GetUINode(self.ui, string.format("zhucheng/%s/img_benguo", forceId))
		--
        if self.ruleInfo.action == "init" or self.ruleInfo.action == "turnStart" then
            name:SetTextStr("world_kfgz_capital_4")
            img_benguo:SetVisible(false)
        else
    		local _t = string.split(self.ruleInfo.turn[force.."NationUid"], "#")
    		local o_server, o_forceId = tonumber(_t[1]), tonumber(_t[2])
    		img_benguo:SetVisible((PlayerData.force == o_forceId) and (PlayerData.serverId == o_server))
    		local force_name = self.ruleInfo.turn[force.."ServerName"]..'-'..Utils.GetString(Utils.GetNationName(o_forceId))
    		local template = Utils.GetForceFontTemplate(forceId)
    		name:SetTextStr(string.format(Utils.GetString("world_kfgz_capital_"..forceId), template, force_name))
        end
	end
end
-- 每个赛季每轮的积分及结果
function TabRuleIntro:UpdateTurnPoint()
	local recordList = self.ruleInfo.recordList

	for day, _tRecord in ipairs(recordList) do
		local panel_day = wolf.UnitUIMgr:GetUINode(self.panel_result, tostring(day))
		if not KFGZEntranceMgr.ruleCtrl:IsJoinRace(day) then  -- 未报名参加
			for i = 1, 5 do
				local img_record = wolf.UnitUIMgr:GetUINode(panel_day, tostring(i))
				img_record:SetImageInfo("kfgz_pt_4")
			end
		else
			for i, record in ipairs(_tRecord) do
				local img_record = wolf.UnitUIMgr:GetUINode(panel_day, tostring(i))
				img_record:SetImageInfo(record.result == 0 and "kfgz_pt_1" or "kfgz_pt_2")
			end
		end	
	end
	-- 当前正在进行的擂台战
	if not KFGZEntranceMgr.ruleCtrl:IsArenaRaceEnd() then
		local day, turn =  KFGZEntranceMgr.ruleCtrl:GetCurrTurn()
		wolf.UnitUIMgr:GetUINode(self.panel_result, day.."/"..turn):SetImageInfo("kfgz_pt_3")
	end
end

function TabRuleIntro:SetFightStatus()
    print("----------TabRuleIntro:SetFightStatus----------")
    print(self.ruleInfo.cd)
    print(self.ruleInfo.action)
    print("----------TabRuleIntro:SetFightStatus----------")
	if self.ruleInfo.cd >= 0 then
		local node_cd = nil
		if self.ruleInfo.action == "taskStart" then
			node_cd = self.cd2
			wolf.UnitUIMgr:GetUINode(self.panel_status, "lbl_status"):SetTextStr("world_kfgz_fight_going")
			self.cd2:Show()
			self.cd1:Hide()
		elseif self.ruleInfo.action == "turnStart" or
                self.ruleInfo.action == "taskEnd" or
                self.ruleInfo.action == "turnEnd" or
                self.ruleInfo.action == "init" then
			node_cd = self.cd1
			if self.ruleInfo.action == "turnStart" then
				wolf.UnitUIMgr:GetUINode(self.panel_status, "lbl_status"):SetTextStr("world_kfgz_fight_opening")
			elseif self.ruleInfo.action == "taskEnd" then
				wolf.UnitUIMgr:GetUINode(self.panel_status, "lbl_status"):SetTextStr("world_kfgz_fight_getting")
			elseif self.ruleInfo.action == "turnEnd" or self.ruleInfo.action == "init" then
				wolf.UnitUIMgr:GetUINode(self.panel_status, "lbl_status"):SetTextStr("world_kfgz_fight_next_open")
			end
			self.cd2:Hide()
			self.cd1:Show()
		end
		if node_cd then
			local leftTime = self.ruleInfo.cd
		    node_cd:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
		    node_cd:SetProgressTime(3600*24)
		    node_cd:SetMaxNum(3600*24*1000)
		    node_cd:SetCurNum(leftTime, true)
		    node_cd:SetCurNum(0, false)
		    local function TimerOver()
		        node_cd:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
		        -- self:UpdateEnterStatus()
		    end
		    node_cd:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
		end
	end
end

function TabRuleIntro:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.divisions[index]
    --
    local btn 	   = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local lbl_name = wolf.UnitUIMgr:GetUINode(ui, "lbl_name")
    local lbl_num  = wolf.UnitUIMgr:GetUINode(btn, "lbl_num")
    local img_gou  = wolf.UnitUIMgr:GetUINode(btn, "img_gou")
    local img_bx   = wolf.UnitUIMgr:GetUINode(btn, "img_bx")
    --
    lbl_name:SetTextStr(data.name)
    lbl_num:SetTextStr(data.score)
    img_gou:SetVisible(data.beReward)
    -- img_bx:SetImageInfo()
    local function GetDivReward()
    	if data.beReward then
    		PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(data.rewards, RewardsState.received, "mission_reward_chest", "", DialogSign.none))
    	else
    		if data.score > self.ruleInfo.recordScore then
    			PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(data.rewards, RewardsState.unavailable, "mission_reward_chest", "", DialogSign.none))
    		else
    			self:GetDivReward(data.division)
    		end
    	end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, GetDivReward)
end

function TabRuleIntro:GetDivReward(div)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	KFGZEntranceMgr.ruleCtrl:SetDivRewardStatus(div, true)
        	self.box_chest:RefreshItem()
        	Utils.ShowRewards(recv_data.data.rewards)
        end
	end
	self.div_reward = Network.Send_B("cross@getDivisionReward", {division = div}, Recv)
end

function TabRuleIntro:UpdateDivRewardRed()
	wolf.UnitUIMgr:GetUINode(self.btn_reward, "img_red"):SetVisible(KFGZEntranceMgr.ruleCtrl:CanReward())
end


function TabRuleIntro:PushFunc(pushInfo)
	local function Delay()
		-- if pushInfo.data.action == "taskStart" then
	        --
	        self.ruleInfo = KFGZEntranceMgr.ruleCtrl:GetKFRuleInfo()
	        if self.ruleInfo then
	        	self:SetFightStatus()
	        	self:UpdateEnterStatus()
                self:UpdateForceDis()
	        end
		-- end
		self.timer = nil
	end
	if not self.timer then
		self.timer = Utils.Delay(Delay, 0.1)
	end
end

return TabRuleIntro