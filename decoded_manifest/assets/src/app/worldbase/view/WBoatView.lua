WBoatView = class("WBoatView")

function WBoatView:ctor() 
    self.rtview  = display.newDragonBones()
    self.rtview:NotReleaseByParent()
    self.rtview:SetFileInfo("Data/Art/DragonBones/world/chuan/chuan.xml")
    self.rtview:SetResData("chuan0/chuan")
end

function WBoatView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WBoatView:Play(to,time)
    self.rtview:Stop()
    self.rtview:RemoveAllAction()
    self.rtview:Play()

    self.rtview:SetLocalAlpha(0)
    local a1 = wolf.DoFadeIn:Create(2)
    local a2 = wolf.DoMoveTo:Create(time, to)
    local a3 = wolf.DoFadeOut:Create(2)
    self.rtview:RunAction(wolf.DoSequence:Create(a1, a2, a3))
end

function WBoatView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:Stop()
        self.rtview:RemoveAllAction()
        self.rtview:LeaveParent()
    end
end

function WBoatView:SetParent()
    if self.rtview then
        self.rtview:SetRenderLayer(1)
        self.rtview:Show()
        WViewMgr.XDHNd:AddChild(self.rtview)
    end
end

function WBoatView:Free()
    if self.rtview then
        self:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
