WMiniFogView = class("WMiniFogView")

function WMiniFogView:ctor()
    self.ivfog = display.newFrame()
    self.ivfog:NotReleaseByParent()
    self.ivfog:SetFileInfo("Data/Art/UI_new/world/world_fog.plist")
    self.ivfog:SetFrame("common_miwu1")
    self.ivfog:SetAnchorPoint(cc.p(0.5, 0.5))
    self.ivfog:SetLocalScale(1.4)
end

function WMiniFogView:SetLocalPos(pos)
    self.ivfog:SetLocalPos(cc.pAdd(pos,cc.p(10,10)))
end

function WMiniFogView:SetParent()
    WMiniMgr.FG_VIEW:AddChild(self.ivfog)
end

function WMiniFogView:LeaveParent()
   self.ivfog:LeaveParent()
end

function WMiniFogView:Free()
    if self.ivfog then
        self.ivfog:UnActive()
        self.ivfog = nil
    end
end