local TreasureConsumeView = class("TreasureConsumeView", require "src.app.common.view.UIDialogNew")

function TreasureConsumeView:ctor(ui)
    self.ui = ui
    self.consume_need_num = 0
    self.hero_vid = -1
    self.bagVid = -1
    self.consumeSelectFlag = {}
    
    self.super.ctor(self, DialogType.tishi)
    
    -- local function AutoSelect()
    --     local count = 0
    --     for _, v in pairs(self.consumeSelectFlag) do
    --         if v then
    --             count = count + 1
    --         end
    --     end
    --     local need_num = self.consume_need_num - count
    --     for k, v in pairs(CultivateMgr.treasure_up_materials) do
    --         if need_num > 0 and v.current.star == 0 and not self.consumeSelectFlag[k-1] then
    --             self.consumeSelectFlag[k-1] = true
    --             need_num = need_num - 1
    --         elseif need_num <= 0 then
    --             break
    --         end
    --     end
    --     self.ui.Panel.num:SetTextStr(" ( " .. self.consume_need_num .. "/" .. self.consume_need_num .. " )")
    --     self.ui.Panel.Panel_main.Box_equip:RefreshItem()
    -- end
    -- UIbtn.MakeBtnLarge(self.ui.Panel.ui_btn_lb, 4, "equip_treasure_auto_select", AutoSelect)

    self.box_equip = wolf.UnitUIMgr:GetUINode(self.ui, "panel_main/box_equip")
    self.btn_left  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_main/left")
    self.btn_right  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_main/right")
    self.need_num  = wolf.UnitUIMgr:GetUINode(self.ui, "num")
    
    self.box_equip:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetEquipConsumeItem(event) end)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_equip, 392)
end

function TreasureConsumeView:Start(hero_vid, bagVid, consume_need_num, callback)
    self.hero_vid = hero_vid
    self.bagVid = bagVid
    self.consume_need_num = consume_need_num
    self.callback = callback
    self.materials_list = EquipmentMgr.materials_list

    local function SelectOK()
        local tItem_id = {}
        for k, v in pairs(self.consumeSelectFlag) do
            table.insert(tItem_id, self.materials_list[k+1].bagVid)
        end
        if #tItem_id < self.consume_need_num then 
            MessageInfo.ShowMsgError("equip_select_enough_treasure")
        else
            EquipmentMgr.TreasureUpStar(self.hero_vid, self.bagVid, tItem_id, function(pre, after)
                self:OnUpStar(pre, after)
            end)
        end
    end
    self.super.Start(self, self.ui, "equip_treasure_select_consume")
    self.super.SetBtn(self, nil, SelectOK)

    self:UpdateUI()
end

function TreasureConsumeView:Over()
    self.super.Over(self)
end

