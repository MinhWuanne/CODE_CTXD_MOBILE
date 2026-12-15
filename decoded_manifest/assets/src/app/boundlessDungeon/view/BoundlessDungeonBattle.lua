local BoundlessDungeonBattle = class("BoundlessDungeonBattle")

function BoundlessDungeonBattle:ctor()
    self.root = wolf.UnitUIMgr:GetUINode(BoundlessDungeonMgr.ui_layout, "Layout_battle/root")
    self.root:Show()

    self.box_self_heros = wolf.UnitUIMgr:GetUINode(self.root, "panel_hero/box_heros_self")
    self.box_self_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()

        self:_UpdateSelfHeroItem(item, index)
    end)

    self.box_other_heros = wolf.UnitUIMgr:GetUINode(self.root, "panel_hero/box_heros_other")
    self.box_other_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()

        self:_UpdateOtherHeroItem(item, index)
    end)

    local btn_battle = wolf.UnitUIMgr:GetUINode(self.root, "panel_duiwu/battle")
    btn_battle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(event)
        local count = 0
        for idx = 1, 6 do
            if self.DataArmyPos[idx].heroId ~= nil and self.DataArmyPos[idx].uniqueId == "" then
                if end_pos ~= idx then
                    count = count + 1
                end
            end
        end
        --
        if count > 0 then
            BoundlessDungeonMgr.SendStartBattle(self.chapter, self.level)
        else
            PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonTips", Common.Pack(self.chapter, self.level), Common.Pack(nil), false)
        end
    end)

    self.panel_move = wolf.UnitUIMgr:GetUINode(self.root, "panel_move")
    self.move_parent = nil
    --
    self.army_items = {}
    for idx = 1, 6 do
        self.army_items[idx] = wolf.UnitUIMgr:GetUINode(self.root, "panel_duiwu/panel_self/army_hero_" .. idx)
    end
    self.army_target = -1
    self.army_selected = true
    --
    self.DataArmy = {}
    self.DataArmyPos = {}
end

function BoundlessDungeonBattle:Start(chapter, level)
    self.chapter = chapter
    self.level = level

    BoundlessDungeonMgr.SendGetBattleInfo(chapter, level, function()
        self:_Display()
    end)

    for index = 1, 6 do
        self:_UpdateEnemysItem(wolf.UnitUIMgr:GetUINode(self.root, "panel_duiwu/panel_other/army_hero_" .. index), nil)
    end
end

function BoundlessDungeonBattle:Over()
    self.root:Hide()
end

function BoundlessDungeonBattle:_Display()
    UITitle.SetTitleUIBack(function ( ... )
        BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Info, self.chapter, self.level)
    end)

    -- 限制条件
    wolf.UnitUIMgr:GetUINode(self.root, "label_title"):SetTextStr(BoundlessDungeonMgr.DataInfo.passLimit)

    --
    --wolf.UnitUIMgr:GetUINode(self.root, "panel_duiwu/panel_other/label_num"):SetTextStr(math.floor(BoundlessDungeonMgr.DataBattle.defender.fightPower))
    for key, value in ipairs(BoundlessDungeonMgr.DataBattle.defender.generals[1]) do
        local index = value.location
        self:_UpdateEnemysItem(wolf.UnitUIMgr:GetUINode(self.root, "panel_duiwu/panel_other/army_hero_" .. index), value)
    end

    -- 处理上阵列表
    self.DataArmyPos = {}
    for idx = 1, 6 do
        table.insert(self.DataArmyPos, {})
    end
    for key, value in ipairs(BoundlessDungeonMgr.DataBattle.attacker.generals[1]) do
        local data = clone(value)
        for lkey, lvalue in ipairs(BoundlessDungeonMgr.DataArmy.myHeros) do
            if tonumber(data.heroId) == tonumber(lvalue.heroId) and data.uniqueId ~= "" then
                data.heroVid = lvalue.heroVid
                data.quality = lvalue.quality
                if lvalue.isJuexing == 0 then
                    data.isJuexing = false
                else
                    data.isJuexing = true
                end
            end
        end
        for lkey, lvalue in ipairs(BoundlessDungeonMgr.DataArmy.helpHeros) do
            if tonumber(data.heroId) == tonumber(lvalue.heroId) and data.uniqueId == "" then
                data.armyId = lvalue.armyId
                if lvalue.isJuexing == 0 then
                    data.isJuexing = false
                else
                    data.isJuexing = true
                end
            end
        end
        self.DataArmyPos[value.location] = data
    end

    self:_UpdateArmysList()
    --
    GuideMgr.CheckShow()
