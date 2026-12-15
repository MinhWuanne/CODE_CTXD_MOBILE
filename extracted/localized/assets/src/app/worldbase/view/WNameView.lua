WNameView = class("WNameView")

function WNameView:ctor() 
    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_map_city", true)
    self.rtview:NotReleaseByParent()

    self.lbname = wolf.UnitUIMgr:GetUINode(self.rtview, "name")
    self.ivicon = wolf.UnitUIMgr:GetUINode(self.rtview, "icon")
    self.ivbg   = wolf.UnitUIMgr:GetUINode(self.rtview, "bg")

    self.size   = cc.p(109,64)
end

function WNameView:SetData(terrain,pos,name,force)
    if self.rtview then
        self.rtview:SetLocalPos(cc.pAdd(pos,cc.p(-self.size.x/2,-self.size.y/2)))
        self.lbname:SetTextStr(name)
        self.lbname:SetTextTemplate("new_"..Utils.GetForceName(force))

        --主城
        if terrain == WTag.TERRAIN_ZC then 
            self.ivicon:SetImageInfo("map_icon_chengchi2")
            self.lbname:SetLocalDeltaPos(cc.p(20,0))
        end
        -- 大城
        if terrain == WTag.TERRAIN_DC then
            self.ivicon:SetImageInfo("map_icon_chengchi3")
        end
        -- 关卡1
        if terrain == WTag.TERRAIN_GQ1 then
            self.ivicon:SetImageInfo("map_icon_chengchi1")
            self.lbname:SetLocalDeltaPos(cc.p(-10,0))
        end
        -- 关卡2
        if terrain == WTag.TERRAIN_GQ2 then
            self.ivicon:SetImageInfo("map_icon_chengchi1")
            self.lbname:SetLocalDeltaPos(cc.p(-10,0))
        end
    end
end

function WNameView:SetNameColor(force)
    if self.lbname then
        self.lbname:SetTextTemplate("new_"..Utils.GetForceName(force))
    end
end

function WNameView:LeaveParent()
    if self.rtview then
        self.lbname:SetLocalPos(cc.p(37,0))
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end
end

function WNameView:SetParent(parent,zorder)
    if self.rtview then
        self.rtview:Show()
        parent:AddChildAt(self.rtview,zorder)
    end
end

function WNameView:Free()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