function TreasureConsumeView:UpdateUI()
    self.need_num:SetTextStr(" ( " .. 0 .. "/" .. self.consume_need_num .. " )")
    self.box_equip:SetItemNum(#self.materials_list)
end

function TreasureConsumeView:SetEquipConsumeItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()        

    local material_def = self.materials_list[index+1]
    if not material_def then return end

    local btn           = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local lbl_lv        = wolf.UnitUIMgr:GetUINode(btn, "lbl_lv")
    local lbl_name      = wolf.UnitUIMgr:GetUINode(btn, "lbl_name")
    local img_qual_bg   = wolf.UnitUIMgr:GetUINode(btn, "img_qual_bg")
    local img_gou       = wolf.UnitUIMgr:GetUINode(btn, "img_gou")
    local icon          = wolf.UnitUIMgr:GetUINode(btn, "common_item_90")   -- 宝物icon
    local panel_base    = wolf.UnitUIMgr:GetUINode(btn, "panel_base")       -- 基础属性
    local panel_random  = wolf.UnitUIMgr:GetUINode(btn, "panel_random")     -- 随机属性
    local panel_trigger = wolf.UnitUIMgr:GetUINode(btn, "panel_trigger")    -- 触发技能

    local t_attr1       = wolf.UnitUIMgr:GetUINode(panel_trigger, "rich_attr1")
    local t_attr2       = wolf.UnitUIMgr:GetUINode(panel_trigger, "rich_attr2")
    -- txt_equip:SetLocalRotate(-33)
    
    img_gou:SetVisible(self.consumeSelectFlag[index])
    -- flag:SetVisible(material_def.heroVid and true or false)

    -- base
    local i = 1
    if material_def.current.attr.att then
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_base, "attr" .. i)
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_base, "lbl_val" .. i)
        Utils.CreateHeroAttrNode(b_attr, "att", true)
        lbl_val:SetTextStr(math.floor(material_def.current.attr.att))
        i = i + 1
    end
    if material_def.current.attr.def then
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_base, "attr" .. i)
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_base, "lbl_val" .. i)
        Utils.CreateHeroAttrNode(b_attr, "def", true)
        lbl_val:SetTextStr(math.floor(material_def.current.attr.def))
        i = i + 1
    end
    if material_def.current.attr.maxHp then
        local b_attr = wolf.UnitUIMgr:GetUINode(panel_base, "attr" .. i)
        local lbl_val = wolf.UnitUIMgr:GetUINode(panel_base, "lbl_val" .. i)
        Utils.CreateHeroAttrNode(b_attr, "maxHp", true)
        lbl_val:SetTextStr(math.floor(material_def.current.attr.maxHp))
    end
    -- random
    for i = 1, 3 do
        local r_attr = wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr" .. i)
        r_attr:SetTextStr(Utils.GenerateHtmlStr({"", "new_common2", 20}))
    end
    if #material_def.randomAttr == 0 then
        local html_str = Utils.GenerateHtmlStr({"equip_random_attr_limit", "new_common2", 20})
        wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr2"):SetTextStr(html_str)
    else
        local str_format = wolf.TranslateMgr:GetInstance():GetText("equip_activation")
        for i, v in pairs(material_def.randomAttr) do
            local r_attr = wolf.UnitUIMgr:GetUINode(panel_random, "rich_attr" .. i)

            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(v.effect)
            local attr_name = attribute_def:GetNameString()
            local attr_value = attribute_def:GetValueString()
            local quality = v.quality
               
            local name_font_template = "new_" .. Utils.GetColorByAptitude(quality+1)
            local star_activation = nil
            if v.star > material_def.current.star then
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
    if material_def.current.skill then
        local str = Utils.GenerateHtmlStr({material_def.current.skill.intro, "new_common2", 20})
        t_attr1:SetTextStr(str)
    else
        local str = Utils.GenerateHtmlStr({"equip_skill_attr_limit", "new_common2", 20})
        t_attr1:SetTextStr(str)
    end

    img_qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(material_def.current.quality))
    lbl_name:SetTextStr(material_def.current.name)
    Utils.UpdateFontColorByQuality(lbl_name, material_def.current.quality, "new_")
    lbl_lv:SetTextStr(material_def.current.lv .. '/' .. material_def.current.lvMax)
    UIicon.SetItem(icon, UIicon.SoliderEquipData(material_def))

    local function SelectConsumeItem()
        local select_num = 0
        for _, v in pairs(self.consumeSelectFlag) do
            if v then
                select_num = select_num + 1
            end
        end
        if self.consumeSelectFlag[index] then
            self.consumeSelectFlag[index] = nil
            img_gou:Hide()
            select_num = select_num - 1
        else
            if select_num >= self.consume_need_num then
                local str = wolf.TranslateMgr:GetInstance():GetText("equip_upstar_consume_treasure")
                MessageInfo.ShowMsgError(string.format(str, self.consume_need_num))
            else
                if material_def.current.star > 0 then
                    MessageInfo.ShowMsgError("equip_treasure_consume_limit")
                else
                    self.consumeSelectFlag[index] = true
                    img_gou:Show()
                    select_num = select_num + 1
                end
            end
        end
        self.need_num:SetTextStr(" ( " .. select_num .. "/" .. self.consume_need_num .. " )")
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectConsumeItem)
end

function TreasureConsumeView:OnUpStar(preData, nextData)
    EquipmentMgr.equipTopCtrl:ShowSuccessView(EquipmentMgr.SUCCESS_TYPE.TreasureUpStar, preData, nextData)
    if self.callback then
        self.callback()
    end
end

return TreasureConsumeView