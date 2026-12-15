--路线点箭头模型
WDireModel = class("WDireModel")

function WDireModel:ctor(id,fm,to,armyuid,last,callback)
    self.id          = id
    --城市view   
    self.view        = nil    
    --是否入屏
    self.inscreen    = false 
    --是否最后
    self.last        = last
    --世界坐标
    self.wpos        = last and to or fm 
    --对应部队
    self.armyuid     = armyuid
    --状态
    self.state       = 0 --0:初始  1:遇到 
    --旋转角度
    self.rotate      = -Utils.CalAngleByRadius(Utils.GetRotateByPoints(fm,to)) + 90
    --回调
    self.cb          = cb

    --更新
    self:UpdatePos(self.wpos)
end

--更新路线(pos:世界坐标)
function WDireModel:UpdatePos(pos)
    if self.state == 1 then return end
    
    self.rect = cc.rect(pos.x,pos.y,44/2,41/2)
    self.inscreen = WViewMgr.IsRectInScreen(self.rect)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowDire()
            self.view:SetScale(self.last)
            self.view:UpdatePos(pos)
        end
        if self.rotate then
            self.view:SetRotate(self.rotate)
        end
    else
        if self.view then
            WPoolMgr.ReturnDire(self.view) 
            self.view = nil
        end
    end
end

--脱离父亲
function WDireModel:LeaveParent()
    if self.view then
        WPoolMgr.ReturnDire(self.view) 
        self.view = nil
    end
    self.state = 1
    self.ismini = false
    self.armyuid = nil
end

--获取路标世界坐标
function WDireModel:GetWorldPos()
    return self.wpos  
end

--碰撞检测
function WDireModel:Update(delta)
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