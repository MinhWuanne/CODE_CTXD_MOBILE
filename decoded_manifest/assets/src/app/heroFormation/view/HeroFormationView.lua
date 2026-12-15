local HeroFormationView = class("HeroFormationView")

function HeroFormationView:ctor()
    self.ui = wolf.UnitUIMgr:GetUINode(HeroFormationMgr.ui_root, "layout_hero_formation")

    self.rpName = {"tbtn_army1", "tbtn_army2", "tbtn_army3",}

    --队伍切换
    self.army_id_current = HeroFormationMgr.ARMY_ID_NONE --当前的队伍
    self.tab_army = -1
    self.panel_tab = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_tab")
    self._tab_txt = {"hero_formation_army_1", "hero_formation_army_2", "hero_formation_army_3"}
    self.tab_armies, self.tab_items, self.page = UITab.MakeTabHor(self.panel_tab, 542, self._tab_txt, nil, 166*#self._tab_txt)
    self:CreateTabRp()
    local function SwitchArmy(event)
        self:SwitchArmy_(event:GetData_int() + 1)
    end
    UnLockMgr.AddTabEventLua(self.tab_armies, {UnLock.TEAM, UnLock.TEAM2, UnLock.TEAM3}, SwitchArmy, UnLockMgr.RT)

    --布阵
    local hero_1 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_hero/hero_1")
    local hero_2 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_hero/hero_2")
    local hero_3 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_hero/hero_3")
    local select_icon_height = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/front_select_1"):GetSize().y
    self.FORMATION_CONFIG = {
        [FormationType.TYPE_0] = {cc.p(hero_1:GetLocalPos().x, hero_1:GetLocalPos().y + select_icon_height), 
        cc.p(hero_2:GetLocalPos().x, hero_2:GetLocalPos().y - select_icon_height), 
        cc.p(hero_3:GetLocalPos().x, hero_3:GetLocalPos().y + select_icon_height)},
        [FormationType.TYPE_1] = {hero_1:GetLocalPos(), hero_2:GetLocalPos(), hero_3:GetLocalPos()}
    }
    self.formation_type_current = FormationType.TYPE_NONE --当前阵型
    self.formation_items_array = {} --阵型item
    self.formation_item_container = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_hero")
    self.formation_moving = -1
    self.formation_target = -1

    --背景框
    self.front_select_items = {}
    self.back_select_items = {}
    for i = 1, 3 do
        table.insert(self.front_select_items, wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/front_select_" .. i))
        table.insert(self.back_select_items, wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/back_select_" .. i))
    end
    -- 背景框文字
    self.front_text_items = {}
    self.back_text_items = {}
    for i = 1, 3 do
        table.insert(self.front_text_items, wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/qian_hou/front_select_" .. i))
        table.insert(self.back_text_items, wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/qian_hou/back_select_" .. i))
    end

    --切换阵型
    self.btn_switch_formation_type = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/btn_switch_formation_type")
    self.btn_switch_formation_type:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:SwitchFormationType_() end)

    --英雄队伍
    self.nation_current = SanNation.NONE
    self.heros_array = {}
    self.tab_nations = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/panel_heros/tab_nations")
    local function SwitchNation(event)
        self:SwitchNation_(event:GetData_int())
    end
    self.tab_nations:AddEventLua(Evt.Evt_Core_UI_Tab_Change, SwitchNation)

    self.box_heros = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/panel_heros/panel_heros/box_heros")
    self.box_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:SetHeroItem_(event) end)

    self.move_tmp = wolf.UnitUIMgr:GetUINode(self.ui, "move_tmp")
    self.move_tmp:Hide()

    self.panel_chariot = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_chariot")
    local btn_chariot = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn")
    btn_chariot:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:OpenChariotSelectsView() end)

    local panel_name = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "panel_name")

    local pos = panel_name:GetLocalPos()
    panel_name:SetAnchorPoint(cc.p(0.5,0.5))
    panel_name:SetLocalPos(cc.p(pos.x + panel_name:GetSize().x / 2,pos.y + panel_name:GetSize().y / 2))

    local changeAnchorPointToCenter = nil
        changeAnchorPointToCenter = function ( ui,size,p_size )
            local _size = size
            if not size then
                local pos = ui:GetLocalPos()
                pos.x = pos.x - p_size.x / 2
                pos.y = pos.y - p_size.y / 2
                if ui.GetSize then
                   size = ui:GetSize()
                else
                   size = ui:GetContentSize()
                end
                ui:SetLocalPos(cc.p(pos))
            end

            local count = ui:GetChildNum()
            local child = nil

            if _size then
                for i=1,count do
                    child = ui:GetChildAt(i - 1)
                    changeAnchorPointToCenter(child,nil,size)
                end
            end
        end 
        changeAnchorPointToCenter(panel_name,panel_name:GetSize())

    -- for 新手引导
    self.gyp_button = nil
end

function HeroFormationView:Start(tab_army)
    self:Show(tab_army)
end

function HeroFormationView:Over()
    self = nil
end

function HeroFormationView:Show(tab_army)
    if nil == self.ui then return end

    self.army_id_current = HeroFormationMgr.ARMY_ID_NONE
    self.formation_type_current = FormationType.TYPE_NONE
    self.nation_current = SanNation.NONE
    self.tab_army = tab_army and tab_army or -1

    self.heros_array = {}

    self:SetUI_()

    local function GetFormationInfo()
        HeroFormationMgr.GetFormationInfo(function() self:UpdateUI_() end)
    end

    if #HeroFormationMgr.heros_array <= 0 then
        HeroFormationMgr.GetHeroList(GetFormationInfo)
    else
        GetFormationInfo()
    end
end

function HeroFormationView:SetUI_()
    self:ClearFormationItems_()
    self.box_heros:SetItemNum(0)
end

function HeroFormationView:ClearFormationItems_()
    for i, formation_item in ipairs(self.formation_items_array) do
        formation_item:Dispose()
    end

    self.formation_items_array = {}
end

--刷新布阵页面
function HeroFormationView:UpdateUI_()
    if nil == self.ui or not self.ui:IsVisible() then return end

    self.tab_armies:InitTab(self.tab_army)
    self.tab_nations:InitTab(0)
    GuideMgr.CheckShow()

    self:RefreshRedPoint()
end

function HeroFormationView:RefreshRedPoint()
    -- 红点显示
    for i = 1, 3 do
        -- local tabUI = wolf.UnitUIMgr:GetUINode(self.tab_items, "Btn_army_" .. i .. "/hong")
        if #self.heros_array > 0 and HeroFormationMgr.HaveEmptyNode(i) then
            -- 判断是否加锁
            self:SetRpVisibleByIdx(i-1, false)
            if 1 == i then
                if UnLockMgr.GetUnLockState(UnLock.TEAM) then
                    self:SetRpVisibleByIdx(i-1, true)
                end
            elseif 2 == i then
                if UnLockMgr.GetUnLockState(UnLock.TEAM2) then
                    self:SetRpVisibleByIdx(i-1, true)
                end
            elseif 3 == i then
                if UnLockMgr.GetUnLockState(UnLock.TEAM3) then
                    self:SetRpVisibleByIdx(i-1, true)
                end
            end
        else
            self:SetRpVisibleByIdx(i-1, false)
        end
    end
end

-- 创建页签红点
function HeroFormationView:CreateTabRp()
    for k, tbtn in ipairs(self.tab_items) do
        local rp = display.newFrame()
        rp:SetFileInfo("Data/Art/UI_new/func_common_other.plist")
        rp:SetAnchorPoint(cc.p(0.5, 0.5))
        rp:SetFrame("common_ts_1")
        tbtn:AddChild(rp)
        rp:SetLocalPos(cc.p(tbtn:GetSize().x-15, tbtn:GetSize().y-15))
        rp:SetNodeName(self.rpName[k])
        rp:Hide()
    end
end

-- 设置红的显示
function HeroFormationView:SetRpVisibleByIdx(tab_idx, visible)
    local tbtn = self.tab_items[tab_idx+1]
    if tbtn then
        local rp = tbtn:GetChildByName(self.rpName[tab_idx+1]):SetVisible(visible)
    end
end

function HeroFormationView:SwitchArmy_(army_id)
    if self.army_id_current == army_id then return end
    if HeroFormationMgr.ARMY_ID_NONE == army_id then return end

    self:SendFormationInfoToServer_(self.army_id_current)

    self.army_id_current = army_id
    self.tab_army = army_id - 1

    self:RefreshFormation_()
    local data = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    data = data.chariotDto
    self:RefreshChariot(data)
    if SanNation.NONE ~= self.nation_current then
        self:RefreshHeros_(true)
    end
    if army_id == 2 then
        GuideMgr.CheckShow()
    end
    PageMgr.SetMgrStartArags("HeroFormationMgr", Common.Pack(self.tab_army))
end

function HeroFormationView:RefreshChariot( chariot_info )
    local panel_chariot = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_chariot")
    local img_icon = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn/panel/panel_chariot_icon/item")
    local img_plus = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn/img_plus")
    local panel_name = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "panel_name")
    local label = wolf.UnitUIMgr:GetUINode(panel_name, "label")
    local img_chariot = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn/panel/panel_chariot_icon/img_chariot")
    local img_border = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn/img_border")
    wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn/panel/panel_chariot_icon/root"):Hide()
    local btn_chariot = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn")
    btn_chariot:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() self:OpenChariotSelectsView() end)
    local label_limit = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn/label_limit")
    label_limit:Hide()
    local open = UnLockMgr.GetUnLockState(UnLock.ZCYC)

    if not open then
        local limit_text = UnLockMgr.GetUnLockDesc(UnLock.ZCYC)
        label:SetTextStr(limit_text)
        btn_chariot:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() MessageInfo.ShowMsgError(limit_text) end)
        img_chariot:Hide()
        img_icon:Hide()
        img_plus:Hide()
        label_limit:Show()
        return
    end

    if chariot_info then
         local name = chariot_info.name
        if chariot_info.lv > 0 then
            name = name .. "+" .. chariot_info.lv
        end
        img_border:Hide()
        
        local anc = img_chariot:GetAnchorPoint()
        
        local pos = self.o_pos
        local size = img_chariot:GetSize()
        if not pos then
            pos = img_chariot:GetLocalPos()
            self.o_pos = pos
        end
        local data = UIicon.ChariotFormationItemData(chariot_info)
        data.star = 0
        data.usename = false
        UIicon.SetIcon(img_chariot, data.type, data.pic)
        
        if anc.x ~= 0.5 then
            img_chariot:SetAnchorPoint(cc.p(0.5,0.5))
        end

        img_chariot:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
        data.pic = ""
        label:SetTextStr(name)
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariot_info.quality))
        img_icon:Show()
        UIicon.SetItem(img_icon,data)
        panel_name:Show()
        img_plus:Hide()
        img_chariot:Show()
    else
        img_border:Show()
        img_chariot:Hide()
        label:SetTextStr("chariot")
        label:SetTextTemplate("new_" .. Utils.GetColorByAptitude(1))
        panel_name:Show()
        img_icon:Hide()
        img_plus:Show()
    end
    local size = label:GetContentSize()
    size.x = size.x + 30
    UIHelper.SetUISize(panel_name,size.x,nil)
    -- label:SetLocalPos(cc.p(- label:GetContentSize().x / 2 + 8,label:GetLocalPos().y))
    -- local btn = wolf.UnitUIMgr:GetUINode(self.panel_chariot, "btn")
    -- panel_name:SetLocalPos(cc.p(btn:GetLocalPos().x + btn:GetSize().x / 2 - size.x / 2,panel_name:GetLocalPos().y))
