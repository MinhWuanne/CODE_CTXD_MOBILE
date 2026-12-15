local NationMzrqTask = class("NationMzrqTask")

function NationMzrqTask:ctor()
	self.panel_root = MainUI.GetPanelByKey("nation_task")
    self.ui = wolf.UnitUIMgr:GetUINode(self.panel_root, "gscc")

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
		local areaId = WNTaskMgr.nationTaskData:GetMZRQTargetAreaId()
		self:_MoveTo(areaId)
	end)
	--
    local function OpenNationalTaskUI()
        PageMgr.OpenMgr("NationTaskMgr")
    end
    self.btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenNationalTaskUI)
    self.tag = WTag.TASK_MZRQ
    --
    AppUser.AddPush("push@nationTaskRequestChange", "NationMzrqTask", function(pushData) self:_PushFunc(pushData) end)
end

function NationMzrqTask:Start(data)
	-- self.mzrqInfo = WNTaskMgr.nationTaskData:GetNationTaskInfo(WTag.TASK_MZRQ)
	-- self:UpdateUI()
    --
    self:ShowSimpleView(data)
    --
    self.task1:Show()
    self.ui:Show()
end

function NationMzrqTask:Over()
    AppUser.RemovePush("push@nationTaskRequestChange", "NationMzrqTask")
    self.ui:Hide()
end

function NationMzrqTask:ShowSimpleView(data)
    data = data["taskData"..self.tag]
	self.img_red:SetVisible(data.canReward)
	wolf.UnitUIMgr:GetUINode(self.btn_click, "img_icon_bg/img"):SetImageInfo("task_savage")
    --
    if WNTaskMgr.STATE.DOING == data.taskState then    	
	    self.mubiao:Show()
	    self.btn_click:Show()
	    self.clock:Show()
	    self.btn_pos:Show()
        --
        self.mubiao:SetTextStr(Utils.GenerateHtmlStr(
            {"world_task_mzrq_mubiao", "new_common2_18"},
            {string.format("%d/%d", data.currVal, data.needVal), "new_common2_18"}
        ))
        --
        wolf.UnitUIMgr:GetUINode(self.btn_click, "label"):SetTextStr(Utils.GenerateHtmlStr(
            {"world_task_mzrq_title", "new_common2_24"},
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
            {Utils.GetString("world_task_mzrq_title"), "new_common2_24"}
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
--
function NationMzrqTask:_MoveTo(areaId)
	if not areaId then return end
    
    local function ShowArrow()
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(areaId), true)
        --
        WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(areaId), cc.p(0, 120)), 5)
    end

    if PageMgr.IsInWorldScene() then
        ShowArrow()
    else
        PageMgr.EnterScene("WorldScene",nil,function ()
            Utils.Delay(ShowArrow, 0.7)
        end)
    end
end

function NationMzrqTask:_PushFunc(pushData)
    local info = pushData.data
    self.mubiao:SetTextStr(Utils.GenerateHtmlStr(
        {"world_task_mzrq_mubiao", "new_common2_18"},
        {string.format("%d/%d", info.currVal, info.needVal), "new_common2_18"}
    ))
end

function NationMzrqTask:BindDetailViewRoot( root )
    
    if self.detal_view_root then
        return
    end

    self.detal_view_root = root
end

function NationMzrqTask:ClearDetailViewRoot( )
    self.detal_view_root = nil
end

function NationMzrqTask:ShowDetailView( data )
    if not self.detal_view_root then
        return
    end
end

function NationMzrqTask:GetTaskTag(  )
    return self.tag
end


return NationMzrqTask