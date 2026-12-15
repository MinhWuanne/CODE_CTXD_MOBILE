NEquipmentData = NEquipmentData or {}

NEquipmentData.ATTRPAGEOFFX = 30
NEquipmentData.FONTSIZE = 22
NEquipmentData.FONT_TEMPLATE = {"ui_icon_title_white", "ui_icon_title_green", "ui_icon_title_blue",
                                 "ui_icon_title_purple", "ui_icon_title_orange", "ui_icon_title_red"}

NEquipmentData.FONT_NUM_TEMPLATE = {"ui_number_white", "new_green", "ui_number_blue", 
                                    "ui_number_purple", "ui_number_orange", "ui_number_red"}

NEquipmentData.FONT_WORD_TEMPLATE = {"ui_white", "ui_green", "ui_blue", 
                                    "ui_purple", "ui_orange", "ui_red"}

local attr_name = {["att"] = "equip_strength_att", 
                    ["def"] = "equip_strength_def", 
                    ["maxHp"] = "equip_strength_life", }

local colorByQuality = {"190,199,199", "50,180,25", "0,241,250", "218,0,250", "255,203,22", "250,35,0",}
local successTitle = {"equip_treasure_upstart_success", "equip_awake_success", "equip_merge_success"}

NEquipmentData.StrengthBtnFlag = {{["select"] = false, ["index"] = -1, ["bagVid"] = -1}, 
                                {["select"] = false, ["index"] = -1, ["bagVid"] = -1}, 
                                {["select"] = false, ["index"] = -1, ["bagVid"] = -1}, 
                                {["select"] = false, ["index"] = -1, ["bagVid"] = -1}}


function NEquipmentData.InitStrengthBtnFlag()
     NEquipmentData.StrengthBtnFlag = {{["select"] = false, ["index"] = -1, ["bagVid"] = -1}, 
                        {["select"] = false, ["index"] = -1, ["bagVid"] = -1}, 
                        {["select"] = false, ["index"] = -1, ["bagVid"] = -1}, 
                        {["select"] = false, ["index"] = -1, ["bagVid"] = -1}}

end

function NEquipmentData.InitTreasureAttrPage(width, equip_data, offX, font_size)
    offX = offX or NEquipmentData.ATTRPAGEOFFX
    font_size = font_size or NEquipmentData.FONTSIZE
    local attr_list = {}
    local base_attr = NEquipmentData.InitTreasureBaseAttr(width, offX, equip_data, font_size)
    local random_attr = NEquipmentData.InitTreasureRandomAttr(width, offX, equip_data, font_size)
    local skill_attr = NEquipmentData.InitTreasureSkillAttr(width, offX, equip_data, font_size)
    table.insert(attr_list, base_attr)
    table.insert(attr_list, random_attr)
    table.insert(attr_list, skill_attr)
    return attr_list
end

function NEquipmentData.InitTreasureBaseAttr(width, offX, equip_data, font_size)
    local list = {}
    local base_title = wolf.UnitUIMgr:CreateUITemplate("obtain_treasure_attr_title", true)
    wolf.UnitUIMgr:GetUINode(base_title, "lbl_name"):SetTextStr("equip_base_attr")
    wolf.UnitUIMgr:GetUINode(base_title, "bg"):Hide()
    table.insert(list, base_title)

    local function GetAttrNode(attr, val)
        local base_attr = wolf.UnitUIMgr:CreateUITemplate("obtain_treasure_attr")
        local icon_attr = wolf.UnitUIMgr:GetUINode(base_attr, "img_circle/icon_attr")
        local lbl_name = wolf.UnitUIMgr:GetUINode(base_attr, "lbl_name")
        local lbl_val = wolf.UnitUIMgr:GetUINode(base_attr, "lbl_val")
        icon_attr:SetImageInfo("common_icon_" .. attr)
        lbl_name:SetTextStr("san_slg_attribute_" .. attr)
        lbl_val:SetTextStr("+" .. val)
        return base_attr
    end

    if equip_data.current.attr.att then
        local attr = GetAttrNode("att", equip_data.current.attr.att)
        attr:SetLocalDeltaPos(cc.p(offX, 0))
        table.insert(list, attr)
    end
    if equip_data.current.attr.def then
        local attr = GetAttrNode("def", equip_data.current.attr.def)
        attr:SetLocalDeltaPos(cc.p(offX, 0))
        table.insert(list, attr)
    end
    if equip_data.current.attr.maxHp then
        local attr = GetAttrNode("maxHp", equip_data.current.attr.maxHp)
        attr:SetLocalDeltaPos(cc.p(offX, 0))
        table.insert(list, attr)
    end

    local base_attr = UIHelper.InitWithSize(list, nil, 0, 0, 0, 10)
    return base_attr
