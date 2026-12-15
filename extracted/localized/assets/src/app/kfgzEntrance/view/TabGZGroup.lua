local TabGZGroup = class("TabGZGroup")

function TabGZGroup:ctor(ui)
	self.ui = ui

	self.turnId = nil
	self.max_cnt = 4
	self.groupInfo = nil
	self.cur_select = 1
	self.GROUP_STATUS = {Finish = 2, Going = 1, UnDo = 0}-- 0 未开始 1 开始 2 结束

	self.panel_rank = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rank")
	self.panel_map  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_map")
	self.panel_box  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_box")
	self.rich_title = wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
	--
	self.panel_group = wolf.UnitUIMgr:GetUINode(self.panel_box, "panel_group")
    self.lbl_group   = wolf.UnitUIMgr:GetUINode(self.panel_box, "lbl_group")
	self.box 		 = wolf.UnitUIMgr:GetUINode(self.panel_box, "box")
	self.btn_left 	 = wolf.UnitUIMgr:GetUINode(self.panel_box, "btn_left")
	self.btn_right 	 = wolf.UnitUIMgr:GetUINode(self.panel_box, "btn_right")
	self.btn_left:Hide()
	self.btn_right:Hide()

	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxItem(evt)
	end)
	self.btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchRank("LEFT")
	end)
	self.btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		self:SwitchRank("RIGHT")
	end)

	self.ui:Hide()
end

function TabGZGroup:Start()
	self:RequestInfo(self.turnId)
    --
    AppUser.AddPush("push@cross", "TabGZGroup", function(pushInfo) self:PushFunc(pushInfo) end)
end

function TabGZGroup:Over()
    print("-------------TabGZGroup:Over-------------")
	DoEvent.RemoveEvent(Evt.Evt_CrossFight_Group, self.requestID)
    --
    AppUser.RemovePush("push@cross", "TabGZGroup")
	self.ui:Hide()
end

function TabGZGroup:RequestInfo(turnId)
    local function RefreshUI(groupInfo)
    	self.panel_group:SetVisible(groupInfo~=nil)
    	if not groupInfo then
            print("--- server error ---")
        else
        	self.groupInfo = groupInfo
        	self.turnId = self.groupInfo.turnId
        	self.cur_select = self.groupInfo.own_nation_taskId
			--
            if self.groupInfo.state == self.GROUP_STATUS.UnDo then
                self.box:SetItemNum(0)
                self:UpdateNationRank()
                self:UpdateMap()
                self.turnId = 0
            else
                self.box:SetItemNum(#self.groupInfo.groupTurnsEx)
            end
            self.lbl_group:SetVisible(self.groupInfo.state == self.GROUP_STATUS.UnDo)
			self:UpdateUI()
			self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_CrossFight_Group, RefreshUI, turnId or 0)
end

function TabGZGroup:UpdateUI()
	if self.turnId <= 1 then
		self.btn_left:SetUIState(false)
		self.btn_right:SetUIState(self.turnId<self.max_cnt)
	elseif self.turnId >= self.max_cnt then
		self.btn_right:SetUIState(false)
		self.btn_left:SetUIState(self.turnId>1)
	end
	self:UpdateTitle()
end

function TabGZGroup:UpdateTitle()
	local lbl_turn   = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_turn")
	local rich_time  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_time")
	local lbl_group  = wolf.UnitUIMgr:GetUINode(self.panel_group, "lbl_group")
	local lbl_status = wolf.UnitUIMgr:GetUINode(self.panel_group, "lbl_status")
	--
	lbl_turn:SetTextStr(string.format(Utils.GetString("world_kfgz_group_info_4"), self.groupInfo.groupTh, self.groupInfo.turnId))
	local time_ymr = os.date("%Y/%m/%d", Utils.TimeToGMT(self.groupInfo.turnStart/1000))
	local time_hms1 = os.date("%X", Utils.TimeToGMT(self.groupInfo.turnStart/1000))
	local time_hms2 = os.date("%X", Utils.TimeToGMT(self.groupInfo.turnEnd/1000))
	rich_time:SetTextStr(
		string.format(Utils.GetString("world_kfgz_group_info_5"), time_ymr .. '  ' .. time_hms1 .. '-' .. time_hms2))
	lbl_group:SetTextStr(string.format(Utils.GetString("world_kfgz_group_info_3"), self.groupInfo.zoonName, self.groupInfo.groupTh, self.groupInfo.turnId, self.groupInfo.groupId))
	lbl_status:SetTextStr("world_kfgz_group_status_info_" .. self.groupInfo.state+1)
end

