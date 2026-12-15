--将军名字
WJjmzView = class("WJjmzView")

function WJjmzView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_general_name", true)
    self.rtview:NotReleaseByParent()
end


function WJjmzView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(cc.pAdd(pos,cc.p(-60,-95)))
    end
end

function WJjmzView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WJjmzView:SetParent()
    if self.rtview then
        self.rtview:Show()
        WViewMgr.MBNd:AddChild(self.rtview)
    end
end

function WJjmzView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
