local ChainView = class("ChainView")

function ChainView:ctor(type)
    Utils.DebugLog("Chain","ChainView:ctor()")
    Utils.DebugLog("Chain",idx)
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chain.layout",true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
	layout:Hide()

    local panel_tab = wolf.UnitUIMgr:GetUINode(layout,"panel_tab")
    self.tabIdx = -1
    self.tablist = {}
    local texts = {
            ["GOD_GENERALS"] = "hero_armys_chain_god_hero_quality",
            ["RED_GENERALS"] = "hero_armys_chain_red_hero_quality",
            ["GENERALS_QULITY"] = "hero_armys_chain_hero_quality",
            ["EQUIPMENT_QULITY"] = "hero_armys_chain_equip_quality",
            ["EQUIPMENT_AWKENING"] = "hero_armys_chain_equip_star",
            ["TREASURE_AWKENING"] = "hero_armys_chain_treasure_quality",
            ["TREASURE_UPLEVEL"] = "hero_armys_chain_treasure_level",
            ["TREASURE_STAR"] = "hero_armys_chain_treasure_star",
            ["OFFICIAL_LEVEL"] = "hero_armys_chain_official_level",
            ["DECO_LV"] = "hero_armys_chain_deco_level"
        }
    local titles = {}

    local fucIds = {
            ["GOD_GENERALS"] = -1,
            ["RED_GENERALS"] = -1,
            ["GENERALS_QULITY"] = -1,
            ["EQUIPMENT_QULITY"] = -1,
            ["EQUIPMENT_AWKENING"] = -1,
            ["TREASURE_AWKENING"] = -1,
            ["TREASURE_UPLEVEL"] = -1,
            ["TREASURE_STAR"] = -1,
            ["OFFICIAL_LEVEL"] = UnLock.YXJS,
            ["DECO_LV"] = UnLock.TZYC
        }
    local lock_funIDs = {}

    local keys = ChainMgr.GetAllKeys()

    for i=1,#keys do
        local key = keys[i]
        titles[i] = texts[key]
        lock_funIDs[i] = fucIds[key]
    end

    local tabs,_ = UITab.MakeTabVer(panel_tab, 245, 671, titles)

    UnLockMgr.AddTabEventLua(tabs, lock_funIDs, function(event)
        self:Secelect(event:GetData_int()+1)
    end, UnLockMgr.RT)

    local box = wolf.UnitUIMgr:GetUINode(layout,"panel_box/box")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowHerosItem(event,nil)
    end)
    local idx = self:GetChainIdx(type)
    tabs:InitTab(idx)
end

function ChainView:Destory(  )
    print("ChainView:Destory")
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function ChainView:ShowHerosItem( evt,index )
     local idx = nil
    local ui = nil

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")

    local box = wolf.UnitUIMgr:GetUINode(layout,"panel_box/box")

    if evt then
        local item = evt:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
    end

    local hear_datas = ChainMgr.GetHerosDatasByIdx( idx + 1 )
    hear_datas.quality = tonumber(Utils.GetHeroInfo(hear_datas.champId, "aptitude"))
    local hero_item = wolf.UnitUIMgr:GetUINode(ui,"hero_item")
    UIicon.SetItem(hero_item, UIicon.ChainHeroItem(hear_datas))

    local img_hero_bg = wolf.UnitUIMgr:GetUINode(ui,"img_hero_bg")
    img_hero_bg:SetImageInfo("common_buzhen_di"..hear_datas.quality)
    local img_line = wolf.UnitUIMgr:GetUINode(img_hero_bg,"img_line")
    img_line:SetImageInfo("common_buzhen_xian"..hear_datas.quality)

    local max = hear_datas.target
    local cur = hear_datas.current

    if ChainMgr.chainTypes.GENERALS_QULITY == ChainMgr.cur_type then
        max = max - 1
        cur = math.max(cur - 1,0)
    end

    local progressBar = wolf.UnitUIMgr:GetUINode(ui,"img_pro/progressBar")
    progressBar:SetMaxNum(max)
    progressBar:SetCurNum(cur, true)

    local label = wolf.UnitUIMgr:GetUINode(ui,"img_pro/label")
    label:SetTextStr(cur.."/"..max)

    local matte = wolf.UnitUIMgr:GetUINode(ui,"matte")
    if cur >= max then
        matte:Show()
    else
        matte:Hide()
    end

    local btn = wolf.UnitUIMgr:GetUINode(ui,"btn")
    
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        ChainMgr.EnterToStrengthen( hear_datas.vid )
    end)

