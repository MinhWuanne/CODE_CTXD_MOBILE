WRwjxView = class("WRwjxView")

function WRwjxView:ctor() 
    self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_task_learn",true)
    self.rootview:NotReleaseByParent()
    self.rootview:Hide()
 
    self.gobtn    = wolf.UnitUIMgr:GetUINode(self.rootview, "gobtn")
    self.lbpg     = wolf.UnitUIMgr:GetUINode(self.rootview, "lbpg")
    self.rtname   = wolf.UnitUIMgr:GetUINode(self.rootview, "rtname")
    self.rtdesc   = wolf.UnitUIMgr:GetUINode(self.rootview, "rtdesc")

    self.particle = display.newParticle()
    self.particle:NotReleaseByParent()
    self.particle:SetFileInfo("Data/Art/Particle/gongxun_renwu.particle")
    self.particle:Hide()
end

function WRwjxView:SetParent()
    if self.particle then
        self.particle:Hide()
    end
    if WUIMgr.UIBM1 then
        self.rootview:Hide()
        self.rootview:SetLocalPos(cc.p(-310,0))
        WUIMgr.UIBM1:AddChild(self.rootview)

        if self.particle:HasParent() == false then
            self.particle:SetLocalPos(cc.p(-650,-140))
            WUIMgr.UIBM1:AddChild(self.particle)
        end
    end
end

function WRwjxView:PlayShow(data,callback) 
    self.rtname:SetTextStr(data.cfg.name)
    self.rtdesc:SetTextStr(data.cfg.intro)
    self.lbpg:SetTextStr(data.currVal.."/"..data.needVal)
    self.rootview:Hide()
    self.rootview:PlayShow()
    if callback then
        self.rootview:AddEventLua(Evt.Evt_Core_UI_Show_Over, callback)
    end
end

function WRwjxView:UpdateProgress(data) 
   if self.rootview then
       self.lbpg:SetTextStr(data.currVal.."/"..data.needVal) 
   end
end

function WRwjxView:PlayHide(callback) 
    self.rootview:Show()
    self.rootview:PlayHide()
    self.rootview:AddEventLua(Evt.Evt_Core_UI_Hide_Over, function ()
        callback()

        self.particle:SetParticle("gongxunrewnu")
        self.particle:Show()
    end)
end

function WRwjxView:Free() 
    self:LeaveParent()

    if self.particle then
        self.particle:UnActive()
        self.particle = nil
    end

    if self.rootview then
        self.rootview:UnActive()
        self.rootview = nil
    end
end

function WRwjxView:LeaveParent() 
    if self.particle then
        self.particle:StopSystem()
        self.particle:Hide()
    end
    if self.rootview then
        self.rootview:RemoveAllAction()
        self.rootview:Hide()
        self.rootview:LeaveParent()
    end
end

function WRwjxView:IsVisible() 
    if self.rootview then
        return self.rootview:IsVisible()
    else
        return false
    end
end


function WRwjxView:SetVisible(visible) 
    if self.rootview then
       self.rootview:SetVisible(visible)
    end
end
