local EquipMasterAchive = class("EquipMasterAchive", require "src.app.common.view.UIDialogNew")

function EquipMasterAchive:ctor(ui)
	self.ui = ui
	self.data = nil
	self.pre_attribute = {}
	self.panel_attrs = wolf.UnitUIMgr:GetUINode(self.ui, "panel_attrs")
	self.panel_icons = wolf.UnitUIMgr:GetUINode(self.ui, "panel_icons")

	self.lbl_lv_b	 = wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_b/lbl_lv")
	self.lbl_lv_a	 = wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_a/lbl_lv")
	self.master_lv_b = wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_lv_b")
	self.master_lv_a = wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_lv_a")

    self.super.ctor(self, DialogType.tishi)
end

function EquipMasterAchive:Start(data)
    if data then
    	self.currentLv = data.currentLv or 0
    	self.nextLv = data.nextLv or self.currentLv
    	self.master_type = data.type
    	self.intro = data.intro
    	self.nextIntro = data.nextIntro or ""
    	self._tpreAddInfo = string.split(data.preAddInfo, ";")
    	self._tnewAddInfo = string.split(data.newAddInfo, ";")

    	self:UpdateAttr()
    	self:UpdateAttrAdd()
    end
    DoAction.RunAction(self.ui, DoActionConfig.equipment_strength_achive)
    self:_ShowEquipIconMove()

    self.super.Start(self, self.ui, "equip_master_achived", nil, nil, true)
end

function EquipMasterAchive:Over()
	self.super.Over(self)
end

function EquipMasterAchive:_ShowEquipIconMove()
    local panel_up_dir = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_up_dir")
    panel_up_dir:Hide()
    panel_up_dir:PlayShow()
    local function OnHideOver()
        panel_up_dir:PlayShow()
    end
    local function OnShowOver()
        panel_up_dir:PlayHide()
    end
    panel_up_dir:AddEventLua(Evt.Evt_Core_UI_Show_Over, OnShowOver)
    panel_up_dir:AddEventLua(Evt.Evt_Core_UI_Hide_Over, OnHideOver)
end

function EquipMasterAchive:UpdateAttr()
	self.lbl_lv_b:SetTextStr(self.currentLv)
	self.lbl_lv_a:SetTextStr(self.nextLv)
	local txt_b, txt_a = "", ""
    if self.master_type-1 == EquipmentMgr.MASTER_TYPE.EquipStrength then
        txt_b = string.format(Utils.GetString("equip_strength_master_lv"), self.currentLv)
        txt_a = string.format(Utils.GetString("equip_strength_master_lv"), self.nextLv)
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_a"):SetImageInfo("btn_erji_qianghuadashi")
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_b"):SetImageInfo("btn_erji_qianghuadashi")
    elseif self.master_type-1 == EquipmentMgr.MASTER_TYPE.EquipAwake then
        txt_b = string.format(Utils.GetString("equip_awake_master_lv"), self.currentLv)
        txt_a = string.format(Utils.GetString("equip_awake_master_lv"), self.nextLv)
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_a"):SetImageInfo("btn_erji_juexingdashi")
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_b"):SetImageInfo("btn_erji_juexingdashi")
    elseif self.master_type-1 == EquipmentMgr.MASTER_TYPE.TreasureStrength then
        txt_b = string.format(Utils.GetString("treasure_strength_master_lv"), self.currentLv)
        txt_a = string.format(Utils.GetString("treasure_strength_master_lv"), self.nextLv)
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_a"):SetImageInfo("btn_erji_qianghuadashi")
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_b"):SetImageInfo("btn_erji_qianghuadashi")
    elseif self.master_type-1 == EquipmentMgr.MASTER_TYPE.TreasureAwake then
        txt_b = string.format(Utils.GetString("treasure_awake_master_lv"), self.currentLv)
        txt_a = string.format(Utils.GetString("treasure_awake_master_lv"), self.nextLv)
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_a"):SetImageInfo("btn_erji_juexingdashi")
        wolf.UnitUIMgr:GetUINode(self.panel_icons, "img_icon_b"):SetImageInfo("btn_erji_juexingdashi")
    end
    self.master_lv_b:SetTextStr(txt_b)
    self.master_lv_a:SetTextStr(txt_a)
    wolf.UnitUIMgr:GetUINode(self.panel_icons, "lbl_condition"):SetTextStr(self.nextIntro)
