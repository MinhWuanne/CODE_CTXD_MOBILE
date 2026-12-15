local ActivityView = class("ActivityView")

function ActivityView:ctor(  )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/activty.layout",true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	self.layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	self.root = wolf.UnitUIMgr:GetUINode(self.layout, "panel_root")
	self.root:Hide()
	self.box_activity = wolf.UnitUIMgr:GetUINode(self.layout, "panel_box/box_activity")
	self.btn_up = wolf.UnitUIMgr:GetUINode(self.layout, "panel_box/panel_up/btn_up")
	self.btn_down = wolf.UnitUIMgr:GetUINode(self.layout, "panel_box/panel_down/btn_down")

	self.activity_list = {}  -- 活动列表
	self.activity_cnt = 0
	self.curr_activity = nil
	self.first_show = true

	self.box_activity:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( evt )
		self:SetBoxItems(evt)
    end)

	self.box_activity:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function ( evt )
		self:HideBoxItem(evt)
    end)

    UIHelper.SetBoxLRBtnActive(self.btn_up, self.btn_down, self.box_activity, 119)

    DoAction.RunAction(self.btn_up, DoActionConfig.tintAction)
    DoAction.RunAction(self.btn_down, DoActionConfig.tintAction)

    self.reds = wolf.UnitUIMgr:GetUINode(self.layout, "panel_red")
    self:HideRedPoint()
    self:HideAllActiveView()
end

function ActivityView:HideAllActiveView(  )
	local panel_activty_root = wolf.UnitUIMgr:GetUINode(self.root, "panel_activty")
	local count = panel_activty_root:GetChildNum()
	local show_arrs = {["img_name_bg"] = true,["time_tip_bg"] = true,["img_top_line"] = true,["img_bottom"] = true,["img_bottom_line"] = true,["img_s_bg"] = true}
	local child = nil
	for i=0,count -1 do
		child = panel_activty_root:GetChildAt(i)
		local name = child:GetNodeName()
		if not show_arrs[name] then
			child:Hide()
		end
	end
end

function ActivityView:Destory( )
	self.first_show = true
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function ActivityView:SetActivitiesItem(typeId, datas)
	local item = nil
	local label_name = nil
	local count = #datas  -- 增加一个未开放活动
	self.activity_list = datas
	self.activity_cnt = count + 1
	self.curr_activity = self:GetIdxByTypeId(typeId)
	self.box_activity:SetItemNum(count)
	self.box_activity:SetFirstItem(self.curr_activity-1)
end

function ActivityView:GetIdxByTypeId(typeId)
	for idx, v in ipairs(self.activity_list) do
		if v.typeId == typeId then
		return idx
		end
	end
	return 1
end

function ActivityView:SelectActivity( index )
	if self.curr_activity and (self.curr_activity == index or index == self.activity_cnt) then return end
	self.curr_activity = index or 1
	ActivityMgr.ChangeActivity(self.curr_activity)
	PageMgr.SetMgrStartArags("ActivityMgr", Common.Pack(self.activity_list[index].typeId))
    self.box_activity:RefreshItem()
end

function ActivityView:SetBoxItems(evt)
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local btn_click = wolf.UnitUIMgr:GetUINode(ui, "btn_click")    
    local con_status = wolf.UnitUIMgr:GetUINode(ui, "con_status")

    local data = self.activity_list[index]
    --
    local function SelectActivity()
    	self:SelectActivity(index)
    end
    btn_click:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectActivity)

    if index == self.activity_cnt then
    	con_status:SetIndex(2)
    else
    	if self.curr_activity == index then
	    	con_status:SetIndex(1)
    		if self.first_show then
				ActivityMgr.ChangeActivity(self.curr_activity)
				self.first_show = false
			end
    	else
    		con_status:SetIndex(0)
    	end
	    for i = 0, 1 do
	    	wolf.UnitUIMgr:GetUINode(con_status:GetControlByIndex(i), "pic"):SetImageInfo(data.pic)
	    	wolf.UnitUIMgr:GetUINode(con_status:GetControlByIndex(i), "frame"):SetVisible(data.frame~=nil and data.frame~="")
	    	wolf.UnitUIMgr:GetUINode(con_status:GetControlByIndex(i), "lbl_name"):SetTextStr(data.activityTitle)
	    end
	end
	if data then
		local control = con_status:GetCurControl()
		local img_red = wolf.UnitUIMgr:GetUINode(control, "img_red")  		
		img_red:Hide()
		local arg = {}
		local tp = ActivityMgr.constant.GetRedTypeByActType(data.type)
		if not tp then
			return
		end
		if data.typeId == 5 or data.typeId == 6 then
			arg = {activityId = data.activityId}
			-- print("data.type      "..data.type.."---"..tp)
		end
		--删除之前的红点
		RedPointMgr.RemoveOneEvent(tp,arg)
		--添加节点
		local pic 	= wolf.UnitUIMgr:GetUINode(control, "pic")
		RedPointMgr.AddRdEvent(nil,tp,arg,pic,true)
	end
