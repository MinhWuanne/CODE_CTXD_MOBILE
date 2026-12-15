local WorldBossInfoView = class("WorldBossInfoView")

function WorldBossInfoView:ctor(type)
    Utils.DebugLog("WorldBossInfo","WorldBossInfoView:ctor()")
    Utils.DebugLog("WorldBossInfo",idx)
    self.tabIdx = -1
    self.last_tab = -1
    self.boss_id = -1
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/boss_rank.layout",true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	layout:Hide()
    self.rule_panel = wolf.UnitUIMgr:GetUINode(layout,"panel_rule")
    self.rule_panel:Show()
    local panel_tab = wolf.UnitUIMgr:GetUINode(layout,"panel_tab")
    local tab = wolf.UnitUIMgr:GetUINode(panel_tab,"tab")
    local function TabsChange( ... )
        self:SwitchTab(...)
    end
    tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change,TabsChange)
    self.panel_shot = wolf.UnitUIMgr:GetUINode(layout,"panel_shot")
    self.container = wolf.UnitUIMgr:GetUINode(layout,"container")

    self.panel_rank = wolf.UnitUIMgr:GetUINode(self.container,"panel_rank")

    self.btn_rule =  wolf.UnitUIMgr:GetUINode(self.panel_rank,"btn_rule")
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowRuleView()
    end)

    self.rank = wolf.UnitUIMgr:GetUINode(self.panel_rank,"rank")
    self.label_title = wolf.UnitUIMgr:GetUINode(self.panel_rank,"label_title")
   
    self.panel_reslut = wolf.UnitUIMgr:GetUINode(self.container,"panel_reslut")
    local panel_edit = wolf.UnitUIMgr:GetUINode(self.panel_reslut, "panel_edit")
    local edit_input = wolf.UnitUIMgr:GetUINode(panel_edit, "edit_input")
    local btn_send = wolf.UnitUIMgr:GetUINode(panel_edit, "btn_send")
    UIbtn.MakeBtn(btn_send, "nation_task_repeat_send", function (  )
        local text = edit_input:GetText()
        self:SendShot(text)
    end)
    self.layout = layout
    tab:InitTab(type)
    self.tab = tab
end

function WorldBossInfoView:Destory(  )
    print("WorldBossInfoView:Destory")
    ChatMgr.delegate = nil
    if self.boss_id ~= -1 then
        WorldBossInfoMgr.LeaveShotGroup( self.boss_id )
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function WorldBossInfoView:BackLastTab( )
    
    if self.last_tab ~= -1 then
        self.tab:InitTab(self.last_tab)
    end

end

function WorldBossInfoView:SwitchTab( evt )
    local index = evt:GetData_int()
    if self.tabIdx == index then
        return
    end
    self.last_tab = self.tabIdx
    self.tabIdx = index
    WorldBossInfoMgr.LoadViewData( self.tabIdx + 1 )
end