end

function HeroFormationView:OpenChariotSelectsView( )
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)

        if UserDefine.MsgRecvOK == recv_data.state then
            local datas = {}
            for i=1,#recv_data.data do
                local data = recv_data.data[i]
                if not data.chipNum then
                    datas[#datas + 1] = data
                end
            end
            if #datas < 1 then
                MessageInfo.ShowMsgError("chariot_que_none_tip")
                return
            end
            local calback = function()
                local function GetFormationInfo()
                    HeroFormationMgr.GetFormationInfo(function()
                        local data = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
                        self:RefreshTitle_()
                        self:RefreshChariot(data.chariotDto)
                    end)
                end
                HeroFormationMgr.GetHeroList(GetFormationInfo)
            end
            PageMgr.OpenView("src.app.chariotQue.view.ChariotSelectView",{datas,calback},{self.army_id_current})
        else
            print(recv_data.data.msg)
        end
    end

    local ret = Network.Send_A("chariot@getPlayerChariotsList",{},recv)
    if ret == -1 then
    end
end

function HeroFormationView:RefreshArmy_()
    self:SendFormationInfoToServer_(self.army_id_current)

    self:RefreshFormation_()

    if SanNation.NONE ~= self.nation_current then
        self:RefreshHeros_(true)
    end
end

function HeroFormationView:SendFormationInfoToServer_(army_id)
    local formation_def = HeroFormationMgr.formation_data.army_formations_map[army_id]
    if nil == formation_def or false == formation_def.changed then return end

    local function OnFailed()
        if nil == self.ui or not self.ui:IsVisible() then return end
        if HeroFormationMgr.ARMY_ID_NONE == self.army_id_current then return end

        local army_id = self.army_id_current
        self.army_id_current = HeroFormationMgr.ARMY_ID_NONE
        if army_id - 1 == self.tab_armies:GetTab() then
            self:SwitchArmy_(army_id)
        else
            self.tab_armies:SetTab(army_id - 1)
        end
    end
    HeroFormationMgr.SetFormation(army_id, function(armyId) self:RefreshRedPoint(armyId) end, OnFailed)
end

function HeroFormationView:RefreshFormation_()
    if HeroFormationMgr.ARMY_ID_NONE == self.army_id_current then return end

    self:RefreshTitle_()
    self:RefreshRedPoint()

    local formation_def = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    if nil == formation_def then return end

    if formation_def.type ~= self.formation_type_current then
        self:ClearFormationItems_()
        self:CreateEmptyFormationItems_(formation_def.type)

        self.formation_type_current = formation_def.type
    end

    self:RefreshFormationItems_()
end

function HeroFormationView:RefreshTitle_()
    local formation_def = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    if nil == formation_def or false == formation_def.is_open then return end

    local nation = SanNation.NONE
    local hero_def = nil

    local is_same_nation = true

    local terrain_type = SanTerrain.NONE
    local terrain_value = 0

    if 3 > #formation_def.formation then is_same_nation = false end
    for _, hero_vid in pairs(formation_def.formation) do
        if HeroFormationMgr.HERO_VID_NONE == hero_vid or nil == hero_vid then
            is_same_nation = false
            break
        else
            hero_def = HeroFormationMgr.GetHeroDefByVid(hero_vid)
            if nil == hero_def then
                is_same_nation = false
                break
            end
            if SanNation.NONE == nation then
                nation = hero_def.nation
                terrain_type = hero_def.terrain_type
                terrain_value = terrain_value + hero_def.terrain_value
            else
                if nation == hero_def.nation then
                    terrain_type = hero_def.terrain_type
                    terrain_value = terrain_value + hero_def.terrain_value
                else
                    is_same_nation = false
                    break
                end
            end
        end
    end

    --上阵武将属性相同
    local label_terrain_info_1 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/label_info_1")
    local label_terrain_info_2 = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/label_info_2")
    if true == is_same_nation then
        label_terrain_info_1:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hero_formation_info_11") ..
        wolf.TranslateMgr:GetInstance():GetText(Utils.GetNationName(nation)))
        label_terrain_info_2:SetTextStr(wolf.TranslateMgr:GetInstance():GetText(Utils.GetTerrainName(terrain_type)) ..
        wolf.TranslateMgr:GetInstance():GetText("hero_formation_info_12"))
        label_terrain_info_2:SetTextTemplate("new_ts2")
    else --上阵武将属性不同
        label_terrain_info_1:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hero_formation_info_9"))
        label_terrain_info_2:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("hero_formation_info_10"))
        label_terrain_info_2:SetTextTemplate("new_common_24")
    end

    local fight_power = 0
    for _, hero_vid in pairs(formation_def.formation) do
         hero_def = HeroFormationMgr.GetHeroDefByVid(hero_vid)
         if nil ~= hero_def then
            fight_power = fight_power + hero_def.fight_power
        end
    end

    local function TransferFightPower(powerFight)
        --大于100万的显示
        if powerFight > 10000 then
            return math.floor(powerFight / 10000) .. wolf.TranslateMgr:GetInstance():GetText("hero_formation_info_13")
        else
            return math.floor(powerFight)
        end
    end
    -- local str = Utils.GetString("hero_formation_info_6") .. TransferFightPower(fight_power)
    -- wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/label_fight_power_info"):SetTextStr(str)
    wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/label_fight"):SetTextStr(Utils.NumberFormat(fight_power))