end
--{EQUIPMENT_QULITY = 1,EQUIPMENT_AWKENING = 2,TREASURE_AWKENING = 3, GENERALS_QULITY =4, TREASURE_UPLEVEL = 5,TREASURE_STAR = 6,OFFICIAL_LEVEL = 7}--1装备品质  2装备觉醒 3宝物觉醒 4 武将品质 5 宝物强化 6 宝物精炼 7晋升等级
function ChainView:GetChainType( index )
    local keys = ChainMgr.GetAllKeys()
    local key = keys[index]
    return ChainMgr.chainTypes[key]
end

function ChainView:GetChainIdx( type )
    local keys = ChainMgr.GetAllKeys()
    local idx = 0
    for i=1,#keys do
        local key = keys[i]
        if type == ChainMgr.chainTypes[key] then
            idx = i - 1
            break
        end
    end
    return idx
end

function ChainView:Secelect( index )
    if self.tabIdx == index then return end
    if self.tabIdx > 0 then
       -- self.tablist[self.tabIdx]:SetIndex(1)
    end
    Utils.DebugLog("Chain",index)
    -- self.tablist[index]:SetIndex(0)
    self.tabIdx = index
    local type = self:GetChainType(index)
    ChainMgr.LoadViewInfo( type )
end

function ChainView:RefreshView( data )

    local heros = data.heros

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local box_btns = wolf.UnitUIMgr:GetUINode(layout,"clip/box_btns")
    -- box_btns:SetLogicNum(4)

    local box = wolf.UnitUIMgr:GetUINode(layout,"panel_box/box")
    box:SetItemNum(#heros)
    local panel_arrow = wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_arrow")
    local current = data.current
    local panel_cur_level_atts = wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_cur_level_atts")
    panel_cur_level_atts:Hide()
    

    if not current.lv then
        current.lv = 0
        current.attr = {}
        current.intro = ChainMgr.GetInitDes()
    end

    if current.lv then
        local attrs = current.attr
        local level = current.lv
        local rich_title = wolf.UnitUIMgr:GetUINode(layout, "panel_att/img_cur_level_att_bg/rich_title")
        local str_rich = Common.DialogBox_Str(
                "hero_armys_chain_level_tip",
                Common.DialogBox_Str(ChainMgr.GetTypeText()),
                Common.DialogBox_Str(tostring(level)))
        rich_title:SetTextStr(str_rich)

        local target = panel_cur_level_atts
        local rich = wolf.UnitUIMgr:GetUINode(target, "rich_att_title")
        local str_rich = current.intro
        rich:SetTextStr(str_rich)

        if current.reward then
            local _t = {"att", "def", "hp", "crit","ext1","ext2"}
            local _tAttr = string.split(current.reward, ";")
            for i = 1, 6 do
                local rich_attr = wolf.UnitUIMgr:GetUINode(target, "rich_".._t[i])
                local attr = _tAttr[i]
                rich_attr:SetVisible(nil~=attr)
                if attr then
                    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
                    attrDef:SetData(attr)
                    rich_attr:SetTextStr(Utils.GenerateHtmlStr({attrDef:GetNameString(), "new_common2", 22}, {attrDef:GetValueString(), "new_common", 22}))
                end
            end
        end
        panel_cur_level_atts:Show()
    end

    local label_limit = wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_limit_cur/label_limit")
    local text = ""
    local restraint = current.restraint or data.next.restraint
    if restraint and restraint > 0  and data.next.restraint then
        text = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_armys_chain_limit_title"),wolf.TranslateMgr:GetInstance():GetText(ChainMgr.GetTypeText()))
        wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_limit_cur/label_title"):SetTextStr(text)
        if ChainMgr.cur_type > 7 then
            text = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_armys_chain_limit_recruit_tip"),wolf.TranslateMgr:GetInstance():GetText(ChainMgr.GetTypeText()),restraint)
        else
            text = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_armys_chain_limit_tip"),wolf.TranslateMgr:GetInstance():GetText(ChainMgr.GetTypeText()),restraint)
        end
        panel_arrow:Hide()
        wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_limit_cur"):Show()
    else
        wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_limit_cur"):Hide()
        panel_arrow:Show()
    end
    label_limit:SetTextStr(text)

    local next = data.next
    local panel_next_level_atts = wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_next_level_atts")
    panel_next_level_atts:Show()
    local label_max_tip = wolf.UnitUIMgr:GetUINode(layout, "label_max_tip")
    label_max_tip:Hide()
    if next.lv then
        local attrs = next.attr
        local level = next.lv
        local rich_title = wolf.UnitUIMgr:GetUINode(layout, "panel_att/img_next_level_att_bg/rich_title")
        local str_rich = Common.DialogBox_Str(
                "hero_armys_chain_level_tip",
                Common.DialogBox_Str(ChainMgr.GetTypeText()),
                Common.DialogBox_Str(tostring(level)))
        rich_title:SetTextStr(str_rich)

        local target = panel_next_level_atts
        local rich = wolf.UnitUIMgr:GetUINode(target, "rich_att_title")
        local str_rich = next.intro
        rich:SetTextStr(str_rich)

        if next.reward then
            local _t = {"att", "def", "hp", "crit","ext1","ext2"}
            local _tAttr = string.split(next.reward, ";")
            for i = 1, 6 do
                local rich_attr = wolf.UnitUIMgr:GetUINode(target, "rich_".._t[i])
                local attr = _tAttr[i]
                rich_attr:SetVisible(nil~=attr)
                if attr then
                    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
                    attrDef:SetData(attr)
                    rich_attr:SetTextStr(Utils.GenerateHtmlStr({attrDef:GetNameString(), "new_common2", 22}, {attrDef:GetValueString(), "new_common", 22}))
                end
            end
        end
    else
        local attrs = next.attr
        local level = next.lv
        local rich_title = wolf.UnitUIMgr:GetUINode(layout, "panel_att/img_next_level_att_bg/rich_title")
        local text = string.format(Utils.GetString("hero_armys_chain_level_limit_tip"), Utils.GetString(ChainMgr.GetTypeText()))
        local str_rich = Utils.GenerateHtmlStr(
            {text, "new_common_24", 22}
        )
        rich_title:SetTextStr(str_rich)
        local idx = ChainMgr.GetCurType()
        label_max_tip:SetTextStr(text)
        label_max_tip:Show()
        panel_next_level_atts:Hide()
    end

    local label_limit = wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_limit_next/label_limit")
    local text = " "
    local restraint = next and next.restraint
    if restraint and restraint > 0 then
        if ChainMgr.cur_type > 7 then
            text = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_armys_chain_limit_recruit_tip"),wolf.TranslateMgr:GetInstance():GetText(ChainMgr.GetTypeText()),restraint)
        else
            text = string.format(wolf.TranslateMgr:GetInstance():GetText("hero_armys_chain_limit_tip"),wolf.TranslateMgr:GetInstance():GetText(ChainMgr.GetTypeText()),restraint)
        end
        wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_limit_next"):Show()
    else
        wolf.UnitUIMgr:GetUINode(layout, "panel_att/panel_limit_next"):Hide()
    end
    label_limit:SetTextStr(text)

    layout:Show()

end
            

return ChainView
