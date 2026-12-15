--路折线条
WLineView = class("WLineView")

function WLineView:ctor()
    self.rtview = display.newLineDraw()
    self.rtview:NotReleaseByParent()
end

--添加父节点
function WLineView:SetParent(parent)
    parent:AddChild(self.rtview)
end

--离开父节点
function WLineView:LeaveParent()
    self.rtview:LeaveParent()
end

--更新位置
function WLineView:DrawLine(from,to)
    self.rtview:ClearAll()
    self.rtview:AddLine(from,to,cc.c4b(0, 194, 255, 255)) 
    self.rtview:Hide()
end

--设置名字
function WLineView:SetNodeName(name)
    self.rtview:SetNodeName(name)
end

function WLineView:SetVisible(visible)
    self.rtview:SetVisible(visible)
end

function WLineView:Free()
    if self.rtview then
        self.rtview:ClearAll()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
