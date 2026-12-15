WAirView = class("WAirView")

function WAirView:ctor() 
    self.rtview  = display.newDragonBones()
    self.rtview:NotReleaseByParent()
    self.rtview:SetFileInfo("Data/Art/DragonBones/world/cloud/cloud.xml")
end

function WAirView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WAirView:Play()
    self.rtview:Stop()
    self.rtview:RemoveAllAction()
    local ramdom = "cloud"..(math.floor(math.random(1,100)%2)+1)
    self.rtview:SetResData(ramdom.."/"..ramdom)
    self.rtview:Play()
    self.rtview:SetLocalAlpha(200)
end

function WAirView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:Stop()
        self.rtview:RemoveAllAction()
        self.rtview:LeaveParent()
    end
end

function WAirView:SetParent()
    if self.rtview then
        self.rtview:SetRenderLayer(3)
        self.rtview:Show()
        WViewMgr.XDHNd:AddChild(self.rtview)
    end
end

function WAirView:Free()
    if self.rtview then
        self:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
