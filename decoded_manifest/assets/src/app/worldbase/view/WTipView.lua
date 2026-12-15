--军令提示(bg+rt)
WTipView = class("WTipView")

function WTipView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_tip", true)
    self.rtview:NotReleaseByParent()
    self.rtview:SetAnchorPoint(cc.p(0.5,0.5))

    self.ivbg = wolf.UnitUIMgr:GetUINode(self.rtview, "ivbg")
    self.rtlb = wolf.UnitUIMgr:GetUINode(self.rtview, "rtlb")
    self.pntm = wolf.UnitUIMgr:GetUINode(self.rtview, "pntm")

    self.lbtime = wolf.UnitUIMgr:GetUINode(self.rtview, "pntm/lbtime")
    self.lbmsg  = wolf.UnitUIMgr:GetUINode(self.rtview, "pntm/lbmsg")
end

function WTipView:UpdatePos(pos,size)
    if self.rtview then
        UIHelper.SetUISize(self.ivbg,size.x,size.y)
        if size.x > 200 then
            self.ivbg:SetLocalPos(cc.p(0,0))
            self.ivbg:SetLocalDeltaPos(cc.p(-40,0))
            self.rtview:SetLocalPos(cc.pAdd(pos,cc.p(-65,70)))
        else
            self.rtview:SetLocalPos(cc.pAdd(pos,cc.p(-70,70)))
            self.ivbg:SetLocalPos(cc.p(0,0))
            self.ivbg:SetLocalDeltaPos(cc.p(-20,0))
        end
    end
end

function WTipView:SetVisible(state)
    if self.rtview then
        self.rtview:SetVisible(state)
    end
end


function WTipView:SetMsg1(msg)
    if self.rtlb then
        self.rtlb:SetTextStr(msg)
        self.rtlb:Show()
    end
    if self.pntm then
        self.pntm:Hide()
    end
end

function WTipView:SetMsg2(msg)
    if self.lbmsg then
        self.lbmsg:SetTextStr(msg)
        self.pntm:Show()
    end
      if self.rtlb then
        self.rtlb:Hide()
    end
end

function WTipView:SetMsg2Time(time)
    if self.lbtime then
        self.lbtime:SetTextStr(time)
    end
end

function WTipView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WTipView:SetParent()
    if self.rtview then
        self.rtview:Show()
        self.rtview:SetRenderLayer(1)
        WViewMgr.BRoadNd:AddChild(self.rtview)
    end
end

function WTipView:Free()
    if self.rtview then
        self.ivbg:SetLocalPos(cc.p(0,0))
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
