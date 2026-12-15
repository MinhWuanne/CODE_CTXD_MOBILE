local TeamInfoView = class("TeamInfoView")

function TeamInfoView:ctor(ui)
	self.ui = ui

	self.teamInfo = nil

	self.rich_fp = wolf.UnitUIMgr:GetUINode(self.ui, "rich_fp")
	self.btn_select = wolf.UnitUIMgr:GetUINode(self.ui, "btn_select")
	self.btn_list = wolf.UnitUIMgr:GetUINode(self.ui, "btn_list")
	self.btn_quit = wolf.UnitUIMgr:GetUINode(self.ui, "btn_quit")
	self.img_yes = wolf.UnitUIMgr:GetUINode(self.btn_select, "img_yes")
	self.img_red = wolf.UnitUIMgr:GetUINode(self.btn_list, "img_red")
	--
	self.img_yes:Hide()
	--
	self.btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		TeamMgr.SetAutoJoin(function(isAutoJoin)
			self.teamInfo.isAutoJoin = isAutoJoin
			self.img_yes:SetVisible(isAutoJoin)
		end)
	end)
	self.btn_list:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.OpenView("src.app.team.view.TeamApplyListView", Common.Pack(nil), Common.Pack(TeamMgr.ui_list))
	end)
	UIbtn.MakeBtn(self.btn_quit, "team_join_info_15", function()
		self:LeaveTeam()
	end)
end

function TeamInfoView:Start(teamInfo)
	self.teamInfo = teamInfo
	self:UpdateUI()
	self.ui:Show()
	--
    AppUser.AddPush("push@teamMemberOut", "TeamInfoView", function(pushData) self:PushFunc(pushData, "MEMOUT") end)
    AppUser.AddPush("push@teamNewApply", "TeamInfoView", function(pushData) self:PushFunc(pushData, "RED") end)
end

function TeamInfoView:Over()
	self.ui:Hide()
	--
    AppUser.RemovePush("push@teamMemberOut", "TeamInfoView")
    AppUser.RemovePush("push@teamNewApply", "TeamInfoView")
end

function TeamInfoView:Intent()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	local hasTeam = recv_data.data.hasTeam
        	if hasTeam then
				self.teamInfo = recv_data.data
				self:UpdateUI()
        	end
        else  
        end
    end
    Network.Send_A("team@getPlayerTeam", {}, Recv)
end

function TeamInfoView:UpdateUI()
	self.img_yes:SetVisible(self.teamInfo.isAutoJoin)
	self.rich_fp:SetTextStr(string.format(Utils.GetString("team_join_info_4"), Utils.NumberFormat(self.teamInfo.fightPower)))
	self:SetListRedVisible(self.teamInfo.applyNum>0)
	--
	-- 我自己是否是队长
	local IsCaptain = false
	if self.teamInfo.member[1] then
		IsCaptain = self:IsCaptain(1, self.teamInfo.member[1].uniqueId)
	end
	wolf.UnitUIMgr:GetUINode(self.ui, "lbl"):SetVisible(IsCaptain)
	wolf.UnitUIMgr:GetUINode(self.ui, "btn_select"):SetVisible(IsCaptain)
	self.btn_list:SetVisible(IsCaptain)
	for i = 1, 3 do
		local player = wolf.UnitUIMgr:GetUINode(self.ui, "player_"..i)
		local btn_del = wolf.UnitUIMgr:GetUINode(player, "btn_del")
		local btn_look = wolf.UnitUIMgr:GetUINode(player, "btn_look")
		local lbl_name = wolf.UnitUIMgr:GetUINode(player, "lbl_name")
		local lbl_fp = wolf.UnitUIMgr:GetUINode(player, "lbl_fp")
		local hero = wolf.UnitUIMgr:GetUINode(player, "hero")
		local icon_role = wolf.UnitUIMgr:GetUINode(player, "icon_role")
		--
		local info = self.teamInfo.member[i]
		for i = 0, player:GetChildNum()-1 do
			player:GetChildAt(i):SetVisible(nil~=info)
		end
		if not info then
		else
			Utils.SetHeroFrameAction(hero, info.pic)
			lbl_name:SetTextStr(info.playerName)
			lbl_fp:SetTextStr(Utils.NumberFormat(info.fightPower))
			if 1 == i then
				btn_del:Hide()
			else
				btn_del:SetVisible(IsCaptain)
			end
			icon_role:SetImageInfo(i==1 and "zudui_icon_duizhang" or "zudui_icon_duiyuan")
			--
			btn_del:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
				self:DelTeamPlayer(info.uniqueId, i)
			end)
			btn_look:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
            	UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.CROSS_ARENA, info.uniqueId, info.serverId)
			end)
		end
		wolf.UnitUIMgr:GetUINode(player, "img_btn/btn"):SetUIState(false)
		wolf.UnitUIMgr:GetUINode(player, "img_btn"):SetVisible(nil == info)
		wolf.UnitUIMgr:GetUINode(player, "hero"):SetVisible(nil ~= info)
	end
end

function TeamInfoView:SetListRedVisible(visible)
	self.img_red:SetVisible(visible)
	WZdrwMgr.UpdateRp2State(visible)
end
-- 自己是否是队长
function TeamInfoView:IsCaptain(idx, uniqueId)
	return (1 == idx) and (uniqueId == PlayerData.uniqueId)
end

function TeamInfoView:DelTeamPlayer(uniqueId, idx)
	local function Callback()
		table.remove(self.teamInfo.member, idx)
		local fightPower = 0
		for i, info in ipairs(self.teamInfo.member) do
			fightPower = fightPower + info.fightPower
		end
		self.teamInfo.fightPower = fightPower
		self:UpdateUI()
	end
	TeamMgr.DelTeamPlayer(uniqueId, Callback)
end

function TeamInfoView:LeaveTeam()
	local function Callback()
		-- local fightPower = 0
		-- for i, info in ipairs(self.teamInfo.member) do
		-- 	if info.uniqueId == PlayerData.uniqueId then
		-- 		table.remove(self.teamInfo.member, i)
		-- 	else
		-- 		fightPower = fightPower + info.fightPower
		-- 	end
		-- end
		-- self.teamInfo.fightPower = fightPower
		-- self:UpdateUI()
		MessageInfo.ShowMsgNormal("team_join_info_16")
		PageMgr.CloseMgr()
	end
	TeamMgr.LeaveTeam(Callback)
end

function TeamInfoView:PushFunc(pushData, tag)
	local data = pushData.data
	--
	if "MEMOUT" == tag then
		if data.isFire then
			-- 被踢出队伍
			if data.outPlayerUniqueId == PlayerData.uniqueId then
				MessageInfo.ShowMsgNormal("team_join_info_21")
				--
				PageMgr.CloseMgr()
			else
				MessageInfo.ShowMsgNormal(string.format(Utils.GetString("team_join_info_22"), data.outPlayerName))
				--
				self:Intent()
			end
		else
			if data.outPlayerUniqueId == PlayerData.uniqueId then
				MessageInfo.ShowMsgNormal("team_join_info_16")
				PageMgr.CloseMgr()
			else
				MessageInfo.ShowMsgNormal(string.format(Utils.GetString("team_join_info_23"), data.outPlayerName))
				--
				self:Intent()
			end
		end
	elseif "RED" == tag then
		self.teamInfo.applyNum = self.teamInfo.applyNum + 1
		self.img_red:SetVisible(self.teamInfo.applyNum>0)
	end
end

return TeamInfoView