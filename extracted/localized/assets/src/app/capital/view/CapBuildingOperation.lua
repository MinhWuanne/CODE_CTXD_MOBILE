local CapBuildingOperation = class("CapBuildingOperation")

CapBuildingOperation.BUTTON_INTERVAL = math.pi / 6
CapBuildingOperation.BUTTON_RADIUS = 240

function CapBuildingOperation:ctor()
    self.widget = wolf.UnitUIMgr:GetUINode(CapitalMgr.stage.root, "Panel_capital_building_operation")
    self.widget:Hide()

    self.buildingId = CapitalConstants.BuildingId.NONE

    self.imgCircleBg = wolf.UnitUIMgr:GetUINode(self.widget, "Image_circle")

    self.btnDetail = wolf.UnitUIMgr:GetUINode(self.widget, "btn_detail")
    self.btnUpgrade = wolf.UnitUIMgr:GetUINode(self.widget, "btn_upgrade")
    self.btnUpgradeKillCD = wolf.UnitUIMgr:GetUINode(self.widget, "btn_upgrade_kill_cd")
    self.btnUpgradeKillCD.lblCost = wolf.UnitUIMgr:GetUINode(self.btnUpgradeKillCD, "Label_cost")
    self.btnReap = wolf.UnitUIMgr:GetUINode(self.widget, "btn_reap")
    self.btnFunc1 = wolf.UnitUIMgr:GetUINode(self.widget, "btn_function_1")

    local function OpenDetailsPanel()
        if CapitalConstants.BuildingId.NONE == self.buildingId then return end

        PageMgr.OpenView("src.app.capital.view.CapBuildingDetails", Common.Pack(self.buildingId))
        self:Over()
    end

    local function OpenUpgradePanel()
        if CapitalConstants.BuildingId.NONE == self.buildingId then return end

        PageMgr.OpenView("src.app.capital.view.CapBuildingUpgrade", Common.Pack(self.buildingId))
        self:Over()
    end

    local function UpgradeKillCD()
        if CapitalConstants.BuildingId.NONE == self.buildingId then return end

        CapitalMgr.FinishBuildingUpgrade(self.buildingId, function(buildingId)
            if buildingId == self.buildingId then
                self:Over()
            end
        end)
    end

    local function Reap()
        if CapitalConstants.BuildingId.NONE == self.buildingId then return end

        CapitalMgr.ReapBuindingRes(self.buildingId, function(buildingId, gain)
            if buildingId == self.buildingId then
                local building = CapitalMgr.data.buildings[self.buildingId]
                if not building.outputData.canReap then
                    self:Over()
                end
            end

            CapitalMgr.GetBuildingItem(buildingId):UpdateState(false, false, false, true, gain)
        end)
    end

    local function Function1()
        if CapitalConstants.BuildingId.NONE == self.buildingId then return end

        local buildingItem = CapitalMgr.stage:GetBuildingItem(self.buildingId)
        
        if buildingItem.func1 then
            buildingItem.func1()
        end

        self:Over()
    end

    self.btnDetail:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenDetailsPanel)
    self.btnUpgrade:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenUpgradePanel)
    self.btnUpgradeKillCD:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, UpgradeKillCD)
    self.btnReap:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Reap)
    self.btnFunc1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Function1)

    self.buttons = {
        self.btnDetail,
        self.btnUpgrade,
        self.btnUpgradeKillCD,
        self.btnReap,
        self.btnFunc1
    }
end

function CapBuildingOperation:Start(buildingId)
    if buildingId == self.buildingId then return end
    
    self.buildingId = buildingId

    self.timerCalcKillCDCost = wolf.TimerMgr:GetInstance():CreateTimer(function() self:UpdateKillCDCost_() end, 1, false)
    self.timerCalcKillCDCost:TimerPause()

    self:UpdateUI_()
    self:PlayShow_()
end

function CapBuildingOperation:Over(anim)
    if nil == anim then anim = true end

    if nil ~= self.timerCalcKillCDCost then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerCalcKillCDCost)
        self.timerCalcKillCDCost = nil
    end

    if anim then
        self:PlayHide_()
    else
        self.widget:Hide()
    end

    self.buildingId = CapitalConstants.BuildingId.NONE
end

function CapBuildingOperation:IsStarted()
    return CapitalConstants.BuildingId.NONE ~= self.buildingId
end

function CapBuildingOperation:GetBuildingId()
    return self.buildingId
end

function CapBuildingOperation:ChangeBuilding(buildingId)
    if not self:IsStarted() or buildingId == self.buildingId then return end

    self.buildingId = buildingId

    self.timerCalcKillCDCost:TimerPause()

    self:UpdateUI_()
    self:PlayShow_()
end

function CapBuildingOperation:Refresh()
    local buildingId = self.buildingId
    self:Over(false)
    self:Start(buildingId)
end

