local ChariotTipView = class("ChariotTipView",require "src.app.common.view.UIDialogNew")

function ChariotTipView:ctor( type )
    self.tip_type = type
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chariot_top.layout")
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "Layout/root")

    wolf.UnitUIMgr:GetUINode(self.root, "panel_improve"):Hide()
    wolf.UnitUIMgr:GetUINode(self.root, "panel_up_star"):Hide()
    wolf.UnitUIMgr:GetUINode(self.root, "panel_recruit"):Hide()

    self.panel = wolf.UnitUIMgr:GetUINode(self.root, "panel_"..type)
    self.panel:Show()

    self.super.ctor(self, DialogType.huode)
end


function ChariotTipView:Start( viewDatas )
    local titles = { ["recruit"] = "merge_success",["improve"] = "chariot_develop_improve_tip",["up_star"] = "hero_upstar_success"}
    self.super.Start(self, self.root, titles[self.tip_type], false, nil, true)
    self:UpdatePanel(viewDatas)
end

function ChariotTipView:Over(  )
    self.super.Over(self)
end

function ChariotTipView:UpdatePanel( viewDatas )
    if self.tip_type == "recruit" then
        self:UpdateRecruitPanel(viewDatas)
    elseif self.tip_type == "improve" then
        self:UpdateImprovePanel(viewDatas)
    elseif self.tip_type == "up_star" then
        self:UpdateUpStarPanel(viewDatas)
    end
end

function ChariotTipView:UpdateRecruitPanel( viewDatas )
    local data = viewDatas
    local img_chairot = wolf.UnitUIMgr:GetUINode(self.panel, "img_chairot")
    Utils.SetChariotBigModeByName( img_chairot,data.pic )
    img_chairot:Hide()
    local lbl_name = wolf.UnitUIMgr:GetUINode(self.panel, "lbl_name")
    lbl_name:SetTextStr(data.name)
    lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.quality))
    lbl_name:Hide()

    local tips = string.split(viewDatas.basicAttr.intro,"#")
    local tip = Utils.GenerateHtmlStr({tips[1].."：", "new_common2_24", 24},
                                        {tips[2], "new_ts2", 24}
                                    )
    local rich_tip = wolf.UnitUIMgr:GetUINode(self.panel, "rich_tip")
    rich_tip:SetTextStr(tip)
    rich_tip:Hide()
    local function Show( )
        img_chairot:Show()
        lbl_name:Show()
        rich_tip:Show()
    end
    self:PlayShowAction(Show)
end

function ChariotTipView:UpdateImprovePanel( viewDatas )
    local data = viewDatas
    local img_chairot = wolf.UnitUIMgr:GetUINode(self.panel, "img_chairot")
    Utils.SetChariotBigModeByName( img_chairot,data.pic )
    img_chairot:Hide()
    local lbl_name = wolf.UnitUIMgr:GetUINode(self.panel, "lbl_name")
    lbl_name:SetTextStr(data.name .. "+" ..data.lv)
    lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(data.quality))
    lbl_name:Hide()

    local datas = {cur = {att = "0",def = "0",maxHp = "0"}, next = {att = "0",def = "0",maxHp = "0"}}
    local attrs = string.split(viewDatas.next.attribute,";") or {}
    print("UpdateImprovePanel")
    print(viewDatas.next.attribute)
    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        datas.cur[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    local panel_attrs = wolf.UnitUIMgr:GetUINode(self.panel, "panel_attrs")
    local panel_attr = wolf.UnitUIMgr:GetUINode(panel_attrs, "panel_attr1/panel_attr")
    Utils.CreateHeroAttrNode(panel_attr, "att", false)
    local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attrs, "panel_attr1/lbl_val")
    lbl_val:SetTextStr(datas.cur.att)

    panel_attr = wolf.UnitUIMgr:GetUINode(panel_attrs, "panel_attr1/panel_attr_a")
    Utils.CreateHeroAttrNode(panel_attr, "def", false)
    local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attrs, "panel_attr1/lbl_val_a")
    lbl_val:SetTextStr(datas.cur.def)

    panel_attr = wolf.UnitUIMgr:GetUINode(panel_attrs, "panel_attr2/panel_attr")
    Utils.CreateHeroAttrNode(panel_attr, "maxHp", false)
    local lbl_val = wolf.UnitUIMgr:GetUINode(panel_attrs, "panel_attr2/lbl_val")
    lbl_val:SetTextStr(datas.cur.maxHp)

    panel_attrs:Hide()
    local function Show( )
        img_chairot:Show()
        lbl_name:Show()
        panel_attrs:Show()
    end
    self:PlayShowAction(Show)
