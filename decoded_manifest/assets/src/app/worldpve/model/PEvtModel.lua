--世界事件
PEvtModel = class("PEvtModel")

PEvtData = class("PEvtData")
function PEvtData:ctor(data)
	self.id 	   = data.id               --事件唯一ID 
	self.cityid    = data.areaId           --事件城市ID
	self.type      = data.type             --事件类型 1:资源征收 2.蛮族任务奖励 3.悬赏通缉事件
	self.pic       = data.pic              --资源图片
	self.num       = data.num              --剩余次数
    self.itemtype  = data.itemType         --资源类型

	self.pos       = PRoadMgr.GetCityPos(data.areaId)
end

function PEvtModel:ctor(data)
    self.data = PEvtData.new(data)
    self.view   = nil 
    self.delta  = 0  
    self.init   = true  
    self.rect   = {x = self.data.pos.x - 36, y = self.data.pos.y + 74, width = 72, height = 72}
end

function PEvtModel:IsInEvt(pos)
    return cc.rectContainsPoint(self.rect,pos)   
end

function PEvtModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:TouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        self:OnClick()
    end
end

function PEvtModel:BorrowEvt()
    if self.view == nil then
        self.view = WPoolMgr.BorrowEvt(PViewMgr.EtNd)
        self.view:UpdateIcon(self.data)
        self.view:UpdatePos(self.data)
    end
end

function PEvtModel:ReturnEvt()
    if self.view then
        WPoolMgr.ReturnEvt(self.view) 
        self.view = nil
    end
end

--释放城市
function PEvtModel:Free()
    self.init = false
    if self.view then
        WPoolMgr.ReturnEvt(self.view) 
        self.view = nil
    end
end

function PEvtModel:GetClickNode()
    if self.view then
        return self.view.ivIconBg
    else
        return nil
    end
end

function PEvtModel:LoadRes()
    if self.view then
        self.view:LoadRes()
    end
end

function PEvtModel:FreeRes()
    if self.view then
        self.view:FreeRes()
    end
end

function PEvtModel:OnClick()
	--是否本国属地
    if not PCityMgr.GetIsLocalArea(self.data.cityid) then
        MessageInfo.ShowMsgError("world_catch_hint22")
        return
    end

     --是否有部队在此
    if not PArmyMgr.IsArmyInCity(self.data.cityid) then  
        MessageInfo.ShowMsgError("world_event_mybdzz")
        return
    end

    --战斗状态
    if not PCityMgr.GetInPeaceState(self.data.cityid) then
        MessageInfo.ShowMsgError("world_event_wfwczs")
        return
    end
    
    --部队待命状态
    if PArmyMgr.IsArmyWait(self.data.cityid) then
        MessageInfo.ShowMsgError("world_event_dmzt")
        return
    end

    Network.Send_B("campWorld@doAreaEvent", {id = self.data.id, areaId = self.data.cityid, choose = 1},function (recv)
        local rwddata = Network.RecvEvt(recv)
        if UserDefine.MsgRecvOK == rwddata.state then

            local list = {}
            for k,rwd in pairs(rwddata.data.data.rewards) do
                table.insert(list,UIicon.EvtRewardItem(rwd))
            end
            PageMgr.OpenView("src.app.common.view.UIDialogPlayRewards", Common.Pack(list, "" ,function ()
                PEvtMgr.Remove(self.data.id)
            end))

        end
    end)
end


