local DrawCardView = class("DrawCardView")

function DrawCardView:ctor()
    self.ui = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_draw_card/Panel_draw_card")
    self.ui:Hide()
    
    self.pnlDrawNormal = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_draw_normal")
    self.pnlDrawNormalCover = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_draw_normal_img")
    self.pnlDrawSuper = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_draw_super")
    self.pnlDrawSuperCover = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_draw_super_img")

--    self.pnlDrawNormal:SetUpdateWithDisable(true)
--    self.pnlDrawNormalCover:SetUpdateWithDisable(true)

    local function InitUI(type)
        local pnlDraw
        local pnlDrawCover

        if DrawCardConstants.DrawType.NORMAL == type then
            pnlDraw = self.pnlDrawNormal
            pnlDrawCover = self.pnlDrawNormalCover
        elseif DrawCardConstants.DrawType.SUPER == type then
            pnlDraw = self.pnlDrawSuper
            pnlDrawCover = self.pnlDrawSuperCover
        end
        
        pnlDraw.lblTitle = wolf.UnitUIMgr:GetUINode(pnlDraw, "Label_name")
        pnlDraw.lblCostX1 = wolf.UnitUIMgr:GetUINode(pnlDraw, "Image_x1_cost/Label_cost_x1")
        pnlDraw.lblCostX10 = wolf.UnitUIMgr:GetUINode(pnlDraw, "Image_x10_cost/Label_cost_x10")
        pnlDraw.containerFreeTimeState = wolf.UnitUIMgr:GetUINode(pnlDraw, "Container_draw_x1_state")
        pnlDraw.containerFreeTimeState.lblFreeTimes = wolf.UnitUIMgr:GetUINode(pnlDraw.containerFreeTimeState, "Panel_has_free_time/Label_free_times")
        pnlDraw.lblDrawAfter = wolf.UnitUIMgr:GetUINode(pnlDraw, "Image_draw_x1_tip/Label_draw_x1_after")
        pnlDraw.imgFreeTimeHint = nil

        pnlDrawCover.lblCost = wolf.UnitUIMgr:GetUINode(pnlDrawCover, "Label_cost")
        pnlDrawCover.lblFreeTimes = wolf.UnitUIMgr:GetUINode(pnlDrawCover, "Label_free_times")
        pnlDrawCover.imgFreeTimeHint = wolf.UnitUIMgr:GetUINode(pnlDrawCover, "Image_free_hint")
        
        if type == DrawCardConstants.DrawType.NORMAL then
            pnlDraw.containerFreeTimeState.timerCD = wolf.UnitUIMgr:GetUINode(pnlDraw.containerFreeTimeState, "Panel_no_free_time/Timer_cd")
            pnlDrawCover.timerCD = wolf.UnitUIMgr:GetUINode(pnlDrawCover, "Timer_cd")
        elseif type == DrawCardConstants.DrawType.SUPER then
            pnlDrawCover.lblReset = wolf.UnitUIMgr:GetUINode(pnlDrawCover, "Label_reset") 
        end
        
        pnlDraw.btnDrawX1 = wolf.UnitUIMgr:GetUINode(pnlDraw, "Btn_draw_x1")
        pnlDraw.btnDrawX10 = wolf.UnitUIMgr:GetUINode(pnlDraw, "Btn_draw_x10")
        UIbtn.MakeBtnLarge(pnlDraw.btnDrawX1, 4, "draw_card_free_draw_x1", function() self:_DrawX1(type) end)
        UIbtn.MakeBtnLarge(pnlDraw.btnDrawX10, 4, "draw_card_free_draw_x10", function() self:_DrawX10(type) end)
    end

    InitUI(DrawCardConstants.DrawType.NORMAL)
    InitUI(DrawCardConstants.DrawType.SUPER)
    
    self.pnlDrawNormal:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_Flip(self.pnlDrawNormal, self.pnlDrawNormalCover) end)
    self.pnlDrawNormalCover:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_Flip(self.pnlDrawNormalCover, self.pnlDrawNormal) end)
    self.pnlDrawSuper:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_Flip(self.pnlDrawSuper, self.pnlDrawSuperCover) end)
    self.pnlDrawSuperCover:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:_Flip(self.pnlDrawSuperCover, self.pnlDrawSuper) end)

    self.btnTavern =  wolf.UnitUIMgr:GetUINode(self.ui, "Btn_tavern")
    self.btnTavern:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.OpenView("src.app.drawCard.view.TavernView")
    end)
