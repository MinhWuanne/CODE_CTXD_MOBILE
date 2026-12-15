local ChariotDevelopInfoView = class("ChariotDevelopInfoView")

function ChariotDevelopInfoView:ctor( ui )
    self.ui = ui
    self.panel_info = wolf.UnitUIMgr:GetUINode(self.ui, "panel_info")
    self.panel_skill = wolf.UnitUIMgr:GetUINode(self.ui, "panel_skill")
    self.panel_none_skill = wolf.UnitUIMgr:GetUINode(self.ui, "panel_none_skill")
    self.panel_none_skill:Hide()
end

function ChariotDevelopInfoView:Destory( )

end

function ChariotDevelopInfoView:Start( viewDatas )


    -- local intros = string.split(intro,"#")
    -- local tips = Utils.GenerateHtmlStr({intros[1].."：", "new_common2_24", 24},
    --                                     {intros[2], "new_ts2", 24}
    --                                 )
    -- local solo_skill = self:GeneralSoloSkill()
    -- self.page:AddPage(solo_skill)

    -- local item = self:GetTipsItem("equip_base_attr",tips)
    -- self.page:AddPage(item)

    -- local item = self:GetAttItem("chariot_develop_info_attr_title",attr)
    -- self.page:AddPage(item)

    -- local intro = viewDatas.starAttr.intro
    -- intro = wolf.TranslateMgr:GetInstance():GetText(intro)
    -- local intros = string.split(intro,"#")
    -- local tips = Utils.GenerateHtmlStr({intros[1].."：", "new_common2_24", 24},
    --                                     {intros[2], "new_ts2", 24}
    --                                 )
    -- local item = self:GetTipsItem("chariot_develop_info_next_attr_title",tips)
    -- self.page:AddPage(item)
    self:UpdateAttrs(viewDatas)
    self:UpdateSkill(viewDatas)
    self:TransformMaxDef(viewDatas)
end

function ChariotDevelopInfoView:Over(  )

end

