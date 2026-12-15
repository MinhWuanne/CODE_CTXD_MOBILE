local AllStarGamePrepareView = class("AllStarGamePrepareView")

function AllStarGamePrepareView:ctor(ui)
    self.ui = ui
    self.ui:Hide()
    self.cur_info = nil
    self.stage_info = nil
    self.first_init_page = true

    self.con_prepare = wolf.UnitUIMgr:GetUINode(self.ui, "con_prepare")
    self.btn_help = wolf.UnitUIMgr:GetUINode(self.ui, "btn_help")

    local panel_vote = self.con_prepare:GetControlByIndex(0)
    self.box_vote = wolf.UnitUIMgr:GetUINode(panel_vote, "box")
    self.box_vote:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
        self:UpdateVoteBoxItem(event)
    end)
    self.box_vote:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function (event)
        DownloadMgr.DeleteDownloadPic("AllStarGamePrepareView", event:GetData_int() + 1)
    end)
end

function AllStarGamePrepareView:Start()
end

function AllStarGamePrepareView:Over()
    DownloadMgr.DeleteAllDownload("AllStarGamePrepareView")
end

function AllStarGamePrepareView:ShowView(data)
    self.ui:Show()
    self.btn_help:Hide()

    self.cur_info = data
    AllStarGameEnterMgr.ShowCurStageEndTime(self.cur_info.endTime)

    self.stage_info = AllStarGameEnterMgr.dataMgr:GetStageInfo()
    if self.stage_info.stage == 1 then
        self:ShowVote()
    elseif self.stage_info.stage == 2 then
        self:ShowSelectForce()
    elseif self.stage_info.stage >=3 then
        self:ShowQueue()
    end
end

function AllStarGamePrepareView:ShowVote()
    -- 显示候选者投票
    self.con_prepare:SetIndex(0)

    local cur_offset = self.box_vote:GetCurScroll()
    self.box_vote:SetItemNum(#self.cur_info.candidates)
    if cur_offset then
        self.box_vote:SetCurScroll(cur_offset)
    end

    -- local panel_vote = self.con_prepare:GetCurControl()
    
    self.btn_help:Show()
    self.btn_help:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    self.btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        AllStarGameEnterMgr.ShowRule("all_star_game_vote_rule")
    end)
end

function AllStarGamePrepareView:SetRoleInfo(ui, data, index)
    if not data then
        return
    end

    local panel_icon = wolf.UnitUIMgr:GetUINode(ui, "panel_icon")
    UIicon.SetItem(panel_icon, UIicon.RolePics(data))

    if data.playerPic ~= nil then
        DownloadMgr.AddDownloadPic("VotePrepareView", data.playerPic, panel_icon, index)
    end

    local img_force = wolf.UnitUIMgr:GetUINode(ui, "img_force")
    img_force:SetImageInfo(Utils.GetForceIcon(data.forceId))

    local label_lv = wolf.UnitUIMgr:GetUINode(ui, "label_lv")
    label_lv:SetTextStr("Lv:"..tostring(data.playerLv))

    local label_server_name = wolf.UnitUIMgr:GetUINode(ui, "label_server_name")
    label_server_name:SetTextStr(data.productLine)

    local label_poll_num = wolf.UnitUIMgr:GetUINode(ui, "label_poll_num")
    label_poll_num:SetTextStr(data.votesNum)

    local label_name = wolf.UnitUIMgr:GetUINode(ui, "label_name")
    label_name:SetTextStr(data.playerName)
end

function AllStarGamePrepareView:UpdateVoteBoxItem(event)
    -- 刷新候选人列表
    local objectData = event:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()
    local data = self.cur_info.candidates[index]

    self:SetRoleInfo(item, data)

    local btn_vote = wolf.UnitUIMgr:GetUINode(item, "btn_vote")
    btn_vote:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        if self.cur_info.votedUid and self.cur_info.votedUid ~= "" then
            MessageInfo.ShowMsgError("all_star_game_btn_had_vote_tips")
            return
        end

        -- AllStarGameEnterMgr.RequestVoteRewardList(function (rewardList)
        --     PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(rewardList, RewardsState.available, 
        --     "check_chest_title", "all_star_game_vote_tips", DialogSign.none, function ( ... )
        --         AllStarGameEnterMgr.ToVote(data.uniqueId)
        --     end))
        -- end)
        AllStarGameEnterMgr.RequestVoteRewardList(function (rewardList)
            AllStarGameEnterMgr.ShowRule("all_star_game_vote_tips", function ( ... )
                AllStarGameEnterMgr.ToVote(data.uniqueId)
            end)
        end) 
    end)
    local label_vote = wolf.UnitUIMgr:GetUINode(btn_vote, "label_vote")
    label_vote:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("all_star_game_btn_vote_title"))

    if self.cur_info.votedUid and self.cur_info.votedUid ~= "" then
        if self.cur_info.votedUid == data.uniqueId then
            btn_vote:SetUIState(true)
            label_vote:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("all_star_game_btn_had_vote_title"))
        else
            btn_vote:SetUIState(false)
        end
    else
        btn_vote:SetUIState(true)
    end
