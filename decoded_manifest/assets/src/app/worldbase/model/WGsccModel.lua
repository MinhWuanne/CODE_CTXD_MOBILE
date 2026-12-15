WGsccModel = class("WGsccModel")

function WGsccModel:ctor(areaId,type,time,task,quick)
    self.pos     = WRoadMgr.GetCityPos(areaId)
    self.time    = time - 500
    self.cid     = areaId
    self.tp      = type
    self.quick   = quick
    self.task    = task

    self.rect    = {x = self.pos.x - 120, y = self.pos.y - 20, width = 240, height = 40} 
    self.pos     = cc.p(self.pos.x - 120,self.pos.y - 20)
    self.view    = nil 


    self.init    = true 
    self.delta   = 0
end

function WGsccModel:Update(delta)
    self.delta = self.delta + delta
    if self.delta >= 1 then
        self.time = self.time - (self.delta*1000)
        if self.time and self.time > 0 then
            if self.view then
                self.view:UpdateTime(Utils.Time2MS(self.time/1000))
            end
            self.delta = 0
        else
            WGsccMgr.DelSdzMark(self.cid)
            WMiniMgr.DelSdzMark(self.cid)
        end
    end
end

function WGsccModel:BorrowGscc()
    if not self.view then
        self.view = WPoolMgr.BorrowGscc()
        self.view:UpdatePos(self.pos)
        self.view:SetType(self.tp,self.task,self.quick)
    end
end

function WGsccModel:ReturnGscc()
    if self.view then
        WPoolMgr.ReturnGscc(self.view) 
        self.view = nil
    end
end

