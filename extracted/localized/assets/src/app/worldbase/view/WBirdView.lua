WBirdView = class("WBirdView")

function WBirdView:ctor() 
    self.rtview  = display.newDragonBones()
    self.rtview:NotReleaseByParent()
    self.rtview:SetFileInfo("Data/Art/DragonBones/bird/bord.xml")
    self.rtview:SetResData("bord/bord")
end

function WBirdView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WBirdView:Play()
    self.rtview:Stop()
    self.rtview:Play()
end

function WBirdView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:Stop()
        self.rtview:LeaveParent()
    end
end

function WBirdView:SetParent()
    if self.rtview then
        self.rtview:SetRenderLayer(2)
        self.rtview:Show()
        WViewMgr.XDHNd:AddChild(self.rtview)
    end
end

function WBirdView:Free()
    if self.rtview then
        self.rtview:Stop()
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