end

function AllStarGamePrepareView:ShowSelectForce()
    -- 显示队长选势力情况
    self.con_prepare:SetIndex(1)

    self.btn_help:Show()
    self.btn_help:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    self.btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        AllStarGameEnterMgr.ShowRule("all_star_game_select_force_rule")
    end)

    local panel_select_force = self.con_prepare:GetCurControl()
    local label_selcet_tips = wolf.UnitUIMgr:GetUINode(panel_select_force, "label_selcet_tips")
    if self.cur_info.selectedForce ~= 0 then
        label_selcet_tips:Hide()
    else
        label_selcet_tips:Show()
    end

    for i=1, 3 do
        local panel_force = wolf.UnitUIMgr:GetUINode(panel_select_force, "panel_force"..i)

        local btn_select = wolf.UnitUIMgr:GetUINode(panel_force, "btn_select")
        btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
            if self.cur_info.selectedForce ~= 0 then
                return
            end
            AllStarGameEnterMgr.ShowRule("all_star_game_selected_force_tips", function ( ... )
                AllStarGameEnterMgr.ToSelectForce(i)
            end)
        end)

        local img_shine = wolf.UnitUIMgr:GetUINode(panel_force, "img_shine")
        if self.cur_info.selectedForce ~= 0 then
            if self.cur_info.selectedForce == i then
                img_shine:Show()
                panel_force:SetUIState(true)
            else
                img_shine:Hide()
                panel_force:SetUIState(false)
            end
        end
    end
end

function AllStarGamePrepareView:ShowQueue()
    -- 显示战队信息
    self.btn_help:Show()
    if not self.first_init_page then
        self:RefreshQueue(self.page_queue:GetCurPage())
        return
    end
    self.con_prepare:SetIndex(2)

    self.btn_help:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    self.btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        AllStarGameEnterMgr.ShowRule("all_star_game_join_queue_rule")
    end)

    local panel_queue = self.con_prepare:GetCurControl()
    self.page_queue = wolf.UnitUIMgr:GetUINode(panel_queue, "page")
    self.page_queue:AddEventLua(Evt.Evt_Core_UI_Box_Page_Active, function(evt_data) 
        self:OnPageScrollActive(evt_data)
    end)
    self.page_queue:AddEventLua(Evt.Evt_Core_UI_Box_Page_Show, function(evt_data) 
    end)

    local queues_info = AllStarGameEnterMgr.dataMgr:GetFirstQueuesInfo()
    for i = 0, queues_info.maxGroupId - 1 do
        local snode = self.page_queue:GetPageControl(i)
        if not snode then
            snode = wolf.UnitUIMgr:CreateUITemplate("all_star_panel_queue_cell") 
            self.page_queue:AddPage(snode)
        end
    end

    if queues_info.myGroupId > 1 then
        self.page_queue:SetCurPage(queues_info.myGroupId - 1, true)
    else
        self:RefreshQueue(0)
    end

    local btn_left = wolf.UnitUIMgr:GetUINode(panel_queue, "btn_left")
    btn_left:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:OnPageLeft() end)

    local btn_right = wolf.UnitUIMgr:GetUINode(panel_queue, "btn_right")
    btn_right:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:OnPageRight() end)

    self.first_init_page = false
    -- AllStarGameEnterMgr.RequestQueuesInfo(2)
end

function AllStarGamePrepareView:OnPageLeft()
    self.page_queue:SetCurPage(self.page_queue:GetCurPage() - 1, false)
end

function AllStarGamePrepareView:OnPageRight()
    -- local page = self.page_queue:GetCurPage()
    -- local queues_info = AllStarGameEnterMgr.dataMgr:GetQueuesInfo(page + 1)
    -- if queues_info then
    --     self.page_queue:SetCurPage(page + 1, false)
    -- end

    self.page_queue:SetCurPage(self.page_queue:GetCurPage() + 1, false)
end

function AllStarGamePrepareView:OnPageScrollActive(evt_data)
    local page = evt_data:GetData_int()
    self:RefreshQueue(page)
    -- local queues_info = AllStarGameEnterMgr.dataMgr:GetQueuesInfo(page + 1)

    -- if not self.first_init_page and ( not queues_info or page + 1 < queues_info.maxGroupId) then
    --     AllStarGameEnterMgr.RequestQueuesInfo(page + 2)
    -- end