end

function BoundlessDungeonBattle:_UpdateArmysList()
    -- 处理拥有的英雄列表
    self.DataArmy.myHeros = {}
    for key, value in ipairs(BoundlessDungeonMgr.DataArmy.myHeros) do
        local worked = false
        for idx = 1, 6 do
            local data = self.DataArmyPos[idx]
            if data.heroId ~= nil and tonumber(data.heroId) == tonumber(value.heroId) and data.uniqueId ~= "" then
                worked = true
                break
            end
        end
        local data = clone(value)
        data.uniqueId = BoundlessDungeonMgr.DataBattle.attacker.playerInfo.uniqueId
        data.isWorked = worked
        table.insert(self.DataArmy.myHeros, data)
    end
    self.DataArmy.helpHeros = {}
    for key, value in ipairs(BoundlessDungeonMgr.DataArmy.helpHeros) do
        local worked = false
        for idx = 1, 6 do
            local data = self.DataArmyPos[idx]
            if data.heroId ~= nil and tonumber(data.heroId) == tonumber(value.heroId) and data.uniqueId == "" then
                worked = true
                break
            end
        end
        local data = clone(value)
        data.uniqueId = ""
        data.isWorked = worked
        table.insert(self.DataArmy.helpHeros, data)
    end
    --
    self:_UpdateSelfHeros()
    self:_UpdateOtherHeros()
    --
    --wolf.UnitUIMgr:GetUINode(self.root, "panel_duiwu/panel_self/label_num"):SetTextStr(math.floor(BoundlessDungeonMgr.DataBattle.attacker.fightPower))
    for index = 1, 6 do
        self:_UpdateArmysItem(self.army_items[index], index)
    end
end

function BoundlessDungeonBattle:_CheckArmysList(start_type, start_pos, end_pos)
    local haa_change = false
    end_pos = self.army_target

    if   start_type == 3 then
        if end_pos ~= -1 then
            local temp = self.DataArmyPos[start_pos]
            self.DataArmyPos[start_pos] = self.DataArmyPos[end_pos]
            self.DataArmyPos[end_pos] = temp
            --
            haa_change = true
            self:_UpdateArmysItem(self.army_items[start_pos], start_pos)
            self:_UpdateArmysItem(self.army_items[end_pos], end_pos)
        else
            -- 判断剩余上阵武将数
            local count = 0
            for idx = 1, 6 do
                if self.DataArmyPos[idx].heroId ~= nil then
                    count = count + 1
                end
            end

            if count > 1 then
                self.DataArmyPos[start_pos] = {}
                haa_change = true
                self:_UpdateArmysList()
            else
                MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_battle_error_3"))
            end
        end
    elseif start_type == 1 then
        if end_pos ~= -1 then
            -- 判断剩余上阵自己武将数
            local count = 0
            for idx = 1, 6 do
                if self.DataArmyPos[idx].heroId ~= nil and self.DataArmyPos[idx].uniqueId ~= "" then
                    if end_pos ~= idx then
                        count = count + 1
                    end
                end
            end

            if count < 3 then
                self.DataArmyPos[end_pos] = self.DataArmy.myHeros[start_pos]
                haa_change = true
                self:_UpdateArmysList()
            else
                MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_battle_error_1"))
            end
        end
    elseif start_type == 2 then
        if end_pos ~= -1 then
            -- 判断剩余上阵援助武将数
            local count = 0
            for idx = 1, 6 do
                if self.DataArmyPos[idx].heroId ~= nil and self.DataArmyPos[idx].uniqueId == "" then
                    if end_pos ~= idx then
                        count = count + 1
                    end
                end
            end

            if count < 1 then
                self.DataArmyPos[end_pos] = self.DataArmy.helpHeros[start_pos]
                haa_change = true
                self:_UpdateArmysList()
            else
                MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_battle_error_2"))
            end
        end
    end

    self.army_target = -1

    if haa_change then
        local heros = ""
        local helpers = ""
        for idx = 1, 6 do
            local data = self.DataArmyPos[idx]
            if data.heroId ~= nil then
                if data.uniqueId == "" then
                    if data.armyId ~= nil then
                        helpers = tostring(idx) .. "," .. tostring(data.armyId)
                    end
                else
                    if data.heroVid ~= nil then
                        heros = heros .. tostring(idx) .. "," .. tostring(data.heroVid) .. ";"
                    end
                end
            end
        end
        BoundlessDungeonMgr.SendSetBattleInfo(self.chapter, self.level, heros, helpers, function ( ... )
            GuideMgr.CheckShow(nil, true)
        end)
    end
