WFogAtkView = class("WFogAtkView")
function WFogAtkView:ctor() 
    self.view   = wolf.UnitUIMgr:CreateUITemplate("fog_fight", true)
    self.view:NotReleaseByParent()

    self.lbname = wolf.UnitUIMgr:GetUINode(self.view, "lbname")
    self.btnatk = wolf.UnitUIMgr:GetUINode(self.view, "btnatk")
    self.ivgd   = wolf.UnitUIMgr:GetUINode(self.view, "pnfight")
    self.btnbg  = wolf.UnitUIMgr:GetUINode(self.btnatk, "btnbg")

    self.rwd1  = wolf.UnitUIMgr:GetUINode(self.view, "plrwd/reward1")
    self.rwd2  = wolf.UnitUIMgr:GetUINode(self.view, "plrwd/reward2")
    self.rwd3  = wolf.UnitUIMgr:GetUINode(self.view, "plrwd/reward3")

    self.amr   = display.newDragonBones()
    self.amr:SetFileInfo("Data/Art/DragonBones/world/jiandonghua/jiandonghua.xml")
    self.amr:SetResData("jiandonghua/jiandonghua")
    self.amr:SetLocalPos(cc.p(140/2,130/2))
    self.amr:SetRenderLayer(9)
    self.btnatk:AddChild(self.amr)
end

function WFogAtkView:UpdatePos(data)
     self.view:SetLocalPos(cc.pSub(data.atkpos,cc.p(276/2,276/2)))
end

function WFogAtkView:UpdateData(data)
	self.lbname:SetTextStr(data.name)
    UIicon.SetItem(self.rwd1, UIicon.FogRwdData2ItemData(data.rewards[1]))
    UIicon.SetItem(self.rwd2, UIicon.FogRwdData2ItemData(data.rewards[2]))
    UIicon.SetItem(self.rwd3, UIicon.FogRwdData2ItemData(data.rewards[3]))
    self.view:SetUIState(data.canFight)
end

function WFogAtkView:SetUIState(state)
    if state then
        self.amr:Stop()
        self.amr:Play()
        self.amr:Show()
        self.amr:SetLocalPos(cc.p(140/2,130/2))
        self.btnbg:Hide()
        self:FloatAction(self.amr)
    else
        self.amr:RemoveAllAction()
        self.amr:Stop()
        self.amr:Hide()
        self.btnbg:Show()
    end
    self.view:SetUIState(state)  
end

function WFogAtkView:ShowGuide()
    if self.ivgd then
        WRydMgr.ShowTaskRyd(WRydMgr.ID.GUANZHAN,self.ivgd,"world_ryd_fog")
    end
end

function WFogAtkView:CloseGuide()
    WRydMgr.CloseTaskRyd(WRydMgr.ID.GUANZHAN)
end

function WFogAtkView:SetParent()
    self.view:Show()
    self.view:SetRenderLayer(1)
    WViewMgr.FogNd:AddChild(self.view)
end

function WFogAtkView:LeaveParent()
    if self.amr then
        self.amr:RemoveAllAction()
        self.amr:Stop()
    end
    
    if self.view then
        self.view:Hide()
        self.view:LeaveParent()
    end
end

function WFogAtkView:Free()
     if self.amr then
        self.amr:RemoveAllAction()
        self.amr:Stop()
        self.amr:Hide()
    end
    if self.view then
        self.view:ClearChild()
        self.view:UnActive()
        self.view = nil
    end
end

function WFogAtkView:GetAtkBtn()
    if self.btnatk then return self.btnatk end
end

function WFogAtkView:FloatAction(node)
    local a = wolf.DoMoveBy:Create(1.2, cc.p(0,10))
    local b = wolf.DoMoveBy:Create(1.2, cc.p(0,-10))
    node:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(a,b)))
end






