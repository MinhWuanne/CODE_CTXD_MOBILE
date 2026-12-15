local TeamView = class("TeamView")

function TeamView:ctor(ui)
	self.ui = ui
	--
	self.requestId = nil
	--
	self.box 		= wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.btn_join 	= wolf.UnitUIMgr:GetUINode(self.ui, "btn_join")
	self.btn_create = wolf.UnitUIMgr:GetUINode(self.ui, "btn_create")
	--
	UIbtn.MakeBtn(self.btn_join, "team_join_info_10", function()
		TeamMgr.QuickJoin(function(isJoin)
            if true == isJoin then
                -- self.teamList = TeamMgr.teamCtrl:GetTeamList()
                -- self.box:RefreshItem()
                MessageInfo.ShowMsgNormal("team_join_info_25")
                PageMgr.CloseMgr()
            else
            end
		end)
	end)
	UIbtn.MakeBtn(self.btn_create, "team_join_info_11", function()
		TeamMgr.CreateTeam(function()
			self.teamList = TeamMgr.teamCtrl:GetTeamList()
			self.box:SetItemNum(#self.teamList)
			MessageInfo.ShowMsgNormal("team_join_info_13")
            PageMgr.CloseMgr()
		end)
	end)
	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
		self:SetBoxItem(event)
	end)
end

function TeamView:Start()
    local function RefreshUI(teamList)
    	if 0 == teamList then
            print("--- server error ---")
        else
        	self.teamList = teamList
			--
			self.box:SetItemNum(#self.teamList)
			self.ui:Show()
        end
    end
    self.requestId = DoEvent.RequestEvent(Evt.Evt_Team_List, RefreshUI)
    --
    AppUser.AddPush("push@teamInfo", "TeamView", function(pushData) self:PushFunc(pushData) end)
end

function TeamView:Over()
	DoEvent.RemoveEvent(Evt.Evt_Team_List, self.requestId)
    --
    AppUser.RemovePush("push@teamInfo", "TeamView")
	self.ui:Hide()
end

function TeamView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.teamList[index]
    --
    local rich_fp  = wolf.UnitUIMgr:GetUINode(ui, "rich_fp")
    local btn_join = wolf.UnitUIMgr:GetUINode(ui, "btn_join")
    local img_apply = wolf.UnitUIMgr:GetUINode(ui, "img_apply")
    img_apply:SetVisible(data.isApply)
    btn_join:SetVisible(not data.isApply)
    rich_fp:SetTextStr(string.format(Utils.GetString("team_join_info_1"), Utils.NumberFormat(data.fightPower)))
    for i = 1, 3 do
    	local icon = wolf.UnitUIMgr:GetUINode(ui, "icon_"..i)
    	local info = data.member[i]
        local on_btn = UIicon.GetNodeUserInBtnTop(icon, false)
    	if not info then
			local child = on_btn:GetChildByName("none_plus")
			if not child then
    			local panel_btn_plus = wolf.UnitUIMgr:CreateUITemplate("panel_btn_plus")
                panel_btn_plus:SetUIState(false)
    			panel_btn_plus:SetCreateRenderLayer(true)
    			panel_btn_plus:SetRenderLayer(14)
    			panel_btn_plus:SetLocalPos(cc.p(12, 12))
				panel_btn_plus:SetNodeName("none_plus")
				on_btn:AddChild(panel_btn_plus)
			end
    	end
        on_btn:SetVisible(nil==info)
    	UIicon.SetItem(icon, UIicon.PlayerInfoData(info or {}))
    end
    --
    local function Join()
    	TeamMgr.ApplyTeam(data.teamId, function(isJoin)
            if isJoin then
                MessageInfo.ShowMsgNormal("team_join_info_25")
                PageMgr.CloseMgr()
            else
                self.teamList = TeamMgr.teamCtrl:GetTeamList()
                self.box:RefreshItem()
            end
    	end)
    end
    UIbtn.MakeBtn(btn_join, "team_join_info_12", Join)
end

function TeamView:RefreshTeam()
    self.teamList = TeamMgr.teamCtrl:GetTeamList()
    self.box:RefreshItem()
end

function TeamView:PushFunc(pushData)
    local data = pushData.data
    --
    MessageInfo.ShowMsgNormal("team_join_info_25")
    PageMgr.CloseMgr()
end

return TeamView