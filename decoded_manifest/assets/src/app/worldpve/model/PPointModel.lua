--路线点模型
PPointModel = class("PPointModel")

function PPointModel:ctor(id,wpos,armyuid,cb)
    --序号
    self.id          = id
    --销毁
    self.cb          = cb
    --城市view   
    self.view        = nil    
    --是否入屏
    self.inscreen    = false   
    --世界坐标
    self.wpos        = wpos 
    --对应部队
    self.armyuid     = armyuid
    --状态
    self.state       = 0 --0:初始  1:遇到  
end

--更新路线(pos:世界坐标)
function PPointModel:UpdatePos(pos)
    if self.state == 1 then return end
    
    self.rect = cc.rect(pos.x,pos.y,4,4)
    self.inscreen = PViewMgr.IsRectInScreen(self.rect)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowPoint(PViewMgr.RoadNd)
            self.view:UpdatePos(pos)
        end
    else
        if self.view then
            WPoolMgr.ReturnPoint(self.view) 
            self.view = nil
        end
    end
end

--设置缩放
function PPointModel:SetLocalScale(scale)
    if self.view then
        self.view:GetRoot():SetLocalScale(scale)
    end
end

--设置可见
function PPointModel:SetVisible(visible)
    if self.view then
        self.view:GetRoot():SetVisible(visible)
    end
end

--脱离父亲
function PPointModel:LeaveParent()
    if self.view then
        WPoolMgr.ReturnPoint(self.view) 
        self.view = nil
    end
    self.state = 1
    self.ismini = false
    self.armyuid = nil
end

--获取路标世界坐标
function PPointModel:GetWorldPos()
    return self.wpos  
end

--碰撞检测
function PPointModel:Update(delta)
    if self.armyuid then
        local pos = PViewMgr.GetNodePos(self.wpos)
        PArmyMgr.IsMeetByArmyId(self.armyuid,pos,function()
            self:LeaveParent()
            if self.cb then self.cb(self.id) end
        end)
    end
end
