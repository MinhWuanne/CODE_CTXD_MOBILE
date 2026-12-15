local TeamTaskView = class("TeamTaskView")

function TeamTaskView:ctor()
	self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/teamTask.layout")
	self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root")
	self.panel_btn = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btn")
	self.panel_city = wolf.UnitUIMgr:GetUINode(self.ui, "panel_city")
	self.btn_rule = wolf.UnitUIMgr:GetUINode(self.ui, "btn_rule")
	self.btn_close = wolf.UnitUIMgr:GetUINode(self.ui, "btn_close")
	self.btn_create = wolf.UnitUIMgr:GetUINode(self.panel_btn, "btn_create")
	self.btn_join = wolf.UnitUIMgr:GetUINode(self.panel_btn, "btn_join")
	self.btn_list = wolf.UnitUIMgr:GetUINode(self.panel_btn, "btn_list")
	self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.img_hero = wolf.UnitUIMgr:GetUINode(self.ui, "clip/hero")
	self.rich_num = wolf.UnitUIMgr:GetUINode(self.ui, "rich_num")
	--
	self.panel_btn:Hide()
	self.panel_city:Hide()
	--
	self.teamTaskInfo = nil
	self.taskType = nil
	self.heroConfig = {
		[1] = {
			hero = "guojia",
			scale = 66,
			flipx = false,
			pos = cc.p(365, 228),
		},
		[2] = {
			hero = "zhugeliang",
			scale = 60,
			flipx = true,
			pos = cc.p(314, 103),
		},
		[3] = {
			hero = "zhouyu",
			scale = 66,
			flipx = true,
			pos = cc.p(395, 205),
		},
	}
	--
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
		self:SetBoxItem(event)
	end)
	self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		local first, second = UIHelper.GetRule("team_task_rule_", 5)
		PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
	end)
	self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
	UIbtn.MakeBtn(self.btn_create, "team_join_info_11", function()
		TeamMgr.CreateTeam(function()
			MessageInfo.ShowMsgNormal("team_join_info_13")
			self:RequestInfo()
		end)
	end)
	UIbtn.MakeBtn(self.btn_join, "team_join_info_10", function()
		TeamMgr.QuickJoin(function()
			self:RequestInfo()
		end)
	end)
	UIbtn.MakeBtn(self.btn_list, "team_join_info_27", function()
		PageMgr.CloseStackView("TeamTaskView")
		if UnLockMgr.GetUnLockState(UnLock.ZDRW) then
			PageMgr.OpenMgr("TeamMgr")
		else
			MessageInfo.ShowMsgError(UnLockMgr.GetUnLockDesc(UnLock.ZDRW))
		end
	end)
	--
	self.modal = Utils.AddModal(self.ui)
	self.ui:Hide()
end

function TeamTaskView:Start(taskType)
	self.taskType = taskType
	--
	self:RequestInfo()
end

