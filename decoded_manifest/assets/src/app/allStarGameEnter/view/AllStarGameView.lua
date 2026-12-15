local AllStarGameView =  class("AllStarGameView", require "src.app.common.view.UIDialogNew")

function AllStarGameView:ctor()
    self.tab_idx = -1
    self.prapare_view = nil

    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/all_star_game_entrance.layout")
    self.layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")

    self.panel_queue = wolf.UnitUIMgr:GetUINode(self.layout, "panel_queue")
    self.panel_rule = wolf.UnitUIMgr:GetUINode(self.layout, "panel_rule")
    self.panel_appoint = wolf.UnitUIMgr:GetUINode(self.layout, "panel_appoint")

    local panel_enter = wolf.UnitUIMgr:GetUINode(self.layout, "panel_enter")
    self.con_enter = wolf.UnitUIMgr:GetUINode(panel_enter, "con")
    self.con_enter:Hide()

    self.label_time = wolf.UnitUIMgr:GetUINode(panel_enter, "img_bottom_tips_bg/label_time")
    self.label_not_open = wolf.UnitUIMgr:GetUINode(panel_enter, "label_not_open")
    self:ShowIsOpen(false)

    local panel_tab = wolf.UnitUIMgr:GetUINode(panel_enter, "panel_tab")
    local tab_txt = {"all_star_game_tab_name_1", "all_star_game_tab_name_2", "all_star_game_tab_name_3"}
    self.tab  = UITab.MakeTabHorDlg(panel_tab, 1334, tab_txt, function ( event )
        local idx = event:GetData_int()
        self:SwitchView(idx)
    end)
end

function AllStarGameView:Start()
    AppUser.AddPush("qmx@push@stageChange", "AllStarGameView", function(pushInfo)
        self:PushFunc(pushInfo)
    end)
end

function AllStarGameView:Over()
    self:ClearTimer()
    AppUser.RemovePush("qmx@push@stageChange", "AllStarGameView")
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function AllStarGameView:InitTab( idx )
    self.con_enter:Show()
    self.tab:InitTab(idx - 1)
end

function AllStarGameView:SwitchView( idx )
    if self.tab_idx == idx then
        return
    end
    self.con_enter:SetIndex(idx)
    self.tab_idx = idx

    if self.tab_idx > 1 then
       self:ClearTimer()
    end
    self:ShowIsOpen(false)
    AllStarGameEnterMgr.LoadAllStarGameInfo( idx + 1 )
end

function AllStarGameView:GetPanel( idx )
    if not idx then
        return self.con_enter:GetCurControl()
    end
    return self.con_enter:GetControlByIndex(idx)
end

function AllStarGameView:ClearTimer()
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
    self.label_time:Hide()
end

function AllStarGameView:ShowIsOpen(visible)
    self.label_not_open:SetVisible(visible)
end

function AllStarGameView:ShowTimer(leftMilliseconds)
    self:ClearTimer()
    self:ShowIsOpen(false)

    if leftMilliseconds <= 0 then
        return
    end

    local stage_str = "all_star_game_stage_end_time_"
    local stage_info = AllStarGameEnterMgr.dataMgr:GetStageInfo()
    if stage_info.stage == 1 or stage_info.stage == 2 then
        stage_str = stage_str..stage_info.stage
    elseif stage_info.stage >=3 and stage_info.stage < 5 then
        stage_str = stage_str.."3"
    elseif stage_info.stage == 5 then
        stage_str = stage_str.."4"
    elseif stage_info.stage == 6 and self.tab_idx == 1 then
        stage_str = stage_str.."5"
    else
        return
    end

    self.label_time:Show()
    self.timer = Utils.SetTextTimerUI(self.label_time, leftMilliseconds, function ()
        AllStarGameEnterMgr.RequestStageInfo()
    end , nil, stage_str)
end

-- 赛前准备阶段
function AllStarGameView:ShowPrepareView(data)
    if not self.prapare_view then
        self.prapare_view = require("src.app.allStarGameEnter.view.AllStarGamePrepareView").new(self:GetPanel(0))
    end
    self.prapare_view:ShowView(data)
end

-- 战斗入口界面
function AllStarGameView:ShowBattleView(data)
    self:ShowTimer(data.endTime)
    local panel_battle = self:GetPanel()

    local btn_battle = wolf.UnitUIMgr:GetUINode(panel_battle, "battle")
    if data.battleState == 1 then
        btn_battle:SetUIState(true)
        btn_battle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
            AllStarGameEnterMgr.EnterBattleScene()
        end)
    else
        btn_battle:SetUIState(false)
    end

    local img_force = wolf.UnitUIMgr:GetUINode(panel_battle, "panel_force/img_force")
    img_force:SetImageInfo("img_force_"..data.forceId)
    if data.forceId > 0 then
        img_force:Show()
    else
        img_force:Hide()
        btn_battle:SetUIState(false)
    end

    local zhucheng = wolf.UnitUIMgr:GetUINode(panel_battle, "zhucheng")
    for i=1, 3 do
        local panel = wolf.UnitUIMgr:GetUINode(zhucheng, i)
        local img_benguo = wolf.UnitUIMgr:GetUINode(panel, "img_benguo")
        if data.forceId == i then
            img_benguo:Show()
        else
            img_benguo:Hide()
        end
    end

    local btn_help = wolf.UnitUIMgr:GetUINode(panel_battle, "btn_help")
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function (event)
        AllStarGameEnterMgr.ShowRule("all_star_game_battle_rule")
    end)
end

-- 奖励预览界面
function AllStarGameView:ShowRewardView(data)
    self.reward_list = data.rewardList
    local panel_reward = self:GetPanel()
    for i=1,3 do
        local item = wolf.UnitUIMgr:GetUINode(panel_reward, "panel/item"..i)
        local con_rank = wolf.UnitUIMgr:GetUINode(item, "con_rank")
        con_rank:SetIndex(i - 1)

        local box_rwd = wolf.UnitUIMgr:GetUINode(item, "box_rwd")
        if self.reward_list then
            if self.reward_list[i] and #self.reward_list[i].reward > 0 then
                box_rwd:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function (event)
                    local objectData = event:GetData_object()
                    local index = objectData:GetIndex() + 1
                    local item = objectData:GetUIControl()
                    local data = self.reward_list[i].reward[index]

                    data = UIicon.AllStarGame_Reward(data)
                    if not data.pic then
                        data.pic = UIicon.GetPic( data.name )
                    end
                    UIicon.SetItem(item, data)

                end)
                box_rwd:SetItemNum(#self.reward_list[i].reward)
            end
        end
        local glory = wolf.UnitUIMgr:GetUINode(item, "glory")
        if self.reward_list[i].glory > 0 then
            glory:SetTextStr(self.reward_list[i].glory)
        else
            glory:SetTextStr("???")
        end
    end
end

function AllStarGameView:PushFunc(pushInfo)
    -- stage       // 投票阶段(1), 队长确认势力阶段(2), 队员加入队伍阶段(3), 对战批准阶段(4)，备战阶段(5), 战斗阶段(6)
    if pushInfo.state == 4 and pushInfo.data.stage == 4 then
        AllStarGameEnterMgr.RequestStageInfo()
    end
end

return AllStarGameView