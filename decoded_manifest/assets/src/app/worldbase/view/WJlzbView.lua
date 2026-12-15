WJlzbView = class("WJlzbView")
local path = "Data/Art/Layout/world_token_show.layout"

function WJlzbView:ctor()
    self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_jlzb")
    self.rootview:NotReleaseByParent()
    self.rootview:Hide()

    self.lbname1  = wolf.UnitUIMgr:GetUINode(self.rootview, "lbname1")
    self.lbname2  = wolf.UnitUIMgr:GetUINode(self.rootview, "lbname2")
    self.rootview:Hide()
end

function WJlzbView:SetParent() 
    if WUIMgr.UICT then
        self.rootview:Show()
        self.rootview:SetLocalPos(cc.p(0,0))
        WUIMgr.UICT:AddChild(self.rootview)
    end
end

function WJlzbView:LeaveParent() 
    if self.rootview then
        self.rootview:RemoveAllAction()
        self.rootview:Hide()
        self.rootview:LeaveParent()
    end
end

function WJlzbView:PlayShow(name1,name2,func)
    self.rootview:Show()
    self.rootview:SetLocalAlpha(0)
    self.lbname1:SetTextStr(name1)
    self.lbname2:SetTextStr(name2)
    local action = wolf.DoSequence:Create(wolf.DoFadeIn:Create(0.5), wolf.DoDelayTime:Create(1), wolf.DoFadeOut:Create(0.5))
    action:AddEventLua(Evt.Evt_Core_DoAction_Over, func)
    self.rootview:RunAction(action)
end

function WJlzbView:Free()
     if self.rootview then
        self.rootview:RemoveAllAction()
        self.rootview:LeaveParent()
        self.rootview:UnActive()
        self.rootview = nil
    end
end

function WJlzbView:Return() 
    if self.rootview then
        WPoolMgr.ReturnJlzb(self)
    end
end

return WJlzbView