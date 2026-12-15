--世界事件
WEvtModel = class("WEvtModel")

WEvtData = class("WEvtData")
function WEvtData:ctor(data)
	self.id 	   = data.id               --事件唯一ID 
	self.cityid    = data.areaId           --事件城市ID
	self.type      = data.type             --事件类型 1:资源征收 2.蛮族任务奖励 3.悬赏通缉事件 8.护送战车奖励
	self.pic       = data.pic              --资源图片
	self.num       = data.num              --剩余次数
    self.itemtype  = data.itemType         --资源类型
	self.cdtime    = data.leftMillis or 0  --剩余时间-毫秒
    self.arrestId  = data.arrestId or 0    --悬赏令ID         

    --需要时间类型
    self.istime    = data.type == WTag.ZYZS_EVT or 
                     data.type == WTag.XSRW_EVT or 
                     data.type == WTag.SJRW_EVT or 
                     data.type == WTag.SJBS_EVT

	self.pos       = WRoadMgr.GetCityPos(data.areaId)

    if data.type == WTag.BFMS_EVT then
        self.item1    = data.item1
        self.item2    = data.item2
        self.cost1    = data.cost1
        self.cost2    = data.cost2
        self.heroName = data.heroName
        self.loveItem = data.loveItem
        self.heroId   = data.heroId
        self.pic      = HeroConfig.GetHeroDataByID(data.heroId).pic
    end
end

function WEvtModel:ctor(data)
    self.data = WEvtData.new(data)
    self.view   = nil 
    self.delta  = 0  
    self.init   = true      
    self.rect   = {x = self.data.pos.x - 36, y = self.data.pos.y + 74, width = 72, height = 72}
end

function WEvtModel:SetVisible(visible)
    if self.view then
        self.view:SetVisible(visible)
    end
end

function WEvtModel:IsInEvt(pos)
    return cc.rectContainsPoint(self.rect,pos)   
end

function WEvtModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:TouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        self:OnClick()
    end
end

function WEvtModel:Update(delta)
    if self.init == true and self.data.istime == true then
        self.delta = self.delta + delta
        if self.delta >= 1 then
            self.data.cdtime = self.data.cdtime - (self.delta*1000)
            self.delta = 0
        end
        if self.data.cdtime > 0 then
            if self.view then
                self.view:UpdateTime(self.data)
            end
        else
            self:Free()
        end
    end
end

function WEvtModel:BorrowEvt()
    if self.view == nil then
        self.view = WPoolMgr.BorrowEvt(WViewMgr.EtNd)
        self.view:UpdateIcon(self.data)
        self.view:UpdatePos(self.data)
        self.view:UpdateTip(self.data)
    end
end

function WEvtModel:ReturnEvt()
    if self.view then
        WPoolMgr.ReturnEvt(self.view) 
        self.view = nil
    end
end

--释放城市
function WEvtModel:Free()
    self.init = false
    if self.view then
        WPoolMgr.ReturnEvt(self.view) 
        self.view = nil
    end
end

function WEvtModel:LoadRes()
    if self.view then
        print("WEvtModel:LoadIn")
        self.view:LoadRes()
    end
end

function WEvtModel:FreeRes()
    if self.view then
        self.view:FreeRes()
    end
end