end

function HeroFormationView:CreateEmptyFormationItems_(formation_type)
    local pos_info = self.FORMATION_CONFIG[formation_type]
    if nil == pos_info then return end

    local formation_def = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    if nil == formation_def or false == formation_def.is_open then return end

    --底框
    if FormationType.TYPE_0 == formation_type then
        for _, v in ipairs(self.front_select_items) do
            v:SetIndex(1)
        end
        for _, v in ipairs(self.back_select_items) do
            v:SetIndex(0)
        end
        for _, v in ipairs(self.front_text_items) do
            v:SetIndex(0)
        end
        for _, v in ipairs(self.back_text_items) do
            v:SetIndex(1)
        end
    elseif FormationType.TYPE_1 == formation_type then
        for _, v in ipairs(self.front_select_items) do
            v:SetIndex(0)
        end
        for _, v in ipairs(self.back_select_items) do
            v:SetIndex(1)
        end
        for _, v in ipairs(self.front_text_items) do
            v:SetIndex(1)
        end
        for _, v in ipairs(self.back_text_items) do
            v:SetIndex(0)
        end
    end

    local formation_item = nil
    for i, pos in pairs(pos_info) do
        local formation_ui_item = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_hero/hero_" .. i)
        formation_item = require("src.app.heroFormation.view.HeroFormationItem").new()
        formation_item:Start(i, formation_ui_item)

        formation_item:SetHero(formation_def.formation[i])

        formation_item:GetNode():SetLocalPos(pos)
        formation_item:GetNode():SetSrcPos(pos)

        formation_item:SetPressListener(function(index) self:OnFormationItemsPress_(index) end)
        formation_item:SetMoveListener(function(index, pos) self:OnFormationItemsMove_(index, pos) end)
        formation_item:SetReleaseListener(function(index) self:OnFormationItemsRelease_(index) end)

        table.insert(self.formation_items_array, formation_item)
    end
