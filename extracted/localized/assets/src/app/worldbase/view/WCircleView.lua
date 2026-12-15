--世界选中圆圈
WCircleView = class("WCircleView")

function WCircleView:ctor()
	self.circle = display.newFrame()
	self.circle:SetFileInfo("Data/Art/UI_new/world/world_city.plist")
	self.circle:SetAnchorPoint(cc.p(0.5, 0.5))
	self.circle:NotReleaseByParent()
end

function WCircleView:SetColor(isred)
	if isred then
		self.circle:SetFrame("shijie_chengchi_xuanzhong_1")
	else
		self.circle:SetFrame("shijie_chengchi_xuanzhong_2")
	end
end

function WCircleView:LeaveParent()
    if self.circle then
    	self.circle:LeaveParent()
    end
end

function WCircleView:SetLocalPos(pos)
    if self.circle then
    	self.circle:SetLocalPos(pos)
    end
end

function WCircleView:SetParent()
	if self.circle then
        self.circle:SetRenderLayer(1)
    	WViewMgr.RoadNd:AddChild(self.circle)
	end
end

function WCircleView:Free()
    if self.circle then
        self.circle:LeaveParent()
        self.circle:UnActive()
        self.circle = nil
    end
end