function TeamTaskView:Over()
	Utils.RemoveModal(self.modal, true)
	local heroData = self.heroConfig[PlayerData.force]
	wolf.CreatureMgr:GetInstance():RemoveFileImage(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", heroData.hero, heroData.hero))
	wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/teamTask.layout")
end

function TeamTaskView:RequestInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	self.teamTaskInfo = recv_data.data
        	self.taskNum = self.teamTaskInfo.taskNum
        	self._tRewardId = string.split(self.teamTaskInfo.reward, ",")
        	self:UpdateUI()
        	self.box:SetItemNum(#self.teamTaskInfo.taskRewards)
        	self.ui:Show()
        else
        	PageMgr.CloseView()
        end
    end	
	Network.Send_A("teamTask@getPlayerTeamTaskInfo", {taskType = self.taskType}, Recv)
end

function TeamTaskView:UpdateUI()
	local heroData = self.heroConfig[PlayerData.force]
    self.img_hero:SetImageFileInfo(string.format("Data/Art/Creature/hero/%s.CreaExport/%s_character_data.creature_pack", heroData.hero, heroData.hero))
    self.img_hero:SetImageInfo("default")
    self.img_hero:SetLocalScale(cc.p(heroData.flipx and -1 or 1, 1))
    self.img_hero:SetImageScale(heroData.scale)
    self.img_hero:SetLocalPos(heroData.pos)
    --
    self.rich_num:SetTextStr(string.format(Utils.GetString("team_join_info_7"), self.teamTaskInfo.taskNum))
	self.panel_btn:SetVisible(not self.teamTaskInfo.hasTeam)
	self.panel_city:SetVisible(self.teamTaskInfo.hasTeam and self.teamTaskInfo.eastAttackWestTask.hasWorldArea)
	if self.teamTaskInfo.hasTeam then
		wolf.UnitUIMgr:GetUINode(self.ui, "talk/rich_talk"):SetTextStr("team_join_info_5")
		if self.teamTaskInfo.eastAttackWestTask.hasWorldArea then
			for i = 1, 2 do
				local city = wolf.UnitUIMgr:GetUINode(self.panel_city, "city"..i)
				local data = self.teamTaskInfo.eastAttackWestTask["worldArean"..i.."Force"]
				city:SetVisible(nil~=data)
				if data then
					local btn_pos = wolf.UnitUIMgr:GetUINode(city, "btn_pos")
					local prog_timer = wolf.UnitUIMgr:GetUINode(city, "prog_timer")
					local name = wolf.UnitUIMgr:GetUINode(city, "name")
					local icon_city = wolf.UnitUIMgr:GetUINode(city, "city")
					--
					name:SetTextStr(self.teamTaskInfo.eastAttackWestTask["worldArean"..i.."Name"])
					local forceId = WCityMgr.GetCityOwner(self.teamTaskInfo.eastAttackWestTask["worleArea"..i.."Id"])
					name:SetTextTemplate(Utils.GetForceFontTemplate(forceId))
	    			icon_city:SetImageInfo(WCityMgr.GetCityTerrain(self.teamTaskInfo.eastAttackWestTask["worleArea"..i.."Id"]))
				    if self.teamTaskInfo.eastAttackWestTask.leftTime > 0 then
				        prog_timer:SetProgressTime(self.teamTaskInfo.eastAttackWestTask.leftTime/1000)
				    end
				    prog_timer:SetMaxNum(self.teamTaskInfo.eastAttackWestTask.leftTime/1000)
				    prog_timer:SetCurNum(self.teamTaskInfo.eastAttackWestTask.leftTime/1000, true)
				    prog_timer:SetCurNum(0, false)
				    UIbtn.MakeBtn(btn_pos, "world_catch_hint7", function()
				        PageMgr.CloseStackView("TeamTaskView")
				        WViewMgr.MoveTo(WRoadMgr.GetCityPos(self.teamTaskInfo.eastAttackWestTask["worleArea"..i.."Id"]), true)
				        WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(self.teamTaskInfo.eastAttackWestTask["worleArea"..i.."Id"]), cc.p(0, 120)), 5)
				    end)
				end
			end
		else
			wolf.UnitUIMgr:GetUINode(self.ui, "talk/rich_talk"):SetTextStr("team_join_info_26")
		end
	end
end

function TeamTaskView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local particle = wolf.UnitUIMgr:GetUINode(ui, "particle")
    local num = wolf.UnitUIMgr:GetUINode(ui, "bg_num/num")
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local circle = wolf.UnitUIMgr:GetUINode(ui, "circle")
    local bar = wolf.UnitUIMgr:GetUINode(ui, "bar")
    local img_chest = wolf.UnitUIMgr:GetUINode(btn, "chest")

    local data = self.teamTaskInfo.taskRewards[index]

	local needNum = data.needNum
	if index > 1 then
		needNum = needNum - self.teamTaskInfo.taskRewards[index-1].needNum
	end
    if self.taskNum >= needNum then
    	self.taskNum = self.taskNum - needNum
    	bar:SetPercentage(1, true)
    	circle:SetVisible(true)
    else
    	bar:SetPercentage(self.taskNum/needNum, true)
    	circle:SetVisible(false)
    	self.taskNum = self.taskNum - data.needNum
    	if self.taskNum < 0 then self.taskNum = 0 end
    end
    particle:SetVisible((false==table.indexof(self._tRewardId, tostring(data.id))) and self.teamTaskInfo.taskNum >= data.needNum)
    img_chest:SetImageInfo("worldChest"..index)
    num:SetTextStr(data.needNum)
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
    	if self.teamTaskInfo.taskNum < data.needNum then
    		PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(data.items, RewardsState.unavailable, "mission_reward_chest", "", DialogSign.none))
		elseif false ~= table.indexof(self._tRewardId, tostring(data.id)) then
			PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(data.items, RewardsState.received, "mission_reward_chest", "", DialogSign.none))
		else
    		self:GetTaskReward(self.taskType, data.id)
		end
    end)
end

function TeamTaskView:GetTaskReward(taskType, id, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	Utils.ShowRewards(recv_data.data.rewards)
        	table.insert(self._tRewardId, tostring(id))
        	--
        	self.taskNum = self.teamTaskInfo.taskNum
        	self.box:RefreshItem()
            if callback then
                callback()
            end
            self:UpdateRwdIconRp()
        else
        	PageMgr.CloseView()
        end
    end
    Network.Send_A("teamTask@getTeamTaskReward", {taskType = taskType, id = id}, Recv)
end

function TeamTaskView:UpdateRwdIconRp()
	local visible = false
	for k,data in pairs(self.teamTaskInfo.taskRewards) do
		if self.teamTaskInfo.taskNum >= data.needNum and false == table.indexof(self._tRewardId, tostring(data.id)) then
			visible = true
			break
		end
	end
    WZdrwMgr.UpdateRp1State(visible)
end
	
return TeamTaskView