function CapBuildingOperation:UpdateUI_()
    local building = CapitalMgr.data.buildings[self.buildingId]

    self.widget:SetLocalPos(CapitalMgr.stage:GetBuildingPosition(self.buildingId))
    
    for _, btn in pairs(self.buttons) do
        btn:Hide()
    end

    self.btnDetail:Show()
    if CapitalConstants.BuildingState.NORMAL == building.state and not building.isLvMax then
        self.btnUpgrade:Show()
    elseif CapitalConstants.BuildingState.UPGRADING == building.state then
        self.btnUpgradeKillCD:Show()
        self:UpdateKillCDCost_()
        self.timerCalcKillCDCost:TimerStart(1)
    end
    if building.outputData and building.outputData.canReap and
        CapitalConfig.buildings[self.buildingId].btn_reap
    then
        self.btnReap:Show()
        local icon = wolf.UnitUIMgr:GetUINode(self.btnReap, "Image_icon")
        icon:SetImageFileInfo(CapitalConfig.buildings[self.buildingId].btn_reap.icon.file)
        icon:SetImageInfo(CapitalConfig.buildings[self.buildingId].btn_reap.icon.res)
        icon:SetImageScale(CapitalConfig.buildings[self.buildingId].btn_reap.icon.scale or 1)
        local label = wolf.UnitUIMgr:GetUINode(self.btnReap, "Label")
        label:SetTextStr(CapitalConfig.buildings[self.buildingId].btn_reap.text)
    end

    if CapitalConfig.buildings[self.buildingId].function_1 then
        self.btnFunc1:Show()
        local icon = wolf.UnitUIMgr:GetUINode(self.btnFunc1, "Image_icon")
        local label = wolf.UnitUIMgr:GetUINode(self.btnFunc1, "Label")
        icon:SetImageFileInfo(CapitalConfig.buildings[self.buildingId].function_1.icon.file or "")
        icon:SetImageInfo(CapitalConfig.buildings[self.buildingId].function_1.icon.res or "")
        icon:SetImageScale(CapitalConfig.buildings[self.buildingId].function_1.icon.scale or 1)
        label:SetTextStr(CapitalConfig.buildings[self.buildingId].function_1.text)

    end
end

function CapBuildingOperation:PlayShow_(callback)
    self.widget:Show()

    local btnsToShow = {}
    for _, btn in pairs(self.buttons) do
        if btn:IsVisible() then
            table.insert(btnsToShow, 1, btn)
        end
    end
    local btnCount = #btnsToShow

    local duration = 0.2
    local delay = 0.1

    local position = cc.p(0, 0)
    local size = nil
    local theta = (math.pi - (btnCount - 1) * CapBuildingOperation.BUTTON_INTERVAL) / 2

    for i = 1, btnCount do
        size = btnsToShow[i]:GetRect()
        position.x = CapBuildingOperation.BUTTON_RADIUS * math.cos(theta) - size.w / 2
        position.y = - CapBuildingOperation.BUTTON_RADIUS * math.sin(theta) - size.h / 2 + 90

        btnsToShow[i]:SetLocalPos(cc.p(-size.w / 2, -50))

        local moveAction = wolf.DoMoveTo:Create(duration, position)
        btnsToShow[i]:SetLocalAlpha(0)
        local fadeInAction = wolf.DoFadeIn:Create(duration)
        local spawnAction = wolf.DoSpawn:Create(moveAction, fadeInAction)
        local delayAction = wolf.DoDelayTime:Create(delay * (btnCount - i))
        local sequenceAction = wolf.DoSequence:Create(delayAction, spawnAction)
        if 1 == i and callback then
            sequenceAction:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
                callback()
            end)
        end
        btnsToShow[i]:RunAction(sequenceAction)
        theta = theta + CapBuildingOperation.BUTTON_INTERVAL
    end

    self.imgCircleBg:SetLocalAlpha(0)
    local fadeInAction = wolf.DoFadeIn:Create(0.15)
    self.imgCircleBg:RunAction(fadeInAction)
end

function CapBuildingOperation:PlayHide_()
    local btnsToHide = {}
    for _, btn in pairs(self.buttons) do
        if btn:IsVisible() then
            table.insert(btnsToHide, 1, btn)
        end
    end
    local btnCount = #btnsToHide
    
    local duration = 0.2
    local delay = 0.1

    local size = nil

    for i = 1, btnCount do
        size = btnsToHide[i]:GetRect()

        local moveAction = wolf.DoMoveTo:Create(duration, cc.p(-size.w / 2, -50))
        local fadeOutAction = wolf.DoFadeOut:Create(duration)
        local spawnAction = wolf.DoSpawn:Create(moveAction, fadeOutAction)
        local delayAction = wolf.DoDelayTime:Create(delay * (i - 1))
        local sequenceAction = wolf.DoSequence:Create(delayAction, spawnAction)
        btnsToHide[i]:RunAction(sequenceAction)
    end

    local fadeOutAction = wolf.DoFadeOut:Create(0.2)
    self.imgCircleBg:RunAction(fadeOutAction)

    local delayAction = wolf.DoDelayTime:Create(duration + (btnCount - 1) * delay)
    delayAction:AddEventLua(Evt.Evt_Core_DoAction_Over, function() self.widget:Hide() end)
    self.widget:RunAction(delayAction)
end

function CapBuildingOperation:UpdateKillCDCost_()
    local building = CapitalMgr.data.buildings[self.buildingId]
    local constructorData = CapitalMgr.data.constructors[building.constructorId]

    self.btnUpgradeKillCD.lblCost:SetTextStr(constructorData.killCDCost)
end

function CapBuildingOperation:GetBuildingOperationBtn(btnName)
    if "func1" == btnName then
        return self.btnFunc1
    end
    return nil
end

return CapBuildingOperation