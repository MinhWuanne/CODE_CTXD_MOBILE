--城池血量
WCcxlModel = class("WCcxlModel")

function WCcxlModel:ctor(areaId,curhp,maxhp)
    self.areaId = areaId
    self.curhp  = curhp
    self.maxhp  = maxhp

    self.view   = nil 
    self.pos    = cc.pAdd(WRoadMgr.GetCityPos(areaId),cc.p(-115,75))
end

--释放城市
function WCcxlModel:Free()
    self:ReturnCcxl()
end

function WCcxlModel:BorrowCcxl()
    if self.view == nil then
        self.view = WPoolMgr.BorrowCcxl(WViewMgr.RUINSNd)
        self.view:UpdatePos(self.pos)
        self.view:InitHp(self.curhp,self.maxhp)
    end
end

function WCcxlModel:ReturnCcxl()
    if self.view then
        WPoolMgr.ReturnCcxl(self.view) 
        self.view = nil
    end
end

function WCcxlModel:UpdateHp(curhp,maxhp)
    local oldhp = self.curhp
    self.curhp  = curhp
    self.maxhp  = maxhp
    if self.view then
        self.view:UpdateHp(oldhp,curhp,maxhp)
    end
end



