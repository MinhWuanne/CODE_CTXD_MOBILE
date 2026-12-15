local AllStarGameQueueView = class("AllStarGameQueueView",require("src.app.common.view.UIDialogNew"))

function AllStarGameQueueView:ctor(root)
    self.cur_list = {}
    self.cur_tab_index = 0
    self.captain_uid = ""
    self.stage_info = nil

    self.super.ctor(self, DialogType.tishi)
    self.ui = root
    self.ui:Show()

    self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_tab")
    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "panel_nation/panel_rank/box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:UpdateBoxItem(event)
    end)
    self.label_apply_members = wolf.UnitUIMgr:GetUINode(self.ui, "panel_nation/panel_rank/label_apply_members")
    self.label_apply_members:Hide()
end

function AllStarGameQueueView:Start(uid)
    AllStarGameEnterMgr.queue_view = self
    self.captain_uid = uid
    self.stage_info = AllStarGameEnterMgr.dataMgr:GetStageInfo()
    self.super.Start(self, self.ui, true, true, nil, false, false)
    self:SetTitle("all_star_game_show_queue_title")
    self:InitTab()
end

function AllStarGameQueueView:Over()
    DownloadMgr.DeleteAllDownload("AllStarGameQueueView")
    self.ui:Hide()
    self.cur_list = {}
    self.super.Over(self)
    AllStarGameEnterMgr.LoadAllStarGameInfo(1)
end

function AllStarGameQueueView:InitTab()
    local tabTitle = {"all_star_game_queue_tab_members", "all_star_game_queue_tab_apply"}
    if self.stage_info.isLeader == 0 or self.captain_uid ~= PlayerData.uniqueId then
        tabTitle = {"all_star_game_queue_tab_members"}
    end

    local tab = self.panel_tab:GetChildAt(0)
    if tab then
        tab:LeaveParent()
    end
    UITab.MakeTabVerDlg(self.panel_tab, 149, 516, tabTitle, function(event) 
        self:SwitchTab(event) 
    end)
end

function AllStarGameQueueView:SwitchTab(event)
    local index = event:GetData_int()
    self.cur_tab_index = index

    local function callback(data)
        self.cur_list = data

        if self.cur_list then
            self.box:SetItemNum(#self.cur_list.playerList)
            if index == 1 and #self.cur_list.playerList == 0 then
                self.label_apply_members:Show()
            end
        end
    end

    self.label_apply_members:Hide()
    if index == 0 then
        AllStarGameEnterMgr.RequestQueueMembersList(self.captain_uid, callback)
    else
        AllStarGameEnterMgr.RequestApplyMembersList(callback)
    end
end

function AllStarGameQueueView:UpdateBoxItem(event)
    local objectData = event:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    local data = self.cur_list.playerList[index]

    local panel_icon = wolf.UnitUIMgr:GetUINode(item, "panel_icon")
    UIicon.SetItem(panel_icon, UIicon.RolePics(data))

    if data.playerPic ~= nil then
        DownloadMgr.AddDownloadPic("AllStarGameQueueView", data.playerPic, wolf.UnitUIMgr:GetUINode(item, "panel_icon"), self.cur_tab_index*100 + index)
    end

    local img_force = wolf.UnitUIMgr:GetUINode(item, "img_force")
    img_force:SetImageInfo(Utils.GetForceIcon(data.forceId))

    local label_lv = wolf.UnitUIMgr:GetUINode(item, "label_lv")
    label_lv:SetTextStr("Lv:"..tostring(data.playerLv))

    local label_server_name = wolf.UnitUIMgr:GetUINode(item, "label_server_name")
    label_server_name:SetTextStr(data.productLine)

    local label_name = wolf.UnitUIMgr:GetUINode(item, "label_name")
    label_name:SetTextStr(data.playerName)

    local label_glory = wolf.UnitUIMgr:GetUINode(item, "label_glory")
    if self.stage_info.isLeader == 1 and self.captain_uid == PlayerData.uniqueId then
        label_glory:SetTextStr(data.glory)
    else
        label_glory:SetTextStr("???")
    end

    local function callback(list)
        self.cur_list = list
        self.box:SetItemNum(#self.cur_list.playerList)
    end

    local btn_agree = wolf.UnitUIMgr:GetUINode(item, "btn_agree")
    btn_agree:Show()
    btn_agree:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        if self.cur_tab_index == 0 then
            -- 任命
            AllStarGameEnterMgr.RequestAppointInfo(data.uniqueId, callback)
        else
            -- 同意加入
            AllStarGameEnterMgr:ToExamineJoin(data.uniqueId, 1, callback)
        end
    end)

    local img_official = wolf.UnitUIMgr:GetUINode(item, "img_official")
    img_official:Hide()

    local label_agree = wolf.UnitUIMgr:GetUINode(btn_agree, "label_agree")
    if self.cur_tab_index == 0 then
        -- 任命
        label_agree:SetTextStr("all_star_game_btn_appoint_title")
        if self.stage_info.isLeader == 0 or data.canAppoint == false or self.captain_uid ~= PlayerData.uniqueId then
            btn_agree:Hide()
            
            if data.officialName and data.officialName ~= "" then
                local label_official_name = wolf.UnitUIMgr:GetUINode(img_official, "label_official_name")
                label_official_name:SetTextStr(data.officialName)
                img_official:Show()
            end
        end
    else
        -- 同意
        label_agree:SetTextStr("all_star_game_btn_agree_title")
    end
end

return AllStarGameQueueView