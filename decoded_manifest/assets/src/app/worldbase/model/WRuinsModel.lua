--废墟
WRuinsModel = class("WRuinsModel")

function WRuinsModel:ctor(areaId,type,pos)
    self.areaId = areaId
    self.type   = type
    self.pos    = pos

    self.view   = nil 
end

--释放城市
function WRuinsModel:Free()
    self:ReturnRuins()
end

function WRuinsModel:BorrowRuins()
    if self.view == nil then
        self.view = WPoolMgr.BorrowRuins(WViewMgr.RUINSNd)
        self.view:UpdatePos(self.pos)
    end
end

function WRuinsModel:ReturnRuins()
    if self.view then
        WPoolMgr.ReturnRuins(self.view) 
        self.view = nil
    end
end

