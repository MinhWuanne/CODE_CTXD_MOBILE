local ArenaRankView = class("ArenaRankView", require("src.app.common.view.UIDialogNew"))

function ArenaRankView:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui

    self.rankID = nil
    self.firstShow = true
    self.isCross = false

    self.box_rank = wolf.UnitUIMgr:GetUINode(self.ui, "1/common_rank")
    self.box_reward = wolf.UnitUIMgr:GetUINode(self.ui, "2/box")
    self.ui:Hide()
    
    self.box_reward:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetRewardBox(event)
    end)

    self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "tab")
    local tabTitle = {"arena_fight_point_rank", "arena_fight_pt_randk_reward"}
    self.tab = UITab.MakeTabVerDlg(self.panel_tab, 149, 516, tabTitle)
    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(event)
        self:SwitchTab(event)
    end)
end

function ArenaRankView:Start(isCross)
    self.isCross = isCross
    self.tab:InitTab(0)
    self.super.Start(self, self.ui, "arena_fight_rankboard", true, true, false)
end

function ArenaRankView:Over()
    DownloadMgr.DeleteAllDownload("UIRank")
    self.ui:Hide()

    if self.rankID then
        Network.Remove_B(self.rankID)
        self.rankID = nil
    end

    PlayerRankMgr.RemoveDelegateAndOverMgr()
    self.super.Over(self)
end

function ArenaRankView:SwitchTab(event)
    local index = event:GetData_int()
    self:SwitchRankShow(index+1)
    if index == 0 then
        if self.firstShow then
            PlayerRankMgr.SetCross(self.isCross and PlayerHeroInfoType.CROSS_ARENA or PlayerHeroInfoType.NORMAL)
            PlayerRankMgr.ShowRankInOtherMgr(self.isCross and 1001 or 101, self)
            self.firstShow = false
        end
    elseif index == 1 then
        self:GetRankRewards(function(rankRewards)
            self.rankRewards = rankRewards
            self.box_reward:SetItemNum(#rankRewards)
        end)
    end
end

function ArenaRankView:SwitchRankShow(index)
    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.ui, tostring(i)):SetVisible(i == index)
    end
end

function ArenaRankView:SetRewardBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local rewardInfo = self.rankRewards[index]

    local panel_rank = wolf.UnitUIMgr:GetUINode(ui, "rank")
    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")

    wolf.UnitUIMgr:GetUINode(panel_rank, "num"):SetVisible(rewardInfo.rank > 3)
    wolf.UnitUIMgr:GetUINode(panel_rank, "img"):SetVisible(rewardInfo.rank <= 3)
    if rewardInfo.rank <= 3 then
        wolf.UnitUIMgr:GetUINode(panel_rank, "img"):SetIndex(rewardInfo.rank-1)
    else
        local preRank = self.rankRewards[index-1].rank
        wolf.UnitUIMgr:GetUINode(panel_rank, "num"):SetTextStr(preRank+1 .. "-" .. rewardInfo.rank)
    end
    local width = 72*#rewardInfo.rewards+25*(#rewardInfo.rewards-1)
    for i = 1, 6 do
        local icon = wolf.UnitUIMgr:GetUINode(panel_reward, "item"..i)
        local reward = rewardInfo.rewards[i]
        icon:SetVisible(reward~=nil)
        if reward then
            UIicon.SetItem(icon, UIicon.SevenRewardItem(reward))
        end
    end
    panel_reward:SetLocalPos(cc.p(318+(552-width)/2, 0))
end

---------
function ArenaRankView:Show(rank_info)
    UIRank.InitUI(self.box_rank, 470, #rank_info, PlayerRankMgr.GetDatasByIdx, "kindom_battle_rank_info_9", "kindom_battle_dialogbox_info_20", "kindom_battle_rank_info_10", "arena_fight_point", nil, PlayerRankMgr.CheckDatas, nil, rank_info.self)
end

function ArenaRankView:SetRankNum( num, top_data, scroll )
    UIRank.InitUI(self.box_rank, 470, num, PlayerRankMgr.GetDatasByIdx, "kindom_battle_rank_info_9", "kindom_battle_dialogbox_info_20", "kindom_battle_rank_info_10", "arena_fight_point", nil, PlayerRankMgr.CheckDatas, nil, top_data)
    if scroll then
        local box = wolf.UnitUIMgr:GetUINode(self.box_rank,"rank")
        box:SetCurScroll(scroll)
    end
end

function ArenaRankView:SetChangeNum()
end

function ArenaRankView:GetRankRewards(callback)
    if self.rankRewards then
        if callback then
            callback(self.rankRewards)
        end
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if callback then
                    callback(recv_data.data.rankRewars)
                end
            end
        end
        if not self.isCross then
            self.rankID = Network.Send_B("getArenaRankRewardList", {}, Recv)
        else
            self.rankID = Network.Send_B("cross@getArenaRankRewardList", {}, Recv)
        end
    end
end

---------

return ArenaRankView