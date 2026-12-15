local CapStageUI = class("CapStageUI")

function CapStageUI:ctor()
    self.boxConstructors = wolf.UnitUIMgr:GetUINode(CapitalMgr.layout, "Layout_constructor/Box_constructors")
    self.boxConstructors:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetConstructorItem_(event) end)
end

function CapStageUI:Start()
    self:ResetUI_()

    self.constructorItemUIs = {}
    self.timerUpdateConstructorItemUIs = wolf.TimerMgr:GetInstance():CreateTimer(function()
        for constructorId, ui in pairs(self.constructorItemUIs) do
            self:UpdateKillCDStateForConstructorItem_(constructorId, ui)
        end
    end, 1, false)
end

function CapStageUI:Over()
    wolf.TimerMgr:GetInstance():RemoveTimer(self.timerUpdateConstructorItemUIs)
    self.timerUpdateConstructorItemUIs = nil
    self.constructorItemUIs = nil
end

function CapStageUI:Show(anim)
    if anim then
        self.boxConstructors:PlayShow()
    else
        self.boxConstructors:Show()
    end
end

function CapStageUI:Hide(anim)
    if anim then
        self.boxConstructors:PlayHide()
    else
        self.boxConstructors:Hide()
    end
end

function CapStageUI:ResetUI_()
    self.boxConstructors:SetItemNum(0)
    self.constructorItemUIs = {}
end

function CapStageUI:RefreshConstructors()
    self.boxConstructors:SetItemNum(0)
    self.constructorItemUIs = {}

    self.boxConstructors:SetItemNum(table.nums(CapitalMgr.data.constructors))
end

function CapStageUI:SetConstructorItem_(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local constructor = CapitalMgr.data.constructors[index + 1]

    self.constructorItemUIs[constructor.constructorId] = ui

    local btnConstructor =  wolf.UnitUIMgr:GetUINode(ui, "Btn_constuctor")
    local btnUnlock = wolf.UnitUIMgr:GetUINode(ui, "Btn_constuctor_locked")
    local btnKillCD = wolf.UnitUIMgr:GetUINode(ui, "Btn_constuctor_kill_cd")
    local btnKillCDFree = wolf.UnitUIMgr:GetUINode(ui, "Btn_constuctor_kill_cd_free")

    local function KillCD()
        CapitalMgr.stage:MoveToBuilding(constructor.buildingId, true)
    end

    local function Unlock()
        CapitalMgr.BuyBuildingConstructor()
    end

    btnKillCD:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, KillCD)
    btnKillCDFree:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, KillCD)
--    btnUnlock:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Unlock)

    local imgBg = wolf.UnitUIMgr:GetUINode(ui, "Image_bg")
    imgBg.timer = wolf.UnitUIMgr:GetUINode(imgBg, "ProgressTimer")
    imgBg.imgUnlockCost = wolf.UnitUIMgr:GetUINode(imgBg, "Image_unlock_cost")
    imgBg.lblUnlockCost = wolf.UnitUIMgr:GetUINode(imgBg, "Label_unlock_cost")

    local imgState = wolf.UnitUIMgr:GetUINode(ui, "Image_state_info")
    imgState.lblState = wolf.UnitUIMgr:GetUINode(imgState, "Label_state")
    imgState.imgBubbleCorner = wolf.UnitUIMgr:GetUINode(imgState, "img_corner")

    btnConstructor:Hide()
    btnKillCD:Hide()
    btnKillCDFree:Hide()
    btnUnlock:Hide()

    imgBg:Hide()
    imgBg.timer:Hide()
    imgBg.imgUnlockCost:Hide()
    imgBg.lblUnlockCost:Hide()

    if constructor.isBusy then
        imgBg:Show()
        imgBg.timer:Show()
        imgBg.timer:SetProgressTime(constructor.timeTotal / 1000)
        imgBg.timer:SetMaxNum(constructor.timeTotal)
        imgBg.timer:SetCurNum(constructor.timeRemaining - (os.time() - constructor.timestamp) * 1000, true)
        imgBg.timer:SetCurNum(0, false)

        local building = CapitalMgr.data.buildings[constructor.buildingId]
        imgState.lblState:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("capital_constructor_working"), building.name, building.lv))

--        if nil == btnKillCD.imgBuilding then
--            local img = display.newFrame()
--            img:SetFileInfo("Data/Art/Frame/capital/buildings.plist")
--            img:SetLocalPos(cc.pMul(btnKillCD:GetSize(), 0.5))
--            btnKillCD:AddChild(img)
--            btnKillCD.imgBuilding = img
--        end
--        btnKillCD.imgBuilding:SetResData(CapitalConfig.buildings[constructor.buildingId].frame)
--        local sizeImgBuilding = btnKillCD.imgBuilding:GetRect()
--        local sizeBtn = btnKillCD:GetSize()
--        local scaleX = sizeBtn.x / sizeImgBuilding.w
--        local scaleY = sizeBtn.y / sizeImgBuilding.h
--        local scale = scaleX
--        if scaleY < scale then scale = scaleY end
--        btnKillCD.imgBuilding:SetLocalScale(scale)

        self:UpdateKillCDStateForConstructorItem_(constructor.constructorId, ui)

    elseif constructor.isLocked then
        btnUnlock:Show()

--        imgBg:Show()
--        imgBg.imgUnlockCost:Show()
--        imgBg.lblUnlockCost:Show()
--        imgBg.lblUnlockCost:SetTextStr(tostring(constructor.unlockCost))

        imgState.lblState:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("capital_constructor_locked"), constructor.constructorId))
    
    else
        btnConstructor:Show()

--        if nil ~= btnKillCD.imgBuilding then
--            btnKillCD.imgBuilding:LeaveParent()
--            btnKillCD.imgBuilding:UnActive()
--            btnKillCD.imgBuilding = nil
--        end

        imgState.lblState:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("capital_constructor_idle"), constructor.constructorId))
    end

    local bubbleSize = imgState:GetSize()
    UIHelper.SetUISize(imgState, 15 + imgState.lblState:GetContentSize().x + 30, bubbleSize.y)
    imgState:SetLocalPos(cc.p(-imgState:GetSize().x - 20, imgState:GetLocalPos().y))
    imgState.lblState:SetLocalPos(cc.p(-(imgState.lblState:GetSize().x - imgState:GetSize().x + 30), imgState.lblState:GetLocalPos().y))
    imgState.imgBubbleCorner:SetLocalPos(cc.p(imgState:GetSize().x - 7, imgState.imgBubbleCorner:GetLocalPos().y))
end

function CapStageUI:UpdateKillCDStateForConstructorItem_(constructorId, ui)
    local constructor = CapitalMgr.data.constructors[constructorId]

    local btnKillCD = wolf.UnitUIMgr:GetUINode(ui, "Btn_constuctor_kill_cd")
    local btnKillCDFree = wolf.UnitUIMgr:GetUINode(ui, "Btn_constuctor_kill_cd_free")

    if constructor.isBusy then
        if constructor.killCDCost > 0 then
            btnKillCD:Show()
            btnKillCDFree:Hide()
        else
            btnKillCD:Hide()
            btnKillCDFree:Show()    
        end
    end
end

return CapStageUI