end

function HeroFormationView:RefreshFormationItems_()
    local formation_def = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    if nil == formation_def or false == formation_def.is_open then return end

    for i, formation_item in pairs(self.formation_items_array) do
        formation_item:SetHero(formation_def.formation[i])
    end
end

function HeroFormationView:OnFormationItemsPress_(index)
    local formation_item = self.formation_items_array[index]

    self.formation_moving = index
    self.formation_target = index

    --层级最高
    formation_item:GetNode():GetParent():AddChild(formation_item:GetNode())
end

function HeroFormationView:OnFormationItemsMove_(index, pos)
    local node = self.formation_items_array[index]:GetNode()
    local rect = node:GetRect()
    pos.x = pos.x + rect.w / 2 * node:GetWorldScale().x
    pos.y = pos.y + rect.h / 2 * node:GetWorldScale().y
    self.formation_target = self:CheckFormationItemTarget(pos)

    for index, formation_item in ipairs(self.formation_items_array) do
        if index == self.formation_target then
            self:SetHighlight(true, index)
        else
            self:SetHighlight(false, index)
        end
    end
end

function HeroFormationView:CheckFormationItemTarget(pos)
    local size = nil
    local pos_1 = nil
    local pos_2 = nil
    local select_items = nil
    if 0 == self.formation_type_current then
        select_items = self.front_select_items
    elseif 1 == self.formation_type_current then
        select_items = self.back_select_items
    end
    for index, formation_item in ipairs(select_items) do
        size = formation_item:GetSize()
        size.x = size.x * formation_item:GetWorldScale().x
        size.y = size.y * formation_item:GetWorldScale().y
        pos_1 = formation_item:GetWorldPos()
        pos_2 = cc.pAdd(pos_1, size)
        if pos.x >= pos_1.x and pos.x <= pos_2.x and pos.y >= pos_1.y and pos.y <= pos_2.y then
            return index
        end
    end
    return -1
