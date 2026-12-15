local DrawResultView = class("DrawResultView")

function DrawResultView:ctor(isX10)
    self.isX10 = isX10

    if self.isX10 then
        self.ui = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_draw_result_x10/Panel_draw_result_x10")
    else
        self.ui = wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_draw_result_x1/Panel_draw_result_x1")
    end
    self.ui:Hide()

    self.boxRewards = wolf.UnitUIMgr:GetUINode(self.ui, "Box_result")
    self.boxRewards:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:_SetRewardItem(event) end)

    self.pnlBtns = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_buttons")
    self.btnRedraw = wolf.UnitUIMgr:GetUINode(self.pnlBtns, "Btn_redraw")
    if self.isX10 then
        UIbtn.MakeBtn(self.btnRedraw, "draw_card_free_draw_redraw_x10", function() self:_ReDraw() end)
    else
        UIbtn.MakeBtn(self.btnRedraw, "draw_card_free_draw_redraw_x1", function() self:_ReDraw() end)
    end
    self.imgRedrawCost = wolf.UnitUIMgr:GetUINode(self.pnlBtns, "Image_redraw_cost")
    self.lblRedrawCost = wolf.UnitUIMgr:GetUINode(self.imgRedrawCost, "Label_redraw_cost")

    self.btnOK = wolf.UnitUIMgr:GetUINode(self.pnlBtns, "Btn_ok")
    UIbtn.MakeBtn(self.btnOK, "san_slg_btn_common_ok", function()
        PageMgr.CloseView()
    end)
end

function DrawResultView:Start(type, drawAdditionalReward, drawResults, drawInfo, closeCallback)
    self:Refresh(type, drawAdditionalReward, drawResults, drawInfo, closeCallback)

    self.ui:PlayShow()

    self.modal = Utils.AddModal(self.ui)

    -- if self.isX10 then
    --     DrawCardMgr.drawCardView.drawResultX10 = self
    -- else
    --     DrawCardMgr.drawCardView.drawResultX1 = self
    -- end
end

function DrawResultView:Refresh(type, drawAdditionalReward, drawResults, drawInfo, closeCallback)
    self.type = type
    self.drawAdditionalReward = drawAdditionalReward
    self.drawResults = drawResults
    self.drawInfo = drawInfo
    self.closeCallback = closeCallback

    self:_ResetUI()
    self:_UpdateUI()
end

function DrawResultView:Over()
    if self.timerPlay then
        self:_StopPlayRewards()
    end

    Utils.RemoveModal(self.modal)
    self.modal = nil

    self.ui:PlayHide()

    -- if self.isX10 then
    --     DrawCardMgr.drawCardView.drawResultX10 = nil
    -- else
    --     DrawCardMgr.drawCardView.drawResultX1 = nil
    -- end

    if self.closeCallback then
        self.closeCallback()
    end

end

function DrawResultView:_ResetUI()
    self.boxRewards:SetItemNum(0)
    self.pnlBtns:Hide()
    
    if self.timerPlay then
        self:_StopPlayRewards()
    end
end

