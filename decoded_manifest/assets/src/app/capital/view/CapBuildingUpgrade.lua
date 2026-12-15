local CapBuildingUpgrade = class("CapBuildingUpgrade", require "src.app.capital.view.CapBuildingViewBase")

function CapBuildingUpgrade:ctor()
    self.super.ctor(self)

    self.root = wolf.UnitUIMgr:GetUINode(CapitalMgr.LoadLazyLayout(), "Layout_building_upgrade/Panel_building_upgrade")
    self.root:Hide()

    self.pnlName = wolf.UnitUIMgr:GetUINode(self.root, "Panel_name")
    self.pnlName.lblName = wolf.UnitUIMgr:GetUINode(self.pnlName, "Label_name")
    self.pnlName.lblLv = wolf.UnitUIMgr:GetUINode(self.pnlName, "Label_lv")

    self.pnlNextLvInfo = wolf.UnitUIMgr:GetUINode(self.root, "Panel_next_lv")
    self.pnlNextLvInfo.container = wolf.UnitUIMgr:GetUINode(self.pnlNextLvInfo, "Container_info")

    self.pnlConditions = wolf.UnitUIMgr:GetUINode(self.root, "Panel_conditions")
    self.pnlConditions.boxConditions = wolf.UnitUIMgr:GetUINode(self.pnlConditions, "Box_conditions")
    self.pnlConditions.boxConditions:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:UpdateConditionItem_(event)
    end)

    self.pnlConditions.btnUpgrade = wolf.UnitUIMgr:GetUINode(self.pnlConditions, "Btn_upgrade")
    self.pnlConditions.btnUpgradeNoCD = wolf.UnitUIMgr:GetUINode(self.pnlConditions, "Btn_upgrade_no_cd")
    UIbtn.MakeBtn(self.pnlConditions.btnUpgrade, "capital_building_upgrade", function()
        CapitalMgr.UpgradeBuilding(self.buildingId, function(buildingId)
            if buildingId == self.buildingId then
                UITitle.CloseTitle()
            end
        end)
    end)
    UIbtn.MakeBtn(self.pnlConditions.btnUpgradeNoCD, "capital_building_upgrade_no_cd", function()
        CapitalMgr.UpgradeBuildingNoCD(self.buildingId)
        --
        GuideMgr.CheckShow()
    end)

    self.pnlConditions.timerUpgradeTimeSpend = wolf.UnitUIMgr:GetUINode(self.pnlConditions, "ProgressTimer_time")
    self.pnlConditions.lblUpgradeNOCDCost = wolf.UnitUIMgr:GetUINode(self.pnlConditions, "Label_cost")
end

function CapBuildingUpgrade:Start(buildingId)
    self.super.Start(self, buildingId)

    UITitle.SetTitle("CapBuildingUpgrade", CapitalMgr.GetLazyLayoutName(), 0, "capital_building_upgrade")
    UITitle.HideAutoBG()

    CapitalMgr.buildingUpgradeView = self

    self:ResetUI_()
    self.root:PlayShow()

    CapitalMgr.GetBuildingInfo(self.buildingId, function(buildingId)
        if buildingId == self.buildingId then
            self:UpdateUI_()
            GuideMgr.CheckShow()
        end
    end)
end

function CapBuildingUpgrade:Over()
    self.root:PlayHide()

    CapitalMgr.buildingUpgradeView = nil
    
    self.super.Over(self)

    GuideMgr.CheckShow()
end

function CapBuildingUpgrade:Refresh()
    self.super.Refresh(self)

    self:ResetUI_()
    CapitalMgr.GetBuildingInfo(self.buildingId, function(buildingId)
        if buildingId == self.buildingId then
            self:UpdateUI_()
        end
    end)
end

function CapBuildingUpgrade:ResetUI_()
    local building = CapitalMgr.data.buildings[self.buildingId]

    self.pnlName.lblName:SetTextStr(building.name)
    if not (1 == building.lv and building.isLvMax) then
        self.pnlName.lblLv:SetTextStr("Lv " .. building.lv)
    else
        self.pnlName.lblLv:SetTextStr("")
    end

    self.pnlNextLvInfo.container:Hide()

    self.pnlConditions.boxConditions:SetItemNum(0)