end

function HeroFormationView:OnFormationItemsRelease_(index)
    for index, formation_item in ipairs(self.formation_items_array) do
        self:SetHighlight(false, index)
    end

    local formation_def = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    if nil == formation_def then return end

    --下阵
    if -1 == self.formation_target then
        local hero_def = HeroFormationMgr.GetHeroDefByVid(formation_def.formation[self.formation_moving])
        if nil ~= hero_def then
            hero_def.army_id = HeroFormationMgr.ARMY_ID_NONE
        end

        -- 英雄下阵
        self:HeroOffline(formation_def.formation[self.formation_moving])

        formation_def.formation[index] = HeroFormationMgr.HERO_VID_NONE

        formation_def.changed = true
    --放入空的位置或者交换位置
    elseif self.formation_target ~= self.formation_moving then
        local hero_vid = formation_def.formation[self.formation_target]
        formation_def.formation[self.formation_target] = formation_def.formation[self.formation_moving]
        formation_def.formation[self.formation_moving] = hero_vid

        formation_def.changed = true
    end

    self.formation_moving = -1
    self.formation_target = -1

    self:RefreshArmy_()

    for i = 1, 3 do
        local temItem1 = "panel_duiwu/panel_hero/front_light_" .. i
        local temItem2 = "panel_duiwu/panel_hero/back_light_" .. i
        temItem1 = wolf.UnitUIMgr:GetUINode(self.ui, temItem1)
        temItem2 = wolf.UnitUIMgr:GetUINode(self.ui, temItem2)
        temItem1:GetParent():AddChild(temItem1)
        temItem2:GetParent():AddChild(temItem2)
    end