end

function ActivityView:HideBoxItem( evt )
    local index = evt:GetData_int() + 1
    local data = self.activity_list[index]

	if data then
		local arg = {}
		local tp = ActivityMgr.constant.GetRedTypeByActType(data.type)
		if not tp then
			return
		end
		if data.typeId == 5 then
			arg = {activityId = data.activityId}
			-- print("data.type      "..data.type.."---"..tp)
		end
		--删除之前的红点
		RedPointMgr.RemoveOneEvent(tp,arg)
	end
end

function ActivityView:RefrshRD(sign)

	local pos    = string.find(sign,"#")
	local tp,id  = nil,nil

	if pos then
		tp = string.sub(sign,0,pos - 1)
		id = string.sub(sign,pos + 1)
	else
		tp = sign
	end

	local count = #self.activity_list
	local idx = nil

	for i=1,count do
		local data = self.activity_list[i]
		local isty = data.type == ActivityMgr.constant.GetActTypeByRedType(tp)
		-- if isty and not data.activityId then return end
		if isty and (id == nil or tonumber(id) == tonumber(data.activityId)) then
			idx = i
			break
		end
	end

	if idx == nil then return end

	local ui = self.box_activity:GetItemControl(idx-1)
	local con_status = wolf.UnitUIMgr:GetUINode(ui, "con_status")
	local control = con_status:GetCurControl()
	local img_red = wolf.UnitUIMgr:GetUINode(control, "img_red")
	local is_show_red = RedPointMgr.GetActiveStateByType(sign)
	if not is_show_red then
		is_show_red = self.activity_list[idx].isShowPseudoRed
	end

	if not img_red then
		return
	end

	if is_show_red then
		img_red:Hide()
	else
		img_red:Hide()
	end

end

function ActivityView:SetActivityTitle( title )
	local label = wolf.UnitUIMgr:GetUINode(self.root, "panel_activty/img_name_bg/label")
	label:SetTextStr(title)
end

function ActivityView:SetTitleImageVisilbe(visible)
	wolf.UnitUIMgr:GetUINode(self.root, "panel_activty/img_name_bg"):SetVisible(visible)
end

function ActivityView:SetActivityTimer( left )
	local time_tip_bg = wolf.UnitUIMgr:GetUINode(self.root, "panel_activty/time_tip_bg")
    local ui_timer = wolf.UnitUIMgr:GetUINode(time_tip_bg, "timer")
    if not left or  left < 1 then
    	ui_timer:Hide()
    	time_tip_bg:Hide()
		if left == 0 then
			ActivityMgr.TimeOver()
		end
		return
	end
	time_tip_bg:Show()
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, nil)
    local totalMilsec = 7 * 24 * 3600 * 1000
    -- Utils.DebugLog("Activity","SetTimerUI")
    -- Utils.DebugLog("Activity",totalMilsec)
    -- Utils.DebugLog("Activity",left)
    ui_timer:Show()
    -- ui_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    ui_timer:SetProgressTime(totalMilsec/1000)
    ui_timer:SetMaxNum(totalMilsec)
    ui_timer:SetCurNum(left, true)
    ui_timer:SetCurNum(0, false)
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, ActivityMgr.TimeOver)
end

function ActivityView:ShowActivityView( )
	self.root:Show()
end

function ActivityView:RefreshRedPoint(red_datas,cur_idx)
	local check_targets = {}

	check_targets[1] = -1

	if cur_idx - 1 > 0 then
		check_targets[1] = cur_idx - 1
	end

	check_targets[2] = cur_idx

	check_targets[3] = -1 
	if cur_idx + 1 <= self.box_activity:GetItemControlNum() then
		check_targets[3] = cur_idx + 1
	end

	for i=1,4 do
		local target = check_targets[i]
		local ui = wolf.UnitUIMgr:GetUINode(self.reds, "img_red_"..i)
		local is_show = false

		for i=1,#red_datas do
			if red_datas[i] == target then
				is_show = true
				break
			end
		end

		if is_show then
			ui:Show()
		else
			ui:Hide()
		end
	end

	self.reds:Show()
end

function ActivityView:HideRedPoint()
	self.reds:Hide()
end

return ActivityView