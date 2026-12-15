--攻陷城池或者守卫城池
WRegardView = class("WRegardView")

function WRegardView:ctor()
    self.rtview    = wolf.UnitUIMgr:CreateUITemplate("world_city_guard",true)
    self.rtview:NotReleaseByParent()
    
    self.pneffect  = wolf.UnitUIMgr:GetUINode(self.rtview, "pneft")
    self.lbname    = wolf.UnitUIMgr:GetUINode(self.rtview, "lbname")
    self.lbtitle   = wolf.UnitUIMgr:GetUINode(self.rtview, "lbtitle")
    self.ivicon    = wolf.UnitUIMgr:GetUINode(self.rtview, "icon_clip/iv_icon")
    
    self.dbeffect1  = display.newDragonBones()
    self.dbeffect1:NotReleaseByParent()
    self.dbeffect1:SetFileInfo("Data/Art/DragonBones/world/zhandoujieshu/zhandoujieshu.xml")
    self.dbeffect1:SetResData("export/di/shandian")
    self.pneffect:AddChild(self.dbeffect1)

    self.dbeffect2  = display.newDragonBones()
    self.dbeffect2:NotReleaseByParent()
    self.dbeffect2:SetFileInfo("Data/Art/DragonBones/world/zhandoujieshu/zhandoujieshu.xml")
    self.dbeffect2:SetResData("export/di/di")
    self.pneffect:AddChild(self.dbeffect2)
end

-- data:
-- "playerId":0,
-- "playerName":"xx",
-- "mainGeneralName":"",
-- "mainGeneralPic":"",
-- "occupied":true //是否被攻陷 true 城池攻陷 false 防守成功
function WRegardView:Play(data,cb)
    UIicon.SetIcon(self.ivicon,102,data.mainGeneralPic)
    self.lbname:SetTextStr(Utils.GetString(Utils.GetNationName(data.forceId)).."."..data.playerName)
    local title = data.occupied and "world_info_gongxiandicheng" or "world_info_shouweidicheng"
    self.lbtitle:SetTextStr(Utils.GetString(title))
    -- self.rtview:SetLocalPos(pos)

    self.dbeffect2:Play()
    self.dbeffect1:Play()

    self.rtview:Hide()
    self.rtview:PlayShow()

    self.rtview:AddEventLua(Evt.Evt_Core_UI_Show_Over, function()
        WPoolMgr.ReturnRgd(self)
        if cb then cb() end
    end)
end

function WRegardView:SetParent(parent)
    if parent then
        self.rtview:Show()
        parent:AddChild(self.rtview)
        self.dbeffect1:Show()
        self.dbeffect1:SetLocalPos(cc.p(47,86))
        self.rtview:AddChild(self.dbeffect1)
        self.dbeffect2:Show()
        self.dbeffect2:SetLocalPos(cc.p(47,86))
        self.rtview:AddChild(self.dbeffect2)
    end
end

function WRegardView:LeaveParent()
    if self.rtview then
        self.rtview:RemoveAllAction()
        self.rtview:Hide()
        self.rtview:LeaveParent()
    end

     if self.dbeffect1 then
        self.dbeffect1:Stop()
        self.dbeffect1:Hide()
        self.dbeffect1:LeaveParent()
    end

     if self.dbeffect2 then
        self.dbeffect2:Stop()
        self.dbeffect2:Hide()
        self.dbeffect2:LeaveParent()
    end
end


function WRegardView:Free()
    if self.dbeffect1 then
        self.dbeffect1:Stop()
        self.dbeffect1:Hide()
        self.dbeffect1:LeaveParent()
        self.dbeffect1:UnActive()
        self.dbeffect1 = nil
    end

    if self.dbeffect2 then
        self.dbeffect2:Stop()
        self.dbeffect2:Hide()
        self.dbeffect2:LeaveParent()
        self.dbeffect2:UnActive()
        self.dbeffect2 = nil
    end

    if self.rtview then
        self.rtview:RemoveAllAction()
        self.rtview:Hide()
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end