end

function HeroFormationView:SetHighlight(highlight, index)
    local light_item = ""
    if 0 == self.formation_type_current then
        light_item = "front_light_"
    elseif 1 == self.formation_type_current then
        light_item = "back_light_"
    end
    light_item = "panel_duiwu/panel_hero/" .. light_item .. index
    if highlight then
        local highlight_item = wolf.UnitUIMgr:GetUINode(self.ui, light_item)
        highlight_item:Show()
    else
        local unHightLight_item = wolf.UnitUIMgr:GetUINode(self.ui, light_item)
        unHightLight_item:Hide()
    end
end

--切换阵型
function HeroFormationView:SwitchFormationType_()
    local formation_def = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    if nil == formation_def then return end

    local formation_type_num = 0
    for _, _ in pairs(self.FORMATION_CONFIG) do
        formation_type_num = formation_type_num + 1
    end
    formation_def.type = (formation_def.type + 1) % formation_type_num

    formation_def.changed = true

    self:RefreshFormation_()

    self:SendFormationInfoToServer_(self.army_id_current)
end

--英雄列表
function HeroFormationView:SwitchNation_(nation)
    if self.nation_current == nation then return end
    if SanNation.NONE == nation then return end

    for i = 0, 4 do
        if nation == i then
            wolf.UnitUIMgr:GetUINode(self.tab_nations:GetTabControl(i), "container_icon"):SetIndex(0)
            wolf.UnitUIMgr:GetUINode(self.tab_nations:GetTabControl(i), "container_label"):SetIndex(0)
        else
            wolf.UnitUIMgr:GetUINode(self.tab_nations:GetTabControl(i), "container_icon"):SetIndex(1)
            wolf.UnitUIMgr:GetUINode(self.tab_nations:GetTabControl(i), "container_label"):SetIndex(1)
        end
    end

    self.nation_current = nation

    self:RefreshHeros_(false)
