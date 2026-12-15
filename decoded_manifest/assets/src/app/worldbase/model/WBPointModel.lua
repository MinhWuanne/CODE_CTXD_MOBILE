--暗道路点模型
WBPointModel = class("WBPointModel")

function WBPointModel:ctor(pos)
    --城市view   
    self.view        = nil    
    --是否入屏
    self.inscreen    = false   
    --世界坐标
    self.pos         = pos 
    --矩形区域
    self.rect        = {x = pos.x - 2 , y = pos.y - 2, width = 4, height = 4}
end

--更新路线(pos:世界坐标)
function WBPointModel:UpdatePos()
    self.inscreen = WViewMgr.IsRectInScreen(self.rect)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowBPoint()
            self.view:UpdatePos(self.pos)
        end
    else
        if self.view then
            WPoolMgr.ReturnBPoint(self.view) 
            self.view = nil
        end
    end
end

function WBPointModel:Free()
    if self.view then
        WPoolMgr.ReturnBPoint(self.view) 
        self.view = nil
    end
end


