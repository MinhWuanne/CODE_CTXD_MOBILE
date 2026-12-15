--资源部队
WZybdModel = class("WZybdModel")

WHjrwData = class("WHjrwData")

function WZybdModel:ctor(data)
    self.data        = {}
    self.data.areaId = data.areaId
    self.data.pic    = data.reward[1].pic
    self.data.type   = data.reward[1].type
    self.data.name   = data.reward[1].name

    self.pos    = WRoadMgr.GetCityPos(data.areaId)
    self.view   = nil 
end

--释放城市
function WZybdModel:Free()
    if self.view then
        WPoolMgr.ReturnZybd(self.view) 
        self.view = nil
    end
end

function WZybdModel:BorrowZybd()
    if self.view == nil then
        self.view = WPoolMgr.BorrowZybd(WViewMgr.ZYBDNd)
        self.view:UpdatePos(cc.pAdd(self.pos,cc.p(0,-10)))
    end
end

function WZybdModel:ReturnZybd()
    if self.view then
        WPoolMgr.ReturnZybd(self.view) 
        self.view = nil
    end
end

