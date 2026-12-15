WBwzModel = class("WBwzModel")

WBwzModel.PINCER  = "PINCER"     --夹击
WBwzModel.CLOSEIN = "CLOSE_IN"   --包围
WBwzModel.BREAK   = ""           --解除

function WBwzModel:ctor(areaId,pos,tp)
    self.pos     = pos
    self.areaId  = areaId
    self.tp      = tp

    self.rect    = {x = self.pos.x - 57, y = self.pos.y - 98, width = 114, height = 38} 
    self.pos     = cc.p(self.pos.x - 57,self.pos.y - 98)

    self.view    = nil 
end

function WBwzModel:BorrowBwz()
    if not self.view then
        self.view = WPoolMgr.BorrowBwz()
        self.view:UpdatePos(self.pos)
        self.view:SetData(self.tp)
    end
end

function WBwzModel:ReturnBwz()
    if self.view then
        WPoolMgr.ReturnBwz(self.view) 
        self.view = nil
    end
end

