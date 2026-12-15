local TabDivReward = class("TabDivReward")

function TabDivReward:ctor(ui)
    self.ui = ui

    self.box      = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.rich_div = wolf.UnitUIMgr:GetUINode(self.ui, "rich_div")

    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxItem(evt)
    end)
end

function TabDivReward:Start()
    self:RequestInfo()
end

function TabDivReward:Over()
    DoEvent.RemoveEvent(Evt.Evt_CrossFight_Div_Reward, self.requestID)
end

function TabDivReward:RequestInfo()
    local function RefreshUI(rewardInfo)
        if not rewardInfo then
            print("--- server error ---")
        else
            self.rewardInfo = rewardInfo
            self.rich_div:SetTextStr(string.format(Utils.GetString("world_kfgz_div_reward_name"), self.rewardInfo.divName))
            self.box:SetItemNum(#self.rewardInfo.divList)
            self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_CrossFight_Div_Reward, RefreshUI)
end

function TabDivReward:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = self.rewardInfo.divList[index]
    --
    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")
    local img_div      = wolf.UnitUIMgr:GetUINode(ui, "img_div")
    local lbl_div      = wolf.UnitUIMgr:GetUINode(ui, "lbl_div")
    local img_recv     = wolf.UnitUIMgr:GetUINode(ui, "img_recv")
    local btn          = wolf.UnitUIMgr:GetUINode(ui, "btn")
    --
    img_div:SetImageInfo(KFGZEntranceMgr.GetImageByLevel(data.div))
    lbl_div:SetTextStr(data.name)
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
    --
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
        self:GetDivReward(data.div)
    end)
end

function TabDivReward:GetDivReward(div)
    local function Callback()
        KFGZEntranceMgr.divCtrl:SetDivRewardStatus(div, true)
        self.box:RefreshItem()
    end
    KFGZEntranceMgr.GetDivReward(div, Callback)
end

return TabDivReward