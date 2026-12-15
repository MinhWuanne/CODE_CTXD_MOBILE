local CapEntranceBuildingItem = class("CapEntranceBuildingItem", require "src.app.capital.view.buildings.CapBuildingItem")

function CapEntranceBuildingItem:ctor(buildingId)
    (require "src.app.capital.view.buildings.CapBuildingItem").ctor(self, buildingId)

    self.btnEntrance = wolf.UnitUIMgr:GetUINode(self.uiNode, "Btn_entering")
    self.btnEntrance:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        self:OnClick()
    end)

    self.btnEntrance:Hide()

    self.btnEntranceShakeTimer = wolf.TimerMgr:GetInstance():CreateTimer(function()
        self:ShakeEntranceBtn()
    end, 5, false)
    self.btnEntranceShakeTimer:TimerPause()

    self.redPointState = false
end

function CapEntranceBuildingItem:Dispose()
    wolf.TimerMgr:GetInstance():RemoveTimer(self.btnEntranceShakeTimer)
    self.btnEntranceShakeTimer = nil

    require("src.app.capital.view.buildings.CapBuildingItem").Dispose(self)
end

function CapEntranceBuildingItem:UpdateState(isUnlocked, isUpgradingStarted, isUpgraded)
    require("src.app.capital.view.buildings.CapBuildingItem").UpdateState(self, isUnlocked, isUpgradingStarted, isUpgraded)
end

function CapEntranceBuildingItem:SetHighlight(highlight)
    require("src.app.capital.view.buildings.CapBuildingItem").SetHighlight(self, highlight)
end

function CapEntranceBuildingItem:SetState(state)
    self.redPointState = state

    if self.redPointState and CapitalConstants.BuildingState.LOCKED ~= CapitalMgr.data.buildings[self.buildingId].state then
        self.btnEntrance:Show()
        if not self.btnEntranceShakeTimer:IsActive() then
            self.btnEntranceShakeTimer:TimerStart(5)
        end
    else
        self.btnEntrance:Hide()
        self.btnEntranceShakeTimer:TimerPause()
    end
end

function CapEntranceBuildingItem:OnLocked_()
    if self.redPointState then
        self:SetState(self.redPointState)
    end

    (require "src.app.capital.view.buildings.CapBuildingItem").OnLocked_(self)
end

function CapEntranceBuildingItem:ShakeEntranceBtn()
    self.btnEntrance:PlayUser(UIAct.user_0)
end

return CapEntranceBuildingItem