local EscortArmyView = class("EscortArmyView", require "src.app.common.view.UIDialogNew")

function EscortArmyView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/escort_army.layout")
    --
    self.vehicleInfo = nil
    self.requestID = nil
    --
    self.ui = wolf.UnitUIMgr:GetUINode(self.layout, "layout/root")
    self.prog_cd = wolf.UnitUIMgr:GetUINode(self.ui, "prog_cd")
    self.lbl_cnt = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_cnt")
    self.lbl_time = wolf.UnitUIMgr:GetUINode(self.ui, "lbl_time")
    self.panel_rewards = wolf.UnitUIMgr:GetUINode(self.ui, "panel_rewards")
    self.box = wolf.UnitUIMgr:GetUINode(self.panel_rewards, "box")
    self.btn_rule = wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro/btn_rule")
    self.btn_start = wolf.UnitUIMgr:GetUINode(self.ui, "1/btn_start")

    for i = 1, 2 do
        wolf.UnitUIMgr:GetUINode(self.ui, tostring(i)):Hide()
    end

    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxItem(evt)
    end)

    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local first, second = UIHelper.GetRule("escort_army_rule_", 4)
        PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(first, second), Common.Pack(nil))
    end)

    self.btn_start:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
         WHszcMgr.StartHsTask(PageMgr.CloseView)
    end)

    self.ui:Hide()

    self.super.ctor(self, DialogType.tishi)
end

function EscortArmyView:Start()
    local function Callback()
        self:UpdateUI()
        self.ui:Show()
        self.box:SetItemNum(#self.vehicleInfo.rewards)
    end
    self:GetPlayerVehicleInfo(Callback)
    self.super.Start(self, self.ui, "escort_army_info_8")
end

function EscortArmyView:Over()
    if self.requestID then
        Network.Remove_B(self.requestID)
        self.requestID = nil
    end
    self.super.Over(self)
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/escort_army.layout")
end

function EscortArmyView:UpdateUI()
    self.lbl_cnt:SetTextStr(string.format(Utils.GetString("escort_army_info_3"), self.vehicleInfo.count..'/'..self.vehicleInfo.maxCount))
    local startMonth, startDay = os.date("%m", Utils.TimeToGMT(self.vehicleInfo.startDate/1000)), os.date("%d", Utils.TimeToGMT(self.vehicleInfo.startDate/1000))
    local endMonth, endDay = os.date("%m", Utils.TimeToGMT(self.vehicleInfo.endDate/1000)), os.date("%d", Utils.TimeToGMT(self.vehicleInfo.endDate/1000))
    self.lbl_time:SetTextStr(string.format(Utils.GetString("escort_army_info_10"), startMonth, startDay, endMonth, endDay, self.vehicleInfo.dayStarHour, self.vehicleInfo.dayEndHour))
    wolf.UnitUIMgr:GetUINode(self.ui, "1"):SetVisible(not self.vehicleInfo.haveTask)
    wolf.UnitUIMgr:GetUINode(self.ui, "2"):SetVisible(self.vehicleInfo.haveTask)
    if self.vehicleInfo.haveTask then
        self:UpdateTask()
    end
end

function EscortArmyView:UpdateTask()
    local btn_city = wolf.UnitUIMgr:GetUINode(self.ui, "2/city")
    local rich_seat = wolf.UnitUIMgr:GetUINode(self.ui, "2/rich_seat")
    local img_nation = wolf.UnitUIMgr:GetUINode(btn_city, "img_nation")
    local lbl_name = wolf.UnitUIMgr:GetUINode(btn_city, "name")
    local img_city = wolf.UnitUIMgr:GetUINode(btn_city, "city")
    --
    rich_seat:SetTextStr(string.format(Utils.GetString("escort_army_info_9"), self.vehicleInfo.inAreaName))
    lbl_name:SetTextStr(self.vehicleInfo.targetAreaName)
    Utils.GetNationAlias(img_nation, self.vehicleInfo.targetAreaForce)
    img_city:SetImageInfo(WCityMgr.GetCityTerrain(self.vehicleInfo.targetAreaId))
    --
    btn_city:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.CloseStackView("EscortArmyView")
        WViewMgr.MoveTo(WRoadMgr.GetCityPos(self.vehicleInfo.targetAreaId), true)
        WArrowMgr.ShowLimit(cc.pAdd(WRoadMgr.GetCityPos(self.vehicleInfo.targetAreaId), cc.p(0, 120)), 5)
    end)
end

function EscortArmyView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    local data = self.vehicleInfo.rewards[index]
    UIicon.SetItem(ui, UIicon.ItemDataWithTipsAName(data))
end

function EscortArmyView:GetPlayerVehicleInfo(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            self.vehicleInfo = recv_data.data
            if callback then
                callback()
            end
        end
    end
    self.requestID = Network.Send_B("vehicle@getPlayerVehicleInfo", {}, Recv)
end

function EscortArmyView:StartTask(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("vehicle@playerStartVehicleTask", {}, Recv)
end

return EscortArmyView