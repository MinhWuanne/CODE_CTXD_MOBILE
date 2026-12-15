--城池血量
WCcxlView = class("WCcxlView")

function WCcxlView:ctor() 
    self.rtview   = wolf.UnitUIMgr:CreateUITemplate("world_city_hp", true)
    self.rtview:NotReleaseByParent()

    self.lbpg     = wolf.UnitUIMgr:GetUINode(self.rtview, "lbpg")
    self.ivfm     = wolf.UnitUIMgr:GetUINode(self.rtview, "ivfram")
    self.prgbar   = wolf.UnitUIMgr:GetUINode(self.rtview, "ivfram/prgbar")
end

function WCcxlView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WCcxlView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WCcxlView:SetParent(parent)
    if self.rtview then
        self.rtview:Show()
        parent:AddChild(self.rtview)
    end
end

function WCcxlView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end

function WCcxlView:InitHp(curhp,maxhp)
    local progress = (curhp/maxhp)*100
    print("progress:"..progress)
    self.lbpg:SetTextStr(progress.."%")
    self.prgbar:SetMaxNum(maxhp)
    self.prgbar:SetCurNum(curhp, true)
end

function WCcxlView:UpdateHp(oldhp,curhp,maxhp)
    self.ivfm:Hide()
    self.ivfm:SetUpdateTimer(2.75)
    self.ivfm:PlayShow()
    self.ivfm:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
    local progress = (curhp/maxhp)*100
    print("progress:"..progress)
    self.prgbar:SetMaxNum(maxhp)
    self.prgbar:SetCurNum(oldhp, true)
    self.prgbar:SetCurNum(curhp, false)
        self.lbpg:Hide()
        self.lbpg:SetUpdateTimer(2.75)
        self.lbpg:PlayShow()
        self.lbpg:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
            self.lbpg:SetTextStr(progress.."%")
        end)
    end)
end