end

function BoundlessDungeonBattle:_CheckArmyItemTarget(pos)
    local size = nil
    local pos_1 = nil
    local pos_2 = nil

    for index, item in ipairs(self.army_items) do
        size = item:GetSize()
        pos_1 = item:GetWorldPos()
        pos_2 = cc.pAdd(pos_1, size)
        if pos.x >= pos_1.x and pos.x <= pos_2.x and pos.y >= pos_1.y and pos.y <= pos_2.y then
            return index
        end
    end

    return -1
end

function BoundlessDungeonBattle:_UpdateSelfHeros()
    self.box_self_heros:SetItemNum(#self.DataArmy.myHeros)
end

function BoundlessDungeonBattle:_UpdateSelfHeroItem(item, index)
    local hero_info = self.DataArmy.myHeros[index]

    local default_item = wolf.UnitUIMgr:GetUINode(item, "panel_default")
    local move_item = wolf.UnitUIMgr:GetUINode(item, "panel_move/move")
    local move_item_panel = wolf.UnitUIMgr:GetUINode(move_item, "panel")
    local img_invaild = wolf.UnitUIMgr:GetUINode(item, "label_invaild")
    local img_worked = wolf.UnitUIMgr:GetUINode(item, "label_worked")

    if hero_info.canUse == false then
        move_item:SetTouchable(false)
        img_invaild:Show()
        img_worked:Hide()
    elseif hero_info.isWorked == true then
        move_item:SetTouchable(false)
        img_invaild:Hide()
        img_worked:Show()
    else
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Press, function()
            self.move_parent = move_item:GetParent()
            local deltaPos = move_item:GetWorldPos()
            self.panel_move:AddChild(move_item)
            self.panel_move:SetWorldPos(deltaPos)
            self.army_target = -1
        end)
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Move, function(event)
            move_item_panel:Show()
            --
            local pos = event:GetData_pos()
            local rect = move_item:GetRect()
            pos.x = pos.x + rect.w / 2
            pos.y = pos.y + rect.h / 2
            self.army_target = self:_CheckArmyItemTarget(pos)
            self:_UpdateArmysHighlight(self.army_target)
            self.army_selected = false
        end)
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Release, function()
            move_item_panel:Hide()
            --
            self.move_parent:AddChild(move_item)
            self.move_parent = nil
            self:_UpdateArmysHighlight(-1)
            if self.army_selected then
                self:_ShowHeroInfo(self:_GetHeroDefById(hero_info.heroId, hero_info.name, hero_info.quality, hero_info.isJuexing), true)
                self.army_target = -1
            else
                self:_CheckArmysList(1, index)
                self.army_selected = true
            end
        end)

        move_item:SetTouchable(true)
        img_invaild:Hide()
        img_worked:Hide()
    end

    self:_UpdateHeroItem(default_item, self:_GetHeroDefById(hero_info.heroId, hero_info.name, hero_info.quality, hero_info.isJuexing))
    self:_UpdateHeroItem(move_item_panel, self:_GetHeroDefById(hero_info.heroId, hero_info.name, hero_info.quality, hero_info.isJuexing))
end