function DrawResultView:_UpdateUI()
    self.itemUIs = {}
    self.boxRewards:SetItemNum(#self.drawResults)
    for _, ui in pairs(self.itemUIs) do
        ui:Hide()
    end
    local data = DrawCardMgr.drawCardCtrl.drawInfo[self.type]
    local times = 1
    local money = 200
    local token = data.token
    local icon_names = {"mingjiangling","shenjiangling"}
    if DrawCardConstants.DrawType.NORMAL == self.type then
        UIicon.SetIcon(self.imgRedrawCost, 101, "mingjiangling")
    elseif DrawCardConstants.DrawType.SUPER == self.type then
        money = 2000
        self.imgRedrawCost:SetImageInfo("icon_" .. UIicon.GetIcon(ResourceSign.recruitCoin))
        self.imgRedrawCost:SetImageScale(1)
    end

    if self.isX10 then
        times = 10
        self.lblRedrawCost:SetTextStr(tostring(self.drawInfo[self.type].x10_cost.num))
        -- self.lblRedrawCost:SetLocalPos(cc.p(-109,12))
    else
        self.lblRedrawCost:SetTextStr(tostring(self.drawInfo[self.type].x1_cost.num))
        -- self.lblRedrawCost:SetLocalPos(cc.p(-107,-58))
    end

    local html_str = nil
    local rich_label_token = wolf.UnitUIMgr:GetUINode(self.imgRedrawCost, "rich_label_token")
    rich_label_token:SetTextStr("")

    if token >= times then
        UIicon.SetIcon(self.imgRedrawCost, 101, icon_names[data.type])
        -- self.lblRedrawCost:SetTextStr(token.."/"..tostring(times))
        -- if self.isX10 then
        --     self.lblRedrawCost:SetLocalPos(cc.p(-118,10))
        -- else
        --     self.lblRedrawCost:SetLocalPos(cc.p(-118,-63))
        -- end
        self.lblRedrawCost:SetTextStr("")
        html_str = Utils.GenerateHtmlStr({token, "new_ts2", 24}, {"/"..tostring(times), "new_common", 24})
        rich_label_token:SetTextStr(html_str)
    elseif DrawCardConstants.DrawType.NORMAL == self.type then
        -- self.lblRedrawCost:SetTextStr(token.."/"..tostring(times))
        -- self.lblRedrawCost:SetTextTemplate("new_ts4")
        self.lblRedrawCost:SetTextStr("")
        html_str = Utils.GenerateHtmlStr({token, "new_ts4", 24}, {"/"..tostring(times), "new_common", 24})
        rich_label_token:SetTextStr(html_str)
    end

    local Label_title = wolf.UnitUIMgr:GetUINode(self.ui, "Label_title")
    local title = string.format(wolf.TranslateMgr:GetInstance():GetText("draw_card_result_title_x"..times),times * money)
    Label_title:SetTextStr(title)
    local function ShowBtns()
        self.pnlBtns:Show()
        GuideMgr.CheckShow()
    end
    local total_size = self.imgRedrawCost:GetSize().x * self.imgRedrawCost:GetWorldScale().x + self.lblRedrawCost:GetContentSize().x * self.lblRedrawCost:GetWorldScale().x
    local pos = self.btnRedraw:GetWorldPos()
    local size = self.btnRedraw:GetSize()
    size.x = size.x * self.btnRedraw:GetWorldScale().x

    pos.x = pos.x + size.x / 2 - total_size / 2
    self.imgRedrawCost:SetWorldPos(cc.p(pos.x, self.imgRedrawCost:GetWorldPos().y))

    -- pos.x = pos.x + self.imgRedrawCost:GetSize().x * self.imgRedrawCost:GetWorldScale().x
    -- self.lblRedrawCost:SetWorldPos(cc.p(pos.x, self.lblRedrawCost:GetWorldPos().y))

    self:_StartPlayRewards(ShowBtns)
end

function DrawResultView:_SetRewardItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local reward = self.drawResults[index + 1]
    if reward.reward_to.heroInfo then
        local hero_datas = Config.GetDataWithId("hero", "champ_id")             
        reward.reward_to.heroInfo.aptitude = tonumber(hero_datas[tostring(reward.reward_to.heroInfo.champId)].aptitude)
    end
    
    UIicon.SetItem(ui, UIicon.DrawCardData(reward.reward_to))

    table.insert(self.itemUIs, ui)
end

function DrawResultView:_StartPlayRewards(finishCallback)
    self.curPlayIdx = 0

    local function PlayOneResult()
        self.curPlayIdx = self.curPlayIdx + 1
        local itemUI = self.itemUIs[self.curPlayIdx]
        if nil == itemUI then
            self:_StopPlayRewards()
            if finishCallback then finishCallback() end
        else
            local reward = self.drawResults[self.curPlayIdx]
            if (reward.reward_from and 9 == reward.reward_from.type) or 9 == reward.reward_to.type then
                self:_PausePlayRewards()
                local heroDef = (require "src.app.drawCard.data.HeroDef").new()
                --local heroId
                if reward.reward_from and 9 == reward.reward_from.type then
                    heroDef:SetData(reward.reward_from.heroInfo)
                    heroDef.hero_id = reward.reward_from.itemId
                    --heroId = reward.reward_from.itemId
                else
                    heroDef:SetData(reward.reward_to.heroInfo)
                    heroDef.hero_id = reward.reward_to.itemId
                    --heroId = reward.reward_to.itemId
                end
                local num = nil
                if reward.reward_from then
                    num = reward.reward_to.num
                end
                PageMgr.OpenView("src.app.common.view.UINewHeroView", Common.Pack(heroDef.champ_id, function()
                    self:_ResumePlayRewards()
                    DrawCardMgr.AddTitle()
                end,nil,num, false))
            else
                self:_DoTweenOneReward(itemUI)
            end
        end
    end

    self.timerPlay = wolf.TimerMgr:GetInstance():CreateTimer(PlayOneResult, 0.15, false)
end

function DrawResultView:_PausePlayRewards()
    self.timerPlay:TimerPause()
end

function DrawResultView:_ResumePlayRewards()
    local itemUI = self.itemUIs[self.curPlayIdx]
    self:_DoTweenOneReward(itemUI)

    self.timerPlay:TimerStart(0.15)
end

function DrawResultView:_StopPlayRewards()
    wolf.TimerMgr:GetInstance():RemoveTimer(self.timerPlay)
    self.timerPlay = nil
end

function DrawResultView:_DoTweenOneReward(itemUI)
    itemUI:Show()

    local pic = itemUI
    local name = wolf.UnitUIMgr:GetUINode(itemUI, "item/common_item/btn/name")
    
    pic:SetLocalAlpha(0)
    name:SetLocalAlpha(0)

    local fadeIn = wolf.DoFadeIn:Create(0.1)
    pic:RunAction(fadeIn)

    local size = pic:GetRect()
    local moveTo = wolf.DoMoveTo:Create(0.2, pic:GetLocalPos())
    local moveFromPos = pic:PosWorld2Parent(cc.p(wolf.SystemData:GetScreenW() / 2 - size.w / 2, wolf.SystemData:GetScreenH() * 0.2))
    pic:SetLocalPos(moveFromPos)
    pic:RunAction(moveTo)

    fadeIn = wolf.DoFadeIn:Create(0.2)
    local delay = wolf.DoDelayTime:Create(0.3)
    local sequence = wolf.DoSequence:Create(delay, fadeIn)
    name:RunAction(sequence)
end

function DrawResultView:_ReDraw()
    PageMgr.CloseView()
    if self.isX10 then
        DrawCardMgr.drawCardCtrl:_ResponseDraw(self.type,10,true,self.drawInfo[self.type].x10_cost)
        -- DrawCardMgr.drawCardView:_DrawX10(self.type)
    else
        DrawCardMgr.drawCardCtrl:_ResponseDraw(self.type,1,true,self.drawInfo[self.type].x1_cost)
        -- DrawCardMgr.drawCardView:_DrawX1(self.type)
    end

end

return DrawResultView