local PreferentialView = class("PreferentialView")

function PreferentialView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/preferential.layout")

    self.activityInfo = nil
    self.activityId = nil
    self.taskId = nil

    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root")
    self.btn_jump = wolf.UnitUIMgr:GetUINode(self.ui, "btn_jump")
    self.lbl_time = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time")
    self.prog_time = wolf.UnitUIMgr:GetUINode(self.ui, "prog_time")
    self.rich_task = wolf.UnitUIMgr:GetUINode(self.ui, "rich_task")
    self.rich_target = wolf.UnitUIMgr:GetUINode(self.ui, "rich_target")
    self.lbl_extra = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_extra")
    self.rich_title = wolf.UnitUIMgr:GetUINode(self.ui, "rich_title")
    self.panel_rewards = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rewards")
    self.img_hero = wolf.UnitUIMgr:GetUINode(self.ui, "clip/img_hero")

    self.modal, self.btn = Utils.AddModal(self.ui, 200)
    self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
    self.ui:Show()
end

function PreferentialView:Start(activityId)
    self.activityId = activityId
    self.taskId = taskId
    self:GetActivityInfo()
end

function PreferentialView:Over()
    if self.modal then
        Utils.RemoveModal(self.modal, true)
        self.modal = nil
    end
	UICreature.Release("PreferentialView")
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/preferential.layout")
end

function PreferentialView:UpdateUI()
    if self.activityInfo.bigIcon then
        local champId = HeroConfig.GetHeroInfoByName(self.activityInfo.bigIcon)
        UICreature.Set("PreferentialView", self.img_hero, false, champId, HeroConfig.TARGET.Card, true, nil, true)
    end
    --
    if self.activityInfo.taskList[1].requestList[1].completed then
        UIbtn.MakeBtn(self.btn_jump, "san_slg_ui_btn_lingqu", function()
            self:RecvReward(self.activityInfo.taskList[1].taskVid)
        end)
    else
        UIbtn.MakeBtn(self.btn_jump, "san_slg_common_charge", function()
            PageMgr.CloseStackView("PreferentialView")
            PageMgr.OpenMgr("ChargeMgr")
        end)
    end
    --
    self.rich_title:SetTextStr("preferential_activity_info_3")
    self.rich_task:SetTextStr(self.activityInfo.smallTitle)
    self.rich_target:SetTextStr(self.activityInfo.taskList[1].requestList[1].requestName)
    self.rich_target:SetTextStr(string.format(Utils.GetString("preferential_activity_info_4"), self.activityInfo.taskList[1].requestList[1].requestName))
    self.lbl_extra:SetTextStr(self.activityInfo.extraDesc)
    --
    self:UpdateRewards()
    self:UpdateTimer()
end

function PreferentialView:UpdateRewards()
    for i = 1, 4 do
        local reward = self.activityInfo.taskList[1].rewardList[i]
        local icon = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "reward"..i)
        icon:SetVisible(nil~=reward)
        if reward then
            UIicon.SetItem(icon, UIicon.ItemDataWithTips(reward))
        end
    end
    --
    local rewardCnt = #self.activityInfo.taskList[1].rewardList
    self.panel_rewards:SetLocalPos(cc.p(-90+((4-rewardCnt)*120)/2, -62))
    for i = 1, 3 do
        local lbl = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "lbl_"..i)
        if i >= rewardCnt then
            lbl:SetTextStr("")
        else
            if self.activityInfo.taskList[1].rewardNum == 0 then
                lbl:SetTextStr("preferential_activity_info_5")
            else
                lbl:SetTextStr("preferential_activity_info_6")
            end
        end
    end
    if 0 == self.activityInfo.taskList[1].rewardNum then
        wolf.UnitUIMgr:GetUINode(self.ui, "lbl_intro"):SetTextStr("")
    else
        wolf.UnitUIMgr:GetUINode(self.ui, "lbl_intro"):SetTextStr(string.format(Utils.GetString("preferential_activity_info_2"), rewardCnt, self.activityInfo.taskList[1].rewardNum))
    end
end

function PreferentialView:UpdateTimer()
    local day = math.floor(self.activityInfo.leftTime / (3600*24*1000))
    local leftTime = self.activityInfo.leftTime - day*3600*24*1000
    if leftTime == 0 and day >= 1 then
        leftTime = 3600*24*1000
        day = day - 1
    end

    if leftTime > 0 then
        self.lbl_time:SetTextStr(string.format(Utils.GetString("preferential_activity_info_1"), day))

        self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        self.prog_time:SetProgressTime(3600*24)
        self.prog_time:SetMaxNum(3600*24*1000)
        self.prog_time:SetCurNum(leftTime, true)
        self.prog_time:SetCurNum(0, false)
        --
        local function TimerOver()
            self.prog_time:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            self.activityInfo.leftTime = self.activityInfo.leftTime - leftTime
            self:UpdateTimer()
        end
        self.prog_time:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, TimerOver)
    end
end

function PreferentialView:RecvReward(taskId)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            Utils.ShowRewards(recv_data.data.rewardList)
            PageMgr.CloseStackView("PreferentialView")
        else  
        end
    end
    if 0 == self.activityInfo.taskList[1].rewardNum then
        Network.Send_A("specialCharge@receiveReward", {activityId = self.activityId, taskId = taskId, args = ""}, Recv)
    else
        local rewardList = self.activityInfo.taskList[1].rewardList
        local rewardNum = self.activityInfo.taskList[1].rewardNum
        local function Callback(selects)
            Network.Send_A("specialCharge@receiveReward", {activityId = self.activityId, taskId = taskId, args = table.concat(selects, ",")}, Recv)
        end
        PageMgr.OpenView("src.app.seven.view.UIDialogSelectRewards", Common.Pack(rewardList, rewardNum, nil, Callback, nil, nil, nil, nil))
    end
end

function PreferentialView:GetActivityInfo()
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.activityInfo = recv_data.data
            self:UpdateUI()
        else  
        end
    end
    Network.Send_A("specialCharge@getActivityInfo", {activityId = self.activityId}, Recv)
end

return PreferentialView