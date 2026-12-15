local CapResBuildingItem = class("CapResBuildingItem", require "src.app.capital.view.buildings.CapBuildingItem")

function CapResBuildingItem:ctor(buildingId)
    (require "src.app.capital.view.buildings.CapBuildingItem").ctor(self, buildingId)

    self.btnReap = wolf.UnitUIMgr:GetUINode(self.uiNode, "Btn_reap")
    self.btnReap.icon = wolf.UnitUIMgr:GetUINode(self.btnReap, "icon")
    self.btnReap.icon:SetImageFileInfo(CapitalConfig.buildings[self.buildingId].btn_reap.icon.file or "")
    self.btnReap.icon:SetImageInfo(CapitalConfig.buildings[self.buildingId].btn_reap.icon.res or "")
    self.btnReap.icon:SetImageScale(CapitalConfig.buildings[self.buildingId].btn_reap.icon.scale or 1)

    self.btnReap:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        CapitalMgr.ReapBuindingRes(self.buildingId, function(buildingId, gain)
            self:UpdateState(false, false, false, true, gain)
            GuideMgr.CheckShow()
        end)
    end)

    self.btnReapShakeTimer = wolf.TimerMgr:GetInstance():CreateTimer(function()
        self:ShakeReapBtn()
    end, 5, false)
    self.btnReapShakeTimer:TimerPause()
end

function CapResBuildingItem:Dispose()
    wolf.TimerMgr:GetInstance():RemoveTimer(self.btnReapShakeTimer)
    self.btnReapShakeTimer = nil

    require("src.app.capital.view.buildings.CapBuildingItem").Dispose(self)
end

function CapResBuildingItem:UpdateState(isUnlocked, isUpgradingStarted, isUpgraded, isReaped, gain)
    local data = CapitalMgr.data.buildings[self.buildingId]

    if data.outputData and data.outputData.canReap and CapitalConstants.BuildingState.NORMAL == data.state then
        self.btnReap:Show()
        if not self.btnReapShakeTimer:IsActive() then
            self.btnReapShakeTimer:TimerStart(5)
        end
    else
        self.btnReap:Hide()
        self.btnReapShakeTimer:TimerPause()
    end

    if true == isReaped then
        self:OnReaped(gain)
    end

    (require "src.app.capital.view.buildings.CapBuildingItem").UpdateState(self, isUnlocked, isUpgradingStarted, isUpgraded)
end

function CapResBuildingItem:OnReaped(gain)
    local str = gain.name .. " +" .. tostring(gain.num)
    MessageInfo.ShowMsg(str, "ui_content_special", cc.pAdd(self.btnReap:GetWorldPos(), cc.pMul(self.btnReap:GetSize(), 0.5)))

    UIReward.ShowGetResourceEffect({gain})
end

function CapResBuildingItem:SetHighlight(highlight)
    (require "src.app.capital.view.buildings.CapBuildingItem").SetHighlight(self, highlight)
end

function CapResBuildingItem:ShakeReapBtn()
    self.btnReap:PlayUser(UIAct.user_0)
end

return CapResBuildingItem