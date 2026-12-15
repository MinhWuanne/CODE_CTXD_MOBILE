--将军军令
WJjjlModel = class("WJjjlModel")

function WJjjlModel:ctor(areaId,type)
    self.areaId = areaId
    self.type   = type
    self.pos    = WRoadMgr.GetCityPos(areaId)

    self.pic    = WTag["GENERAL_PIC"..type]
    self.name   = string.format(Utils.GetString("world_jtxt_4"),Utils.GetString("world_jtxt_"..(4+type)))
    print("WJjjlModel"..self.pic.." "..self.name)
    self.view   = nil 
end

--释放城市
function WJjjlModel:Free()
    self:ReturnRuins()
end

function WJjjlModel:BorrowJjjl()
    if self.view == nil then
        self.view = WPoolMgr.BorrowJjjl(WViewMgr.RUINSNd)
        self.view:UpdatePos(self.pos)
    end
    self.view:SetData(self.pic,self.name)
end

function WJjjlModel:ReturnJjjl()
    if self.view then
        WPoolMgr.ReturnJjjl(self.view) 
        self.view = nil
    end
end

