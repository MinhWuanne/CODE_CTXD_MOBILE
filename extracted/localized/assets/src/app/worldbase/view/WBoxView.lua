WBoxView = class("WBoxView")
function WBoxView:ctor() 
    self.rtview = display.newFrame()
    self.rtview:NotReleaseByParent()
    self.rtview:SetFileInfo("Data/Art/UI_new/world/world_city.plist")
    self.rtview:SetLocalScale(0.7)
end

function WBoxView:SetData(data)
    if self.rtview then
        self.rtview:SetLocalPos(data.pos)
        self.rtview:SetFrame(data.pic)
    end
end

function WBoxView:SetParent()
    if self.rtview then
        self.rtview:Show()
        self.rtview:SetRenderLayer(1)
        WViewMgr.BoxNd:AddChild(self.rtview)
    end
end

function WBoxView:OnTouchAction(touchType)
    if touchType == TouchType.Touch_Release then
        self.rtview:SetLocalScale(0.7)
    end
    if touchType == TouchType.Touch_Push then
        self.rtview:SetLocalScale(0.6)
    end
end

function WBoxView:LeaveParent()
    if self.rtview then
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WBoxView:Free()
    if self.rtview then
        self:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end



