WTJXRView = class("WTJXRView")

function WTJXRView:ctor() 
    self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_city_tjxr")
    self.rootview:NotReleaseByParent()
    self.lbtime   = wolf.UnitUIMgr:GetUINode(self.rootview, "lbtime") 
    self.lbscore  = wolf.UnitUIMgr:GetUINode(self.rootview, "lbscore") 

end

function WTJXRView:UpdatePos(pos)
    if self.rootview then
        self.rootview:SetLocalPos(pos)
    end
end

function WTJXRView:SetPoint(point)
    if self.rootview then
        self.lbscore:SetTextStr(string.format(Utils.GetString("world_task_tjxr_score"),point))
    end
end

function WTJXRView:SetParent()
    if self.rootview then
        self.rootview:Show()
        WViewMgr.TJXRNd:AddChild(self.rootview)
    end
end

function WTJXRView:LeaveParent()
    if self.rootview then
        self.rootview:LeaveParent()
        self.rootview:Hide()
    end
end

function WTJXRView:Free()
     if self.rootview then
        self.rootview:UnActive()
        self.rootview = nil
        self.lbtime   = nil
    end
end

function WTJXRView:UpdateTime(time)
    if self.lbtime then
        self.lbtime:SetTextStr(time)
    end
end


