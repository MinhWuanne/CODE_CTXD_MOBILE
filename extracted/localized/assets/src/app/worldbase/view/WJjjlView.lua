--将军军令
WJjjlView = class("WJjjlView")

function WJjjlView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_area_general", true)
    self.rtview:NotReleaseByParent()

    self.icon  = wolf.UnitUIMgr:GetUINode(self.rtview, "clip/icon") 
    self.name  = wolf.UnitUIMgr:GetUINode(self.rtview, "lbmsg") 
end


function WJjjlView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(cc.pAdd(pos,cc.p(-120,100)))
    end
end

function WJjjlView:SetData(pic,name)
    if self.rtview then
        self.icon:SetImageInfo(pic)
        self.name:SetTextStr(name)
    end
end

function WJjjlView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WJjjlView:SetParent()
    if self.rtview then
        self.rtview:Show()
        WViewMgr.MBNd:AddChild(self.rtview)
    end
end

function WJjjlView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
