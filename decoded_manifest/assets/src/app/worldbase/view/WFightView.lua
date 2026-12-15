--战火特效
WFightView = class("WFightView")

function WFightView:ctor()
    self.rtview = display.newDragonBones()
    self.rtview:NotReleaseByParent()
    self.rtview:SetFileInfo("Data/Art/DragonBones/world/fire/fire.xml")
    self.rtview:SetResData("effect_shijie_fire/effect_shijie_fire")
    self.rtview:SetLocalPos(cc.p(10,20))
end

--添加父节点
function WFightView:SetParent(parent)
    if parent then
        parent:AddChild(self.rtview)
    end
end

--播放动画
function WFightView:Play()
    if self.rtview then
        self.rtview:Play()
        self.rtview:Show()
    end
end

--离开父节点
function WFightView:LeaveParent()
    if self.rtview then
        self.rtview:Stop()
        self.rtview:Hide()
        self.rtview:LeaveParent() 
    end
end

function WFightView:Free()
    if self.rtview then
        self.rtview:UnActive()
        self.rtview = nil
    end
end
