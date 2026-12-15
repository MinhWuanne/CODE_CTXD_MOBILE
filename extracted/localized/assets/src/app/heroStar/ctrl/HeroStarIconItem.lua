local HeroStarIconItem = class("HeroStarIconItem")

function HeroStarIconItem:ctor()
    self.icon = nil
    self.iconType = nil
    self.tag = nil
end

function HeroStarIconItem:Start(iconType)
    if Config.BIG == iconType then
        self.icon = wolf.UnitUIMgr:CreateUITemplate("panel_jxl_master_hero")
        self.icon:NotReleaseByParent()
        self.iconType = Config.BIG
    elseif Config.SMALL == iconType then
        self.icon = wolf.UnitUIMgr:CreateUITemplate("panel_jxl_retinue_hero")
        self.icon:NotReleaseByParent()
        self.iconType = Config.SMALL
    end
end

function HeroStarIconItem:Over()
    self.icon:UnActive()
    self.icon = nil
end

function HeroStarIconItem:SetItem(data, icon_func, btn_func)
    local btn_active = wolf.UnitUIMgr:GetUINode(self.icon, "btn_active")
    local btn        = wolf.UnitUIMgr:GetUINode(self.icon, "btn_active/btn")
    local lbl_name   = wolf.UnitUIMgr:GetUINode(self.icon, "bg_name/name")
    local img_shine  = wolf.UnitUIMgr:GetUINode(self.icon, "img_shine")
    local img_select = wolf.UnitUIMgr:GetUINode(self.icon, "img_select")
    local icon_hero  = wolf.UnitUIMgr:GetUINode(self.icon, "icon_hero")
    --
    lbl_name:SetTextStr(data.name)
    lbl_name:SetTextTemplate("new_"..Utils.GetQuality(data.hasItem.quality))
    if not data.isActivate and data.hasItem.num >= HeroStarMgr.CONST_COST then
        img_shine:SetVisible(true)
    else
        img_shine:SetVisible(false)
    end
    icon_hero:SetUIState(data.isActivate or data.hasItem.num >= HeroStarMgr.CONST_COST)
    --
    self:SetBtnVisible(false, true)
    self:SetSelectVisible(false)
    --
    UIicon.SetItem(icon_hero, UIicon.JiangxingData(data.hasItem), icon_func)
    UIbtn.MakeBtn(btn_active, "hero_upgrade_fate_active", btn_func)
end

----------------------------------------

function HeroStarIconItem:SetBtnVisible(visible, immediately)
    local btn = wolf.UnitUIMgr:GetUINode(self.icon, "btn_active")
    if not immediately then
        if visible then
            btn:PlayShow()
        else
            btn:PlayHide()
        end
    else
        btn:SetVisible(visible)
    end
end

function HeroStarIconItem:SetSelectVisible(visible)
    wolf.UnitUIMgr:GetUINode(self.icon, "img_select"):SetVisible(visible)
end

function HeroStarIconItem:SetParent(parent)
    parent:AddChild(self.icon)
end

function HeroStarIconItem:LeaveParent()
    self.icon:LeaveParent()
end

function HeroStarIconItem:SetPos(pos)
    self.icon:SetLocalPos(pos)
end

function HeroStarIconItem:SetTag(tag)
    self.tag = tag
end

function HeroStarIconItem:GetIcon()
    return self.icon
end

function HeroStarIconItem:GetIconType()
    return self.iconType
end

return HeroStarIconItem