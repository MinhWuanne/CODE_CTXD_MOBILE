local CapBuildingDetails = class("CapBuildingDetails", require "src.app.capital.view.CapBuildingViewBase")

function CapBuildingDetails:ctor()
    self.super.ctor(self)

    self.root = wolf.UnitUIMgr:GetUINode(CapitalMgr.LoadLazyLayout(), "Layout_building_details/Panel_building_details")
    self.root:Hide()

    self.pnlName = wolf.UnitUIMgr:GetUINode(self.root, "Panel_name")
    self.pnlName.lblName = wolf.UnitUIMgr:GetUINode(self.pnlName, "Label_name")
    self.pnlName.lblLv = wolf.UnitUIMgr:GetUINode(self.pnlName, "Label_lv")

    self.pnlInfo = wolf.UnitUIMgr:GetUINode(self.root, "Panel_info")
    self.pnlInfo.lblIntro = wolf.UnitUIMgr:GetUINode(self.pnlInfo, "Label_intro")

    self.pnlDetails = wolf.UnitUIMgr:GetUINode(self.root, "Panel_details")

    self.pnlDetails.pnlIntro = wolf.UnitUIMgr:GetUINode(self.pnlDetails, "Panel_intro")
    self.pnlDetails.pnlIntro.lblTitle = wolf.UnitUIMgr:GetUINode(self.pnlDetails.pnlIntro, "Label_title")
    self.pnlDetails.pnlIntro.lblIntro1 = wolf.UnitUIMgr:GetUINode(self.pnlDetails.pnlIntro, "Label_intro_1")
    self.pnlDetails.pnlIntro.lblIntro2 = wolf.UnitUIMgr:GetUINode(self.pnlDetails.pnlIntro, "Label_intro_2")
    self.pnlDetails.pnlIntro.btnCancelUpgrade = wolf.UnitUIMgr:GetUINode(self.pnlDetails.pnlIntro, "Btn_cancel_upgrade")
    UIbtn.MakeBtn(self.pnlDetails.pnlIntro.btnCancelUpgrade, "capital_building_cancel_upgrade", function()
        CapitalMgr.CancelBuildingUpgrade(self.buildingId, function(buildingId)
            if buildingId == self.buildingId then
                UITitle.CloseTitle()
            end
        end)
    end)

    self.pnlDetails.pnlUnlock = wolf.UnitUIMgr:GetUINode(self.pnlDetails, "Panel_unlock")
    self.pnlDetails.pnlUnlock.boxUnlock = wolf.UnitUIMgr:GetUINode(self.pnlDetails.pnlUnlock, "Box_unlock")
    self.pnlDetails.pnlUnlock.boxUnlock:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetUnlockItem_(event)
    end)

    self.pnlDetails.pnlOutput = wolf.UnitUIMgr:GetUINode(self.pnlDetails, "Panel_more_info")
    self.pnlDetails.pnlOutput.lblTitle = wolf.UnitUIMgr:GetUINode(self.pnlDetails.pnlOutput, "Label_title")
    self.pnlDetails.pnlOutput.boxLv_Output = wolf.UnitUIMgr:GetUINode(self.pnlDetails.pnlOutput, "Box_lv_outputs")
    self.pnlDetails.pnlOutput.boxLv_Output:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:SetLvOutputItem_(event)
    end)

--    self.pnlDetails.btnFunc1 = wolf.UnitUIMgr:GetUINode(self.pnlDetails, "Btn_function_1")
end

function CapBuildingDetails:Start(buildingId)
    self.super.Start(self, buildingId)

    UITitle.SetTitle("CapBuildingDetails", CapitalMgr.GetLazyLayoutName(), 0, "capital_building_details", nil)
    UITitle.HideAutoBG()

    CapitalMgr.buildingDetailsView = self

    self:ResetUI_()
    self.root:PlayShow()

    CapitalMgr.GetBuildingInfo(self.buildingId, function(buildingId)
        if buildingId == self.buildingId then
            self:UpdateUI_()
        end
    end)
end

function CapBuildingDetails:Over()
    self.root:PlayHide()

    CapitalMgr.buildingDetailsView = nil

    self.super.Over(self)
end

function CapBuildingDetails:Refresh()
    self.super.Refresh(self)

    self:ResetUI_()
    CapitalMgr.GetBuildingInfo(self.buildingId, function(buildingId)
        if buildingId == self.buildingId then
            self:UpdateUI_()
        end
    end)
end

function CapBuildingDetails:ResetUI_()
    local building = CapitalMgr.data.buildings[self.buildingId]

    self.pnlName.lblName:SetTextStr(building.name)
    if not (1 == building.lv and building.isLvMax) then
        self.pnlName.lblLv:SetTextStr("Lv " .. building.lv)
    else
        self.pnlName.lblLv:SetTextStr("")
    end

    self.pnlInfo.lblIntro:SetTextStr("")

    self.pnlDetails.pnlIntro.lblIntro1:SetTextStr("")
    self.pnlDetails.pnlIntro.lblIntro2:SetTextStr("")

