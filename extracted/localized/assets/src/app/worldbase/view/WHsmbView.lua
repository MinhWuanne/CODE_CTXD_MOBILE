--战车目标护送目标
WHsmbView = class("WHsmbView")

function WHsmbView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_hszc_target")
    self.rtview:NotReleaseByParent()
    self.lbtime = wolf.UnitUIMgr:GetUINode(self.rtview, "lbtime")
end

function WHsmbView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(cc.pAdd(pos,cc.p(-90,70)))
    end
end

function WHsmbView:SetVisible(state)
    if self.rtview then
        self.rtview:SetVisible(state)
    end
end

function WHsmbView:UdpateTime(time)
    if self.lbtime then
        self.lbtime:SetTextStr(time)
    end
end

function WHsmbView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WHsmbView:SetParent()
    if self.rtview then
        self.rtview:Show()
        self.rtview:SetRenderLayer(1)
        WViewMgr.EtNd:AddChild(self.rtview)
    end
end

function WHsmbView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
