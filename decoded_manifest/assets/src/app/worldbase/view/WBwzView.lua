--包围战
WBwzView = class("WBwzView")

function WBwzView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_city_bw", true)
    self.rtview:NotReleaseByParent()

    self.lbmsg = wolf.UnitUIMgr:GetUINode(self.rtview, "lbstate")
    self.ivbg  = wolf.UnitUIMgr:GetUINode(self.rtview, "ivbg")
end

function WBwzView:UpdatePos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

function WBwzView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WBwzView:SetData(tp)
    local msg = WBwzModel.PINCER == tp and "world_bwz_5" or "world_bwz_4"
    local img = WBwzModel.PINCER == tp and "shijie_jiaji_bg" or "shijie_baowei_bg"
    local fnt = WBwzModel.PINCER == tp and "new_jiaji" or "new_baowei"
    self.ivbg:SetImageInfo(img)
    self.lbmsg:SetTextStr(msg)
    self.lbmsg:SetTextTemplate(fnt)
end

function WBwzView:SetParent()
    if self.rtview then
        self.rtview:Show()
        WViewMgr.BwzNd:AddChild(self.rtview)
    end
end

function WBwzView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