function WEvtModel:OnClick()
    --拜访名仕
    if self.data.type == WTag.BFMS_EVT then  
        if not WArmyMgr.IsArmyInCity(self.data.cityid) then
            print("self.data.heroId"..self.data.heroId)
            StoryMgr.Show(12488,nil,true,self.data.heroId)
            return
        end
    end

    --是否本国属地
    if self.data.type ~= WTag.HSZC_EVT and not WCityMgr.GetIsLocalArea(self.data.cityid) then
        MessageInfo.ShowMsgError("world_catch_hint22")
        return
    end

     --是否有部队在此
    if self.data.type ~= WTag.HSZC_EVT and not WArmyMgr.IsArmyInCity(self.data.cityid) then  
        if self.data.type == WTag.XSRW_EVT then
            MessageInfo.ShowMsgError("world_catch_hint14")
        else
            MessageInfo.ShowMsgError("world_event_mybdzz")
        end
        return
    end

    --战斗状态
    if not WCityMgr.GetInPeaceState(self.data.cityid) then
        if self.data.type == WTag.XSRW_EVT then
            MessageInfo.ShowMsgError("world_catch_hint15")
        else
            MessageInfo.ShowMsgError("world_event_wfwczs")
        end
        return
    end

    --部队待命状态
    if WArmyMgr.IsArmyWait(self.data.cityid) then
        MessageInfo.ShowMsgError("world_event_dmzt")
        return
    end

    --1.资源征收
    if self.data.type == WTag.ZYZS_EVT then
        Network.Send_B(WPack("world@getAreaEvent"), {id = self.data.id, areaId = self.data.cityid},function (recv)
            local rwddata = Network.RecvEvt(recv)
            if UserDefine.MsgRecvOK == rwddata.state then
                PageMgr.OpenView("src.app.worldbase.view.WEvtRwdView", Common.Pack({rwddata.data,self.data,function() 
                    WEvtMgr.Remove(self.data.id)
                end}))
            end
        end)
    end

    --2.蛮族奖励 --3.通缉事件 --6.世界任务 --8.护送战车奖励
    if self.data.type == WTag.MZRW_EVT or self.data.type == WTag.XSRW_EVT or self.data.type == WTag.HSZC_EVT or self.data.type == WTag.SJRW_EVT then
        local function ReqEvt()
            Network.Send_B(WPack("world@doAreaEvent"), {id = self.data.id, areaId = self.data.cityid, choose = 1},function (recv)
                local rwddata = Network.RecvEvt(recv)
                if UserDefine.MsgRecvOK == rwddata.state then

                    local list = {}
                    for k,rwd in pairs(rwddata.data.data.rewards) do
                        table.insert(list,UIicon.EvtRewardItem(rwd))
                    end
                    PageMgr.OpenView("src.app.common.view.UIDialogPlayRewards", Common.Pack(list, "" ,function ()
                        WEvtMgr.Remove(self.data.id)
                        WMiniMgr.RemoveXsrwMark(self.data.id)
                        if self.data.type == WTag.SJRW_EVT then
                            MainUI.RequestWorldTask()
                        end
                        if self.data.type == WTag.XSRW_EVT then
                            if WFuncMgr.IsXslWillFinsh() == true then
                                WHstsMgr.ShowXSLMsg()
                            end
                        end
                    end))

                end
            end)
        end

        if self.data.type == WTag.XSRW_EVT then
            local item  = WCatchMgr.GetWantedCfg(tostring(self.data.arrestId))
            local wcity = WCityMgr.GetCityById(self.data.cityid)
            local cname = wcity and wcity.data.name or ""
            item.desc   = string.format(Utils.GetString(item.intro),cname)

            StoryMgr.Show(tonumber(item.dialogue),function ()
                PageMgr.OpenView("src.app.worldbase.view.WXSLView", Common.Pack(item,WTag.XSL_OVER,function ()
                    ReqEvt()
                end))
            end)
        else
            ReqEvt()
        end
    end
    --5.拜访名仕    
    if self.data.type == WTag.BFMS_EVT then

        Network.Send_B(WPack("world@getAreaEvent"), {id = self.data.id, areaId = self.data.cityid},function (recv)
            local rwddata = Network.RecvEvt(recv)
            if UserDefine.MsgRecvOK == rwddata.state then
                PageMgr.OpenView("src.app.worldbase.view.WBfmsRwdView", Common.Pack({rwddata.data,self.data,function() 
                    WEvtMgr.Remove(self.data.id)
                end}))
            end
        end)
    end
        
    --10跨服1v1幻影事件
    if self.data.type == WTag.CFT_PHA_EVT then
        Network.Send_B(WPack("world@doAreaEvent"), {id = self.data.id, areaId = self.data.cityid,choose = 1},function (recv)
            local rwddata = Network.RecvEvt(recv)
            if UserDefine.MsgRecvOK == rwddata.state then
                local list = {}
                    for k,rwd in pairs(rwddata.data.data.rewards) do
                        table.insert(list,UIicon.EvtRewardItem(rwd))
                    end
                    PageMgr.OpenView("src.app.common.view.UIDialogPlayRewards", Common.Pack(list, "" ,function ()
                        WEvtMgr.Remove(self.data.id)
                        -- WMiniMgr.RemoveXsrwMark(self.data.id)
                    end))
            end
        end)
    end

end
