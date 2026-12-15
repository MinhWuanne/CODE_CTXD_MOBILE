--将军军令
WJjmzModel = class("WJjmzModel")

function WJjmzModel:ctor(areaId,type,pos)
    self.areaId = areaId
    self.view   = nil 
end

--释放城市
function WJjmzModel:Free()
    self:ReturnRuins()
end

function WJjmzModel:BorrowJjjl()
    if self.view == nil then
        self.view = WPoolMgr.BorrowJjjl(WViewMgr.RUINSNd)
        self.view:UpdatePos(self.pos)
    end
    self.view:SetData(self.pic,self.name)
end

function WJjmzModel:ReturnJjjl()
    if self.view then
        WPoolMgr.ReturnJjjl(self.view) 
        self.view = nil
    end
end