end

function CapBuildingUpgrade:UpdateUI_()
    local building = CapitalMgr.data.buildings[self.buildingId]

    local productionCur
    local volumeCur
    local productionNext
    local volumeNext

    self.pnlNextLvInfo.container:Show()
    if CapitalConfig.buildings[self.buildingId].show_output then
        self.pnlNextLvInfo.container:SetIndex(0)

        if building.outputData.current.production and building.outputData.current.volume then
            productionCur = building.outputData.current.production
            volumeCur = building.outputData.current.volume
        else
            productionCur, volumeCur = CapitalConfig.CalcProductionAndVolume(
                building.outputData.current.stack,
                building.outputData.current.output,
                building.outputData.current.interval)
        end

        if building.outputData.next then
            if building.outputData.next.production and building.outputData.next.volume then
                productionNext = building.outputData.next.production
                volumeNext = building.outputData.next.volume
            else
                productionNext, volumeNext = CapitalConfig.CalcProductionAndVolume(
                    building.outputData.next.stack,
                    building.outputData.next.output,
                    building.outputData.next.interval)
            end
        end

        local pnl = self.pnlNextLvInfo.container:GetCurControl()
        local lblProduction = wolf.UnitUIMgr:GetUINode(pnl, "RichText_production_val")
        if building.outputData.next then
            lblProduction:SetTextStr(Utils.GenerateHtmlStr(
                {productionCur, "new_common", 25},
                {" +" .. tostring(productionNext - productionCur), "new_green", 25}
            ))
        else
            lblProduction:SetTextStr(Utils.GenerateHtmlStr(
                {productionCur, "new_common", 25}
            ))
        end

        local lblVolume = wolf.UnitUIMgr:GetUINode(pnl, "RichText_volume_val")
        if building.outputData.next then
            lblVolume:SetTextStr(Utils.GenerateHtmlStr(
                {volumeCur, "new_common", 25},
                {" +" .. tostring(volumeNext - volumeCur), "new_green", 25}
            ))
        else
            lblVolume:SetTextStr(Utils.GenerateHtmlStr(
                {volumeCur, "new_common", 25}
            ))
        end
    
    elseif self.buildingId >= CapitalConstants.BuildingId.TRAINING_GROUND_1 and self.buildingId <= CapitalConstants.BuildingId.TRAINING_GROUND_4 then
        self.pnlNextLvInfo.container:SetIndex(1)

        local pnl = self.pnlNextLvInfo.container:GetCurControl()
        local lblProduction = wolf.UnitUIMgr:GetUINode(pnl, "RichText_production_val")
        if building.outputData.next then
            lblProduction:SetTextStr(Utils.GenerateHtmlStr(
                {building.outputData.current.production, "new_common", 25},
                {" +" .. tostring(building.outputData.next.production - building.outputData.current.production), "new_green", 25}
            ))
        else
            lblProduction:SetTextStr(Utils.GenerateHtmlStr(
                {building.outputData.current.production, "new_common", 25}
            ))
        end

    elseif CapitalConstants.BuildingId.SMITHY == self.buildingId then
        self.pnlNextLvInfo.container:SetIndex(2)

        local pnl = self.pnlNextLvInfo.container:GetCurControl()
        pnl.lblIntro = wolf.UnitUIMgr:GetUINode(pnl, "RichText_intro")
        pnl.lblIntro:SetTextStr(Utils.GenerateHtmlStr(
            {"capital_smithy_upgrade_info_1", "ui_content", 25},
            {"capital_smithy_upgrade_info_2", "ui_green", 25},
            {"capital_smithy_upgrade_info_3", "ui_content", 25}))
    
    else
        self.pnlNextLvInfo.container:SetIndex(3)
    end

    self.pnlConditions.boxConditions:SetItemNum(#building.upgradeConditions)

    local cost = CapitalConfig.CalcBuilingUpgradeKillCDCost(building.upgradeData.timeTotal)
    self.pnlConditions.lblUpgradeNOCDCost:SetTextStr(tostring(cost))

    self.pnlConditions.timerUpgradeTimeSpend:SetProgressTime(building.upgradeData.timeTotal / 1000)
    self.pnlConditions.timerUpgradeTimeSpend:SetPercentage(1, true)

    if building:CanUpgradeNow() then
        UIbtn.ActiveBtnLarge(self.pnlConditions.btnUpgrade)
        UIbtn.ActiveBtnLarge(self.pnlConditions.btnUpgradeNoCD)
    else
        UIbtn.ForbidBtnLarge(self.pnlConditions.btnUpgrade)
        UIbtn.ForbidBtnLarge(self.pnlConditions.btnUpgradeNoCD)
    end
end

function CapBuildingUpgrade:UpdateConditionItem_(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local building = CapitalMgr.data.buildings[self.buildingId]
    local condition = building.upgradeConditions[index + 1]

    local pnlMeet = wolf.UnitUIMgr:GetUINode(ui, "Panel_meet")
    local pnlNotMeet = wolf.UnitUIMgr:GetUINode(ui, "Panel_not_meet")

    local pnlCur = nil

    if condition.isMeet then
        pnlMeet:Show()
        pnlNotMeet:Hide()

        pnlCur = pnlMeet
    else
        pnlMeet:Hide()
        pnlNotMeet:Show()

        pnlCur = pnlNotMeet
    end

    local lblState = wolf.UnitUIMgr:GetUINode(pnlCur, "Label_info")
    lblState:SetTextStr(condition:Desc())

    local timerConstructor = wolf.UnitUIMgr:GetUINode(pnlNotMeet, "ProgressTimer_constructor")
    local btnKillCD = wolf.UnitUIMgr:GetUINode(pnlNotMeet, "Btn_kill_cd")
    local btnUpgradeBuilding = wolf.UnitUIMgr:GetUINode(pnlNotMeet, "Btn_upgrade_building")
    local btnGetRes = wolf.UnitUIMgr:GetUINode(pnlNotMeet, "Btn_get_res")

    timerConstructor:Hide()
    btnKillCD:Hide()
    btnUpgradeBuilding:Hide()
    btnGetRes:Hide()

    if not condition.isMeet then
        if CapitalConstants.BuildingUpgradeConditionType.CONSTRUCTOR == condition.type then
            local constructor = CapitalMgr.data.constructors[condition.id]
  
            timerConstructor:Show()
            timerConstructor:SetProgressTime(constructor.timeTotal / 1000)
            timerConstructor:SetMaxNum(constructor.timeTotal)
            timerConstructor:SetCurNum(constructor.timeRemaining - (os.time() - constructor.timestamp) * 1000, true)
            timerConstructor:SetCurNum(0, false)

            btnKillCD:Show()
            local function KillCD()
                UITitle.CloseTitle()
                CapitalMgr.stage:MoveToBuilding(CapitalMgr.data.constructors[condition.id].buildingId, 0)
            end
            UIbtn.MakeBtn(btnKillCD, "capital_building_upgrade_speed_up", KillCD)
    
        elseif CapitalConstants.BuildingUpgradeConditionType.BUILDING == condition.type then
            btnUpgradeBuilding:Show()
            local function UpgradeBuilding()
                UITitle.CloseTitle()
                CapitalMgr.stage:MoveToBuilding(condition.id, 0)
            end
            UIbtn.MakeBtn(btnUpgradeBuilding, "capital_building_upgrade", UpgradeBuilding)
    
        elseif CapitalConstants.BuildingUpgradeConditionType.RESOURCE == condition.type then
            btnGetRes:Show()
            local function GetRes()
                PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.UpBuildingItem2ItemData(condition.item), nil, UITitle.CloseTitle))
            end
            UIbtn.MakeBtn(btnGetRes, "san_slg_common_get", GetRes)
        end
    end
end

return CapBuildingUpgrade