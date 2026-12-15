--天降祥瑞
WTJXRModel = class("WTJXRModel")

WTJXRData = class("WTJXRData")
function WTJXRData:ctor(data)
	self.id 	   = data.requestId        --需求编号 
	self.areaId    = data.areaId           --城市ID
    self.cdtime    = data.cdtime
    self.point     = data.basePoint
	self.pos       = WRoadMgr.GetCityPos(data.areaId)
	self.rect      = {x = self.pos.x - 110, y = self.pos.y-15, width = 220, height = 35}

    self.view      = nil
end

function WTJXRModel:ctor(data)
    self.data = WTJXRData.new(data)
    self.view   = nil 
    self.delta  = 0  
end

function WTJXRModel:Update(delta)
    if self.delta < 1 then
        self.delta = self.delta + delta 
    else
        self.data.cdtime = self.data.cdtime - (self.delta*1000) -10
        self.delta = 0

        if self.data.cdtime and self.data.cdtime > 0 then
            if self.view then
                local time = Utils.Time2MS(self.data.cdtime/1000)
                self.view:UpdateTime(time)
            end
        end
    end
end

--更新城市移动
function WTJXRModel:BorrowTJXR()
    if self.view == nil then
        self.view = WPoolMgr.BorrowTJXR()
        self.view:UpdatePos(cc.pAdd(self.data.pos,cc.p(-100,-15)))
        self.view:SetPoint(self.data.point)
    end
end

--更新城市移动
function WTJXRModel:ReturnTJXR()
    if self.view then
        WPoolMgr.ReturnTJXR(self.view) 
        self.view = nil
    end
end

--释放城市
function WTJXRModel:Free()
    if self.view then
        WPoolMgr.ReturnTJXR(self.view) 
        self.view = nil
    end
end



