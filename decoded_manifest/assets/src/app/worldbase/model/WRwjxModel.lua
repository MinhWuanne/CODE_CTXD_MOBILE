--任务教学
WRwjxModel = class("WRwjxModel")

function WRwjxModel:ctor(data,cfg)
    self.data = {}
    self.data.taskId       = data.taskId
    self.data.currVal      = data.requestList[1].currVal 
    self.data.needVal      = data.requestList[1].needVal
    self.data.cfg          = cfg

    self.view              = nil
    self.visible           = false
end

function WRwjxModel:AutoPlay(callback)
    if self.view == nil then
        self.view = WPoolMgr.BorrowRwjx()
    end
    self.view:PlayShow(self.data,function()
        Utils.Delay(function ( ... )
            self:PlayHide(callback)
        end,2)
    end)
end

function WRwjxModel:PlayShow()
    if self.visible == true then return end
    
    if self.view == nil then
        self.view = WPoolMgr.BorrowRwjx()
    end
    if self.view then
        self.view.gobtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
            WRwjxMgr.ShowLight()
            WRwjxMgr.SetVisible(false)
            if GuideMgr.IsCompleteSSDC() == false then
                GuideMgr.CheckShow()
            else
                WRwjxMgr.DoClick()
            end
        end)
        self.view:PlayShow(self.data)
    end
    self.visible = true
    GuideMgr.CheckLocalShow()
end

function WRwjxModel:PlayHide(callback)
    if self.view and self.visible == true then
        self.visible = false
        self.view:PlayHide(function()
            self:Free()
            if callback then callback() end
        end) 
    end
end

function WRwjxModel:UpdateProgress(data)
    self.data.currVal = data.requestList[1].currVal 
    self.data.needVal = data.requestList[1].needVal
    if self.view then
        self.view:UpdateProgress(self.data)
    end
end

function WRwjxModel:GetGoBtn()
    if self.view then
        return self.view.gobtn
    end
    return nil
end

function WRwjxModel:Free()
    if self.view then
        WPoolMgr.ReturnRwjx(self.view)
    end
    self.visible = false
    self.view = nil
end

function WRwjxModel:IsSameId(taskId)
    return tonumber(self.data.taskId) == tonumber(taskId)
end