end

function DrawCardView:Start()
    self.ui:Show()

    self:_ResetUI()
    DoEvent.RequestEvent(Evt.Evt_Draw_Card_Get_Info, function(data) self:_UpdateUI(data) end)
end

function DrawCardView:Over()
    self.ui:Hide()
    
    self.isOver = true
end

function DrawCardView:_ResetUI()
    self.pnlDrawNormalCover:Show()
    self.pnlDrawSuperCover:Show()
    self.pnlDrawNormal:Hide()
    self.pnlDrawSuper:Hide()

    local function ResetUI(type)
        local pnlDraw
        local pnlDrawCover

        if DrawCardConstants.DrawType.NORMAL == type then
            pnlDraw = self.pnlDrawNormal
            pnlDrawCover = self.pnlDrawNormalCover
        elseif DrawCardConstants.DrawType.SUPER == type then
            pnlDraw = self.pnlDrawSuper
            pnlDrawCover = self.pnlDrawSuperCover
        end

        pnlDrawCover.lblCost = wolf.UnitUIMgr:GetUINode(pnlDrawCover, "Label_cost")
        pnlDrawCover.lblFreeTimes = wolf.UnitUIMgr:GetUINode(pnlDrawCover, "Label_free_times")

        --pnlDraw.imgFreeTimeHint:Hide()
        pnlDrawCover.imgFreeTimeHint:Hide()

        pnlDraw.containerFreeTimeState:Hide()

        pnlDraw.lblTitle:Hide()
        pnlDraw.lblCostX1:Hide()
        pnlDraw.lblCostX10:Hide()
        pnlDraw.lblDrawAfter:Hide()

        pnlDrawCover.lblFreeTimes:Hide()
        if type == DrawCardConstants.DrawType.NORMAL then
            pnlDrawCover.timerCD:Hide()
        elseif type == DrawCardConstants.DrawType.SUPER then
            pnlDrawCover.lblReset:Hide()
        end
    end

    ResetUI(DrawCardConstants.DrawType.NORMAL)
    ResetUI(DrawCardConstants.DrawType.SUPER)
end

