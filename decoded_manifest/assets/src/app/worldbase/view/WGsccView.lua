--闪电战
WGsccView = class("WGsccView")

function WGsccView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_sdz", true)
    self.rtview:NotReleaseByParent()

    self.lbtime = wolf.UnitUIMgr:GetUINode(self.rtview, "lb2")
    self.lbtask = wolf.UnitUIMgr:GetUINode(self.rtview, "lb1")
    self.iv1 = wolf.UnitUIMgr:GetUINode(self.rtview, "iv1")
    self.iv2 = wolf.UnitUIMgr:GetUINode(self.rtview, "iv2")
end

function WGsccView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WGsccView:UpdateTime(time)
    if self.lbtime then
        self.lbtime:SetTextStr(time)
    end
end

function WGsccView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WGsccView:SetType(mode,task,quick) 
    if quick then
        local pic =  (mode == 1) and "guojiarenwu_shandian_gong2" or "guojiarenwu_shandian_shou2"
        self.iv1:SetImageInfo(pic)
        self.iv2:SetImageInfo(pic)
    else
        self.iv1:SetImageInfo("")
        self.iv2:SetImageInfo("")
    end
    self.lbtask:SetTextStr(task)
end

function WGsccView:SetParent()
    if self.rtview then
        self.rtview:Show()
        WViewMgr.GSCCNd:AddChild(self.rtview)
    end
end

function WGsccView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
