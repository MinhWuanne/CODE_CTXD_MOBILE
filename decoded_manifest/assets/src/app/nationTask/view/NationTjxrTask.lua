local NationTjxrTask = class("NationTjxrTask")

function NationTjxrTask:ctor(ui)
	self.panel_root = MainUI.GetPanelByKey("nation_task")
    self.ui = wolf.UnitUIMgr:GetUINode(self.panel_root, "tjxr")

	-- self.tjxrInfo = {}
	self.move_timer = nil

	self.panel_nation_pt = wolf.UnitUIMgr:GetUINode(self.ui, "panel_nation_pt")
    self.img_red         = wolf.UnitUIMgr:GetUINode(self.ui, "img_red")
	self.lbl_pt			 = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_pt")
	self.lbl_turn		 = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_turn")
	self.lbl_name 		 = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_name")
	self.clock			 = wolf.UnitUIMgr:GetUINode(self.ui, "clock")
	self.btn_p 			 = wolf.UnitUIMgr:GetUINode(self.ui, "btn_p")
	self.btn_click		 = wolf.UnitUIMgr:GetUINode(self.ui, "btn_click")

	UIbtn.MakeBtn(self.btn_p, "world_ui_weizhi", function()
		self:_MoveTo()
	end)
	--
	self.btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if WGroupMgr.IsInCrs() then
            PageMgr.OpenMgr("KfgzTaskMgr", Common.Pack(0))
        elseif WGroupMgr.IsInQMX() then
            PageMgr.OpenMgr("AllStarGameTaskMgr", Common.Pack(0))
        else
            PageMgr.OpenMgr("NationTaskMgr", Common.Pack(0))
        end
	end)
    self.tag = WTag.TASK_TJXR
end

function NationTjxrTask:Start(data)
	--
	-- self:UpdateUI()
    self.tag = data["taskId"]
	--
    self:ShowSimpleView(data)
    --
	self.ui:Show()
end

function NationTjxrTask:Over()
    self.ui:Hide()
end

function NationTjxrTask:ShowSimpleView(data)
    data = data["taskData"..self.tag]
	-- self.tjxrInfo = WNTaskMgr.nationTaskData:GetNationTaskInfo(WTag.TASK_TJXR)
	--
    self.img_red:Hide()
    self.lbl_pt:SetVisible(not (WNTaskMgr.STATE.OVER == data.taskState))
    self.clock:SetVisible(not (WNTaskMgr.STATE.OVER == data.taskState))
    self.btn_p:SetVisible(not (WNTaskMgr.STATE.OVER == data.taskState))
    if WNTaskMgr.STATE.OVER == data.taskState then
        self.lbl_turn:SetTextStr("san_slg_common_over")
        self.img_red:Show()
    else
        if WGroupMgr.IsInQMX() then
            self.lbl_pt:Hide()
            self.lbl_turn:Hide()
        else
            self.lbl_turn:Show()
            local cur_turn = Utils.GetString("san_slg_num_"..data.turn)
            self.lbl_turn:SetTextStr(string.format(Utils.GetString("nation_task_turn_tip"), cur_turn))
            self.lbl_pt:Show()
            self.lbl_pt:SetTextStr(string.format(Utils.GetString("nation_task_occupy_point"), data.basePoint))
        end
    	--
        WNTaskMgr.SetTimerUI(
            wolf.UnitUIMgr:GetUINode(self.clock, "clock/nromal/timer"), 
            wolf.UnitUIMgr:GetUINode(self.clock, "clock/red/timer_ex"), 
            data.leftMilsec, 
            data.totalMilsec)
    end
    --
    local force_points = data.nationRank
    if not force_points then
        force_points = {}
        for i=1,#data.result.forceList do
            local f = data.result.forceList[i]
            local tp_list = f.turnList
            local point = 0
            for i=1,#tp_list do
                point = tp_list[i].point + point
            end
            force_points[i] = {}
            force_points[i].forceId = f.forceId
            force_points[i].point = point
        end
    end
    for i, v in ipairs(force_points) do
    	local nation = Utils.GetAreaType(v.forceId)
    	local bar 	 = wolf.UnitUIMgr:GetUINode(self.panel_nation_pt, string.format("panel_%s/bar_bg/bar", nation))
    	local lbl_pt = wolf.UnitUIMgr:GetUINode(self.panel_nation_pt, string.format("panel_%s/lbl_pt", nation))
        local lbl_nation = wolf.UnitUIMgr:GetUINode(self.panel_nation_pt, string.format("panel_%s/lbl_nation", nation))

        if PageMgr.IsInQMXScene() then
            lbl_nation:SetTextStr(Utils.GetAreaName(v.forceId))
        else
            lbl_nation:SetTextStr(Utils.GetAliasByForceId(v.forceId))
        end
    	bar:SetPercentage(v.point/6, true)
    	lbl_pt:SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"), v.point))
    end
    self.ui:Show()
end

function NationTjxrTask:_MoveTo()
    local areaId = WNTaskMgr.nationTaskData:GetTJXRTargetAreaId()
    
    local function ShowArrow()
        local pos = WRoadMgr.GetCityPos(areaId)
        WViewMgr.MoveTo(pos, true,function( ... )
            WArrowMgr.Show(cc.pAdd(WViewMgr.GetNodePos(pos),cc.p(0,100)))
        end)
        --
        WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(areaId), cc.p(0, 120)), 5)
    end

    if PageMgr.IsInCrossScene() or PageMgr.IsInQMXScene()  then
        ShowArrow()
    else
        if PageMgr.IsInWorldScene() then
            ShowArrow()
        else
            PageMgr.EnterScene("WorldScene", nil, function()
                Utils.Delay(ShowArrow, 0.7)
            end)
        end
    end
end

function NationTjxrTask:BindDetailViewRoot( root )
    
    if self.detal_view_root then
        return
    end

    self.detal_view_root = root
end

function NationTjxrTask:ClearDetailViewRoot( )
    self.detal_view_root = nil
end

function NationTjxrTask:ShowDetailView( data )
    if not self.detal_view_root then
        return
    end
end

function NationTjxrTask:GetTaskTag(  )
    return self.tag
end

return NationTjxrTask