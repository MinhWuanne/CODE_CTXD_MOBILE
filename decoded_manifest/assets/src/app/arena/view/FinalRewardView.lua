local FinalRewardView = class("FinalRewardView", require("src.app.common.view.UIDialogNew"))

function FinalRewardView:ctor(ui)
    self.super.ctor(self, DialogType.tishi)

    self.ui = ui

    self.rankID = nil
    self.rankRewards = nil

    self.box_reward = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.ui:Hide()
    
    self.box_reward:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetRewardBox(event)
    end)
end

function FinalRewardView:Start()
    self.super.Start(self, self.ui, "arena_kf_final_rank_reward", true, true, false)

    self:GetRankRewards(function(rankRewards)
        self.rankRewards = rankRewards
        self.box_reward:SetItemNum(#rankRewards)
    end)
end

function FinalRewardView:Over()
    self.ui:Hide()

    if self.rankID then
        Network.Remove_B(self.rankID)
        self.rankID = nil
    end
    self.super.Over(self)
end

function FinalRewardView:SetRewardBox(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local rewardInfo = self.rankRewards[index]

    local panel_rank = wolf.UnitUIMgr:GetUINode(ui, "rank")
    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")

    wolf.UnitUIMgr:GetUINode(panel_rank, "num"):SetVisible(rewardInfo.rank > 2)
    wolf.UnitUIMgr:GetUINode(panel_rank, "img"):SetVisible(rewardInfo.rank <= 2)
    if rewardInfo.rank <= 2 then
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

function FinalRewardView:GetRankRewards(callback)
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
            else
            end
        end
        Network.Send_A("cross@getFinalRewardList", {}, Recv)
    end
end

---------

return FinalRewardView