function WorldBossInfoView:ShowRankView( datas )
    local title = nil
    self.btn_rule:Hide()
    if WorldBossInfoMgr.WorldBossInfoTabTypes.NATION_RANK == self.tabIdx then
        title = "kindom_battle_report_info_4"
        self.btn_rule:Show()
    elseif WorldBossInfoMgr.WorldBossInfoTabTypes.PERSION_RANK == self.tabIdx then
        title = "kindom_battle_dialogbox_info_20"
    else
        title = "kindom_battle_report_info_4"
    end

    local function GetDataByIdx( idx )
        return datas[idx + 1]
    end
    local top_data = datas.self
    UIRank.InitUI(self.rank, 540, #datas, GetDataByIdx, "kindom_battle_rank_info_9", title, "worldBossRank_demage_tip", "activity_common_text_reward", nil, nil, nil, top_data)
    self:UpdateTitle()
    self:UpdateFailRankUI(datas.failRewards)
    self.container:SetIndex(0)
    self:SetShotVisible(false)
    self.container:Show()
    self.layout:Show()
end

function WorldBossInfoView:UpdateFailRankUI( datas )
    local fail_rank = wolf.UnitUIMgr:GetUINode(self.panel_rank, "fail_rank")
    if datas then
        local function ShowReward( evt )
            local item = evt:GetData_object()
            local ui = item:GetUIControl()
            local idx = item:GetIndex()
            local data = datas[idx + 1]
            local icon_data = UIicon.SacrificeRwdData(data)
            icon_data.usename = false
            UIicon.SetItem(ui,icon_data)
        end
        local box_reward = wolf.UnitUIMgr:GetUINode(fail_rank, "box_reward")
        box_reward:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,ShowReward)
        box_reward:SetItemNum(#datas)
        fail_rank:Show()
    else
        fail_rank:Hide()
    end
end

function WorldBossInfoView:UpdateTitle()
    local title = "worldBossRank_title"..(self.tabIdx + 1)
    self.label_title:SetTextStr(title)
end

function WorldBossInfoView:ShowResultView( data )
    
    self.boss_id = data.id
    local demages = {data.weiHarm, data.shuHarm, data.wuHarm}
    local is_suc = data.result == 1
    local max_demages = 0
    local img_succ = nil
    local img_fail = nil
    for i=1,3 do
        local demage = demages[i]
        local panel = wolf.UnitUIMgr:GetUINode(self.panel_reslut, "panel"..i)
        local icon_nation  = wolf.UnitUIMgr:GetUINode(panel, "panel_info/nation_bg/icon_nation")
        local img_nation   = wolf.UnitUIMgr:GetUINode(panel, "panel_info/img_nation")
        local label_demage = wolf.UnitUIMgr:GetUINode(panel, "panel_info/panel_demage/lbl_val")
        local img_succ_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_info/img_succ_tip")
        local img_fail_tip = wolf.UnitUIMgr:GetUINode(panel, "panel_info/img_fail_tip")
        Utils.GetNationAlias(icon_nation, i)
        img_nation:SetImageInfo("img_force_" .. i)
        label_demage:SetTextStr(Utils.NumberFormat(demage))
        img_succ_tip:Hide()
        img_fail_tip:Hide()
        if is_suc then
            img_succ_tip:Show()
            img_fail_tip:Hide()
        else
            local boss_area_id = MainUI.GetBossArear()
            if data.state ~= 0 then
                img_fail_tip:Show()
            end
            img_succ_tip:Hide()
        end
    end

    if not self.shots then
        WorldBossInfoMgr.JoinShotGroup(self.boss_id)
    else
        self:SetShotVisible(true)
    end
    self.container:SetIndex(1)
    self.container:Show()
    self.layout:Show()
end

function WorldBossInfoView:SendShot( msg )
    ChatMgr.SendTextContent(msg, ChatChannelType.NATIONTASKSHOT, function ( ... )
        local edit_input = wolf.UnitUIMgr:GetUINode(self.panel_reslut, "panel_edit/edit_input")
        edit_input:SetText("")
    end,self.boss_id)
end

function WorldBossInfoView:InitShot( datas )
    if self.shots then
        self:SetShotVisible(false)
    else
        self.shots = require("src.app.common.message.ShotMessage").new(self.panel_shot, 160, 10,1)
        self.shots:SetLoop(-1)
        self.shots:SetOverlapping(false)
        ChatMgr.delegate = self
    end
    self.shots:SetShotDatas(datas)
    self:SetShotVisible(true)
end

function WorldBossInfoView:SetShotVisible( visible )
    if self.shots == nil then
        return
    end
    if visible then
        self.shots:StartShot()
        self.panel_shot:Show()
    else
        self.shots:StopShot()
        self.panel_shot:Hide()
    end
end

function WorldBossInfoView:AddShot( data ,uid )
    if uid and tonumber(uid) ~= tonumber(self.boss_id) then
        return
    end
    self.shots:AddShotData(data)
end

function WorldBossInfoView:ShowRuleView(  )
    PageMgr.OpenView("src.app.worldbossInfo.view.WorldBossInfoRule",nil,Common.Pack(self.rule_panel))
end
            

return WorldBossInfoView