end

function NEquipmentData.InitTreasureRandomAttr(width, offX, equip_data, font_size, isAdapterPos)
    local random_title = wolf.UnitUIMgr:CreateUITemplate("obtain_treasure_attr_title", true)
    wolf.UnitUIMgr:GetUINode(random_title, "lbl_name"):SetTextStr("equip_random_attr")
    local random_obj = nil
    if 0 == #equip_data.randomAttr then
        local rich_text1 = UIHelper.CreateUIRichText(width, {"", "new_common2_24", font_size})
        local rich_text2 = UIHelper.CreateUIRichText(width, {"equip_random_attr_limit", "new_common2_24", font_size})
        local rich_text3 = UIHelper.CreateUIRichText(width, {"", "new_common2_24", font_size})
        rich_text1:SetLocalDeltaPos(cc.p(offX, 0))
        rich_text2:SetLocalDeltaPos(cc.p(offX, 0))
        rich_text3:SetLocalDeltaPos(cc.p(offX, 0))
        if not isAdapterPos then
            random_obj = UIHelper.InitWithSize({random_title, rich_text2, rich_text1, rich_text3}, nil, 0, 0, 24, 10)
        else
            random_obj = UIHelper.InitWithSize({random_title, rich_text2}, nil, 0, -2, 0, 20)
        end
    else
        local list = {}
        table.insert(list, random_title)
        local str_format = wolf.TranslateMgr:GetInstance():GetText("equip_refine_activation")
        for i, v in pairs(equip_data.randomAttr) do
            local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
            attribute_def:SetData(v.effect)
            local attr_name = attribute_def:GetNameString()
            local attr_value = attribute_def:GetValueString()
            local quality = v.quality
               
            local star_activation = "new_common2_24"
            if v.star <= equip_data.current.star then
                star_activation = "new_"..Utils.GetQuality(quality+1)
            end
            local rich_text = UIHelper.CreateUIRichText(width, 
                    {string.format(str_format, v.star), star_activation, font_size},
                    {" " .. attr_name, "new_"..Utils.GetQuality(quality+1), font_size},
                    {attr_value, "new_"..Utils.GetQuality(quality+1), font_size})
            rich_text:SetLocalDeltaPos(cc.p(offX, 0))
            table.insert(list, rich_text)
        end
        random_obj = UIHelper.InitWithSize(list, nil, 0, -2, 0, 20)
    end
    return random_obj
end

function NEquipmentData.InitTreasureSkillAttr(width, offX, equip_data, font_size)
    local skill_title = wolf.UnitUIMgr:CreateUITemplate("obtain_treasure_attr_title", true)
    wolf.UnitUIMgr:GetUINode(skill_title, "lbl_name"):SetTextStr("equip_trigger_skill")
    local skill_obj = nil
    if equip_data.current.skill then
        local rich_text = UIHelper.CreateUIRichText(width, {equip_data.current.skill.intro, "new_common2_24", font_size})
        rich_text:SetLocalDeltaPos(cc.p(offX, 0))
        skill_obj = UIHelper.InitWithSize({skill_title, rich_text}, nil, 0, -3, 0, 20)
    else
        local skill_limit_tips = UIHelper.CreateUIRichText(width, {"equip_skill_attr_limit", "new_common2_24", font_size})
        skill_limit_tips:SetLocalDeltaPos(cc.p(offX, 0))
        skill_obj = UIHelper.InitWithSize({skill_title, skill_limit_tips}, nil, 0, -3, 0, 20)
    end
    return skill_obj
end

function NEquipmentData.CreateItemByData_Middle(data, node, use_quality_for_hero, show_num)
    if nil == node then
        node = wolf.UnitUIMgr:CreateUITemplate("equip_icon_90")
    end

    Utils.UpdateItemByData(node, data, use_quality_for_hero, show_num)

    return node
end