function ChariotDevelopInfoView:UpdateAttrs( datas )

    local data = ChariotDevelopMgr.view.cur_chariot_info

    local panel_att = wolf.UnitUIMgr:GetUINode(self.ui, "panel_att")
    local panel_val_base_bf = wolf.UnitUIMgr:GetUINode(panel_att, "panel_val_base_bf")
    local lbl_att = wolf.UnitUIMgr:GetUINode(panel_val_base_bf, "lbl_att")
    lbl_att:SetTextStr(datas.attAptitude)
    lbl_att:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.attColor))
    local lbl_def = wolf.UnitUIMgr:GetUINode(panel_val_base_bf, "lbl_def")
    lbl_def:SetTextStr(datas.defAptitude)
    lbl_def:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.defColor))
    local lbl_hp = wolf.UnitUIMgr:GetUINode(panel_val_base_bf, "lbl_hp")
    lbl_hp:SetTextStr(datas.hpAptitude)
    lbl_hp:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.hpColor))

    local atts = datas.attribute
    local attrs = {cur = {att = "0",def = "0",maxHp = "0"}}
    local infos = string.split(atts,";") or {}

    for i=1,#infos do
        if infos[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(infos[i])
        attrs.cur[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    atts = attrs.cur

    local panel_attr_name = wolf.UnitUIMgr:GetUINode(panel_att, "panel_ext_name")
    local panel_attr_num = wolf.UnitUIMgr:GetUINode(panel_att, "panel_val_ext_bf")

    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["maxHp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "panel_"..v.."/lbl_attr"):SetTextStr("san_slg_attribute_"..v)
    end

    -- local panel_star = wolf.UnitUIMgr:GetUINode(panel_attr_num, "panel_star")
    local label_att = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_att")
    local label_hp = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_hp")
    local label_def = wolf.UnitUIMgr:GetUINode(panel_attr_num, "lbl_def")
    
    -- Utils.ShowStar(panel_star, self.heroDef.star, false)
    label_att:SetTextStr(atts.att)
    label_hp:SetTextStr(atts.maxHp)
    -- label_aptitude:SetTextStr(Utils.GetAptitudeString(self.heroDef.aptitude))
    label_def:SetTextStr(atts.def)
    self.atts = atts
    local btn_help = wolf.UnitUIMgr:GetUINode(panel_att, "btn_help")
    if btn_help then
        local hp = btn_help:GetLocalPos()
        if hp and hp.x < 218 then
            btn_help:SetLocalPos(cc.p(218, hp.y))
        end
    end
    btn_help:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        self:ShowTip()
    end)

end

function ChariotDevelopInfoView:UpdateSkill( info )

    if not info.skillInfo then
        self.panel_skill:Hide()
        self.panel_none_skill:Show()
        return
    end
    self.panel_skill:Show()
    self.panel_none_skill:Hide()
    local skill_data = UIicon.ChariotSkillItemData(info.skillInfo)
    skill_data.sign         = 0
    skill_data.skill_lv     = ChariotDevelopMgr.view.cur_chariot_info.star
    local rich_title = wolf.UnitUIMgr:GetUINode(self.panel_skill, "rich_title")
    local rich_str = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_skill"),skill_data.name,ChariotDevelopMgr.view.cur_chariot_info.star)
    rich_str = Utils.GenerateHtmlStr(
        {"chariot_develop_info_skill_title", "new_touxiang_caozuo", 20},
        {rich_str, "new_" .. Utils.GetColorByAptitude(skill_data.quality), 20}
        )
    rich_title:SetTextStr(rich_str)

    local rich_intro = wolf.UnitUIMgr:GetUINode(self.panel_skill, "rich_intro")
    rich_str = info.skillInfo.intro
    rich_intro:SetTextStr(rich_str)

    local skill_item = wolf.UnitUIMgr:GetUINode(self.panel_skill, "skill_item")
    UIicon.SetItem(skill_item,skill_data)

end

function ChariotDevelopInfoView:GetTipsItem( title,tips )
    local item = wolf.UnitUIMgr:CreateUITemplate("panel_chariot_info_tip", true)
    local size = item:GetSize()
    local img_title = wolf.UnitUIMgr:GetUINode(item, "img_title")
    local lbl_title = wolf.UnitUIMgr:GetUINode(img_title, "lbl_title")
    lbl_title:SetTextStr(title)
    local rich_tip = wolf.UnitUIMgr:GetUINode(item, "rich_tip")
    local text_size = UIHelper.CalcSizeRichText(tips, rich_tip:GetSize().x)
    local row = math.ceil(text_size.x / rich_tip:GetSize().x)
    text_size.y = row * text_size.y
    UIHelper.SetUISize(rich_tip,nil,text_size.y)
    rich_tip:SetTextStr(tips)

    if text_size.y > size.y then
        local interval = 16
        size.y = text_size.y + img_title:GetSize().y + interval
        UIHelper.SetUISize(rich_tip,nil,size.y)
        img_title:SetLocalPos(cc.p(img_title:SetLocalPos().x,size.y - img_title:GetSize().y))
        rich_tip:SetLocalPos(cc.p(img_title:SetLocalPos().x,size.y - img_title:GetSize().y - interval - text_size.y))
    end
    return item
end

function ChariotDevelopInfoView:GetAttItem( title,atts )
    print("ChariotDevelopInfoView:GetAttItem")
    local datas = {cur = {att = "0",def = "0",maxHp = "0"}}
    local infos = string.split(atts,";") or {}

    for i=1,#infos do
        if infos[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(infos[i])
        print(infos[i])
        datas.cur[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    atts = datas.cur

    local item = wolf.UnitUIMgr:CreateUITemplate("panel_chariot_info_att", true)
    local panel_attr_name = wolf.UnitUIMgr:GetUINode(item, "panel_attr_name")
    local panel_attr_num = wolf.UnitUIMgr:GetUINode(item, "panel_attr_num")
    local title_name = wolf.UnitUIMgr:GetUINode(item, "img_title/lbl_title")
    title_name:SetTextStr(title)

    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["maxHp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_attr_name, "icon_" .. k .. "/img_icon"):SetImageInfo("common_icon_" .. v)
    end

    -- local panel_star = wolf.UnitUIMgr:GetUINode(panel_attr_num, "panel_star")
    local label_lv = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_lv_num")
    local label_att = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_att_num")
    local label_hp = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_hp_num")
    local label_aptitude = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_aptitude_num")
    local label_def = wolf.UnitUIMgr:GetUINode(panel_attr_num, "label_def_num")

    -- Utils.ShowStar(panel_star, self.heroDef.star, false)
    label_att:SetTextStr(atts.att)
    label_hp:SetTextStr(atts.maxHp)
    -- label_aptitude:SetTextStr(Utils.GetAptitudeString(self.heroDef.aptitude))
    label_def:SetTextStr(atts.def)
    return item
end

function ChariotDevelopInfoView:ShowChariotItem( event )
	local item  = event:GetData_object()
    local ui   = item:GetUIControl()
    local index = item:GetIndex() + 1
    
    local soul_def = self.data[index]
    if not soul_def then return end
    soul_def.lv = 1
    local img_yes       = wolf.UnitUIMgr:GetUINode(ui, "btn_select_box/img_select")
    local item_chariot  = wolf.UnitUIMgr:GetUINode(ui, "item_chariot")
    local label_name    = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_name/label")
    local panel_tip     = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_tip")
    local panel_star     = wolf.UnitUIMgr:GetUINode(item_chariot, "panel_star")
    panel_star:Hide()
    local rich          = wolf.UnitUIMgr:GetUINode(panel_tip, "rich")
    local img_seq       = wolf.UnitUIMgr:GetUINode(item_chariot, "img_seq")
    img_seq:Hide()

    if false == table.indexof(self.selects, soul_def.id) then
        img_yes:Hide()
    else
        img_yes:Show()
    end
    
    if soul_def.lv == 0 then
        label_name:SetTextStr(soul_def.name)
    else
        label_name:SetTextStr(soul_def.name .. "+" .. soul_def.lv)
    end
    label_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(soul_def.lv + 1))

    local btn_select_box = wolf.UnitUIMgr:GetUINode(ui, "btn_select_box")
    btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function ( ... )
        self:Selcet(index,img_yes)
    end)
    if not soul_def.opened then
        local text = Utils.GenerateHtmlStr({soul_def.notOpenedReason, "new_ts4", 26})
        rich:SetTextStr(text)
        panel_tip:Show()
        btn_select_box:Hide()
    else
        panel_tip:Hide()
        btn_select_box:Show()
    end
end

function ChariotDevelopInfoView:TransformMaxDef( viewDatas )
    self.max_atts = {att = "0",def = "0",maxHp = "0"}

    local attrs = string.split(viewDatas.maxAdd,";") or {}
    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        self.max_atts[attribute_def.attribute_type] = attribute_def:GetValueString()
    end
end

function ChariotDevelopInfoView:ShowTip( )
    PageMgr.OpenView("src.app.chariotDevelop.view.ChariotInfoAttrView",{self.max_atts,"chariot_develop_all_star_intro"},{self.panel_info})
end

function ChariotDevelopInfoView:ShowChariotDatailView( ... )
    -- body
end
function ChariotDevelopInfoView:ClearDirty( )
    -- body
end
return ChariotDevelopInfoView