--组队任务
WZdrwModel = class("WZdrwModel")

function WZdrwModel:ctor(data)
    self.areaId   = data.areaId
    self.leftTime = data.leftTime
    self.pos      = WRoadMgr.GetCityPos(data.areaId)

    self.init     = true    
    self.delta    = 0
    self.rect     = {x = self.pos.x - 36, y = self.pos.y + 74, width = 72, height = 72}
end


function WZdrwModel:IsInZdrw(pos)
    return cc.rectContainsPoint(self.rect,pos)   
end

function WZdrwModel:BorrowZdrw()
    if self.view == nil then
        self.view = WPoolMgr.BorrowZdrw(WViewMgr.ZdNd)
        self.view:UpdatePos(self.pos)
    end
end

function WZdrwModel:ReturnZdrw()
    if self.view then
        WPoolMgr.ReturnZdrw(self.view) 
        self.view = nil
    end
end

function WZdrwModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:TouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        self:OnClick()
    end
end

function WZdrwModel:Update(delta)
    if self.init == true then
        self.delta = self.delta + delta
        if self.delta >= 1 then
            self.leftTime = self.leftTime - (self.delta*1000)
            self.delta = 0
        end
        if self.leftTime > 0 then
            if self.view then
                self.view:UpdateTime(self.leftTime)
            end
        else
            self:Free()
        end
    end
end


function WZdrwModel:Free()
    self.delta= 0
    self.init = false
    self:ReturnZdrw() 
end

function WZdrwModel:OnClick()
    PageMgr.OpenView("src.app.team.view.TeamTaskView", Common.Pack(1))
end