end

function EquipMasterAchive:UpdateAttrAdd()
    self:_SetVisibleByIdx(1, true)
	local index = 1
	local panel_attr_name = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr_name")
	local panel_val_b	  = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val_b")
	local panel_val_a	  = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val_a")
	local panel_val_add	  = wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val_add")
	if "" == self._tpreAddInfo[1] then
        for i, attribute_info in ipairs(self._tnewAddInfo) do
            if attribute_info and '' ~= attribute_info then
                local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
                attribute_def:SetData(attribute_info)

                local img_icon  	= wolf.UnitUIMgr:GetUINode(panel_attr_name, "img_icon_" .. i)
                local lbl_name  	= wolf.UnitUIMgr:GetUINode(panel_attr_name, "lbl_txt_" .. i)
                local lbl_val_b 	= wolf.UnitUIMgr:GetUINode(panel_val_b, "lbl_val_b_" .. i)
                local lbl_val_a 	= wolf.UnitUIMgr:GetUINode(panel_val_a, "lbl_val_a_" .. i)
                local lbl_val_add 	= wolf.UnitUIMgr:GetUINode(panel_val_add, "lbl_val_add_" .. i)

                if wolf.Utility:IsDataExist("Data/Art/UI_new/func_common_other.plist", "common_icon_" .. attribute_def.attribute_type) then
                    img_icon:SetImageInfo("common_icon_" .. attribute_def.attribute_type)
                end
                lbl_name:SetTextStr(attribute_def:GetNameString())

                if attribute_def.add_type == 0 then
                    lbl_val_b:SetTextStr("0%")
                else
                    lbl_val_b:SetTextStr("0")
                end
                lbl_val_a:SetTextStr(attribute_def:GetValueString(true))
                lbl_val_add:SetTextStr("+" .. attribute_def:GetValueString(true))

                index = index + 1
            end
        end
    else
        if self._tnewAddInfo[1] == "" then
            self._tnewAddInfo = self._tpreAddInfo
        end

        for i, attribute_info in ipairs(self._tpreAddInfo) do
            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(attribute_info)

            local img_icon  	= wolf.UnitUIMgr:GetUINode(panel_attr_name, "img_icon_" .. i)
            local lbl_name  	= wolf.UnitUIMgr:GetUINode(panel_attr_name, "lbl_txt_" .. i)
            local lbl_val_b 	= wolf.UnitUIMgr:GetUINode(panel_val_b, "lbl_val_b_" .. i)
            local lbl_val_a 	= wolf.UnitUIMgr:GetUINode(panel_val_a, "lbl_val_a_" .. i)
            local lbl_val_add 	= wolf.UnitUIMgr:GetUINode(panel_val_add, "lbl_val_add_" .. i)

            if wolf.Utility:IsDataExist("Data/Art/UI_new/func_common_other.plist", "common_icon_" .. attribute_def.attribute_type) then
                img_icon:SetImageInfo("common_icon_" .. attribute_def.attribute_type)
            end
            lbl_name:SetTextStr(attribute_def:GetNameString())
            lbl_val_b:SetTextStr(attribute_def:GetValueString(true))
            
            local attribute_def_a = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def_a:SetData(self._tnewAddInfo[i])
 
            lbl_val_a:SetTextStr(attribute_def_a:GetValueString(true))
            attribute_def_a.add_value = tonumber(attribute_def_a.add_value) - tonumber(attribute_def.add_value)
	    	lbl_val_add:SetTextStr(attribute_def_a:GetValueString())

            index = index + 1
        end
    end
    self:_SetVisibleByIdx(index, false)
end

function EquipMasterAchive:_SetVisibleByIdx(idx, visible)
    for i = idx, 3 do
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_up_dir/panel_dir_" .. i):SetVisible(visible)
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_dir/img_jiantou_" .. i):SetVisible(visible)
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val_add/lbl_val_add_" .. i):SetVisible(visible)
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val_a/lbl_val_a_" .. i):SetVisible(visible)
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_val_b/lbl_val_b_" .. i):SetVisible(visible)
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr_name/img_icon_" .. i):SetVisible(visible)
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr_name/lbl_txt_" .. i):SetVisible(visible)
        wolf.UnitUIMgr:GetUINode(self.panel_attrs, "panel_attr_name/img_circle_" .. i):SetVisible(visible)
    end
end

return EquipMasterAchive