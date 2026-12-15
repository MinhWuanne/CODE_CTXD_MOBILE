local CapBuildingItem = class("CapBuildingItem")

function CapBuildingItem:ctor(buildingId)  
    self.buildingId = buildingId
    local data = CapitalMgr.data.buildings[self.buildingId]

    self.buildingNode = CapitalMgr.stage:GetBuildingNode(buildingId)
    self.buildingNode:Show()

    self.rect = CapitalMgr.stage:GetBuildingRect(self.buildingId)
    self.pos = CapitalMgr.stage:GetBuildingPosition(self.buildingId)

    local config = CapitalConfig.buildings[self.buildingId]

    self.uiNode = CapitalMgr.GetBuildingUI(buildingId)
    if self.uiNode then
        local uiSize = self.uiNode:GetRect()
        self.uiNode:SetLocalPos(cc.pSub(self.pos, cc.p(uiSize.w / 2, uiSize.h / 2)))

        self.pnlName = wolf.UnitUIMgr:GetUINode(self.uiNode, "Panel_name")
        self.pnlName.lblName = wolf.UnitUIMgr:GetUINode(self.pnlName, "Label_name")

        self.pnlLock = wolf.UnitUIMgr:GetUINode(self.uiNode, "Panel_lock")
        self.pnlLock.btnLockEnable = wolf.UnitUIMgr:GetUINode(self.pnlLock, "Btn_lock_enable")
        self.pnlLock.btnLockDisable = wolf.UnitUIMgr:GetUINode(self.pnlLock, "Btn_lock_disable")
        self.pnlLock.imgUnlocked = wolf.UnitUIMgr:GetUINode(self.pnlLock, "Image_unlocked")
        self.pnlLock.imgUnlocked:Hide()

        self.pnlUpgradingProcess = wolf.UnitUIMgr:GetUINode(self.uiNode, "Panel_upgrading")
        self.pnlUpgradingProcess.processTimer = wolf.UnitUIMgr:GetUINode(self.pnlUpgradingProcess, "ProgressTimer_remain_time")
        self.pnlUpgradingProcess.processBar = wolf.UnitUIMgr:GetUINode(self.pnlUpgradingProcess, "Image_timer_bg/ProgressBar")

        self.pnlUpgradingOperations = wolf.UnitUIMgr:GetUINode(self.uiNode, "Panel_upgrading_2")
        self.pnlUpgradingOperations.imgHammer = wolf.UnitUIMgr:GetUINode(self.pnlUpgradingOperations, "Image_hammer")
        self.pnlUpgradingOperations.btnKillCDFree = wolf.UnitUIMgr:GetUINode(self.pnlUpgradingOperations, "Btn_kill_cd_free")

        self.pnlLv = wolf.UnitUIMgr:GetUINode(self.uiNode, "Panel_lv")
        self.pnlLv.imgCanUpgrade = wolf.UnitUIMgr:GetUINode(self.pnlLv, "Image_can_upgrade_arrow")
        self.pnlLv.imgLvBoard = wolf.UnitUIMgr:GetUINode(self.pnlLv, "Image_board_lv")
        self.pnlLv.imgLvBoard.lblLv = wolf.UnitUIMgr:GetUINode(self.pnlLv.imgLvBoard, "Panel_skew/Label_lv")
        
        self.imgUpgrading = wolf.UnitUIMgr:GetUINode(self.uiNode, "Actions_upgrading")
        self.imgUpgrading:Hide()
        self.imgUpgraded = wolf.UnitUIMgr:GetUINode(self.uiNode, "Image_upgraded")
        self.imgUpgraded:Hide()
        self.imgUpgraded2 = wolf.UnitUIMgr:GetUINode(self.uiNode, "Image_upgraded2")
        self.imgUpgraded2:Hide()

        self.pnlName.lblName:SetTextStr(data.name)

        local function TryUnlockBuilding()
            CapitalMgr.UnlockBuilding(self.buildingId)
        end

        self.pnlLock.btnLockEnable:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, TryUnlockBuilding)
        self.pnlLock.btnLockDisable:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, TryUnlockBuilding)

        self.pnlUpgradingOperations.btnKillCDFree:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
            CapitalMgr.FinishBuildingUpgrade(self.buildingId)
        end)
    end