--    if CapitalConstants.BuildingState.UPGRADING == building.state then
--        self.pnlDetails.pnlIntro.btnCancelUpgrade:Show()
--    else
--        self.pnlDetails.pnlIntro.btnCancelUpgrade:Hide()
--    end
    self.pnlDetails.pnlIntro.btnCancelUpgrade:Hide()

    self.pnlDetails.pnlUnlock:Hide()
    self.pnlDetails.pnlOutput:Hide()

    if CapitalConfig.buildings[self.buildingId].show_output then
        self.pnlDetails.pnlOutput:Show()
        self.pnlDetails.pnlOutput.boxLv_Output:SetItemNum(0)
    
    elseif CapitalConfig.buildings[self.buildingId].show_unlock then
        self.pnlDetails.pnlUnlock:Show()
        self.pnlDetails.pnlUnlock.boxUnlock:SetItemNum(0)
    end
end

function CapBuildingDetails:UpdateUI_()
    local building = CapitalMgr.data.buildings[self.buildingId]

    self.pnlInfo.lblIntro:SetTextStr(building.intro)

    self.pnlDetails.pnlIntro.lblIntro1:SetTextStr(building.intro)
    if CapitalConfig.buildings[self.buildingId].show_output then
        self.pnlDetails.pnlIntro.lblIntro2:SetTextStr("capital_reap_tip")
    end

    if self.pnlDetails.pnlOutput:IsVisible() then
        self.pnlDetails.pnlOutput.boxLv_Output:SetItemNum(#building.lv_outputData)
    end

    if self.pnlDetails.pnlUnlock:IsVisible() then
        self.pnlDetails.pnlUnlock.boxUnlock:SetItemNum(#building.unlockData.unlocks)
    end
end

function CapBuildingDetails:SetLvOutputItem_(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local lblLv = wolf.UnitUIMgr:GetUINode(ui, "Label_lv")
    local lblProduction = wolf.UnitUIMgr:GetUINode(ui, "Label_production")
    local lblVolume = wolf.UnitUIMgr:GetUINode(ui, "Label_volume")
    local imgCurLv = wolf.UnitUIMgr:GetUINode(ui, "Image_cur_lv")

    local building = CapitalMgr.data.buildings[self.buildingId]
    local outputData = building.lv_outputData[index + 1]

    local production
    local volume
    if outputData.production and outputData.volume then
        production = outputData.production
        volume = outputData.volume
    else
        production, volume = CapitalConfig.CalcProductionAndVolume(outputData.stack, outputData.output, outputData.interval)
    end
    lblLv:SetTextStr(tostring(index + 1))
    lblProduction:SetTextStr(tostring(production))
    lblVolume:SetTextStr(tostring(volume))

    if index + 1 == building.lv then
        imgCurLv:Show()
        lblLv:SetTextTemplate("new_common_24")
        lblProduction:SetTextTemplate("new_common_24")
        lblVolume:SetTextTemplate("new_common_24")
    else
        imgCurLv:Hide()
        lblLv:SetTextTemplate("new_common2_24")
        lblProduction:SetTextTemplate("new_common2_24")
        lblVolume:SetTextTemplate("new_common2_24")
    end
end

function CapBuildingDetails:SetUnlockItem_(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local lblLvName = wolf.UnitUIMgr:GetUINode(ui, "Label_lv_name")
    local lblLv = wolf.UnitUIMgr:GetUINode(ui, "Label_lv")
    local lblUnlockName = wolf.UnitUIMgr:GetUINode(ui, "Label_unlock_name") 
    local lbDetail = wolf.UnitUIMgr:GetUINode(ui, "Label_detail") 
    local containerStr = wolf.UnitUIMgr:GetUINode(ui, "Container_state") 

    local building = CapitalMgr.data.buildings[self.buildingId]

    lblLvName:SetTextStr(building.unlockData.lvName)

    local unlockItem = building.unlockData.unlocks[index + 1]

    -- lblLv:SetTextStr(unlockItem.lv .. wolf.TranslateMgr:GetInstance():GetText("san_slg_common_lv_2"))
    lblLv:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), unlockItem.lv))

    lblUnlockName:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("capital_unlock"), unlockItem.unlockName))
    lbDetail:SetTextStr(building.unlockData.lvCur .. "/" .. unlockItem.lv)

    if building.unlockData.lvCur >= unlockItem.lv then
        containerStr:SetIndex(0)
        lbDetail:SetTextTemplate("new_ts2")
    else
        containerStr:SetIndex(1)
        lbDetail:SetTextTemplate("new_ts4")
    end
end

return CapBuildingDetails