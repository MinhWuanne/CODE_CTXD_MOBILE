WRydView = class("WRydView")

function WRydView:ctor() 
    local armfile = "Data/Art/DragonBones/xinshouyindao/xinshouyindao.xml"
    self.amt1 = display.newDragonBones()
    self.amt1:NotReleaseByParent()
    self.amt1:SetFileInfo(armfile)
    self.amt1:SetDragonBones("quanquan/quanquan")
    self.amt1:SetLocalScale(cc.p(0.5,0.5))

    self.amt2 = display.newDragonBones()
    self.amt2:NotReleaseByParent()
    self.amt2:SetFileInfo(armfile)
    self.amt2:SetDragonBones("shou/shou")  
    self.amt2:SetLocalScale(cc.p(0.5,0.5)) 
    self.amt2:NotReleaseByParent()

    self.talk = wolf.UnitUIMgr:CreateUITemplate("world_ryd_talk", true)
    self.talk:NotReleaseByParent()

    self.ltalk = self.talk:GetChildByName("ltalk", true)
    self.rtalk = self.talk:GetChildByName("rtalk", true)
    self.lmsg  = self.ltalk:GetChildByName("lbctn",true)
    self.rmsg  = self.rtalk:GetChildByName("lbctn",true)
end

function WRydView:SetMsg(msg)
    if msg then
        if self.right == true then
            self.rtalk:Show()
            self.rtalk:GetChildByName("lbctn", true):SetTextStr(msg)
        else
            self.ltalk:Show()
            self.ltalk:GetChildByName("lbctn", true):SetTextStr(msg)
        end
    else
        self.ltalk:Hide()
        self.rtalk:Hide()
    end
end


function WRydView:LeaveParent()
    if self.amt1 and self.amt2 then
        self.amt1:Hide()
        self.amt2:Hide()
        
        self.talk:Hide()
        self.ltalk:Hide()
        self.rtalk:Hide()

        self.amt1:Stop()
        self.amt2:Stop()

        self.amt2:LeaveParent()
        self.amt1:LeaveParent()
        self.talk:LeaveParent()
    end
end

function WRydView:SetParent(parent,right)
    self.right = right or false
    if self.amt1 and self.amt2 then
        self.amt1:Show()
        self.amt2:Show()
        self.talk:Show()

        self.amt1:Play()
        self.amt2:Play()

        self.amt1:SetLocalPos(cc.p(34,34))
        self.amt2:SetLocalPos(cc.p(36,36))

        self.ltalk:Hide()
        self.rtalk:Hide()
        if right == true then
            self.rtalk:PlayShow()
            self.rtalk:SetLocalPos(cc.p(80,40))
        else
            self.ltalk:PlayShow()
            self.ltalk:SetLocalPos(cc.p(-290,40))
        end

        self.amt1:SetRenderLayer(10)
        self.amt2:SetRenderLayer(11)
        self.ltalk:SetRenderLayer(12)
        self.rtalk:SetRenderLayer(12)
        self.rmsg:SetRenderLayer(12)
        self.lmsg:SetRenderLayer(12)

        parent:AddChild(self.amt1)
        parent:AddChild(self.amt2)
        parent:AddChild(self.talk)
    end
end

function WRydView:Free()
     if self.amt1 and self.amt2 then
        self:LeaveParent()
        self.amt1:UnActive()
        self.amt1 = nil
        self.amt2:UnActive()
        self.amt2 = nil
        self.talk:UnActive()
        self.talk = nil
    end
end
