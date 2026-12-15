--路线上箭头
WDireView = class("WDireView")

function WDireView:ctor()
	self.rtview = display.newFrame()
	self.rtview:NotReleaseByParent()
	self.rtview:SetFileInfo("Data/Art/UI_new/ui_world.plist")
	self.rtview:SetFrame("world_lujing_fx")
    self.rtview:SetLocalScale(cc.p(0.7,0.7))
end

function WDireView:SetParent(parent)
    self.rtview:SetRenderLayer(3)
    parent:AddChild(self.rtview)
end

function WDireView:LeaveParent()
    self.rtview:SetLocalScale(0.7)
    self.rtview:LeaveParent()
    self.rtview:RemoveAllAction()
end

function WDireView:UpdatePos(pos)
    self.rtview:SetLocalPos(pos)
end

function WDireView:SetNodeName(name)
    self.rtview:SetNodeName(name)
end

function WDireView:GetRoot()
    return self.rtview
end

function WDireView:GetLocalPos()
    return self.rtview:GetLocalPos()
end

function WDireView:SetRotate(rotate)
    if self.rtview then 
        self.rtview:SetLocalRotate(rotate)
    end
end

function WDireView:SetScale(last)
    if self.rtview then 
        self.rtview:SetLocalScale(last and 1 or 0.7)
    end
end

function WDireView:Free()
    if self.rtview then
        self.rtview:UnActive()
        self.rtview = nil
    end
end
