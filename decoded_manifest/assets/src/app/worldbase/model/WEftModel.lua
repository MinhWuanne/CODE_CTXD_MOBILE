--世界特效
WEftModel = class("WEftModel")

WEftModel.BIRD = 1
WEftModel.AIR  = 2
WEftModel.BOAT = 3

function WEftModel:ctor(tp,data)
    self.tp = tp
    self.fm = data.fm 
    self.to = data.to 
    self.tm = data.time

    self.rect1 = {x = self.fm.x - 30, y = self.fm.y - 30, width = 60, height = 60}
    self.rect2 = {x = self.fm.x - 30, y = self.fm.y - 30, width = 60, height = 60}
    self.rect3 = {x = self.fm.x - 30, y = self.fm.y - 30, width = 60, height = 60}
end

function WEftModel:UpdatePos()
    if self.tp == WEftModel.BIRD then
        self:UpdateBird()
        return
    end 
    if self.tp == WEftModel.AIR then
        self:UpdateAir()
        return
    end 
    if self.tp == WEftModel.BOAT then
        self:UpdateBoat()
        return
    end 
end

function WEftModel:UpdateBoat()
    self.inscreen = WViewMgr.IsRectInScreen(self.rect3)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowBoat()
            self.view:UpdatePos(self.fm)
            self.view:Play(self.to,self.tm)
        end
    else
        if self.view then
            WPoolMgr.ReturnBoat(self.view) 
            self.view = nil
        end
    end
end

function WEftModel:UpdateAir()
    self.inscreen = WViewMgr.IsRectInScreen(self.rect2)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowAir()
            self.view:UpdatePos(self.fm)
            self.view:Play()
        end
    else
        if self.view then
            WPoolMgr.ReturnAir(self.view) 
            self.view = nil
        end
    end
end


function WEftModel:UpdateBird()
    self.inscreen = WViewMgr.IsRectInScreen(self.rect1)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowBird()
            self.view:UpdatePos(self.fm)
            self.view:Play()
        end
    else
        if self.view then
            WPoolMgr.ReturnBird(self.view) 
            self.view = nil
        end
    end
end

function WEftModel:Free()
    if self.view then
        if self.tp == WEftModel.BIRD then
            WPoolMgr.ReturnBird(self.view)
        end 
        if self.tp == WEftModel.AIR then
            WPoolMgr.ReturnAir(self.view)
        end 
        if self.tp == WEftModel.BOAT then
            WPoolMgr.ReturnBoat(self.view)
        end 
        self.view = nil
    end
end




