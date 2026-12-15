--押送部队
WYsbdModel = class("WYsbdModel")

WYsbdData = class("WYsbdData")
function WYsbdData:ctor(data)
    self.armyName = data.armyName
    self.armyPic  = data.armyPic
    self.areaId   = data.areaId
    self.areaName = data.areaName
    self.leftNum  = data.leftNum  
    self.pos      = WRoadMgr.GetCityPos(data.areaId)

end

function WYsbdModel:ctor(data)
    self.data = WYsbdData.new(data)
    self.view   = nil 
    self.delta  = 0  
    self.rect   = {x = self.data.pos.x - 36, y = self.data.pos.y + 74, width = 72, height = 72}
end

function WYsbdModel:IsInYsbd(pos)
    return cc.rectContainsPoint(self.rect,pos)   
end

function WYsbdModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:TouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        self:OnClick()
    end
end

function WYsbdModel:BorrowYsbd()
    if self.view == nil then
        self.view = WPoolMgr.BorrowYsbd(WViewMgr.BMYSNd)
        self.view:UpdateIcon(self.data)
        self.view:UpdatePos(self.data)
    end
end

function WYsbdModel:ReturnYsbd()
    if self.view then
        WPoolMgr.ReturnYsbd(self.view) 
        self.view = nil
    end
end

--释放城市
function WYsbdModel:Free()
    if self.view then
        WPoolMgr.ReturnYsbd(self.view) 
        self.view = nil
    end
end

function WYsbdModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:TouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        if not WArmyMgr.IsArmyInCity(self.data.areaId) then
            MessageInfo.ShowMsgError(Utils.GetString("world_bfms_10")) 
        end
    end
end