end

function CapBuildingItem:Dispose()
    if self.buildingNode then
        self.buildingNode = nil
    end

    if self.uiNode then
        self.uiNode = nil
    end

    if self.timerUpdateKillCD then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerUpdateKillCD)
        self.timerUpdateKillCD = nil
    end
end

function CapBuildingItem:UpdateState(isUnlocked, isUpgradingStarted, isUpgraded)
    if nil == self.buildingNode or nil == self.uiNode then return end

    local data = CapitalMgr.data.buildings[self.buildingId]

    if self.timerUpdateKillCD then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timerUpdateKillCD)
        self.timerUpdateKillCD = nil
    end

    if not data.visible then
        self.buildingNode:Hide()
        self.uiNode:Hide()
    
    else
        self.buildingNode:Show()
        self.uiNode:Show()

        self.pnlLock.btnLockEnable:Hide()
        self.pnlLock.btnLockDisable:Hide()

        self.pnlUpgradingOperations.btnKillCDFree:Hide()
        self.pnlUpgradingOperations.imgHammer:Hide()

        self.pnlUpgradingProcess:Hide()

        self.pnlLv.imgCanUpgrade:Hide()
        self.pnlLv.imgLvBoard:Hide()

        self.imgUpgrading:Hide()

        if CapitalConstants.BuildingState.LOCKED == data.state then
            self:OnLocked_()
        elseif CapitalConstants.BuildingState.NORMAL == data.state then
            self:OnIdle_(isUnlocked, isUpgraded)
        elseif CapitalConstants.BuildingState.UPGRADING == data.state then
            self:OnUpgrading_(isUpgradingStarted)
        end
    end
end

function CapBuildingItem:ShowUI()
    if self.uiNode then
        local fadeInAction = wolf.DoFadeIn:Create(0.3)
        self.uiNode:RunAction(fadeInAction)
    end
end

function CapBuildingItem:HideUI()
    if self.uiNode then
        local fadeOutAction = wolf.DoFadeOut:Create(0.3)
        self.uiNode:RunAction(fadeOutAction)
    end
end

function CapBuildingItem:OnPress()
    if self.buildingNode then
        self.buildingNode:RemoveAllAction()
        self.buildingNode:SetLocalColor({r = 255, g = 255, b = 255, a = 255})

        local tintDarkAction = wolf.DoTintTo:Create(0.25, 200, 200, 200)
        local tintBackAction = wolf.DoTintTo:Create(0.2, 255, 255, 255)
        local sequenceAction = wolf.DoSequence:Create(tintDarkAction, tintBackAction)
        local reqeatAction = wolf.DoRepeat:Create(sequenceAction, 2)
        self.buildingNode:RunAction(reqeatAction)
    end
end

function CapBuildingItem:OnClick()
    CapitalMgr.stage:ShowBuildingOperation(self.buildingId)
end

function CapBuildingItem:OnClickOfLocked()
end

function CapBuildingItem:SetHighlight(highlight)
end

function CapBuildingItem:OnLocked_()
    local data = CapitalMgr.data.buildings[self.buildingId]

    if data.canUpgrade then
        self.pnlLock.btnLockEnable:Show()
    else
        self.pnlLock.btnLockDisable:Show()
    end
end

function CapBuildingItem:OnIdle_(isUnlocked, isUpgraded)
    local data = CapitalMgr.data.buildings[self.buildingId]

    if not (1 == data.lv and data.isLvMax) then
        self.pnlLv.imgLvBoard:Show()
        self.pnlLv.imgLvBoard.lblLv:SetTextStr(data.lv)
    end

    if data.canUpgrade and CapitalMgr.HasFreeConstructor() then
        self.pnlLv.imgCanUpgrade:Show()
    end

    if isUnlocked then
        self:PlayUnlocked_()
        if PageMgr.IsInCaptical() then
            GuideMgr.CheckShow()
        end
   

    elseif isUpgraded then
        self:PlayUpgraded_()
        if PageMgr.IsInCaptical() then
            GuideMgr.CheckShow()
        end
    end
