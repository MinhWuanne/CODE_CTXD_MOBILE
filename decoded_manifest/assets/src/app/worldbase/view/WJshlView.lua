--军师号令(bg+rt)
WJshlView = class("WJshlView")

function WJshlView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_junshi", true)
    self.rtview:NotReleaseByParent()
    self.rtview:SetAnchorPoint(cc.p(0.5,0.5))

    self.pngong = wolf.UnitUIMgr:GetUINode(self.rtview, "pngong")
    self.pnshou = wolf.UnitUIMgr:GetUINode(self.rtview, "pnshou")
    self.pnche = wolf.UnitUIMgr:GetUINode(self.rtview, "pnche")
    self.pnju = wolf.UnitUIMgr:GetUINode(self.rtview, "pnju")

    self.rtview:Hide()
end

function WJshlView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WJshlView:SetType(tp)
    self.pngong:SetVisible(tp == WTag.JSHL_ATK)
    self.pnshou:SetVisible(tp == WTag.JSHL_DEF)
    self.pnche:SetVisible(tp == WTag.JSHL_RETREAT)
    self.pnju:SetVisible(tp == WTag.JSHL_CLUMP)
end


function WJshlView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WJshlView:SetParent()
    if self.rtview then
        self.rtview:Show()
        WViewMgr.JSHLNd:AddChild(self.rtview)
    end
end

function WJshlView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
