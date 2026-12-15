local TabPtReward = class("TabPtReward")

function TabPtReward:ctor(ui)
    self.ui = ui

    self.requestID = nil
    self.rewardInfo = nil

    self.lbl_score = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_score")
    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    --
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxItem(evt)
    end)
end

function TabPtReward:Start()
    self:RequestInfo()
end

function TabPtReward:Over()
    DoEvent.RemoveEvent(Evt.Evt_CrossFight_Season_Reward, self.requestID)
end

function TabPtReward:RequestInfo()
    local function RefreshUI(rewardInfo)
        if not rewardInfo then
            print("--- server error ---")
        else
            self.rewardInfo = rewardInfo
            self.lbl_score:SetTextStr(string.format(Utils.GetString("world_kfgz_div_reward_pt"), self.rewardInfo.score))
            self.box:SetItemNum(#self.rewardInfo.scoreList)
            self:UpdateTitle()
            self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_CrossFight_Season_Reward, RefreshUI)
end

function TabPtReward:UpdateTitle()
    local lbl_turn   = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_turn")
    local rich_time  = wolf.UnitUIMgr:GetUINode(self.ui, "rich_time")
    --
    lbl_turn:SetTextStr(string.format(Utils.GetString("world_kfgz_season_turn"), self.rewardInfo.turnId))
    local time_ymr1 = os.date("%Y/%m/%d", Utils.TimeToGMT(self.rewardInfo.seasonStart/1000))
    local time_hms1 = os.date("%X", Utils.TimeToGMT(self.rewardInfo.seasonStart/1000))
    local time_ymr2 = os.date("%Y/%m/%d", Utils.TimeToGMT(self.rewardInfo.seasonEnd/1000))
    local time_hms2 = os.date("%X", Utils.TimeToGMT(self.rewardInfo.seasonEnd/1000))
    rich_time:SetTextStr(
        string.format(Utils.GetString("world_kfgz_season_cycle"), time_ymr1 .. '  ' .. time_hms1 .. '-' .. time_ymr2 .. ' ' .. time_hms2))
end

function TabPtReward:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.rewardInfo.scoreList[index]
    --
    local panel_reward  = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")
    local num           = wolf.UnitUIMgr:GetUINode(ui, "num")
    local btn           = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local img_recv      = wolf.UnitUIMgr:GetUINode(ui, "img_recv")
    --
    num:SetTextStr(data.score)
    local rewardCnt = #data.rewards > 4 and 4 or #data.rewards
    for i = 1, 4 do
        local child = wolf.UnitUIMgr:GetUINode(panel_reward, "reward"..i)
        child:SetVisible(i<=rewardCnt)
        if i<=rewardCnt then
            UIicon.SetItem(child, UIicon.ActivityFestivalPropData(data.rewards[i]))
        end
    end
    panel_reward:SetLocalPos(cc.p(398+(4-rewardCnt)*(72-26), 0))
    --
    UIbtn.MakeBtn(btn, "san_slg_ui_btn_lingqu", function()
        if 0 == data.rewardState then
            MessageInfo.ShowMsgError("world_kfgz_season_reward_status_err")
        else
            self:RecvReward(data.scoreId)
        end
    end)
    if 2 == data.rewardState then
        btn:SetVisible(false)
        img_recv:SetVisible(true)
    else
        btn:SetVisible(true)
        if 1 == data.rewardState then
            UIbtn.ActiveBtn(btn)
        else
            UIbtn.ForbidBtn(btn)
        end
        img_recv:SetVisible(false)
    end
end

function TabPtReward:RecvReward(id)
    local function Callback()
        self.rewardInfo = KFGZEntranceMgr.rewardCtrl:GetSeasonRewardInfo()
        self.box:RefreshItem()
    end
    KFGZEntranceMgr.GetSeasonReward(id, Callback)
end

return TabPtReward