end

function CapBuildingItem:OnUpgrading_(isUpgradingStarted)
    local data = CapitalMgr.data.buildings[self.buildingId]

    self.pnlUpgradingProcess:Show()

    local constructor = CapitalMgr.data.constructors[data.constructorId]

    self.pnlUpgradingProcess.processTimer:SetProgressTime(constructor.timeTotal / 1000)
    self.pnlUpgradingProcess.processTimer:SetMaxNum(constructor.timeTotal)
    self.pnlUpgradingProcess.processTimer:SetCurNum(constructor.timeRemaining - (os.time() - constructor.timestamp) / 1000, true)
    self.pnlUpgradingProcess.processTimer:SetCurNum(0, false)

    self.pnlUpgradingProcess.processBar:SetProgressTime(constructor.timeTotal / 1000)
    self.pnlUpgradingProcess.processBar:SetMaxNum(constructor.timeTotal)
    self.pnlUpgradingProcess.processBar:SetCurNum(constructor.timeTotal - (constructor.timeRemaining - (os.time() - constructor.timestamp) * 1000), true)
    self.pnlUpgradingProcess.processBar:SetCurNum(constructor.timeTotal, false)

    local function CheckShowFreeKillCD()
        if constructor.killCDCost <= 0 then
            self.pnlUpgradingOperations.imgHammer:Hide()
            self.pnlUpgradingOperations.btnKillCDFree:Show()
        else
            self.pnlUpgradingOperations.imgHammer:Show()
            self.pnlUpgradingOperations.btnKillCDFree:Hide()
        end
    end

    CheckShowFreeKillCD()
    self.timerUpdateKillCD = wolf.TimerMgr:GetInstance():CreateTimer(CheckShowFreeKillCD, 1, false)

    if isUpgradingStarted then
        self:PlayUpgradingStarted_()
        self.imgUpgrading:PlayShow()
    else
        self.imgUpgrading:Show()
    end
end

function CapBuildingItem:PlayUnlocked_()
    self.pnlLock.imgUnlocked:Show()
    local dragonBones = self.pnlLock.imgUnlocked:GetImage():GetDragonBones()
    local function OnOver()
        self.pnlLock.imgUnlocked:Hide()
        MessageInfo.ShowMsg("capital_builidng_unlocked", "ui_content_special", cc.pAdd(self.pnlLock.btnLockEnable:GetWorldPos(), cc.pMul(self.pnlLock.btnLockEnable:GetSize(), 0.5)))
    end
    dragonBones:AddEventLua(Evt.Evt_Core_DB_COMPLETE, OnOver)
    dragonBones:Play()

    AudioMgr.PlaySound(AudioMgr.UISound.Unlock)
end

function CapBuildingItem:PlayUpgradingStarted_()
    AudioMgr.PlaySound(AudioMgr.UISound.Build)
end

function CapBuildingItem:PlayUpgraded_()
    self.imgUpgraded:Show()

    local action = self.imgUpgraded:GetImage():GetAction()
    local function OnOver()
        self.imgUpgraded:Hide()
    end
    action:AddEventLua(Evt.Evt_Core_Action_Over, OnOver)
    action:Play()

    self.imgUpgraded2:Show()
    local dragonBones = self.imgUpgraded2:GetImage():GetDragonBones()
    local function OnOver()
        self.imgUpgraded2:Hide()
    end
    dragonBones:AddEventLua(Evt.Evt_Core_DB_COMPLETE, OnOver)
    dragonBones:Play()

    AudioMgr.PlaySound(AudioMgr.UISound.Upgrade)
end

return CapBuildingItem