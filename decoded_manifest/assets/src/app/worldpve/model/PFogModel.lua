--迷雾UI
PFogModel = class("PFogModel")

PFogData = class("PFogData")
function PFogData:ctor(pos)
    self.pos  = pos
    self.rect = cc.rect(pos.x,pos.y,387*2,362*2)
end

function PFogModel:ctor(pos)
    self.data = PFogData.new(pos)
    self.view = nil
end

function PFogModel:UpdatePos()
    self.inscreen = PViewMgr.IsRectInScreen(self.data.rect)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowFog(PViewMgr.FogNd)
            self.view:UpdatePos(self.data)
        end
    else
        if self.view then
            WPoolMgr.ReturnFog(self.view) 
            self.view = nil
        end
    end
end

function PFogModel:Free()
    if self.view then
        WPoolMgr.ReturnFog(self.view) 
        self.view = nil
    end
end
