local NationKjktTask = class("NationKjktTask")

function NationKjktTask:ctor()
	self.panel_root = MainUI.GetPanelByKey("nation_task")
    self.ui = wolf.UnitUIMgr:GetUINode(self.panel_root, "gscc")

	-- self.kjktInfo = nil
	self.isfinish = false

    self.task1    	= wolf.UnitUIMgr:GetUINode(self.ui, "p_1")
    self.task2 	  	= wolf.UnitUIMgr:GetUINode(self.ui, "p_2")
    self.btn_pos 	= wolf.UnitUIMgr:GetUINode(self.task1, "btn_p")
    self.btn_click  = wolf.UnitUIMgr:GetUINode(self.task1, "btn_c")
    self.mubiao  	= wolf.UnitUIMgr:GetUINode(self.task1, "mubiao")
    self.clock      = wolf.UnitUIMgr:GetUINode(self.task1, "clock")
    self.img_red    = wolf.UnitUIMgr:GetUINode(self.task1, "img_red")

    self.mubiao:Hide()
    self.btn_click:Hide()
    self.clock:Hide()
    self.btn_pos:Hide()
    self.task1:Show()
    self.task2:Hide()
    --
	UIbtn.MakeBtn(self.btn_pos, "world_ui_weizhi", function()
        if PageMgr.IsInWorldScene() then
            self:OnClickSearch()
        else
            local sceneName = PageMgr.GetCurSceneName()
            PageMgr.EnterScene(sceneName, nil, function()
                Utils.Delay(function()
                    self:OnClickSearch()
                end,0.7)
            end)
        end
	end)
	--
    local function OpenNationalTaskUI()
        PageMgr.OpenMgr("NationTaskMgr")
    end
    self.btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenNationalTaskUI)
    self.tag = WTag.TASK_KJKT
    local push_name = "push@nationTaskRequestChange"
    if WGroupMgr.IsInCFT() then
        self.tag = WTag.TASK_CROSS_KJKT
        push_name = "ovo@push@TaskRequestChange"
    end

    AppUser.AddPush(push_name, "NationKjktTask", function(pushData) self:_PushFunc(pushData) end)
end

function NationKjktTask:Start(data)
	-- self.kjktInfo = WNTaskMgr.nationTaskData:GetNationTaskInfo(WTag.TASK_KJKT)
	-- self:UpdateUI()
    --
    --
    self:ShowSimpleView(data)
    self.task1:Show()
    self.ui:Show()
end

function NationKjktTask:Over()
    local push_name = "push@nationTaskRequestChange"
    if WGroupMgr.IsInCFT() then
        push_name = "ovo@push@TaskRequestChange"
    end
    AppUser.RemovePush(push_name, "NationKjktTask")
    self.ui:Hide()
end

function NationKjktTask:ShowSimpleView(data)
    data = data["taskData"..self.tag]
    local canReward = data.canReward
    local node = MainUI.GetPanelByKey("feat")
    if  WNTaskMgr.STATE.OVER == data.taskState and type(canReward) == "nil" then
        canReward = node:IsVisible()
    end
	self.img_red:SetVisible(canReward)
	wolf.UnitUIMgr:GetUINode(self.btn_click, "img_icon_bg/img"):SetImageInfo("task_expan")
    --
    if WNTaskMgr.STATE.DOING == data.taskState then    	
	    self.mubiao:Show()
	    self.btn_click:Show()
	    self.clock:Show()
	    self.btn_pos:Show()
        --
        self.mubiao:SetTextStr(Utils.GenerateHtmlStr(
            {data.requestTarget or "world_task_kjkt_mubiao", "new_common2_18"},
            {string.format("%d/%d", data.currVal, data.needVal), "new_common2_18"}
        ))
        --
        wolf.UnitUIMgr:GetUINode(self.btn_click, "label"):SetTextStr(Utils.GenerateHtmlStr(
            {"world_task_kjkt_title", "new_common2_24"},
            {string.format("(%d/%d)", data.turn, data.turnCount), "new_common2_24"}
        ))
        --
        WNTaskMgr.SetTimerUI(
            wolf.UnitUIMgr:GetUINode(self.clock, "clock/nromal/timer"), 
            wolf.UnitUIMgr:GetUINode(self.clock, "clock/red/timer_ex"), 
            data.leftMilsec, 
            data.totalMilsec)
    elseif WNTaskMgr.STATE.OVER == data.taskState then
        self.btn_click:Show()
        self.mubiao:Show()
        --
        wolf.UnitUIMgr:GetUINode(self.btn_click, "label"):SetTextStr(Utils.GenerateHtmlStr(
            {Utils.GetString("world_task_kjkt_title"), "new_common2_24"}
        ))
        self.mubiao:SetTextStr(Utils.GenerateHtmlStr(
            {"(" .. Utils.GetString("san_slg_common_over") .. ")", "new_common2_18"}
        ))
        self.btn_pos:Hide()
        self.clock:Hide()
        self.img_red:SetVisible(true)
    end
    self.ui:Show()
end

function NationKjktTask:OnClickSearch()
    if self.isfinish then return end
    self.isfinish = true
    WCityMgr.SearchEnemyCity(function()
        self.isfinish = false
        GuideMgr.CheckShow()
    end)
end

function NationKjktTask:_PushFunc(pushData)
    local info = pushData.data
    self.mubiao:SetTextStr(Utils.GenerateHtmlStr(
        {"world_task_kjkt_mubiao", "new_common2_18"},
        {string.format("%d/%d", info.currVal, info.needVal), "new_common2_18"}
    ))
end

function NationKjktTask:BindDetailViewRoot( root )
    
    if self.detal_view_root then
        return
    end

    self.detal_view_root = root
end

function NationKjktTask:ClearDetailViewRoot( )
    self.detal_view_root = nil
end

function NationKjktTask:ShowDetailView( data )
    if not self.detal_view_root then
        return
    end
end

function NationKjktTask:GetTaskTag(  )
    return self.tag
end


return NationKjktTask