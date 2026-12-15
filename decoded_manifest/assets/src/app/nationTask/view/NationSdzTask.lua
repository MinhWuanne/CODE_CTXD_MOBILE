local NationSdzTask = class("NationSdzTask")

function NationSdzTask:ctor()
    self.panel_root = MainUI.GetPanelByKey("nation_task")
    self.ui = wolf.UnitUIMgr:GetUINode(self.panel_root, "gscc")

    self.task1    	= wolf.UnitUIMgr:GetUINode(self.ui, "p_1")
    self.task2 	  	= wolf.UnitUIMgr:GetUINode(self.ui, "p_2")
    self.btn_pos1 	= wolf.UnitUIMgr:GetUINode(self.task1, "btn_p")
    self.btn_click1 = wolf.UnitUIMgr:GetUINode(self.task1, "btn_c")
    self.btn_pos2 	= wolf.UnitUIMgr:GetUINode(self.task2, "btn_p")
    self.btn_click2 = wolf.UnitUIMgr:GetUINode(self.task2, "btn_c")
	--
    local function OpenNationalTaskUI()
        PageMgr.OpenMgr("NationTaskMgr")
    end
    self.btn_click1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenNationalTaskUI)
    self.btn_click2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenNationalTaskUI)
    self.tag = WTag.TASK_SDGS
end

function NationSdzTask:Start(data)
    --
    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/img_red", i)):SetVisible(false)
        wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/btn_p", i)):SetVisible(false)
        wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/clock", i)):SetVisible(false)
    end
    --
    self.task1:Show()
    self.task2:Show()
    self:ShowSimpleView(data)
    self.ui:Show()
end

function NationSdzTask:Over()
    self.ui:Hide()
end

function NationSdzTask:ShowSimpleView(data)
    data = data["taskData"..self.tag]
    if data.turns and #data.turns == 3 then
        table.remove(data.turns, 1)
    end
    if data.turns then
        local icon_name = {"task_def", "task_att"}
        for i, trunInfo in ipairs(data.turns) do
            if trunInfo.isQuick then
                icon_name = {"icon_shandianfangyu", "icon_shandiangongji"}
            end
            if trunInfo.requestList then
                local red = wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/img_red", i))
                local icon = wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/btn_c/img_icon_bg/img", i))
                local task = trunInfo.requestList[1]
                red:SetVisible(task.canReward)
                icon:SetImageInfo(icon_name[trunInfo.requestList[1].mode + 1])
            else
                wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/img_red", i)):SetVisible(false)
                wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/btn_p", i)):SetVisible(false)
            end
        end
    else
        for i = 1, 2 do
            wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/img_red", i)):SetVisible(false)
            wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/btn_p", i)):SetVisible(false)
        end
    end
    --
    if WNTaskMgr.STATE.DOING == data.taskState then
        for i, trunInfo in pairs(data.turns) do
            local body = trunInfo.requestList[1]
        	local btn_p   = wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/btn_p", i))
        	local clock   = wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/clock", i))
        	btn_p:SetVisible(true)
        	clock:SetVisible(true)
            --
            local ui_btn_label = wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/btn_c/label", i))
            if 0 == body.mode then
                ui_btn_label:SetTextStr(Utils.GenerateHtmlStr({body.requestName, "new_common2_24", 25}))
            elseif 1 == body.mode then
                ui_btn_label:SetTextStr(Utils.GenerateHtmlStr({body.requestName, "new_common2_24", 25}))
            else
                ui_btn_label:SetTextStr("")
            end
            --
            local cur = 0   
            local ui_mubiao = wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/mubiao", i))
            ui_mubiao:SetTextStr(Utils.GenerateHtmlStr({"("..cur.."/1)","new_common2_18",18}))
            ui_mubiao:Show()
            --
            if body.isSucc then
                ui_mubiao:SetTextStr(Utils.GenerateHtmlStr(
                	{string.format("(%s)", Utils.GetString("emperor_rule_info_3")),"new_common2_18",18}))
                clock:SetVisible(false)
            elseif body.turnState == 2 then
                ui_mubiao:SetTextStr(Utils.GenerateHtmlStr(
                	{string.format("(%s)", Utils.GetString("emperor_rule_info_4")),"new_common2_18",18}))
                clock:SetVisible(false)
            end
            --
            WNTaskMgr.SetTimerUI(
                wolf.UnitUIMgr:GetUINode(clock, "clock/nromal/timer"), 
                wolf.UnitUIMgr:GetUINode(clock, "clock/red/timer_ex"), 
                trunInfo.leftMilsec, 
                trunInfo.totalMilsec)
        end
    elseif WNTaskMgr.STATE.OVER == data.taskState then
        self.btn_click1:Show()
        --
        local ui_btn_label = wolf.UnitUIMgr:GetUINode(self.btn_click1, "label")
        ui_btn_label:SetTextStr(Utils.GenerateHtmlStr(
            {Utils.GetString("world_task_sdz_title"), "new_common2_24", 25}
        ))
        local ui_mubiao1 = wolf.UnitUIMgr:GetUINode(self.ui, "p_1/mubiao")
        local ui_mubiao2 = wolf.UnitUIMgr:GetUINode(self.ui, "p_2/mubiao")
        ui_mubiao1:SetTextStr(Utils.GenerateHtmlStr(
            {"(" .. Utils.GetString("san_slg_common_over") .. ")", "new_common2_18", 25}
        ))
        ui_mubiao1:Show()
        ui_mubiao2:Hide()
        for i = 1, 2 do
            wolf.UnitUIMgr:GetUINode(self.ui, string.format("p_%d/img_red", i)):SetVisible(true)
        end
        self.task2:Hide()
    end

    UIbtn.MakeBtn(self.btn_pos1, "world_ui_weizhi", function()      
        self:_MoveTo(data.turns[1].requestList[1].areaId)
    end)
    UIbtn.MakeBtn(self.btn_pos2, "world_ui_weizhi", function()
        self:_MoveTo(data.turns[2].requestList[1].areaId)
    end)
    self.ui:Show()
end

--
function NationSdzTask:_MoveTo(areaId)
	if not areaId then return end
    
    local function ShowArrow()
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(areaId), true)   
        --
        WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(areaId), cc.p(0, 120)), 5)
    end

    if PageMgr.IsInWorldScene() then
        ShowArrow()
    else
        PageMgr.EnterScene("WorldScene",nil,function()
            Utils.Delay(ShowArrow, 0.7)
        end)
    end
end

function NationSdzTask:BindDetailViewRoot( root )
    
    if self.detal_view_root then
        return
    end

    self.detal_view_root = root
end

function NationSdzTask:ClearDetailViewRoot( )
    self.detal_view_root = nil
end

function NationSdzTask:ShowDetailView( data )
    if not self.detal_view_root then
        return
    end
end

function NationSdzTask:GetTaskTag(  )
    return self.tag
end

return NationSdzTask