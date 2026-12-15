--世界宝箱
WBoxModel = class("WBoxModel")

WBoxData = class("WBoxData")
function WBoxData:ctor(data)
    self.roadId = data.roadId
    self.pic    = data.pic
    self.pos    = WRoadMgr.GetRoadMP(self.roadId)     
    self.rect   = {x = self.pos.x - 30, y = self.pos.y - 30, width = 60, height = 60}
end

function WBoxModel:ctor(data)
    self.data   = WBoxData.new(data)
    self.view   = nil 
    self.init   = true      
end

function WBoxModel:IsInBox(pos)
    return cc.rectContainsPoint(self.data.rect,pos)
end

function WBoxModel:AddEventLua(touchType,touchpos)
    if self.view then
        self.view:OnTouchAction(touchType)
    end
    if touchType == TouchType.Touch_Release then
        self:PreviewRwds()
    end
end

function WBoxModel:UpdatePos()
    self.inscreen = WViewMgr.IsRectInScreen(self.data.rect)
    if self.inscreen then
        if not self.view then
            self.view = WPoolMgr.BorrowBox()
            self.view:SetData(self.data)
        end
    else
        if self.view then
            WPoolMgr.ReturnBox(self.view) 
            self.view = nil
        end
    end
end

function WBoxModel:Free()
    if self.view then
        WPoolMgr.ReturnBox(self.view) 
        self.view = nil
    end
    self:CloseBoxPre()
    self.init = false
end

function WBoxModel:SetRewards(reward)
    self.rwd = reward[1]
end

function WBoxModel:OpenBox()
    self:CloseBoxPre()
    self:Free()
    Utils.ShowSimpleRewards({self.rwd})
end

function WBoxModel:GetLocalPos()
    return self.data.pos
end


function WBoxModel:PreviewRwds()
    if self.rwd then
        --
    else
        Network.Send_A("world@boxRewardPreview",{roadId = self.data.roadId}, function (eventData)
            local recvData = Network.RecvEvt(eventData)
            if UserDefine.MsgRecvOK == recvData.state then
                self:ShowBoxPre(recvData.data.rewards[1])
            end
        end)
    end
end

--关闭预览
function WBoxModel:CloseBoxPre()
    if self.preview then
        self.preview:Hide()
        self.preview:UnActive()
        self.preview = nil
    end
end

--显示预览
function WBoxModel:ShowBoxPre(rwd)
    self:CloseBoxPre()
    self.preview = wolf.UnitUIMgr:CreateUITemplate("world_box_pre")
    self.preview:NotReleaseByParent()
    self.preview:Hide()
    self.preview:SetLocalPos(cc.pAdd(self.data.pos,cc.p(-100,60)))
    self.preview:SetRenderLayer(1)
    self.preview:SetCreateRenderLayer(true)
    WViewMgr.EtNd:AddChild(self.preview)

    local uiitem = wolf.UnitUIMgr:GetUINode(self.preview, "common_item_90")
    UIicon.SetItem(uiitem, UIicon.WorldBoxPre(rwd))
    self.preview:PlayShow()
end


