local ChariotInfoAttrView = class("ChariotInfoAttrView",require "src.app.common.view.UIDialogNew")

function ChariotInfoAttrView:ctor( root )
    self.root = root

    self.super.ctor(self, DialogType.tishi)
end


function ChariotInfoAttrView:Start( atts ,intro )
    self.super.Start(self, self.root, "chariot_develop_info_tip_title", false, nil, true)
    local panel_attr_name = wolf.UnitUIMgr:GetUINode(self.root, "panel_name")
    local panel_attr_num = wolf.UnitUIMgr:GetUINode(self.root, "panel_val_bf") 

    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["maxHp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
    end
    local label_tip = wolf.UnitUIMgr:GetUINode(self.root, "label_tip")
    label_tip:SetTextStr(intro)

    local label_att = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_att")
    local label_hp = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_hp")
    local label_def = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_def")
    label_att:SetTextStr(atts.att)
    label_hp:SetTextStr(atts.maxHp)
    label_def:SetTextStr(atts.def)
    self.root:Show()
end

function ChariotInfoAttrView:Over(  )
    self.root:Hide()
    self.super.Over(self)
end

return ChariotInfoAttrView