end
--[[
    +armyId [0]
+lv [0]
+picType [111]
+next+attribute [att,1,18060.0;def,1,5490.0;hp,1,79950.0]
|    +star [3]
|    +intro [攻击]
|    +id [5100]
+attAptitude [86]
+hpAptitude [65]
+star [3]
+pic [liaowangta]
+name [铁提巢车]
+cur+attribute [att,1,18060.0;def,1,5490.0;hp,1,79950.0]
|   +star [2]
|   +intro [夹击]
|   +id [5100]
+chariotVid [2029290]
+defAptitude [61]
+quality [4]
+itemId [5100]
+specialAdd[]
]]
function ChariotTipView:UpdateUpStarPanel( viewDatas )
    print("UpdateUpStarPanel")
    print(viewDatas)
    local data = viewDatas
    local img_chairot = wolf.UnitUIMgr:GetUINode(self.panel, "img_chairot")
    Utils.SetChariotBigModeByName( img_chairot,data.pic )
    img_chairot:Hide()
    local quality = viewDatas.quality
    local star = viewDatas.star
    -- local panel_star = wolf.UnitUIMgr:GetUINode(img_chairot, "panel_star")
    -- local star_node = nil
    -- local count = 10
    -- if SanChariotStarLimit < 10 or quality < 6 then
    --     count = 6
    -- end
    -- for i=1,10 do
    --     star_node = wolf.UnitUIMgr:GetUINode(panel_star, "img_star"..i)
    --     star_node:Show()
    --     if star >= i then
    --         star_node:SetImageInfo("common_xing1")
    --     elseif i > count then
    --         star_node:Hide()
    --     else
    --         star_node:SetImageInfo("common_xing2")
    --     end
    -- end
    --
    local tip = ""

    if data.skillInfo then
    local name = data.skillInfo.name
    -- if data.lv > 0 then
    --     name = name .. "+" .. data.lv
    -- end
    local rich_str1 = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_tip"),name,star - 1)
    local rich_str2 = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_tip"),name,star)
    tip = Utils.GenerateHtmlStr({rich_str1, "new_common" , 34},{"   ", "new_ts2", 34})..
            Common.DialogBox_custom_pic("Data/Art/UI_new/func_common_other.plist", "jiantou_2")..
            Utils.GenerateHtmlStr({"   "..rich_str2, "new_common", 34})
    end

    local rich_tip = wolf.UnitUIMgr:GetUINode(self.panel, "rich_tip")
    rich_tip:SetTextStr(tip)
    rich_tip:Hide()

    local panel_star = wolf.UnitUIMgr:GetUINode(img_chairot, "panel_star")
    local star_node = nil
    local count = 10
    if SanChariotStarLimit < 10 or quality < 6 then
        count = 6
    end
    -- local panel_star = wolf.UnitUIMgr:GetUINode(img_chairot, "panel_star")
    -- local star = data.star
    -- local star_node = nil
    local node_list = {}
    for i=1,10 do
        star_node = wolf.UnitUIMgr:GetUINode(panel_star, "img_star"..i)
        star_node:Show()
        if star >= i then
            star_node:SetImageInfo("common_xing1")
            table.insert(node_list, star_node)
        elseif i > count then
            star_node:Hide()
        else
            star_node:SetImageInfo("common_xing2")
            table.insert(node_list, star_node)
        end
    end
    panel_star:Hide()
    UIHelper.RearrangementPos(panel_star, node_list)

    local label_unlock = wolf.UnitUIMgr:GetUINode(self.panel, "label_unlock")

    local def_str = self:TransformDefString(viewDatas.specialAdd)
    local text = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_develop_upstar_unlock_skill_tip"),data.specialName,def_str)
    label_unlock:SetTextStr(text)
    label_unlock:Hide()

    local panel_cur = wolf.UnitUIMgr:GetUINode(self.panel, "panel_cur")
    panel_cur:Hide()

    local datas = {cur = {att = "0",def = "0",maxHp = "0"}, next = {att = "0",def = "0",maxHp = "0"}}
    local attrs = string.split(data.cur.attribute,";") or {}
    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        datas.cur[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    data.next = data.next or data.cur
    local attrs = string.split(data.next.attribute,";") or {}

    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        datas.next[attribute_def.attribute_type] = attribute_def:GetValueString()
    end

    local panel_name = wolf.UnitUIMgr:GetUINode(panel_cur, "panel_name")
    local attr = {"att", "def", "maxHp"}
    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["hp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/lbl_attr"):SetTextStr("san_slg_attribute_"..v)
    end

    local panel_val = wolf.UnitUIMgr:GetUINode(panel_cur, "panel_val_bf")
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_att"):SetTextStr(datas.cur.att)
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_def"):SetTextStr(datas.cur.def)
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_hp"):SetTextStr(datas.cur.maxHp)

    local panel_arrow = wolf.UnitUIMgr:GetUINode(self.panel, "panel_arrow")
    panel_arrow:Hide()

    local panel_next = wolf.UnitUIMgr:GetUINode(self.panel, "panel_next")
    panel_next:Hide()

    local panel_name = wolf.UnitUIMgr:GetUINode(panel_next, "panel_name")
    local attr = {"att", "def", "maxHp"}
    local _tAttrIcon = {["att"] = "att",
                        ["def"] = "def", ["hp"] = "maxHp"}
    for k, v in pairs(_tAttrIcon) do
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/img_icon"):SetImageInfo("common_icon_" .. v)
        wolf.UnitUIMgr:GetUINode(panel_name, "panel_"..v.."/lbl_attr"):SetTextStr("san_slg_attribute_"..v)
    end

    local panel_val = wolf.UnitUIMgr:GetUINode(panel_next, "panel_val_bf")
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_att"):SetTextStr(datas.next.att)
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_def"):SetTextStr(datas.next.def)
    wolf.UnitUIMgr:GetUINode(panel_val, "lbl_hp"):SetTextStr(datas.next.maxHp)

    -- local img_juexing_last = wolf.UnitUIMgr:GetUINode(self.panel, "img_juexing_last")
    -- img_juexing_last:SetUIState(false)
    -- img_juexing_last:Hide()
    -- local img_juexing_cur = wolf.UnitUIMgr:GetUINode(self.panel, "img_juexing_cur")
    -- img_juexing_cur:Hide()
    -- local img_arrow = wolf.UnitUIMgr:GetUINode(self.panel, "img_arrow")
    -- img_arrow:Hide()
    local function Show( )
        img_chairot:Show()
        rich_tip:Show()
        panel_star:Show()
        panel_cur:Show()
        panel_arrow:Show()
        panel_next:Show()
        label_unlock:Show()
    end
    self:PlayShowAction(Show)
end

function ChariotTipView:PlayShowAction( calBack )
    local img_open = wolf.UnitUIMgr:GetUINode(self.panel, "img_open")
    local img_poly = wolf.UnitUIMgr:GetUINode(self.panel, "img_poly")
    
    local function Shark()
        UIHelper.RunImageDB(img_open,calBack)
        -- self:SharkDialog()
        local img_chairot = wolf.UnitUIMgr:GetUINode(self.panel, "img_chairot")
        img_chairot:Show()
        Common.ScreenShake(0.1, 20)

    end
    Utils.Delay(function ( ... )
        Shark()
    end,1)
    UIHelper.RunImageDB(img_poly)
end

function ChariotTipView:TransformDefString( viewDatas )
    local string = ""
    self.max_atts = {att = "0",def = "0",maxHp = "0"}
    
    --
    local attrs = string.split(viewDatas,";") or {}
    for i=1,#attrs do
        if attrs[i]:len() < 1 then
            break
        end
        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
        attribute_def:SetData(attrs[i])
        self.max_atts[attribute_def.attribute_type] = attribute_def:GetValueString()
        string = string .. wolf.TranslateMgr:GetInstance():GetText("san_slg_attribute_"..attribute_def.attribute_type)
        string = string .. self.max_atts[attribute_def.attribute_type]
    end

    return string
end

function ChariotTipView:PlayUpStarAction(  )
    -- body
end

function ChariotTipView:PlayImproveAction(  )
    -- body
end

return ChariotTipView