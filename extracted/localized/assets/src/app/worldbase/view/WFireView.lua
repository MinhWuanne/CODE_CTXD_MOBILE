--小地图上火
WFireView = class("WFireView")

function WFireView:ctor()
    self.rtview = display.newAction()
    self.rtview:NotReleaseByParent()
    self.rtview:SetFileInfo("Data/Art/Action/world.action")
    self.rtview:SetAction("fight")
end

--添加父节点
function WFireView:SetParent(parent)
    if self.rtview then
        parent:AddChild(self.rtview)
    end
end

--播放动画
function WFireView:SetAction(action)
    if self.rtview then
        self.rtview:SetAction(action)
    end
end

--播放动画
function WFireView:Play()
    if self.rtview then
        self.rtview:Play()
    end
end

--设置位置
function WFireView:SetLocalPos(pos)
    if self.rtview then
        self.rtview:SetLocalPos(pos)
    end
end

--离开父节点
function WFireView:LeaveParent()
    if self.rtview then
        self.rtview:Stop()
        self.rtview:LeaveParent() 
    end
end

function WFireView:Free()
    if self.rtview then
        self.rtview:UnActive()
        self.rtview = nil
    end
end