function NEquipmentData.UpdateEquipItemByData(node, data, show_star, show_lv, resource_type)
    if show_star then
        local star_num = data.star or 0
        local star = wolf.UnitUIMgr:GetUINode(container, "equip/star")
        local list = {}
        for i = 1, star_num do
            local item = wolf.UnitUIMgr:CreateUITemplate("Panel_star", true)
            table.insert(list, item)
        end
        UIHelper.InitItemsCenterH(star, list, 3, 5)
    end

    local quality = 1
    if data.quality then
        quality = data.quality
    end
    local frame = wolf.UnitUIMgr:GetUINode(node, "frame")
    frame:SetIndex(quality - 1)
    local zhezhaoImg = wolf.UnitUIMgr:GetUINode(node, "zhezhao")
    zhezhaoImg:SetIndex(quality - 1)
    -- icon
    local photoImg = wolf.UnitUIMgr:GetUINode(node, "clip/icon")
    local img = Utils.GetItemPhotoByData(data)

    local img_material = wolf.UnitUIMgr:GetUINode(node, "clip/img_material")
    if img_material then
        if data.type == SanItemType.TYPE_MATERIAL then
            img_material:Show()
        else
            img_material:Hide()
        end
    end
    resource_type  = resource_type or data.type 
    if img ~= nil then
        if SanItemType.TYPE_EQUIPMENT == data.type then
            photoImg:SetImageFileInfo(Utils.GetEquipmentIconPath())
        elseif SanItemType.TYPE_TREASURE == data.type then
            photoImg:SetImageFileInfo(Utils.GetTreasureIconPath())
        end
        photoImg:SetImageInfo(img)
    end
    -- num
    if show_lv then
        local lv = wolf.UnitUIMgr:GetUINode(node, "equip/lv")
        if data.lv then
            lv:SetTextStr(tostring(data.lv))
        else
            lv:Hide()
        end
    end
end

function NEquipmentData.SetAvatarFrameAction(pic, name)    
    name = name or "machao"
    local actionPath = string.format("Data/Art/Action/role/hero_big/%s.action", name)
    if false == pic:SetImageFileInfo(actionPath) then
        pic:SetImageFileInfo("Data/Art/Action/role/hero_big/macao.action")
    end
    pic:SetImageInfo("idle_5")
end

function NEquipmentData.UpdateHeroAttr(parent, data, hasAction)
    local label_force = wolf.UnitUIMgr:GetUINode(parent, "label_force")
    local label_att   = wolf.UnitUIMgr:GetUINode(parent, "label_att")
    local label_def   = wolf.UnitUIMgr:GetUINode(parent, "label_def")
    local label_hp    = wolf.UnitUIMgr:GetUINode(parent, "label_hp")

    local function SetText()
        label_force:SetTextStr(data.fight_power)
        label_att:SetTextStr(data.att)
        label_def:SetTextStr(data.def)
        label_hp:SetTextStr(data.hp_max)
    end

    if not hasAction then
        SetText()
    else
        DoAction.RunAction(parent, DoActionConfig.cultivateAttrShark, {}, {SetText})
    end
end

function NEquipmentData.SetTabTextShow(tab, tab_num, curr_index)
    tab_num = tab:GetChildNum()
    for i = 0, tab_num-1 do
        local btn = tab:GetTabControl(i)
        local con_label = wolf.UnitUIMgr:GetUINode(btn, "con_txt")
        if i == curr_index then
            con_label:SetIndex(0)
        else
            con_label:SetIndex(1)
        end
    end
end

function NEquipmentData.GetRichStructByAttr(attr)
    local _t = {}
    if attr.att then
        local name = "san_slg_attribute_att"
        local att = math.floor(attr.attGrowth)
        table.insert(_t, {name, "ui_content", 22})
        table.insert(_t, {" +" .. att, "new_green", 22})
    end
    if attr.def then
        local name = "san_slg_attribute_def"
        local def = math.floor(attr.defGrowth)
        table.insert(_t, {name, "ui_content", 22})
        table.insert(_t, {" +" .. def, "new_green", 22})
    end
    if attr.maxHp then
        local name = "san_slg_attribute_maxHp"
        local hp = math.floor(attr.maxHpGrowth)
        table.insert(_t, {name, "ui_content", 22})
        table.insert(_t, {" +" .. hp, "new_green", 22})
    end
    return unpack(_t)
end

function NEquipmentData.UpdateFontColorByQuality(txt, quality)
    local template = NEquipmentData.FONT_TEMPLATE[quality]
    txt:SetTextTemplate(template)
end

function NEquipmentData.GetSuccessTitle(success_type)
    return successTitle[success_type+1]
end

function NEquipmentData.GetCurEquipType(equip_pos)
    if equip_pos == 5 or equip_pos == 6 then
        return EquipmentMgr.SHOW_TAB.Treasure
    else
        return EquipmentMgr.SHOW_TAB.Equipment
    end
end

function NEquipmentData.IsEquipmentDressed(equip_data)
    if not equip_data or not equip_data.heroVid then
        return false, ""
    else
        return true, equip_data.heroName
    end
end

function NEquipmentData.FilterAddList(t, key)
    local list = {}
    for _, v in pairs(t) do
        if not v[key] then
            table.insert(list, v)
        end
    end
    return list
end

function NEquipmentData.SetImgShine(img, quality, extra)
    local pic = img:GetImage()
    local str_color = colorByQuality[quality]
    local str = str_color .. ',' .. extra .. ',' .. "1"
    --pic:UseShader(ShaderType.glow, true, str)
    --pic:UseShader(ShaderType.null)
