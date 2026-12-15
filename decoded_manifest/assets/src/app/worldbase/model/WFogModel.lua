--迷雾UI
WFogModel = class("WFogModel")

WFogData = class("WFogData")
function WFogData:ctor(pos)
    self.pos  = pos
    self.rect = cc.rect(pos.x,pos.y,387*2,362*2)
end

function WFogModel:ctor(pos)
    self.data = WFogData.new(pos)
    self.view = nil
end

function WFogModel:UpdatePos()
    self.inscreen = WViewMgr.IsRectInScreen(self.data.rect)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowFog()
            self.view:UpdatePos(self.data)
        end
    else
        if self.view then
            WPoolMgr.ReturnFog(self.view) 
            self.view = nil
        end
    end
end

function WFogModel:Free()
    if self.view then
        WPoolMgr.ReturnFog(self.view) 
        self.view = nil
    end
end
