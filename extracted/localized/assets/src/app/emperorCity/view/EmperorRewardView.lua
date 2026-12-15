local EmperorRewardView = class("EmperorRewardView")

function EmperorRewardView:ctor()
    self.ui = EmperorRewardMgr.ui_root
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)

    self.ui = wolf.UnitUIMgr:GetUINode(self.ui, "layout_reward")
    local tab = wolf.UnitUIMgr:GetUINode(self.ui, "tab")
    local tabStr = {"emperor_reward_tab_name"}
	UITab.MakeTabHorDlg(tab, 261, tabStr)

    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "panel_content/panel_item/box_item")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetRewardItem(event) end)
end

function EmperorRewardView:Start()
    
end

-- 刷新主界面
function EmperorRewardView:RefreshMainUI()
    local scoreNum = EmperorRewardMgr.rewardInfo.myScore
    
    local myScore = wolf.UnitUIMgr:GetUINode(self.ui, "panel_content/panel_item/score")
    scoreNum = wolf.TranslateMgr:GetInstance():GetText("emperor_reward_info_1") .. scoreNum
    local scoreStr1 = Utils.GenerateHtmlStr({scoreNum, "new_zhanli", 24})
    local scoreStr2 = Utils.GenerateHtmlStr({"        " .. wolf.TranslateMgr:GetInstance():GetText("emperor_reward_info_2"), "new_common_24", 24})
    myScore:SetTextStr(scoreStr1 .. scoreStr2)

    self.box:SetItemNum(#EmperorRewardMgr.rewardInfo.rewards)
end

function EmperorRewardView:SetRewardItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local rewardInfo = EmperorRewardMgr.rewardInfo.rewards[index + 1]

    wolf.UnitUIMgr:GetUINode(ui, "zhezhao"):SetIndex(rewardInfo.rewardState)
    wolf.UnitUIMgr:GetUINode(ui, "score_need"):SetTextStr(wolf.TranslateMgr:GetInstance():GetText("emperor_reward_info_3") .. rewardInfo.needScore)
    for i = 1, 4 do
        if nil ~= rewardInfo.items[i] then
            UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "item_" .. i), UIicon.EmperorBoxRwd2ItemData(rewardInfo.items[i]))
        end
    end

    -- 领取奖励
    if EmperorRewardMgr.RewardState.CanGet == rewardInfo.rewardState then
        local function Click()
            local function onGotCallback()
                Utils.ShowSimpleRewards(rewardInfo.items)
            end
            EmperorRewardMgr.GetReward(rewardInfo.id, onGotCallback)
        end
        wolf.UnitUIMgr:GetUINode(ui, "button"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(ui, "button"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Click)
    else
        local function Click()
            MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("emperor_got_reward_fail"))
        end
        wolf.UnitUIMgr:GetUINode(ui, "button"):RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        wolf.UnitUIMgr:GetUINode(ui, "button"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Click)
    end
end

function EmperorRewardView:Over()
    
end

return EmperorRewardView