local ConfrontationInfoView = class("ConfrontationInfoView")

function ConfrontationInfoView:ctor(root,owner)
    self.root = root
    self.owner = owner
    self.panel_rank = wolf.UnitUIMgr:GetUINode(root, "panel_rank")
    self.rank = wolf.UnitUIMgr:GetUINode(self.panel_rank, "rank")
    self.map = wolf.UnitUIMgr:GetUINode(self.panel_rank, "map_bg")
    self.left_btn = wolf.UnitUIMgr:GetUINode(self.map, "panel_left_btn/btn")
    self.left_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ChangeGroup(math.max(1,self.group_idx - 1))
    end)
    self.right_btn = wolf.UnitUIMgr:GetUINode(self.map, "panel_right_btn/btn")
    self.right_btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ChangeGroup(math.min(#self.data,self.group_idx + 1))
    end)
    self.rich_title = wolf.UnitUIMgr:GetUINode(self.map, "rich_title")
    self.rich_time = wolf.UnitUIMgr:GetUINode(self.map, "rich_time")
    self.label_no_rank = wolf.UnitUIMgr:GetUINode(root, "label_no_rank")
end

function ConfrontationInfoView:Start()
    self.group_idx = -1
    self.idx = nil
end

function ConfrontationInfoView:Over()
    self.group_idx = -1
    self.idx = nil
    self:ClearTimer()
end

function ConfrontationInfoView:UpdateView( data )
    if not data or #data < 1 then
        self.label_no_rank:Show()
        self.panel_rank:Hide()
        return
    end
    self.data = data
    self:UpdateTimeTip(data)
    self:ChangeGroup(self.data.idx or 1)
    self.label_no_rank:Hide()
    self.panel_rank:Show()
    
end

function ConfrontationInfoView:ClearTimer(  )
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end

function ConfrontationInfoView:UpdateTimeTip( data )
    print("UpdateTimeTip----->")
    print(data)
    self:ClearTimer()
    self.rich_time:SetTextStr(Utils.GenerateHtmlStr({"cross_nation_confrontation_battle_none_time","new_common2",24}))
    if not data then
        return
    end
    local time = 0
    local time_format = nil
    if data.begain_time and data.begain_time > 0 then
        time = data.begain_time
        time_format = "cross_nation_confrontation_battle_begain_time"
    elseif data.end_time and data.end_time > 0 then
        time = data.end_time
        time_format = "cross_nation_confrontation_battle_end_time"
    elseif data.trun_time and data.trun_time > 0 then
        time = data.trun_time
        time_format = "cross_nation_confrontation_battle_trun_time"
    end

    local function UpdateTime(  )
        if time <= 0 then
            self:ClearTimer()
            ConfrontationEnterMgr.LoadConfrontationInfo(3)
            return
        end
        time = time - 100
        local time_str = Utils.SetTextTimerUI(nil,time,nil,{hours = true},"%02d:%02d:%02d",true)--os.date("%H:%M:%S", time / 1000)
        local rich_str = Utils.CombinationRichText(time_format,{temp = "new_ts1",size = 24},
            Utils.CombinationRichText(time_str,{temp = "new_ts2",size = 24})
        )
        self.rich_time:SetTextStr(rich_str)
    end
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(UpdateTime, 0.1, false)    
end

function ConfrontationInfoView:UpdateTitle()
    local match_str = Utils.GetString("cross_nation_confrontation_state"..self.data.state)
    local group_str = string.format(Utils.GetString("cross_nation_confrontation_info_rank_title2"),tostring(self.group_idx))
    match_str = string.format(Utils.GetString("cross_nation_confrontation_info_rank_title1"),match_str,tostring(self.data.turnId))
    match_str = Utils.GenerateHtmlStr(
            {match_str,"new_ts1", 22},
            {group_str,"new_ts2", 22}
            )
    self.rich_title:SetTextStr(match_str)
end

function ConfrontationInfoView:ChangeGroup( idx )
    if self.group_idx == idx then 
        return
    end
    self.idx = 0
    self:SetGroup(idx)
    for i=1,#self.groupList do
        self:ShowMatchItem(i)
    end
    -- self.box:SetItemNum(#self.groupList)
    -- self:ShowMatchDetailView(self.groupList[self.idx + 1])
    self:UpdateTitle()
    
end

function ConfrontationInfoView:SetGroup( group_idx )
    self.left_btn:SetUIState(true)
    self.right_btn:SetUIState(true)
    self.groupList = self.data[group_idx]
    self.group_idx = group_idx
    if self.group_idx == 1 then
        self.left_btn:SetUIState(false)
    end
    if self.group_idx == #self.data then
        self.right_btn:SetUIState(false)
    end
end

-- function ConfrontationInfoView:ShowMatchItem( evt, index )
--     local idx = nil
--     local ui = nil

--     if evt then
--         local item = evt:GetData_object()
--         idx = item:GetIndex()
--         ui = item:GetUIControl()
--     elseif index then
--         idx = index - 1
--         local item = self.box:GetItemControl(idx)
--         ui = item
--     end

--     local data = self.groupList[idx + 1]
--     local function Watch(  )
--         self.owner:WatchBattle(data.crossServerId)
--     end
--     local btn_watch = wolf.UnitUIMgr:GetUINode(ui,"btn_watch")
--     UIbtn.MakeBtn(btn_watch, "city_battle_watch", Watch)

--     local function Selected( ui )
--         local panel_select = wolf.UnitUIMgr:GetUINode(ui,"panel_select")
--         panel_select:Show()
--     end

--     local function UnSelected( ui )
--         local panel_select = wolf.UnitUIMgr:GetUINode(ui,"panel_select")
--         panel_select:Hide()
--     end

--     local btn = wolf.UnitUIMgr:GetUINode(ui,"btn")
--     btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
--         if self.idx then
--             local item = self.box:GetItemControl(idx)
--             UnSelected(item)
--         end
--         self.idx = idx
--         Selected(ui)
--         self:ShowMatchDetailView(self.groupList[self.idx + 1])
--     end)
--     btn:Show()
--     if self.idx == idx then
--         Selected(ui)
--     end

--     local vs_str = Utils.CombinationRichText("cross_nation_confrontation_info_rank_vs_tip",{temp = "new_ts3",size = 24},
--         Utils.CombinationRichText(data.aServerName.." "..Utils.GetAliasByForceId(data.aNationId),{temp = "new_common",size = 24}),
--         Utils.CombinationRichText(data.bServerName.." "..Utils.GetAliasByForceId(data.bNationId),{temp = "new_common",size = 24})
--         )
--     local rich_vs = wolf.UnitUIMgr:GetUINode(ui,"rich_vs")
--     rich_vs:SetTextStr(vs_str)

--     local con_bg = wolf.UnitUIMgr:GetUINode(ui,"con_bg")
--     if data.isSelf then
--         con_bg:SetIndex(0)
--         btn_watch:Hide()
--     else
--         con_bg:SetIndex(1)
--         btn_watch:Show()
--     end
-- end

function ConfrontationInfoView:ShowMatchItem( index )
    local data = self.groupList[index]
    local ui = wolf.UnitUIMgr:GetUINode(self.map, tostring(index))
    local aNationId = data.aNationId
    local aServerName = data.aServerName
    local name = aServerName.." "..Utils.GetAliasByForceId(aNationId)
    local lbl = wolf.UnitUIMgr:GetUINode(ui, "1/lbl")
    lbl:SetTextStr(name)

    local bNationId = data.bNationId
    local bServerName = data.bServerName
    local name = bServerName.." "..Utils.GetAliasByForceId(bNationId)
    local lbl = wolf.UnitUIMgr:GetUINode(ui, "2/lbl")
    lbl:SetTextStr(name)

    local img_benguo = wolf.UnitUIMgr:GetUINode(ui, "icon/img_benguo")
    img_benguo:Hide()
    local function Watch(  )
        if data.isSelf then
            MessageInfo.ShowMsgError(Utils.GetString("cross_nation_confrontation_info_watch_limit_tip1"))
            return
        end

        if not self.data.can_watch then
            MessageInfo.ShowMsgError(Utils.GetString("cross_nation_confrontation_info_watch_limit_tip2"))
            return
        end

        self.owner:WatchBattle(data.crossServerId)
    end
    local icon = wolf.UnitUIMgr:GetUINode(ui, "icon")
    icon:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,Watch)
    icon:Show()
    if data.isSelf then
        img_benguo:Show()
    end
end

-- function ConfrontationInfoView:ShowMatchDetailView( data )
--     local myself = data.isSelf
--     local nation1 = data.aNationId
--     local serverName1 = data.aServerName
--     local tip1 = serverName1.."-"..Utils.GetAliasByForceId(nation1)

--     local nation2 = data.bNationId
--     local serverName2 = data.bServerName
--     local tip2 = serverName2.."-"..Utils.GetAliasByForceId(nation2)

--     local img_benguo = wolf.UnitUIMgr:GetUINode(self.map, "img_benguo")
--     if myself then
--         img_benguo:Show()
--     else
--         img_benguo:Hide()
--     end

--     local lbl = wolf.UnitUIMgr:GetUINode(self.map, "force/2/lbl")
--     lbl:SetTextStr(tip1)

--     local lbl = wolf.UnitUIMgr:GetUINode(self.map, "force/3/lbl")
--     lbl:SetTextStr(tip2)
-- end

return ConfrontationInfoView