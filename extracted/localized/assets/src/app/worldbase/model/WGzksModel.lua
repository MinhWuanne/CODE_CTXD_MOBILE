--世界国战开始
WGzksModel = class("WGzksModel")

function WGzksModel:ctor(time,cityId)
    self.cdtime = time
    self.pos    = cc.pAdd(WRoadMgr.GetCityPos(cityId),cc.p(-90,140))
    self.rect   = {x = self.pos.x, y = self.pos.y, width = 180, height = 100} 

    self.view   = nil 
    self.init   = true    
    self.delta  = 0  
end

function WGzksModel:Update(delta)
    self.delta = self.delta + delta
    if self.delta >= 1 then
        self.cdtime = self.cdtime - (self.delta*1000)
        if self.cdtime and self.cdtime > 0 then
            if self.view then
                self.view:SetTime(Utils.Time2HMS(self.cdtime/1000))
            end
            self.delta = 0
        else
            WGzksMgr.Over()
        end
    end
end

function WGzksModel:UpdatePos()
    self.inscreen = WViewMgr.IsRectInScreen(self.rect)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowGZKS()
            self.view:UpdatePos(self.pos)
        end
    else
        self:Free()
    end
end

function WGzksModel:Free()
    if self.view then
        WPoolMgr.ReturnGZKS(self.view) 
        self.view = nil
    end
end
