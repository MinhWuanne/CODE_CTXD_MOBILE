local EquipSuccessView = class("EquipSuccessView", require "src.app.common.view.UIDialogNew")

function EquipSuccessView:ctor(ui)
    self.ui = ui
    self.open_intro = nil

    self.panel_attrs  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/panel_attrs")
    self.equip_icon   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/equip_icon")
    self.lbl_lv       = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/lbl_lv")
    self.lbl_open     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/lbl_open")
    self.lbl_awake    = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/lbl_awake")
    self.img_fengge   = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/img_fengge")
    self.img_open     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/img_open")
    self.img_poly     = wolf.UnitUIMgr:GetUINode(self.ui, "panel_success/img_poly")
    
    self.ui:Hide()

    self.super.ctor(self, DialogType.huode)
end

function EquipSuccessView:Start(success_type, preData, nextData, open)
    self.success_type = success_type
    self.open_intro = open or ""
    -- 设置不显示tips
    TipsMgr.SetTipsShowStatus(false)
    
    local _tTextTitle = {"upstar_success", "awake_success", "merge_success", "awake_success"}
    self.super.Start(self, self.ui, _tTextTitle[success_type+1], false, nil, true)
    self.equip_icon:Hide()
    self.panel_attrs:Hide()
    self.ui:Hide()
    DoAction.RunAction(self.ui, DoActionConfig.EquipmentSuccess)

    self:UpdateSuccessView(preData, nextData)
    self:SetDownTipsVisible(false)
    self.super.SetActionStep(self, false, function() self:ShowAcion() end)
end

function EquipSuccessView:Over()
    TipsMgr.SetTipsShowStatus(true)
    self.super.Over(self)
end

function EquipSuccessView:UpdateSuccessView(preData, nextData)
    UIicon.SetIcon(self.equip_icon, nextData.type, nextData.pic)
    
    local lv = 0
    self.lbl_open:SetVisible(self.success_type == EquipmentMgr.SUCCESS_TYPE.TreasureUpStar and self.open_intro ~= "")
    self.img_fengge:SetVisible(self.success_type ~= EquipmentMgr.SUCCESS_TYPE.TreasureUpStar or self.open_intro == "")
    self.lbl_awake:SetVisible(self.success_type == EquipmentMgr.SUCCESS_TYPE.TreasureAwake and self.open_intro ~= "")
    if self.success_type == EquipmentMgr.SUCCESS_TYPE.TreasureUpStar then
        lv = nextData.star
        self.lbl_lv:SetTextStr(string.format(Utils.GetString("equip_refine_lv"), nextData.star))
        self.lbl_lv:SetTextTemplate("new_zhanli")
        if self.open_intro ~= "" then
            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(self.open_intro)
            self.lbl_open:SetTextStr(string.format(Utils.GetString("equip_refine_activation"), lv) .. attribute_def:GetNameString() .. attribute_def:GetValueString())
        end
    elseif self.success_type == EquipmentMgr.SUCCESS_TYPE.TreasureAwake then
        lv = nextData.star
        self.lbl_lv:SetTextStr(string.format(Utils.GetString("equip_refine_lv"), nextData.star))
        self.lbl_lv:SetTextTemplate("new_zhanli")
        if self.open_intro ~= "" then
            self.lbl_awake:SetTextStr(string.format(Utils.GetString("treasure_casting_info_6"), Utils.GetString(self.open_intro)))
        end
    else
        lv = nextData.jlLv
        self.lbl_lv:SetTextStr(nextData.name)
        self.lbl_lv:SetTextTemplate("new_" .. Utils.GetQuality(nextData.quality))
    end
    -- self.lbl_lv:SetTextStr(string.format(Utils.GetString("equip_refine_lv"), lv))
    local i = 1
    if preData.attr.att then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local b_attr_a = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr_a")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "att", false)
        Utils.CreateHeroAttrNode(b_attr_a, "att", false)
        lbl_val:SetTextStr(math.floor(preData.attr.att))
        lbl_val_a:SetTextStr(math.floor(nextData.attr.att))
        i = i + 1
    end
    if preData.attr.def then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local b_attr_a = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr_a")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "def", true)
        Utils.CreateHeroAttrNode(b_attr_a, "def", false)
        lbl_val:SetTextStr(math.floor(preData.attr.def))
        lbl_val_a:SetTextStr(math.floor(nextData.attr.def))
        i = i + 1
    end
    if preData.attr.maxHp then
        local panel_attr = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr" .. i)
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr")
        local b_attr_a = wolf.UnitUIMgr:GetUINode(panel_attr, "panel_attr_a")
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val")
        local lbl_val_a = wolf.UnitUIMgr:GetUINode(panel_attr, "lbl_val_a")
        Utils.CreateHeroAttrNode(b_attr, "maxHp", true)
        Utils.CreateHeroAttrNode(b_attr_a, "maxHp", false)
        lbl_val:SetTextStr(math.floor(preData.attr.maxHp))
        lbl_val_a:SetTextStr(math.floor(nextData.attr.maxHp))
        i = i + 1
    end
    wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr2"):SetVisible(i >= 3)
end

function EquipSuccessView:ShowAcion()
    self.panel_attrs:Show()
    UIHelper.RunImageDB(self.img_poly)
    local function Shark()
        UIHelper.RunImageDB(self.img_open)
        -- self:SharkDialog()
        Common.ScreenShake(0.1, 20)
    end
    local function ShowAttr()
        local function Close()
            self.super.DoAfterAction(self)
            self:SetDownTipsVisible(true)
        end
        if self.success_type ~= EquipmentMgr.SUCCESS_TYPE.TreasureUpStar then
            DoAction.RunAction(self.ui, DoActionConfig.EquipmentSuccessAttr, {}, {Close})
        else
            Close()
        end
    end
    -- DoAction.RunAction(self.ui, DoActionConfig.EquipmentSuccess)
    DoAction.RunAction(self.ui, DoActionConfig.EquipmentSuccessIcon, {}, {Shark})
    DoAction.RunAction(self.lbl_lv, DoActionConfig.EquipmentSuccessLv)
    if self.success_type == EquipmentMgr.SUCCESS_TYPE.TreasureUpStar and self.open_intro ~= "" then
        DoAction.RunAction(self.lbl_open, DoActionConfig.EquipmentSuccessOpen, {}, {ShowAttr})
    elseif self.success_type == EquipmentMgr.SUCCESS_TYPE.TreasureAwake and self.open_intro ~= "" then
        DoAction.RunAction(self.lbl_awake, DoActionConfig.EquipmentSuccessOpen, {}, {ShowAttr})
    else
        DoAction.RunAction(self.img_fengge, DoActionConfig.EquipmentSuccessFg, {}, {ShowAttr})
    end
end

return EquipSuccessView