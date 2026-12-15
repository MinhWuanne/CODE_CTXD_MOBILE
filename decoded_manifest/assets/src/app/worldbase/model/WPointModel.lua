--路线点模型
WPointModel = class("WPointModel")

function WPointModel:ctor(id,wpos,armyuid,cb)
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
function WPointModel:UpdatePos(pos)
    if self.state == 1 then return end
    if not self.view then
        self.view = WPoolMgr.BorrowPoint()
        self.view:UpdatePos(pos)
    end
end

--设置缩放
function WPointModel:SetLocalScale(scale)
    if self.view then
        self.view:GetRoot():SetLocalScale(scale)
    end
end

--设置可见
function WPointModel:SetVisible(visible)
    if self.view then
        self.view:GetRoot():SetVisible(visible)
    end
end

--脱离父亲
function WPointModel:LeaveParent()
    if self.view then
        WPoolMgr.ReturnPoint(self.view) 
        self.view = nil
    end
    self.state = 1
    self.ismini = false
    self.armyuid = nil
end

--获取路标世界坐标
function WPointModel:GetWorldPos()
    return self.wpos  
end

--碰撞检测
function WPointModel:Update(delta)
    if self.armyuid then
        local pos = WViewMgr.GetNodePos(self.wpos)
        WArmyMgr.IsMeetByArmyId(self.armyuid,pos,function()
            self:LeaveParent()
            if self.cb then self.cb(self.id) end
        end)
    end

    if WHszcMgr.IsZcMoving() == true then
        local pos = WViewMgr.GetNodePos(self.wpos)
        WHszcMgr.IsMeetPoint(pos,function()
            self:LeaveParent()
            if self.cb then self.cb(self.id) end
        end)
    end
end