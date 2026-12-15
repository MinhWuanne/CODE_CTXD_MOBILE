local NationKfyzTask = class("NationKfyzTask")

function NationKfyzTask:ctor()
	self.panel_root = MainUI.GetPanelByKey("nation_task")
    self.ui = wolf.UnitUIMgr:GetUINode(self.panel_root, "kfyz")

    self.tag = WTag.TASK_CROSS_YZ
end

function NationKfyzTask:Start(data)
	local data = WNTaskMgr.nationTaskData:GetNationTaskInfo(WTag.TASK_CROSS_YZ)
    self:ShowSimpleView(data)
    self.ui:Show()

    AppUser.AddPush("yz@push@areaHp", "NationKfyzTask", function(pushData)
    	self:PushFunc(pushData)
    end)
end

function NationKfyzTask:Over()
	self.ui:Hide()
    AppUser.RemovePush("yz@push@areaHp", "NationKfyzTask")
end

function NationKfyzTask:ShowSimpleView(data)
	for i = 1, 2 do
		local task = wolf.UnitUIMgr:GetUINode(self.ui, "task_"..i)
		local img_red = wolf.UnitUIMgr:GetUINode(task, "img_red")
		local lbl_target = wolf.UnitUIMgr:GetUINode(task, "lbl_target")
		local btn_c = wolf.UnitUIMgr:GetUINode(task, "btn_c")
		local lbl_prog = wolf.UnitUIMgr:GetUINode(task, "lbl_prog")
		local clock = wolf.UnitUIMgr:GetUINode(task, "clock")
		local btn_p = wolf.UnitUIMgr:GetUINode(task, "btn_p")
		--
		local task = data.taskList[i]
		--
		img_red:SetVisible(nil~=task and task.canReward)
		btn_p:SetVisible(WNTaskMgr.STATE.DOING == data.taskState)
		clock:SetVisible(WNTaskMgr.STATE.DOING == data.taskState)
		if WNTaskMgr.STATE.DOING == data.taskState then
			if 1 == i then
				lbl_target:SetTextStr(task.requestName)
				lbl_prog:SetTextStr(task.prog)
			else
				lbl_target:SetTextStr(task.requestName.." "..task.prog)
			end
		    WNTaskMgr.SetTimerUI(
		        wolf.UnitUIMgr:GetUINode(clock, "clock/nromal/timer"), 
		        wolf.UnitUIMgr:GetUINode(clock, "clock/red/timer_ex"), 
		        data.leftMilsec, 
		        data.totalMilsec)
		    --
			UIbtn.MakeBtn(btn_p, "world_ui_weizhi", function()
				self:MoveTo(task.requestId)
			end)
		elseif WNTaskMgr.STATE.OVER == data.taskState then
			if 1 == i then
				lbl_target:SetTextStr(task.requestName)
				lbl_prog:SetTextStr(task.prog)
			else
				lbl_target:SetTextStr(task.requestName.." "..task.prog)
			end
		end
		--
		btn_c:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
			PageMgr.OpenMgr("KfyzTaskMgr")
		end)
	end
end



function NationKfyzTask:GetAreaId(id)
	if false ~= table.indexof({1, 6}, id) then
		return 1
	else
		if false ~= table.indexof({2, 3, 4, 5}, id) then
			return tonumber((math.random(1, 30000)%3+1).."01")
		else
			return tonumber(PlayerData.force.."01")
		end
	end
end

function NationKfyzTask:MoveTo(tag)
	local areaId = self:GetAreaId(tag)
    local function ShowArrow()
        local pos = WRoadMgr.GetCityPos(areaId)
        WViewMgr.MoveTo(pos, true,function( ... )
            WArrowMgr.Show(cc.pAdd(WViewMgr.GetNodePos(pos),cc.p(0,100)))
        end)
        --
        WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(areaId), cc.p(0, 120)), 5)
    end
    --
    if PageMgr.IsInCrossScene() or PageMgr.IsInEptScene() then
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

function NationKfyzTask:PushFunc(pushData)
    local info = pushData.data
    local currVal = WNTaskMgr.nationTaskData:SetTaskCurrVal(info.areaId, info.areaHp)
    if info.areaId == 1 then
    	wolf.UnitUIMgr:GetUINode(self.ui, "task_1/lbl_prog"):SetTextStr(info.areaHp/info.areaMaxHp*100 .. "%")
    else
   --  	if 0 == info.areaHp then
			-- wolf.UnitUIMgr:GetUINode(self.ui, "task_2/lbl_target"):SetTextStr(Utils.GetString("kfyz_task_info_3").." "..currVal..'/'.."3")
   --  	end
    end
end

return NationKfyzTask