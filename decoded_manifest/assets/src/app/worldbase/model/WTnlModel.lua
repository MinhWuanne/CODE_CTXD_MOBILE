WTnlModel = class("WTnlModel")

function WTnlModel:ctor(cityid,roads)
    self.cityid = cityid
    self.roads  = roads
    self.list   = {}
    
    for k,v in pairs(self.roads) do
        table.insert(self.list,WBPointModel.new(v))
    end
end

function WTnlModel:UpdatePos()
    for k,wbp in pairs(self.list) do
        wbp:UpdatePos()
    end
end

function WTnlModel:Free()
    for k,wbp in pairs(self.list) do
        wbp:Free()
    end
    self.list = {}
end


