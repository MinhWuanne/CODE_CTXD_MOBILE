local FunctionNew = class("FunctionNew")

function FunctionNew:ctor()
    self.ui = wolf.UnitUIMgr:GetUINode(FunctionNewMgr.ui_root, "layout_func")
    self.ui:Show()
    self.fly_effect_pos = wolf.UnitUIMgr:GetUINode(FunctionNewMgr.ui_root, "layout_effect/fly_effect"):GetLocalPos()
end

function FunctionNew:Start(functionNewData)
    self.functionNewData = functionNewData
    self.function_new_index = 1
    self.function_new_max = #functionNewData
    self:CanShowFunctionNew()
end

function FunctionNew:CanShowFunctionNew()
    if self.function_new_index <= self.function_new_max then
        self:ShowFunctionNewView(self.functionNewData[self.function_new_index])
        self.function_new_index = self.function_new_index + 1
    else
        self:CloseView()
    end
end

function FunctionNew:Over()
    self.ui:Hide()
end

function FunctionNew:ShowFunctionNewView(functionNewData)
    self.ui:Show()
    local item = wolf.UnitUIMgr:GetUINode(self.ui, "function_new/function_new_item")
    local data = functionNewData
    wolf.UnitUIMgr:GetUINode(item, "icon/icon"):SetImageInfo(data.pic)
    wolf.UnitUIMgr:GetUINode(item, "icon/label"):SetTextStr(data.name)

    local isPlayingAction = false
    local function ClosePress()
        local function ScaleAnimationEnd()
            self.ui:Hide()
            local effect = wolf.UnitUIMgr:GetUINode(FunctionNewMgr.ui_root, "layout_effect/fly_effect")
            effect:Show()
            local moveAction = wolf.DoMoveBy:Create(0.4, cc.p(360, -380))
            local function MoveActionOver()
                effect:Hide()
                effect:SetLocalPos(self.fly_effect_pos)
                self:CanShowFunctionNew()
            end
            moveAction:AddEventLua(Evt.Evt_Core_DoAction_Over, MoveActionOver)
            effect:RunAction(moveAction)
        end
        if false == isPlayingAction then
            isPlayingAction = true
            DoAction.RunAction(item, DoActionConfig.FunctionNew, nil, {ScaleAnimationEnd})
        end
    end
    wolf.UnitUIMgr:GetUINode(self.ui, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ClosePress)
end

function FunctionNew:CloseView()
    self:Over()
    self = nil

    PageMgr.CloseMgr()
    if not FunctionNewMgr.CheckFunctionNew() then
        if FunctionNewMgr.complete then
            FunctionNewMgr.complete() 
        end
    end
end

return FunctionNew