function TabGZGroup:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.groupInfo.groupTurnsEx[index]
    --
    local btn  		   = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local rich_vs 	   = wolf.UnitUIMgr:GetUINode(ui, "rich_vs")
    local lbl_site 	   = wolf.UnitUIMgr:GetUINode(ui, "lbl_site")
    local panel_select = wolf.UnitUIMgr:GetUINode(ui, "panel_select")
    local img_benguo   = wolf.UnitUIMgr:GetUINode(ui, "img_benguo")
    local img_bg 	   = wolf.UnitUIMgr:GetUINode(ui, "img_bg")
    --
    local _t = {}
    for _, v in ipairs(data) do
    	if v.isOwn then
    		table.insert(_t, 1, v)
    	else
    		table.insert(_t, v)
    	end
    end
    local str = string.format(Utils.GetString("world_kfgz_group_info_2"), _t[1].server_nation, _t[2].server_nation, _t[3].server_nation)
    rich_vs:SetTextStr(Utils.GenerateOtherHtmlStr(str,
    	{temp= (_t[1].isOwn and "new_ts2" or "new_common"), size = 22},
    	{temp= "new_ts3", size = 22},
    	{temp= (_t[2].isOwn and "new_ts2" or "new_common"), size = 22},
    	{temp= "new_ts3", size = 22},
    	{temp= (_t[3].isOwn and "new_ts2" or "new_common"), size = 22}
    ))
    lbl_site:SetTextStr(string.format(Utils.GetString("world_kfgz_group_info_1"), index))
    img_benguo:SetVisible(_t[1].isOwn or _t[2].isOwn or _t[3].isOwn)

    if index == self.cur_select then
    	panel_select:SetVisible(true)
    	img_bg:SetImageInfo("huangcheng_paihangbang_ziji_bg")
    	--
    	self:UpdateNationRank(data)
		self:UpdateMap(data)
    else
    	panel_select:SetVisible(false)
    	img_bg:SetImageInfo("huangcheng_paihangbang_wanjia_bg")
    end
    --
    local function SelectItem()
    	self.cur_select = index
    	self.box:RefreshItem()
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectItem)
end

function TabGZGroup:UpdateNationRank(data)
	local lbl_unopen  = wolf.UnitUIMgr:GetUINode(self.panel_rank, "lbl_unopen")
	local panel_title = wolf.UnitUIMgr:GetUINode(self.panel_rank, "panel_title")
	--
	lbl_unopen:SetVisible(self.groupInfo.state == self.GROUP_STATUS.UnDo)
	for i = 1, 3 do
		local child = wolf.UnitUIMgr:GetUINode(self.panel_rank, tostring(i))
		child:SetVisible(self.groupInfo.state ~= self.GROUP_STATUS.UnDo)
		if self.groupInfo.state ~= self.GROUP_STATUS.UnDo then
			local lbl_capital= wolf.UnitUIMgr:GetUINode(child, "lbl_capital")
			local lbl_rank 	 = wolf.UnitUIMgr:GetUINode(child, "lbl_rank")
			local lbl_name 	 = wolf.UnitUIMgr:GetUINode(child, "lbl_name")
			local lbl_point  = wolf.UnitUIMgr:GetUINode(child, "lbl_point")
			--
			lbl_capital:SetTextStr(Utils.GetNationCapital(data[i].forceId))
			lbl_capital:SetTextTemplate(Utils.GetForceFontTemplate(data[i].forceId))
			lbl_rank:SetTextStr(i)
			lbl_name:SetTextStr(data[i].server_nation)
			lbl_point:SetTextStr(string.format("%d(%d+%d)", data[i].total_score, data[i].nationScore, data[i].rankScore))
		end
	end
end

function TabGZGroup:UpdateMap(data)
	local forceMap = clone(data or {})
	table.sort(forceMap, function(a, b) return a.forceId < b.forceId end)
	--
	local panel_force = wolf.UnitUIMgr:GetUINode(self.panel_map, "map/force")
	local img_benguo  = wolf.UnitUIMgr:GetUINode(self.panel_map, "map/img_benguo")
	local lbl_unopen  = wolf.UnitUIMgr:GetUINode(self.panel_map, "lbl_unopen")
	lbl_unopen:SetVisible(self.groupInfo.state == self.GROUP_STATUS.UnDo)
	local isBenGuo = false
	for i = 1, 3 do
		local bg = wolf.UnitUIMgr:GetUINode(panel_force, tostring(i))
		local force = wolf.UnitUIMgr:GetUINode(panel_force, string.format("%d/lbl", i))
		if self.groupInfo.state == self.GROUP_STATUS.UnDo then
			force:SetTextStr(Utils.GetNationName(i))
			force:SetTextTemplate(Utils.GetForceFontTemplate(i))
			bg:SetImageInfo("kuafu_guojia_wenzi_bg_"..Utils.GetForceName(i))
			--
			isBenGuo = false
		else
			local orignForce = forceMap[i]["own_forceId"]
			force:SetTextStr(forceMap[i]["server_nation"])
			force:SetTextTemplate(Utils.GetForceFontTemplate(orignForce))
			bg:SetImageInfo("kuafu_guojia_wenzi_bg_"..Utils.GetForceName(orignForce))
			--
			isBenGuo = isBenGuo or forceMap[i]["isOwn"]
		end
	end
	img_benguo:SetVisible(isBenGuo)
end

function TabGZGroup:SwitchRank(dir)
	if "LEFT" == dir then
		if self.turnId > 1 then
			self.turnId = self.turnId - 1
		end
	elseif "RIGHT" == dir then
		if self.turnId < self.max_cnt then
			self.turnId = self.turnId + 1
		end
	end
	self:RequestInfo(self.turnId)
end

-----------------------

function TabGZGroup:PushFunc(pushInfo)
    if pushInfo.data.action == "taskStart" then
        self.turnId = 0
        KFGZEntranceMgr.groupCtrl:ResetGroupInfo()
        self:RequestInfo(0)
    end
end

return TabGZGroup