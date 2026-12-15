-- 蛮族提示模型
WMzTipModel = class("WMzTipModel")
WMzTipData = class("WMzTipData")

function WMzTipData:ctor(data)
    self.cityid = data.areaId 
    self.cdtime = data.unLockMsCd
    self.pos    = cc.pAdd(WRoadMgr.GetCityPos(self.cityid),cc.p(-35,40))
    self.rect   = {x = self.pos.x - 50, y = self.pos.y - 50, width = 100, height = 100}
end

function WMzTipModel:ctor(data)
    self.data = WMzTipData.new(data)
    self.view   = nil 
    self.delta  = 0  
    self.init   = true      
end

function WMzTipModel:Update(delta)
    if self.init and self.data.cdtime > 0 then
        if self.delta < 1 then
            self.delta = self.delta + delta
        else
            self.data.cdtime = self.data.cdtime - (self.delta*1000)
            self.delta = 0
        end
    end
    if self.view then
        self.view:UpdateData(self.data)
    end
end

function WMzTipModel:IsInRange(pos)
    return cc.rectContainsPoint(self.data.rect,pos)   
end

function WMzTipModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:TouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        if self.data.cdtime > 0 then
            PageMgr.OpenView("src.app.common.view.UIDialogBox",Common.Pack("message_box_title",Common.DialogBox_Str2("world_task_mzrq_djts"),nil,nil,nil,nil,nil,false))
        else
            PageMgr.OpenView("src.app.common.view.UIDialogBox",Common.Pack("message_box_title",Common.DialogBox_Str2("world_task_mzrq_gjnjl2"),nil,nil,nil,nil,nil,false))
        end
    end
end

function WMzTipModel:BorrowMzTip()
    if self.view == nil then
        self.view = WPoolMgr.BorrowMzTip()
        self.view:UpdatePos(self.data)
    end
end

function WMzTipModel:ReturnMzTip()
    if self.view then
        WPoolMgr.ReturnMzTip(self.view) 
        self.view = nil
    end
end

--释放城市
function WMzTipModel:Free()
    self:ReturnMzTip()
    self.init = false
end

