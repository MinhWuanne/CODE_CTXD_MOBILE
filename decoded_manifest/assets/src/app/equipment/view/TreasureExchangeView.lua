local TreasureExchangeView = class("TreasureExchangeView", require "src.app.common.view.UIDialogNew")

function TreasureExchangeView:ctor()
    self.treasure_list = {}
    self.select_list = {}

    self.layout      = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/treasure_select.layout", false)

    self.ui          = wolf.UnitUIMgr:GetUINode(self.layout, "treasure_add/Panel")
    self.box_equip   = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_main/Box_equip")
    self.btn_left    = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_main/left")
    self.btn_right   = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_main/right")

    self.ui:Hide()

    self.super.ctor(self, DialogType.tishi)
    
    self.box_equip:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetItems(event) end)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_equip, 391)
end

function TreasureExchangeView:Start(hero_vid, equip_pos, list, callback)
    self.hero_vid = hero_vid
    self.equip_pos = equip_pos
    self.callback = callback
    
    self.super.Start(self, self.ui, "equip_select_treasure_add")
    self.super.SetBtn(self, "bag_item_equip", function() self:ConfirmSelect() end)

    if not list or #list == 0 then
    else
        self.treasure_list = list      
    end        
    self:UpdateUI()
    self.ui:Show()  
end

function TreasureExchangeView:Over()
    self.super.Over(self)
end

function TreasureExchangeView:OnHideOver()
    self.super.OnHideOver(self)
    if self.layout then
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
        self.layout = nil
    end
end