end

function HeroFormationView:RefreshHeros_(holdProg)
    if SanNation.NONE == self.nation_current then return end

    self.heros_array = {}
    for _, hero_def in ipairs(HeroFormationMgr.heros_array) do
        if SanNation.ALL == self.nation_current or hero_def.nation == self.nation_current then
            if HeroFormationMgr.ARMY_ID_NONE == hero_def.army_id then --如果已经上阵，就不要显示了
                table.insert(self.heros_array, hero_def)
            end
        end
    end

    --英雄排序规则
    local function SortFunc(hero_def_a, hero_def_b)
        if hero_def_a.quality_lv > hero_def_b.quality_lv then --品级
            return true
        elseif hero_def_a.quality_lv == hero_def_b.quality_lv then
            if hero_def_a.lv > hero_def_b.lv then --等级
                return true
            elseif hero_def_a.lv == hero_def_b.lv then
                if hero_def_a.aptitude > hero_def_b.aptitude then --资质
                    return true
                elseif hero_def_a.aptitude == hero_def_b.aptitude then
                    if hero_def_a.fight_power > hero_def_b.fight_power then --战斗力
                        return true
                    elseif hero_def_a.fight_power == hero_def_b.fight_power then
                        return hero_def_a.hero_id < hero_def_b.hero_id --id从小到大
                    else
                        return false
                    end
                else
                    return false
                end
            else
                return false
            end
        else
            return false
        end
    end
    table.sort(self.heros_array, SortFunc)

    local prog = holdProg and self.box_heros:GetCurScroll() or 0
    self.box_heros:SetItemNum(#self.heros_array)
    self.box_heros:SetCurScroll(prog)
end

function HeroFormationView:SetHeroItem_(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex()

    local hero_def = self.heros_array[index + 1]
    if nil == hero_def then return end

    -- 设置每一个item
    self:SetHeroItemUI(ui, hero_def)

    -- for 新手引导 gyp
    if 32 == hero_def.hero_id then
        self.gyp_button = ui
    end

    local move_item = wolf.UnitUIMgr:GetUINode(ui, "move")
    move_item:AddEventLua(Evt.Evt_Core_UI_Move_Press, function() self:OnMoveItemPress_(hero_def) end)
    move_item:AddEventLua(Evt.Evt_Core_UI_Move_Move, function(event) self:OnMoveItemMove_(event:GetData_pos()) end)
    move_item:AddEventLua(Evt.Evt_Core_UI_Move_Release, function() self:OnMoveItemRelease_(hero_def.hero_vid) end)
end

-- 设置每一个item
function HeroFormationView:SetHeroItemUI(ui, hero_def)
    UIicon.SetItem(wolf.UnitUIMgr:GetUINode(ui, "move/hero"), UIicon.HeroFormationAvatar(hero_def), nil)
    local ui_name = wolf.UnitUIMgr:GetUINode(ui, "move/name")
    local img_juexing = wolf.UnitUIMgr:GetUINode(ui, "move/img_juexing")
    local name = ""
    if hero_def.quality_lv == 1 then
        name = hero_def.name
    else
        name = hero_def.name .. "+" .. hero_def.quality_lv - 1
    end
    img_juexing:SetVisible(hero_def.isJuexing~=0)
    ui_name:SetTextStr(name)
    ui_name:SetTextTemplate("new_" .. Utils.GetQuality(hero_def.quality))
    -- wolf.UnitUIMgr:GetUINode(ui, "move/quality_bg"):SetIndex(hero_def.quality - 1)
    wolf.UnitUIMgr:GetUINode(ui, "move/quality_bg/img_line"):SetImageInfo("common_buzhen_xian"..hero_def.quality)
    wolf.UnitUIMgr:GetUINode(ui, "move/quality_bg/img_bg"):SetImageInfo("common_buzhen_di"..hero_def.quality)
    wolf.UnitUIMgr:GetUINode(ui, "move/nation"):SetImageInfo(Utils.GetNationIcon(hero_def.nation))
    wolf.UnitUIMgr:GetUINode(ui, "move/type"):SetImageInfo(Utils.GetHeroArms(hero_def.role))
end

function HeroFormationView:OnMoveItemPress_(hero_def)
    --初始化self.move
    self:SetHeroItemUI(self.move_tmp, hero_def)
end

function HeroFormationView:OnMoveItemMove_(pos)
    self.move_tmp:Show()
    self.move_tmp:SetWorldPos(pos)
    local rect = self.move_tmp:GetRect()
    pos.x = pos.x + rect.w / 2 * self.move_tmp:GetWorldScale().x
    pos.y = pos.y + rect.h / 2 * self.move_tmp:GetWorldScale().y
    self.formation_target = self:CheckFormationItemTarget(pos)

    for i = 1, #self.front_select_items do
        if i == self.formation_target then
            self:SetHighlight(true, i)
        else
            self:SetHighlight(false, i)
        end
    end
end

function HeroFormationView:OnMoveItemRelease_(heroVid)
    self.move_tmp:Hide()
    for i = 1, #self.front_select_items do
        self:SetHighlight(false, i)
    end

    local formation_def = HeroFormationMgr.formation_data.army_formations_map[self.army_id_current]
    if nil == formation_def then return end

    --放入空的位置或者交换位置
    if -1 ~= self.formation_target then
        
        local selectBlack = true
        --新手引导做判断
        if nil ~= HeroFormationMgr.GetHeroDefByVid(formation_def.formation[self.formation_target]) then
            selectBlack = false
        end

        -- 英雄下阵
        if false == selectBlack then
            self:HeroOffline(formation_def.formation[self.formation_target])
        end

        --在新手引导的过程中选择了武将
        if true == GuideMgr.IsInDragHuaXiong() and false == selectBlack then
            self.formation_target = -1
            MessageInfo.ShowMsgError("hero_formation_xinshouyindao")
            return
        end
        
        local hero_def = HeroFormationMgr.GetHeroDefByVid(heroVid)
        if nil ~= hero_def then
            hero_def.army_id = self.army_id_current
        end

        local anthor_hero_def = HeroFormationMgr.GetHeroDefByVid(formation_def.formation[self.formation_target])
        if nil ~= anthor_hero_def then
            anthor_hero_def.army_id = HeroFormationMgr.ARMY_ID_NONE
        end
        formation_def.formation[self.formation_target] = heroVid

        formation_def.changed = true

        self:RefreshArmy_()
        -- GuideMgr.CheckShow(false, true)
    end
    self.formation_target = -1
end

function HeroFormationView:HeroOffline(heroVid)
    -- RedPointMgr.OnHeroLeaveLine(heroVid)
end

function HeroFormationView:OnClickArmy2()
    self.tab_armies:SetTab(1)
end

function HeroFormationView:GetTabButton(index)
    return self.tab_items[index]
end

return HeroFormationView
