local ShowCardView = class("ShowCardView")

function ShowCardView:ctor()
    self.ui     = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/show_card_effect.layout")
    self.uishow = wolf.UnitUIMgr:GetUINode(self.ui, "card_show") 
    self.lbage  = wolf.UnitUIMgr:GetUINode(self.uishow, "backtime/title2") 
    self.pnlefct  = wolf.UnitUIMgr:GetUINode(self.uishow, "pnlefct") 

    self.ui:Hide()
end

function ShowCardView:Start(closecb)
    self.ui:Show()
    SCardMgr.ShowLx(self.pnlefct)
    SCrossMgr.ShowLx(self.pnlefct,cc.p(0,0),100,700,3,-1,1,-1)
    AudioMgr.PlayMusic(AudioMgr.MusicType.CapitalBg)
    local agefm,ageto = 254,184
    self.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
        agefm = agefm - 1
        self.lbage:SetTextStr(tostring(agefm))
        if agefm == ageto then
            PageMgr.CloseStackView("ShowCardView")
            if closecb then closecb() end
        end
    end, 0.08, false)
end

function ShowCardView:Over()
    if self.timer then
        wolf.TimerMgr:GetInstance():RemoveTimer(self.timer)
        self.timer = nil
    end

    SCardMgr.Over()
    SCrossMgr.Over()

    if self.ui then
        wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/show_card_effect.layout")
    end
    self.ui = nil
end

return ShowCardView