function TreasureExchangeView:UpdateUI()
    self.box_equip:SetItemNum(#(self.treasure_list))
end

function TreasureExchangeView:SetItems(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local data = self.treasure_list[index]
    if not data then return end
    local btn           = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local rich_lv       = wolf.UnitUIMgr:GetUINode(btn, "rich_lv")
    local lbl_name      = wolf.UnitUIMgr:GetUINode(btn, "lbl_name")
    local img_qual_bg   = wolf.UnitUIMgr:GetUINode(btn, "img_qual_bg")
    local img_gou       = wolf.UnitUIMgr:GetUINode(btn, "img_gou")
    local icon          = wolf.UnitUIMgr:GetUINode(btn, "common_item_90")   -- 宝物icon
    local panel_base    = wolf.UnitUIMgr:GetUINode(btn, "panel_base")       -- 基础属性
    local panel_random  = wolf.UnitUIMgr:GetUINode(btn, "panel_random")     -- 随机属性
    local panel_trigger = wolf.UnitUIMgr:GetUINode(btn, "panel_trigger")    -- 触发技能

    local t_attr1       = wolf.UnitUIMgr:GetUINode(panel_trigger, "rich_attr1")
    local t_attr2       = wolf.UnitUIMgr:GetUINode(panel_trigger, "rich_attr2")

    -- base
    local i = 1
    if data.current.attr.att then
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_base, "attr" .. i)
        local img_icon = wolf.UnitUIMgr:GetUINode(b_attr, "img_icon")
        local rich_attr = wolf.UnitUIMgr:GetUINode(b_attr, "rich_attr")
        img_icon:SetImageInfo("common_icon_att")
        local attr_name = Utils.GetString("san_slg_attribute_att")..": "
        local attr_val = data.current.attr.att
        local html_str = Utils.GenerateHtmlStr({attr_name, "new_common2", 20}, {attr_val, "new_ts2", 20})
        rich_attr:SetTextStr(html_str)
        i = i + 1
    end
    if data.current.attr.def then
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_base, "attr" .. i)
        local img_icon = wolf.UnitUIMgr:GetUINode(b_attr, "img_icon")
        local rich_attr = wolf.UnitUIMgr:GetUINode(b_attr, "rich_attr")
        img_icon:SetImageInfo("common_icon_def")
        local attr_name = Utils.GetString("san_slg_attribute_def")..": "
        local attr_val = data.current.attr.def
        local html_str = Utils.GenerateHtmlStr({attr_name, "new_common2", 20}, {attr_val, "new_ts2", 20})
        rich_attr:SetTextStr(html_str)
        i = i + 1
    end
    if data.current.attr.maxHp then
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_base, "attr" .. i)
        local img_icon = wolf.UnitUIMgr:GetUINode(b_attr, "img_icon")
        local rich_attr = wolf.UnitUIMgr:GetUINode(b_attr, "rich_attr")
        img_icon:SetImageInfo("common_icon_maxHp")
        local attr_name = Utils.GetString("san_slg_attribute_maxHp")..": "
        local attr_val = data.current.attr.maxHp
        local html_str = Utils.GenerateHtmlStr({attr_name, "new_common2", 20}, {attr_val, "new_ts2", 20})
        rich_attr:SetTextStr(html_str)
    end
    -- random
    for i = 1, 4 do
        local r_attr = wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr" .. i)
        r_attr:SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 20}))
    end
    wolf.UnitUIMgr:GetUINode(panel_random, "lbl_attr0"):SetVisible(#data.randomAttr == 0)
    if #data.randomAttr == 0 then
        -- local html_str = Utils.GenerateHtmlStr({"equip_random_attr_limit", "new_common2", 20})
        -- wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr2"):SetTextStr(html_str)
    else
        local str_format = wolf.TranslateMgr:GetInstance():GetText("equip_refine_activation")
        for i, v in pairs(data.randomAttr) do
            local r_attr = wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr" .. i)

            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(v.effect)
            local attr_name = attribute_def:GetNameString()
            local attr_value = attribute_def:GetValueString()
            local quality = v.quality

            local name_font_template = "new_" .. Utils.GetColorByAptitude(quality+1)             
            local star_activation = nil
            if v.star > data.current.star then
                star_activation = "new_common2"
            else
                star_activation = name_font_template
            end
            
            local str = Utils.GenerateHtmlStr( 
                    {string.format(str_format, v.star), star_activation, 20},
                    {" " .. attr_name, name_font_template, 20},
                    {attr_value, name_font_template, 20})
            r_attr:SetTextStr(str)
        end
    end
    -- trigger
    if data.current.skill then
        local str = Utils.GenerateHtmlStr({data.current.skill.intro, "new_common2", 20})
        t_attr1:SetTextStr(str)
    else
        local str = Utils.GenerateHtmlStr({"equip_skill_attr_limit", "new_common2", 20})
        t_attr1:SetTextStr(str)
    end

    img_gou:SetVisible(false)
    for _, v in ipairs(self.select_list) do
        img_gou:SetVisible(v.index == index)
    end

    img_qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(data.current.quality))
    lbl_name:SetTextStr(data.current.name)
    Utils.UpdateFontColorByQuality(lbl_name, data.current.quality, "new_")
    -- lbl_lv:SetTextStr(data.current.lv .. '/' .. data.current.lvMax)
    rich_lv:SetTextStr(string.format(Utils.GetString("equip_strength_lv_ex"), data.current.lv .. '/' .. data.current.lvMax))
    UIicon.SetItem(icon, UIicon.CultivateTreasureData(data))

    local function SelectTreasure()
        if not img_gou:IsVisible() then
            for _, v in pairs(self.select_list) do
                v.ui:Hide()
            end
            self.select_list = {}
            local _t = {}
            _t.index = index
            _t.ui = img_gou
            _t.vid = data.bagVid
            table.insert(self.select_list, _t)
            img_gou:Show()
        end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectTreasure)
end

function TreasureExchangeView:ConfirmSelect()
    if #self.select_list == 0 then
        MessageInfo.ShowMsgError("equip_select_treasure")
    else
        local vid = self.select_list[1].vid
        if self.callback then
            self.callback(vid)
        end
        PageMgr.CloseView()
    end
end

return TreasureExchangeView