end

function NEquipmentData.InitAttrPanel(panel_info, curr_attr, next_attr, font_size, hasAction)
    font_size = font_size or 20
    hasAction =  hasAction or false
    if not next_attr then
        next_attr = curr_attr
    end
    local left_info = wolf.UnitUIMgr:GetUINode(panel_info, "panel_left")
    local right_info = wolf.UnitUIMgr:GetUINode(panel_info, "panel_right")
    for i = 1, 3 do
        local left_row = left_info:GetChildByName("rich_row" .. i)
        local right_row = right_info:GetChildByName("rich_row" .. i)   
        UIHelper.GenerateRichtextWith(162, left_row, {"", "ui_content", font_size})
        UIHelper.GenerateRichtextWith(162, right_row, {"", "ui_content", font_size})
    end
    local index = 1
    if curr_attr.att then
        local left_row = left_info:GetChildByName("rich_row" .. index)
        local right_row = right_info:GetChildByName("rich_row" .. index)
        local name = attr_name["att"]
        local curr_num = " +" .. math.floor(curr_attr.att)
        local next_num = " +" .. math.floor(next_attr.att)
        local rich_left = UIHelper.GenerateRichtextWith(162, left_row, {name, "ui_content", font_size}, {curr_num, "new_common", font_size})
        local rich_right = UIHelper.GenerateRichtextWith(162, right_row, {name, "ui_content", font_size}, {next_num, "new_green", font_size})
        index = index + 1
        
        if hasAction then
            -- NEquipmentData.SetRichtextAction(rich_left, 1)
            -- NEquipmentData.SetRichtextAction(rich_right, 1)
        end 
    end
    if curr_attr.def then
        local left_row = left_info:GetChildByName("rich_row" .. index)
        local right_row = right_info:GetChildByName("rich_row" .. index)
        local name = attr_name["def"]
        local curr_num = " +" .. math.floor(curr_attr.def)
        local next_num = " +" .. math.floor(next_attr.def)
        local rich_left = UIHelper.GenerateRichtextWith(162, left_row, {name, "ui_content", font_size}, {curr_num, "new_common", font_size})
        local rich_right = UIHelper.GenerateRichtextWith(162, right_row, {name, "ui_content", font_size}, {next_num, "new_green", font_size})
        index = index + 1

        if hasAction then
            -- NEquipmentData.SetRichtextAction(rich_left, 1)
            -- NEquipmentData.SetRichtextAction(rich_right, 1)
        end    
    end
    if curr_attr.maxHp then    
        local left_row = left_info:GetChildByName("rich_row" .. index)
        local right_row = right_info:GetChildByName("rich_row" .. index)
        local name = attr_name["maxHp"]
        local curr_num = " +" .. math.floor(curr_attr.maxHp)
        local next_num = " +" .. math.floor(next_attr.maxHp)
        local rich_left = UIHelper.GenerateRichtextWith(162, left_row, {name, "ui_content", font_size}, {curr_num, "new_common", font_size})
        local rich_right = UIHelper.GenerateRichtextWith(162, right_row, {name, "ui_content", font_size}, {next_num, "new_green", font_size})
        index = index + 1

        if hasAction then
            -- NEquipmentData.SetRichtextAction(rich_left, 1)
            -- NEquipmentData.SetRichtextAction(rich_right, 1)
        end 
    end
end

function NEquipmentData.SetBoxLRBtnActive(box, rBtn, lBtn)
    local scroll_length = box:GetScrollLength()
    if box:IsOnHead() then
        if box:IsOnTail() then
            rBtn:UIForbid()
        else
            rBtn:UIActive()
        end
        lBtn:UIForbid()
    elseif box:IsOnTail() then
        rBtn:UIForbid()
        lBtn:UIActive()
    else
        rBtn:UIActive()
        lBtn:UIActive()        
    end
end

function NEquipmentData.SetRichtextAction(richText, num)
    local child = richText:GetChildAt(num)
    local node = display.newNode()
    richText:AddChildAt(node, num)
    node:AddChild(child)
    DoAction.RunAction(node, DoActionConfig.equipAttrShark)
end

table.copy = function(t)
    local u = { }
    if "table" == type(t) then
        for k, v in pairs(t) do 
            u[k] = v 
        end
        return setmetatable(u, getmetatable(t))
    else
        return {}
    end
end

table.deepCopy = function(t)
    local function _deepCopy(from ,to)
        for k, v in pairs(from) do
            if type(v) ~= "table" then
                to[k] = v
            else
                to[k] = {}
                _deepCopy(v,to[k])
            end
        end
        return setmetatable(from, getmetatable(to))
    end

    local u = {}
    _deepCopy(t,u)
    return u
end