function DrawCardView:_UpdateUI(data)
    local function UpdateUI(type)
        local drawInfoDef = data[type]

        local pnlDraw
        local pnlDrawCover

        if DrawCardConstants.DrawType.NORMAL == type then
            pnlDraw = self.pnlDrawNormal
            pnlDrawCover = self.pnlDrawNormalCover
        elseif DrawCardConstants.DrawType.SUPER == type then
            pnlDraw = self.pnlDrawSuper
            pnlDrawCover = self.pnlDrawSuperCover
        end

        pnlDraw.lblTitle:Show()
        pnlDraw.lblCostX1:Show()
        pnlDraw.lblCostX10:Show()
        pnlDraw.lblDrawAfter:Show()

        pnlDraw.lblTitle:SetTextStr(drawInfoDef.name)

        pnlDraw.lblDrawAfter:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("draw_card_after"), drawInfoDef.bingo_times))

        pnlDraw.containerFreeTimeState:Show()

        if drawInfoDef.free_time_count > 0 and drawInfoDef.free_draw_time_remain <= 0 then
            pnlDraw.lblCostX1:SetTextStr(Utils.GenerateHtmlStr({"san_slg_common_free", "ui_content", 25}))
            pnlDrawCover.lblCost:SetTextStr(Utils.GenerateHtmlStr({"san_slg_common_free", "ui_content", 25}))

            --pnlDraw.imgFreeTimeHint:Show()
            pnlDrawCover.imgFreeTimeHint:Show()

            pnlDraw.containerFreeTimeState:SetIndex(0)
            pnlDraw.containerFreeTimeState.lblFreeTimes:SetTextStr(
                string.format(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times"), drawInfoDef.free_time_count, drawInfoDef.free_time_max))

            pnlDrawCover.lblFreeTimes:Show()
            pnlDrawCover.lblFreeTimes:SetTextStr(
                string.format(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times"), drawInfoDef.free_time_count, drawInfoDef.free_time_max))
        
        else
            pnlDraw.lblCostX1:SetTextStr(Utils.GenerateHtmlStr({drawInfoDef.x1_cost.num, "new_common", 25}))
            pnlDrawCover.lblCost:SetTextStr(Utils.GenerateHtmlStr({drawInfoDef.x1_cost.num, "new_common", 25}))

            pnlDraw.containerFreeTimeState:SetIndex(1)
            if DrawCardConstants.DrawType.NORMAL == type then
                pnlDraw.containerFreeTimeState.timerCD:SetProgressTime(drawInfoDef.free_draw_time_remain / 1000)
                pnlDraw.containerFreeTimeState.timerCD:SetPercentage(100)
                pnlDraw.containerFreeTimeState.timerCD:GotoPercentage(0)

                pnlDrawCover.timerCD:Show()
                pnlDrawCover.timerCD:SetProgressTime(drawInfoDef.free_draw_time_remain / 1000)
                pnlDrawCover.timerCD:SetPercentage(100)
                pnlDrawCover.timerCD:GotoPercentage(0)
            
            elseif DrawCardConstants.DrawType.SUPER == type then
                 pnlDrawCover.lblReset:Show()
            end
        end
        
        pnlDraw.lblCostX10:SetTextStr(tostring(drawInfoDef.x10_cost.num))
    end

    UpdateUI(DrawCardConstants.DrawType.NORMAL)
    UpdateUI(DrawCardConstants.DrawType.SUPER)
end

function DrawCardView:_DrawX1(type)
    DoEvent.RequestEvent(Evt.Evt_Draw_Card_Draw_X1, function(resultData)
        if self.isOver then return end
        DoEvent.RequestEvent(Evt.Evt_Draw_Card_Get_Info, function(infoData)
            if self.isOver then return end
            self:_UpdateUI(infoData)
            self:_Hide()

            PageMgr.OpenView("src.app.drawCard.view.CardRotateView", Common.Pack(function()
                if not self.isOver then
                    self:_ShowResult(type, resultData[1], resultData[2], infoData, false)
                end
            end))
        end)
    end, {["type"] = type})
end

function DrawCardView:_DrawX10(type)
    DoEvent.RequestEvent(Evt.Evt_Draw_Card_Draw_X10, function(resultData)
        if self.isOver then return end
        DoEvent.RequestEvent(Evt.Evt_Draw_Card_Get_Info, function(infoData)
            if self.isOver then return end
            self:_UpdateUI(infoData)
            self:_Hide()
            PageMgr.OpenView("src.app.drawCard.view.CardRotateView", Common.Pack(function()
                if not self.isOver then
                    self:_ShowResult(type, resultData[1], resultData[2], infoData, true)
                end
            end))
        end)
    end, {["type"] = type})
end

function DrawCardView:_ShowResult(type, drawAdditionalReward, drarResults, drawInfo, isX10)
    local function OnClosed()
        if not self.isOver then
            self:_Show()
        end
    end

    if isX10 and self.drawResultX10 then
        self.drawResultX10:Refresh(type, drawAdditionalReward, drarResults, drawInfo, OnClosed)
    elseif not isX10 and self.drawResultX1 then
        self.drawResultX1:Refresh(type, drawAdditionalReward, drarResults, drawInfo, OnClosed)
    else
        PageMgr.OpenView("src.app.drawCard.view.DrawResultView", Common.Pack(type, drawAdditionalReward, drarResults, drawInfo, OnClosed), Common.Pack(isX10))
    end
end

function DrawCardView:_Hide()
    self.ui:PlayHide()
end

function DrawCardView:_Show()
    self.ui:PlayShow()
end

function DrawCardView:_Flip(from, to)
    if to:IsVisible() then return end
    
    local function OnHided()
        from:RemoveEventLua(Evt.Evt_Core_UI_Hide_Over)
        from:RemoveEventLua(Evt.Evt_Core_UI_Hide_Break)
        if to == self.pnlDrawSuper then
            to:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
                GuideMgr.CheckShow()
                to:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
            end)
        end

        to:PlayShow()
    end

    from:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHided)
    from:AddEventLua(Evt.Evt_Core_UI_Hide_Break, OnHided)
    from:PlayHide()
end

return DrawCardView