function BoundlessDungeonBattle:_UpdateOtherHeros()
    self.box_other_heros:SetItemNum(#self.DataArmy.helpHeros)
end

function BoundlessDungeonBattle:_UpdateOtherHeroItem(item, index)
    local hero_info = self.DataArmy.helpHeros[index]

    local default_item = wolf.UnitUIMgr:GetUINode(item, "panel_default")
    local move_item = wolf.UnitUIMgr:GetUINode(item, "panel_move/move")
    local move_item_panel = wolf.UnitUIMgr:GetUINode(move_item, "panel")
    local img_invaild = wolf.UnitUIMgr:GetUINode(item, "label_invaild")
    local img_worked = wolf.UnitUIMgr:GetUINode(item, "label_worked")

    if hero_info.canUse == false then
        move_item:SetTouchable(false)
        img_invaild:Show()
        img_worked:Hide()
    elseif hero_info.isWorked == true then
        move_item:SetTouchable(false)
        img_invaild:Hide()
        img_worked:Show()
    else
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Press, function()
            self.move_parent = move_item:GetParent()
            local deltaPos = move_item:GetWorldPos()
            self.panel_move:AddChild(move_item)
            self.panel_move:SetWorldPos(deltaPos)
            self.army_target = -1
        end)
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Move, function(event)
            move_item_panel:Show()
            --
            local pos = event:GetData_pos()
            local rect = move_item:GetRect()
            pos.x = pos.x + rect.w / 2
            pos.y = pos.y + rect.h / 2
            self.army_target = self:_CheckArmyItemTarget(pos)
            self:_UpdateArmysHighlight(self.army_target)
            self.army_selected = false
        end)
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Release, function()
            move_item_panel:Hide()
            --
            self.move_parent:AddChild(move_item)
            self.move_parent = nil
            self:_UpdateArmysHighlight(-1)
            if self.army_selected then
                if GuideMgr.inGuide == false then
                    self:_ShowHeroInfo(self:_GetHeroDefById(hero_info.heroId, hero_info.name, hero_info.quality, hero_info.isJuexing), false)
                end
                self.army_target = -1
            else
                self:_CheckArmysList(2, index)
                self.army_selected = true
            end
        end)

        move_item:SetTouchable(true)
        img_invaild:Hide()
        img_worked:Hide()
    end

    self:_UpdateHeroItem(default_item, self:_GetHeroDefById(hero_info.heroId, hero_info.name))
    self:_UpdateHeroItem(move_item_panel, self:_GetHeroDefById(hero_info.heroId, hero_info.name))
end

function BoundlessDungeonBattle:_UpdateArmysItem(item, index)
    local hero_info = self.DataArmyPos[index]

    local panel_move = wolf.UnitUIMgr:GetUINode(item, "panel_move")
    local img_added = wolf.UnitUIMgr:GetUINode(item, "img")
    local move_item = wolf.UnitUIMgr:GetUINode(panel_move, "hero_move/move")

    if hero_info ~= nil and hero_info.heroId ~= nil then
        panel_move:Show()
        img_added:Hide()

        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Press, function()
            self.move_parent = move_item:GetParent()
            local deltaPos = move_item:GetWorldPos()
            self.panel_move:AddChild(move_item)
            self.panel_move:SetWorldPos(deltaPos)
            self.army_target = -1
        end)
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Move, function(event)
            local pos = event:GetData_pos()
            local rect = move_item:GetRect()
            pos.x = pos.x + rect.w / 2
            pos.y = pos.y + rect.h / 2
            self.army_target = self:_CheckArmyItemTarget(pos)
            self:_UpdateArmysHighlight(self.army_target)
        end)
        move_item:AddEventLua(Evt.Evt_Core_UI_Move_Release, function()
            self.move_parent:AddChild(move_item)
            self.move_parent = nil
            self:_UpdateArmysHighlight(-1)
            self:_CheckArmysList(3, index)
        end)

        self:_UpdateHeroItem(move_item, self:_GetHeroDefById(hero_info.heroId, hero_info.name, hero_info.quality, hero_info.isJuexing))

        if hero_info.uniqueId == "" then
            wolf.UnitUIMgr:GetUINode(move_item, "label_other"):Show()
        else
            wolf.UnitUIMgr:GetUINode(move_item, "label_other"):Hide()
        end
    else
        panel_move:Hide()
        img_added:Show()

        move_item:RemoveEventLua(Evt.Evt_Core_UI_Move_Press)
        move_item:RemoveEventLua(Evt.Evt_Core_UI_Move_Move)
        move_item:RemoveEventLua(Evt.Evt_Core_UI_Move_Release)
    end
end

function BoundlessDungeonBattle:_UpdateArmysHighlight(index)
    for l_index, l_item in ipairs(self.army_items) do
        local front_light = wolf.UnitUIMgr:GetUINode(l_item, "front_light")
        if l_index == index then
            front_light:Show()
        else
            front_light:Hide()
        end
    end
end

