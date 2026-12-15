--路线点View
WBPointView = class("WBPointView")

function WBPointView:ctor()
	self.rtview = display.newFrame()
	self.rtview:NotReleaseByParent()
	self.rtview:SetFileInfo("Data/Art/UI_new/world/world_road.plist")
	self.rtview:SetFrame("tuoyuanlu")
	self.rtview:SetAnchorPoint(cc.p(0.5, 0.5))
end

--添加父节点
function WBPointView:SetParent()
    self.rtview:SetRenderLayer(1)
    WViewMgr.BRoadNd:AddChild(self.rtview)
end

--离开父节点
function WBPointView:LeaveParent()
    self.rtview:LeaveParent()
    self.rtview:RemoveAllAction()
end

--更新位置
function WBPointView:UpdatePos(pos)
    self.rtview:SetLocalPos(pos)
end

function WBPointView:Free()
    if self.rtview then
        self.rtview:UnActive()
        self.rtview = nil
    end
end
