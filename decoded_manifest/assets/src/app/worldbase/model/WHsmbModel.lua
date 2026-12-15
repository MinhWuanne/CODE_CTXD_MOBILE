WHsmbModel = class("WHsmbModel")--(护送军车目标倒计时，可以放入到城池事件上)

function WHsmbModel:ctor(data)
    self.areaId        = data.targetAreaId
    self.leftMilsec    = data.refreshTime 
    self.pos           = WRoadMgr.GetCityPos(data.targetAreaId)

    self.view          = nil 
    self.init          = true 
    self.delta         = 0   
end

function WHsmbModel:Update(delta)
    if self.init == true then
        self.delta = self.delta + delta
        if self.delta >= 1 then
            self.leftMilsec = self.leftMilsec - (self.delta*1000)
            if self.leftMilsec > 0 then
                if self.view  and self.tp ~= WTag.TOKEN_JXL then
                    self.view:UdpateTime(Utils.Time2MS(self.leftMilsec/1000))
                end
                self.delta = 0
            else
                self.init = false
            end
        end
    end
end

function WHsmbModel:BorrowHsmb()
    if self.view == nil then
        self.view = WPoolMgr.BorrowHsmb()
        self.view:UpdatePos(self.pos)
    end
end

function WHsmbModel:ReturnHsmb()
    if self.view then
        WPoolMgr.ReturnHsmb(self.view) 
        self.view = nil
    end
end





