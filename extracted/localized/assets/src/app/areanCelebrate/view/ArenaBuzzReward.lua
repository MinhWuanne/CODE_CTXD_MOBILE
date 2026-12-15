local ArenaBuzzReward = class("ArenaBuzzReward", require("src.app.common.view.UIDialogNew"))

function ArenaBuzzReward:ctor(ui)
    self.super.ctor(self, DialogType.tishi)
    --
    self.ui = ui
    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxItem(evt)
    end)
end

function ArenaBuzzReward:Start()
    local function RefreshUI(info)
        if not info then
            print("--- server error ---")
        else
            self.rewardInfo = info
            self.box:SetItemNum(#self.rewardInfo.list)
            self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Cross_Arena_Buzz_Reward, RefreshUI)
    --
    self.super.Start(self, self.ui, "arenaCelebrate_buzz_reward_info_0", true, true, false)
end

function ArenaBuzzReward:Over()
    self.super.Over(self)
end

function ArenaBuzzReward:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local panel_reward = wolf.UnitUIMgr:GetUINode(ui, "panel_reward")
    local img_recv     = wolf.UnitUIMgr:GetUINode(ui, "img_recv")
    local btn          = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local num          = wolf.UnitUIMgr:GetUINode(ui, "num")
    --
    local data = self.rewardInfo.list[index]
    --
    num:SetTextStr(data.popularity)
    local rewardCnt = #data.rewards > 4 and 4 or #data.rewards
    for i = 1, 4 do
        local child = wolf.UnitUIMgr:GetUINode(panel_reward, "reward"..i)
        child:SetVisible(i<=rewardCnt)
        if i<=rewardCnt then
            UIicon.SetItem(child, UIicon.ActivityFestivalPropData(data.rewards[i]))
        end
    end
    panel_reward:SetLocalPos(cc.p(336+(4-rewardCnt)*(72-26), 0))
    --
    UIbtn.MakeBtn(btn, "san_slg_ui_btn_lingqu", function()
        if 0 == data.rewardState then
            MessageInfo.ShowMsgError("world_kfgz_season_reward_status_err")
        else
            self:RecvReward(data)
        end
    end)
    if not data.isReceived then
        btn:SetVisible(false)
        img_recv:SetVisible(true)
    else
        btn:SetVisible(true)
        if self.rewardInfo.myPopularity >= data.popularity then
            UIbtn.ActiveBtn(btn)
        else
            UIbtn.ForbidBtn(btn)
        end
        img_recv:SetVisible(false)
    end
end

function ArenaBuzzReward:RecvReward(data)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            Utils.ShowRewards(data.rewards)
            ArenaCelebrateMgr.buzzRewardCtrl:SetRewardStatus(data.rewardId)
            self.box:RefreshItem()
        end
    end
    Network.Send_A("celebration@receive", {rewardId = data.rewardId}, Recv)
end

return ArenaBuzzReward