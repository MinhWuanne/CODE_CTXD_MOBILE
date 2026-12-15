--部队View
WArmyFlashList = class("WArmyFlashList")

function WArmyFlashList:ctor(child_count)
    self.list = {}
    local alphas = {0.9,0.7,0.5}
    for i=1,child_count do
        local alpha = alphas[i]
        local flash = WArmyFlashView.new(i,alpha)
        self.list[i] = flash
    end
end

--添加父节点
function WArmyFlashList:SetParent(parent)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetParent(parent)
    end
end

--离开父节点
function WArmyFlashList:LeaveParent()
    for i=1,#self.list do
        local flash = self.list[i]
        flash:LeaveParent()
    end
end

--更新数据
function WArmyFlashList:UpdateData(data)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:UpdateData(data)
    end
end

--设置部队team标记
function WArmyFlashList:SetTeamVisible(visible)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetTeamVisible(visible)
    end
end

--更新部队位置(pos:本地坐标)
function WArmyFlashList:UpdatePos(pos)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:UpdatePos(pos)
    end
end 

--设置部队名称
function WArmyFlashList:UpdateName(data)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:UpdateName(data)
    end
end

function WArmyFlashList:SetNameVisible(state)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetNameVisible(state)
    end
end

--设置官职名称
function WArmyFlashList:UpdateGZ(data)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:UpdateGZ(data)
    end
end

--设置军团名称
function WArmyFlashList:UpdateLegionName(legionLead,legionName)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:UpdateLegionName(legionLead,legionName)
    end
end

--设置特效(突进特效)
function WArmyFlashList:SetDartEffect(data,callback)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetDartEffect(data,callback)
    end
end

--添加疾行令特效
function WArmyFlashList:SetSpeedEffect(data)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetSpeedEffect(data)
    end
end

--删除疾行令特效
function WArmyFlashList:DelSpeedEffect()
    for i=1,#self.list do
        local flash = self.list[i]
        flash:DelSpeedEffect()
    end
end



--设置节点名字
function WArmyFlashList:SetNodeName(name)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetNodeName(name)
    end
end

--设置英雄状态(移动|等待)
function WArmyFlashList:SetHeroAction(dir, state)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetHeroAction(dir,state)
    end
end

function WArmyFlashList:FreePanel()
    for i=1,#self.list do
        local flash = self.list[i]
        flash:FreePanel()
    end
end

function WArmyFlashList:Free()
    for i=1,#self.list do
        local flash = self.list[i]
        flash:Free()
    end
    self.list = {}
end

function WArmyFlashList:SetVisible(state)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetVisible(state)
    end
end

function WArmyFlashList:SetHeroLight(isred)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetHeroLight(isred)
    end
end
 
--设置官职是否可见
function WArmyFlashList:SetGZVisible(visible)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetGZVisible(visible)
    end
end
 
--加载英雄资源
function WArmyFlashList:LoadRes(data)
    for i=1,#self.list do
        local flash = self.list[i]
        flash:LoadRes(data)
    end
end

--加载英雄资源
function WArmyFlashList:FreeRes()
    for i=1,#self.list do
        local flash = self.list[i]
        flash:FreeRes()
    end
end

--动画
function WArmyFlashList:SetFlashTime( time )
    for i=1,#self.list do
        local flash = self.list[i]
        flash:SetFlashTime(time)
    end
end