end

function AllStarGamePrepareView:RefreshQueue(page)
    AllStarGameEnterMgr.RequestQueuesInfo(page + 1, function ()
        local panel_queue = self.page_queue:GetPageControl(page)
        local queues_info = AllStarGameEnterMgr.dataMgr:GetQueuesInfo(page + 1)

        local btn_left = wolf.UnitUIMgr:GetUINode(self.con_prepare:GetCurControl(), "btn_left")
        local btn_right = wolf.UnitUIMgr:GetUINode(self.con_prepare:GetCurControl(), "btn_right")
        btn_left:SetUIState(true)
        btn_right:SetUIState(true)
        if page == 0 then
            btn_left:SetUIState(false)
        elseif page == queues_info.maxGroupId - 1 then
            btn_right:SetUIState(false)
        end
        
        for i = 1, 3 do
            local data = queues_info.teamLeaders[i]
            if not data then
                return
            end

            local panel = wolf.UnitUIMgr:GetUINode(panel_queue, "panel"..i)

            local panel_up = wolf.UnitUIMgr:GetUINode(panel, "panel_up")
            panel_up:Show()
            self:SetRoleInfo(panel_up, data, 100 + i)

            local panel_line = wolf.UnitUIMgr:GetUINode(panel, "panel_line")
            panel_line:Show()

            local panel_down = wolf.UnitUIMgr:GetUINode(panel, "panel_down")
            panel_down:Show()
            local label_selecting = wolf.UnitUIMgr:GetUINode(panel_down, "label_selecting")
            local panel_force_info = wolf.UnitUIMgr:GetUINode(panel_down, "panel_force_info")
            if data.teamForceId and data.teamForceId ~= 0 then
                label_selecting:Hide()
                panel_force_info:Show()

                local img_queue_force = wolf.UnitUIMgr:GetUINode(panel_force_info, "img_queue_force")
                img_queue_force:SetImageInfo("img_force_"..data.teamForceId)

                local img_queue_force_icon = wolf.UnitUIMgr:GetUINode(panel_force_info, "img_queue_force_icon")
                img_queue_force_icon:SetImageInfo(Utils.GetForceIcon(data.teamForceId))

                local label_glory = wolf.UnitUIMgr:GetUINode(panel_force_info, "label_glory")
                if self.stage_info.isLeader == 1 and data.uniqueId == PlayerData.uniqueId then
                    label_glory:SetTextStr(data.glory)
                else
                    label_glory:SetTextStr("???")
                end

                local label_members = wolf.UnitUIMgr:GetUINode(panel_force_info, "label_members")
                label_members:SetTextStr(data.playerNum)
            else
                label_selecting:Show()
                panel_force_info:Hide()
            end

            local panel_btn = wolf.UnitUIMgr:GetUINode(panel, "panel_btn")
            panel_btn:Show()

            local btn_queue = wolf.UnitUIMgr:GetUINode(panel_btn, "btn_queue")
            btn_queue:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
                -- 显示队列信息界面
                AllStarGameEnterMgr.ShowQueueView(data.uniqueId)
            end)

            local btn_join = wolf.UnitUIMgr:GetUINode(panel_btn, "btn_join")
            btn_join:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
                -- 加入战队
                AllStarGameEnterMgr.ShowRule("all_star_game_join_queue_tips", function ( ... )
                    AllStarGameEnterMgr.ToJoinQueue(data.uniqueId, function ( ... )
                        self:RefreshQueue(page)
                    end)
                end)
            end)

            local img_benguo = wolf.UnitUIMgr:GetUINode(panel, "img_benguo")
            img_benguo:Hide()

            local node_list = {}
            table.insert(node_list, btn_queue)
            if self.stage_info.isLeader == 1 or queues_info.isJoined == 1 then
                btn_join:Hide()
            else
                if data.state == 0 and self.stage_info.stage < 5 then
                    btn_join:Show()
                    table.insert(node_list, btn_join)
                else
                    btn_join:Hide()
                    if data.state == 2 then
                        img_benguo:Show()
                    end
                end
            end
            UIHelper.EquidistanceRearrangementPos(panel_btn, node_list)

            local btn_watch = wolf.UnitUIMgr:GetUINode(panel_queue, "btn_watch")
            btn_watch:Show()
            local battle_state_info = AllStarGameEnterMgr.dataMgr:GetBattleStateInfo()
            if queues_info.myGroupId ~= page + 1 and self.stage_info.stage == 6 then
                btn_watch:SetUIState(true)
            else
                btn_watch:SetUIState(false)
            end
            btn_watch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
                -- 开始观战
                AllStarGameEnterMgr.EnterBattleScene(page + 1)
            end)
        end
    end)
end

return AllStarGamePrepareView