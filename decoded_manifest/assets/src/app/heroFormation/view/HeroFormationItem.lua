local HeroFormationItem = class("HeroFormationItem")

function HeroFormationItem:ctor(index)

end

function HeroFormationItem:Start(index, node)
    self.index = index

    self.node = node
    self.node:Show()
    self.move_node = self.node

    self.hero_vid = HeroFormationMgr.HERO_VID_NONE
end

function HeroFormationItem:GetNode()
    return self.node
end

function HeroFormationItem:Dispose()
    self.node:Hide()
    self = nil
end

function HeroFormationItem:SetPressListener(func)
    self.move_node:RemoveEventLua(Evt.Evt_Core_UI_Move_Press)
    if nil ~= func then
        local function Listener(event)
            func(self.index)
        end
        self.move_node:AddEventLua(Evt.Evt_Core_UI_Move_Press, Listener)
    end
end

function HeroFormationItem:SetMoveListener(func)
    self.move_node:RemoveEventLua(Evt.Evt_Core_UI_Move_Move)
    if nil ~= func then
        local function Listener(event)
            func(self.index, event:GetData_pos())
        end
        self.move_node:AddEventLua(Evt.Evt_Core_UI_Move_Move, Listener)
    end
    
end

function HeroFormationItem:SetReleaseListener(func)
    self.move_node:RemoveEventLua(Evt.Evt_Core_UI_Move_Release)
    if nil ~= func then
        local function Listener(event)
            func(self.index)
        end
        self.move_node:AddEventLua(Evt.Evt_Core_UI_Move_Release, Listener)
    end
end

function HeroFormationItem:SetHero(hero_vid)
    if HeroFormationMgr.HERO_VID_NONE == hero_vid or nil == hero_vid then
        self.node:Hide()
        return
    end

    self.node:Show()
    local hero_def = HeroFormationMgr.GetHeroDefByVid(hero_vid)
    if nil == hero_def then
        self.hero_vid = HeroFormationMgr.HERO_VID_NONE
    else
        self.hero_vid = hero_vid
    end

    if nil ~= hero_def then
        UIicon.SetItem(wolf.UnitUIMgr:GetUINode(self.node, "hero"), UIicon.HeroFormationAvatar(hero_def), nil)
        
        local ui_name = wolf.UnitUIMgr:GetUINode(self.node, "name")
        local img_juexing = wolf.UnitUIMgr:GetUINode(self.node, "img_juexing")
        local name = ""
        if hero_def.quality_lv == 1 then
            name = hero_def.name
        else
            name = hero_def.name .. "+" .. hero_def.quality_lv - 1
        end
        ui_name:SetTextStr(name)
        img_juexing:SetVisible(hero_def.isJuexing~=0)
        ui_name:SetTextTemplate("new_" .. Utils.GetQuality(hero_def.quality))
        -- wolf.UnitUIMgr:GetUINode(self.node, "quality_bg"):SetIndex(hero_def.quality - 1)
        wolf.UnitUIMgr:GetUINode(self.node, "quality_bg/img_line"):SetImageInfo("common_buzhen_xian"..hero_def.quality)
        wolf.UnitUIMgr:GetUINode(self.node, "quality_bg/img_bg"):SetImageInfo("common_buzhen_di"..hero_def.quality)

        wolf.UnitUIMgr:GetUINode(self.node, "nation"):SetImageInfo(Utils.GetNationIcon(hero_def.nation))
        wolf.UnitUIMgr:GetUINode(self.node, "type"):SetImageInfo(Utils.GetHeroArms(hero_def.role))
    end
end

return HeroFormationItem