function BoundlessDungeonBattle:_UpdateEnemysItem(item, hero_info)
    local panel_move = wolf.UnitUIMgr:GetUINode(item, "panel_move")
    local btn_select = wolf.UnitUIMgr:GetUINode(item, "btn_select")

    if hero_info ~= nil then
        panel_move:Show()
        btn_select:Show()

        wolf.UnitUIMgr:GetUINode(item, "panel_move/hero_move/move"):SetTouchable(false)
        self:_UpdateHeroItem(wolf.UnitUIMgr:GetUINode(item, "panel_move/hero_move/move"), self:_GetHeroDefById(hero_info.heroId, hero_info.name))

        btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
            self:_ShowHeroInfo(self:_GetHeroDefById(hero_info.heroId, hero_info.name), false)
        end)
    else
        panel_move:Hide()
        btn_select:Hide()
    end
end

function BoundlessDungeonBattle:_GetHeroDefById(hero_id, name, quality_lv, is_juexing)
    local hero_info = clone(Config.tHERO_ID[tostring(hero_id)])
    if hero_info == nil then
        print("----->BoundlessDungeonBattle:_GetHeroDefById() error:" .. tostring(hero_id))
    end
    hero_info.id         = tonumber(hero_info.id)
    hero_info.hero_id    = tonumber(hero_info.id)
    hero_info.quality    = tonumber(hero_info.aptitude)
    hero_info.star       = tonumber(hero_info.star)
    hero_info.nation     = tonumber(hero_info.nation)
    hero_info.role       = tonumber(hero_info.role)
    hero_info.batch      = 0
    hero_info.name       = name or ""
    hero_info.quality_lv = quality_lv or 1
    if is_juexing ~= nil then
        if not is_juexing or is_juexing == 0 then
            hero_info.isJuexing  = false
        else
            hero_info.isJuexing  = true
        end
    else
        hero_info.isJuexing  = false
    end
    return hero_info
end

function BoundlessDungeonBattle:_UpdateHeroItem(item, hero_info)
    local ui_name = wolf.UnitUIMgr:GetUINode(item, "name")
    local name = ""
    if hero_info.quality_lv == 1 then
        name = hero_info.name
    else
        name = hero_info.name .. "+" .. tostring(hero_info.quality_lv - 1)
    end
    name = string.format('<FONT "template"="%s" "size"="20">%s</FONT>', "new_" .. Utils.GetQuality(hero_info.quality), name)
    name = string.format('<FRAME "file"="%s" "scale"=0.5>%s</FRAME>%s', "Data/Art/UI_new/func_common_other.plist", Utils.GetHeroArms(hero_info.role), name)
    ui_name:SetTextStr(name)
    --
    local data = UIicon.CreateItemData()
    data.mode    = 1
    data.type    = 102
    data.id      = hero_info.id
    data.name    = hero_info.name
    data.pic     = hero_info.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = hero_info.quality
    data.qual    = hero_info.quality_lv
    data.star    = hero_info.star
    data.sign    = 0
    data.nation  = hero_info.nation
    data.army    = hero_info.role
    data.point   = false
    data.usename = false
    data.tip     = false
    data.btn     = false
    UIicon.SetItem(wolf.UnitUIMgr:GetUINode(item, "hero"), data, nil)
    --
    local temp_node = wolf.UnitUIMgr:GetUINode(item, "img_juexing")
    if temp_node ~= nil then temp_node:SetVisible(hero_info.isJuexing) end
    temp_node = wolf.UnitUIMgr:GetUINode(item, "quality_bg")
    if temp_node ~= nil then temp_node:SetIndex(hero_info.quality - 1) end
    temp_node = wolf.UnitUIMgr:GetUINode(item, "nation")
    if temp_node ~= nil then temp_node:SetImageInfo(Utils.GetNationIcon(hero_info.nation)) end
end

function BoundlessDungeonBattle:_ShowHeroInfo(hero_info, is_self)
    local call_back = function ()
        UITitle.SetTitleUIBack(function ( ... )
            BoundlessDungeonMgr.ShowView(BoundlessDungeonViewType.View_Info, self.chapter, self.level)
        end)
    end
    PageMgr.OpenView("src.app.boundlessDungeon.view.BoundlessDungeonHero", Common.Pack(self.chapter, self.level, hero_info, is_self, call_back), Common.Pack(nil), false)
end

return BoundlessDungeonBattle