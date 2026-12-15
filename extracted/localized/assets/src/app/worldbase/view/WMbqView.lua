WMbqView = class("WMbqView")

function WMbqView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_mbq", true)
    self.rtview:NotReleaseByParent()
end

function WMbqView:SetData(ismain)
    if self.rtview then
        self.rtview:SetLocalScale(ismain and cc.p(1.2,1.2) or cc.p(1.0,1.0))
    end
end

function WMbqView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(cc.pAdd(pos,cc.p(-60,-95)))
    end
end

function WMbqView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WMbqView:SetParent()
    if self.rtview then
        self.rtview:Show()
        WViewMgr.MBNd:AddChild(self.rtview)
    end
end

function WMbqView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
