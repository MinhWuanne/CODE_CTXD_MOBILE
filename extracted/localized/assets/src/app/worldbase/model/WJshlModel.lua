WJshlModel = class("WJshlModel")

function WJshlModel:ctor(areaId,tp)
    self.pos    = WRoadMgr.GetCityPos(areaId)
    self.tp     = tp
    self.cid    = areaId

    self.rect   = {x = self.pos.x - 130, y = self.pos.y + 100, width = 260, height = 40} 
    self.view   = nil 

    self.pos    = cc.p(self.pos.x - 130, self.pos.y + 100)
    self.init   = true 
end

function WJshlModel:BorrowJshl()
    if self.view == nil then
        self.view = WPoolMgr.BorrowJshl()
        self.view:UpdatePos(self.pos)
        self.view:SetType(self.tp)
    end
end

function WJshlModel:ReturnJshl()
    if self.view then
        WPoolMgr.ReturnJshl(self.view) 
        self.view = nil
    end
end

