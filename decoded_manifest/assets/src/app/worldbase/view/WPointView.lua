--路线点View
WPointView = class("WPointView")

function WPointView:ctor()
	self.rtview = display.newFrame()
	self.rtview:NotReleaseByParent()
	self.rtview:SetFileInfo("Data/Art/UI_new/world/world_city.plist")
	self.rtview:SetFrame("world_lujing")
	self.rtview:SetAnchorPoint(cc.p(0.5, 0.5))
end

--添加父节点
function WPointView:SetParent(parent)
    self.rtview:SetRenderLayer(2)
    parent:AddChild(self.rtview)
end

--离开父节点
function WPointView:LeaveParent()
    self.rtview:SetLocalScale(1)
    self.rtview:LeaveParent()
    self.rtview:RemoveAllAction()
end

--更新位置
function WPointView:UpdatePos(pos)
    self.rtview:SetLocalPos(pos)
end

--设置名字
function WPointView:SetNodeName(name)
    self.rtview:SetNodeName(name)
end

--获取世界坐标
function WPointView:GetRoot()
    return self.rtview
end

--获取坐标
function WPointView:GetLocalPos()
    return self.rtview:GetLocalPos()
end

--获取缩放
function WPointView:SetLocalScale(scale)
    return self.rtview:SetLocalScale(scale)
end

function WPointView:Free()
    if self.rtview then
        self.rtview:UnActive()
        self.rtview = nil
    end
end
