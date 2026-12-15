--红将任务
WHjrwModel = class("WHjrwModel")

WHjrwData = class("WHjrwData")

function WHjrwModel:ctor(data)
    self.heroId        = data.heroId                  --英雄ID 
    self.areaId        = data.areaId                  --城池
    self.refreshTime   = data.refreshTime             --倒计时
    self.heroPic       = data.heroPic                 --英雄图片
    self.dialogue      = data.dialogue                --对话
    self.type          = data.type
    self.pos           = WRoadMgr.GetCityPos(data.areaId)

    self.view          = nil 
    self.delta         = 0  
    self.init          = true    

    self.rect   = {x = self.pos.x - 36, y = self.pos.y + 74, width = 72, height = 72}
end

function WHjrwModel:IsInEvt(pos)
    return cc.rectContainsPoint(self.rect,pos)   
end

function WHjrwModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:TouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        self:OnClick()
    end
end

function WHjrwModel:Update(delta)
    if self.init == true then
        self.delta = self.delta + delta
        if self.delta >= 1 then
            self.refreshTime = self.refreshTime - (self.delta*1000)
            self.delta = 0
        end
        if self.refreshTime >= 0 then
            if self.view then
                self.view:UpdateTime(self.refreshTime)
            end
        else
            self:Free()
        end
    end
end

--释放城市
function WHjrwModel:Free()
    self.init = false
    if self.view then
        WPoolMgr.ReturnHjrw(self.view) 
        self.view = nil
    end
end

function WHjrwModel:BorrowHjrw()
    if self.view == nil then
        self.view = WPoolMgr.BorrowHjrw(WViewMgr.EtNd)
        if self.view ~= nil then
            self.view:UpdateIcon(self.heroPic,self.type == WTag.HERO_GOLD_TASK)
            self.view:UpdatePos(self.pos)
        else
            print("error:BorrowHjrw")
        end
    end
end

function WHjrwModel:ReturnHjrw()
    if self.view then
        WPoolMgr.ReturnHjrw(self.view) 
        self.view = nil
    end
end

function WHjrwModel:OnClick()
    --是否本国属地
    if not WCityMgr.GetIsLocalArea(self.areaId) then
        MessageInfo.ShowMsgError("world_catch_hint22")
        return
    end

     --是否有部队在此
    if not WArmyMgr.IsArmyInCity(self.areaId) then  
        MessageInfo.ShowMsgError("world_event_mybdzz")
        return
    end

    --战斗状态
    if not WCityMgr.GetInPeaceState(self.areaId) then
        MessageInfo.ShowMsgError("world_event_wfwczs")
        return
    end
    
    --部队待命状态
    if WArmyMgr.IsArmyWait(self.areaId) then
        MessageInfo.ShowMsgError("world_event_dmzt")
        return
    end

    Network.Send_B("world@finishRedHeroTask", {heroId = self.heroId,type = self.type},function (recv)
        local rwddata = Network.RecvEvt(recv)
        if UserDefine.MsgRecvOK == rwddata.state then
            StoryMgr.Show(self.dialogue,function()
                local begain = require("src.app.nationTaskUI.view.NationTaskBegin").new()
                begain:Start(nil, nil, "red_generals_task_tip6", function ( ... )
                    begain:Over()
                end)
            end)
        end
    end)
end
