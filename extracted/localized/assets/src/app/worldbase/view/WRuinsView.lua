--废墟view
WRuinsView = class("WRuinsView")

function WRuinsView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_ruins", true)
    self.rtview:NotReleaseByParent()

    self.ivicon = wolf.UnitUIMgr:GetUINode(self.rtview, "ivicon")
    self.ivbg = wolf.UnitUIMgr:GetUINode(self.rtview, "ivbg")
    self.lbname = wolf.UnitUIMgr:GetUINode(self.rtview, "lbname")

    self.ivicon:SetLocalPos(cc.p(-163/2,-30))
    self.ivbg:SetLocalPos(cc.p(-58,-100))
    self.lbname:SetLocalPos(cc.p(-58,-100))
end

function WRuinsView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WRuinsView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WRuinsView:SetParent(parent)
    if self.rtview then
        self.rtview:Show()
        parent:AddChild(self.rtview)
    end
end

function WRuinsView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
