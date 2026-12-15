WFogView = class("WFogView")
function WFogView:ctor()
    self.ivfog = display.newFrame()
    self.ivfog:NotReleaseByParent()
    self.ivfog:SetFileInfo("Data/Art/UI_new/world/world_fog.plist")
    self.ivfog:SetFrame("common_miwu")
    self.ivfog:SetLocalScale(2)
    self.ivfog:SetAnchorPoint(cc.p(0, 0))
end

function WFogView:UpdatePos(data)
    self.ivfog:SetLocalPos(data.pos)
end

function WFogView:SetParent()
    WViewMgr.FogNd:SetRenderLayer(1)
    WViewMgr.FogNd:AddChild(self.ivfog)
end

function WFogView:LeaveParent()
   self.ivfog:LeaveParent()
end

function WFogView:Free()
    if self.ivfog then
        self.ivfog:UnActive()
        self.ivfog = nil
    end
end