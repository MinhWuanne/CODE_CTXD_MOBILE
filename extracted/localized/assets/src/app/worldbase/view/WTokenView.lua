WTokenView = class("WTokenView")

function WTokenView:ctor(normal) 
    if normal == true then
        self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_event_gyl")
    else
        self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_event_gyl", true, 2)
    end
    self.rootview:NotReleaseByParent()
    
    self.btnClick = wolf.UnitUIMgr:GetUINode(self.rootview, "btn")
    self.lbtime   = wolf.UnitUIMgr:GetUINode(self.btnClick, "lbtime") 
    self.lbname   = wolf.UnitUIMgr:GetUINode(self.btnClick, "lbtip") 
    self.ivicon   = wolf.UnitUIMgr:GetUINode(self.btnClick, "lbmark") 
end

function WTokenView:UpdatePos(pos)
    if self.rootview then
        self.rootview:SetLocalPos(pos)
    end
end

function WTokenView:GetRtView()
    return self.rootview
end

function WTokenView:SetParent(parent)
    if self.rootview then
        self.rootview:Show()
        parent = parent or WViewMgr.TkNd
        parent:AddChild(self.rootview)
    end
end

function WTokenView:LeaveParent()
    if self.rootview then
        self.rootview:LeaveParent()
        self.rootview:Hide()
    end
end

function WTokenView:Free()
     if self.rootview then
        self:LeaveParent()
        self.rootview:UnActive()
        self.rootview = nil
        self.lbtime   = nil
    end
end

function WTokenView:Terminal()
    self.rootview = nil
    self.lbtime   = nil
end

function WTokenView:UpdateTime(time)
    if self.lbtime then
        self.lbtime:SetTextStr(time)
    end
end

function WTokenView:UpdateName(name,pic)
    if self.lbname then
        self.lbname:SetTextStr(name)
    end
    if self.ivicon then
        self.ivicon:SetImageInfo(pic)
    end
end

function WTokenView:GetWorldPos()
    return self.lbname:GetWorldPos()
end