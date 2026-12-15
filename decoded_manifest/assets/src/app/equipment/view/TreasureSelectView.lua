local TreasureSelectView = class("TreasureSelectView", require "src.app.common.view.UIDialogNew")

function TreasureSelectView:ctor()
    self.treasureList = {}
    self.selectList = {}
    self.selectCnt = nil
    self.multiSelectList = nil

    self.layout      = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/treasure_select.layout", false)

    self.ui          = wolf.UnitUIMgr:GetUINode(self.layout, "treasure_add/Panel")
    self.box_equip   = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_main/Box_equip")
    self.img_num     = wolf.UnitUIMgr:GetUINode(self.ui, "img_num")
    self.lbl_num     = wolf.UnitUIMgr:GetUINode(self.ui, "img_num/num")
    self.btn_left    = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_main/left")
    self.btn_right   = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_main/right")

    self.ui:Hide()

    self.super.ctor(self, DialogType.tishi)
    
    self.box_equip:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetBoxItems(event) end)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_equip, 391)
end

function TreasureSelectView:Start(title, btnText, treasureList, selectCnt, multiSelectList, confirmFunc)
    self.treasureList = treasureList
    self:ToSortTreasure()
    self.selectCnt = selectCnt or 1
    self.showSelectNum = showSelectNum or false
    self.multiSelectList = multiSelectList
    if multiSelectList then
        for _, vid in pairs(multiSelectList) do
            if vid ~= -1 then
                table.insert(self.selectList, vid)
            end
        end
    end

    self.img_num:SetVisible(self.selectCnt > 1 and 0 ~= #self.selectList)
    self.lbl_num:SetTextStr(#self.selectList)
    
    self.super.Start(self, self.ui, title)
    self.super.SetBtn(self, btnText, function()
        if confirmFunc and "function" == type(confirmFunc) then
            if #self.selectList > 0 then
                confirmFunc(self.selectList, self.multiSelectList)
                PageMgr.CloseView()
            else
                MessageInfo.ShowMsgError("treasure_exchange_select_first")
            end
        end
    end)
    --
    self.box_equip:SetItemNum(#(self.treasureList))
    --
    GuideMgr.CheckShow()
end

function TreasureSelectView:Over()
    self.super.Over(self)
end

function TreasureSelectView:OnHideOver()
    self.super.OnHideOver(self)
    if self.layout then
        wolf.UnitUIMgr:GetInstance():RemoveUI(self.layout)
        self.layout = nil
    end
end

function TreasureSelectView:SetBoxItems(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local data = self.treasureList[index]
    if not data then return end
    local btn           = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local rich_lv       = wolf.UnitUIMgr:GetUINode(btn, "rich_lv")
    local lbl_refine_lv = wolf.UnitUIMgr:GetUINode(btn, "lbl_refine_lv")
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
                    {attr_name, name_font_template, 20},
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

    img_qual_bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_" .. Utils.GetQuality(data.current.quality))
    lbl_name:SetTextStr(data.current.name)
    Utils.UpdateFontColorByQuality(lbl_name, data.current.quality, "new_")
    rich_lv:SetTextStr(string.format(Utils.GetString("equip_strength_lv_ex"), data.current.lv .. '/' .. data.current.lvMax))
    lbl_refine_lv:SetTextStr(string.format(Utils.GetString("equip_refine_lv"), data.current.star))
    UIicon.SetItem(icon, UIicon.CultivateTreasureData(data))

    img_gou:SetVisible(table.indexof(self.selectList, data.bagVid)~=false)

    local function SelectTreasure()
        local idx = table.indexof(self.selectList, data.bagVid)
        if false == idx then
            local cnt = self:GetSelectCnt()
            if self.selectCnt == 1 and cnt == 1 then
                img_gou:Show()

                for i=1,#self.treasureList do
                    if self.treasureList[i].bagVid == self.selectList[1] then
                        local ui = self.box_equip:GetItemControl(i - 1)
                        local img_gou = wolf.UnitUIMgr:GetUINode(ui, "btn/img_gou")
                        img_gou:Hide()
                        break
                    end
                end

                table.remove(self.selectList, 1)
                table.insert(self.selectList, data.bagVid)
            elseif cnt >= self.selectCnt then
                MessageInfo.ShowMsgError(string.format(Utils.GetString("equip_select_treasure_refine_limit"), self.selectCnt))
            else
                img_gou:Show()
                table.insert(self.selectList, data.bagVid)
                if self.multiSelectList then
                    self.multiSelectList[self:GetActiveIdx()] = data.bagVid
                end
            end
        else
            local vid = table.remove(self.selectList, idx)
            if self.multiSelectList then
                self.multiSelectList[table.indexof(self.multiSelectList, vid)] = -1
            end
            img_gou:Hide()
        end
        local cnt = self:GetSelectCnt()
        self.img_num:SetVisible(self.selectCnt > 1 and 0 ~= cnt)
        self.lbl_num:SetTextStr(cnt)
        --
        GuideMgr.CheckShow()
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectTreasure)
end

function TreasureSelectView:GetActiveIdx()
    for idx, vid in ipairs(self.multiSelectList) do
        if -1 == vid then
            return idx
        end
    end
end

function TreasureSelectView:GetSelectCnt()
    if #self.selectList == 0 then
        return 0
    else
        local cnt = 0
        for _, v in ipairs(self.selectList) do
            if v ~= -1 then
                cnt = cnt + 1
            end
        end
        return cnt
    end
end

function TreasureSelectView:GetFirstTreasure()
    self.box_equip:LockScroll()

    local ui = self.box_equip:GetItemControl(0)
    if ui ~= nil then
        return wolf.UnitUIMgr:GetUINode(ui, "btn")
    else
        return nil
    end
end

function TreasureSelectView:ToSortTreasure()
    -- 宝物排序优先规则:
    --     1. 强化等级大的排前
    --     2. 精炼等级
    --     3. 宝物品质
    table.sort( self.treasureList, function (a, b)
        if a.current.lv > b.current.lv then
            return true
        else
            return false
        end
    end)
end

return TreasureSelectView
