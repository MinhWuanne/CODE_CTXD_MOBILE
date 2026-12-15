local SecretArenaBattleView = class("SecretArenaBattleView")

function SecretArenaBattleView:ctor(ui)
    self.ui = ui

    self.box_self_heros = wolf.UnitUIMgr:GetUINode(self.ui, "panel_hero/box_heros_self")
    self.btn_battle = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/battle")
    self.btn_switch_formation_type = wolf.UnitUIMgr:GetUINode(self.ui, "btn_switch_formation_type")
    self.panel_move = wolf.UnitUIMgr:GetUINode(self.ui, "panel_move")

    self.box_self_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:_UpdateSelfHeroItem(event)
    end)

    self.btn_battle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        PageMgr.CloseView()
        SecretArenaMgr.StartBattle(self.defUid, self.defRank, SecretArenaMgr.FIGHT_TYPE.COMMON, self.isKing)
    end)
    self.btn_switch_formation_type:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local locations = self:_SetValidItems()
        local armys = {}
        self.previewData.attacker.generals[1] = {}
        for i,v in ipairs(self.previewInfo) do
            if v.uniqueId then
                local idx = #self.previewData.attacker.generals[1] + 1
                self.previewData.attacker.generals[1][idx] = v
                armys[#armys + 1] = self:_GetHeroVidByHeroId(v.heroId)
                v.location = locations[idx]
            end
        end
        local temp = locations
        locations = {}
        for i=1,#self.previewData.attacker.generals[1] do
            locations[i] = temp[i]
        end
        -- for i=1,#self.previewData.attacker.generals[1] do
        --     local temp = self.previewInfo[self.previewData.attacker.generals[1][i].location]
        --     if temp.level then
        --         self.previewData.attacker.generals[1][i] = temp
        --         armys[#armys + 1] = self:_GetHeroVidByHeroId(self.previewData.attacker.generals[1][i].heroId)
        --     else
        --         self.previewData.attacker.generals[1][i] = temp
        --     end
        --     -- self.previewData.attacker.generals[1][i].location = locations[i]
            
        -- end
        self:SendSetBattleInfo(armys,locations)
        self:UpdateUI()
    end)

    self.move_parent = nil
    --
    self.army_items = {}
    self.valid_items = {}
    for idx = 1, 6 do
        self.army_items[idx] = wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_self/army_hero_" .. idx)
    end
    self.army_target = -1
    self.is_in_army_ui = false
    self.army_selected = true
    --
    self.armyHeros = {}
    self.previewData = {}
end

function SecretArenaBattleView:Start(defUid, defRank, isKing)
	self.defUid = defUid
	self.defRank = defRank
	self.isKing = isKing or false

    SecretArenaMgr.GetFormationInfo(defUid, defRank, isKing, function(armyHeros, previewData)
    	self.armyHeros = armyHeros
    	self.previewData = previewData
    	self:UpdateUI()
        self.ui:Show()
    end)

    for index = 1, 6 do
        self:UpdateEnemysItem(wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_other/army_hero_" .. index), nil)
    end
end

function SecretArenaBattleView:Over()
    self.ui:Hide()
end
function SecretArenaBattleView:UpdateUI()

    local armys = nil
    local army_ids = {}
    for i,v in ipairs(self.previewData.attacker.generals[1]) do
        armys = armys ~= nil and armys..","..v.location or ""..v.location
        army_ids[i] = self:_GetHeroVidByHeroId(v.heroId)
    end
    
    if not self:_CheckArmys(armys) then
        local locations = {1,3,5}
        local function UpdatePreview( ... )
            SecretArenaMgr.GetFormationInfo(self.defUid, self.defRank, self.isKing, function(armyHeros, previewData)
                self.armyHeros = armyHeros
                self.previewData = previewData
                self.valid_items = {}
                self:UpdateUI()
                self.ui:Show()
            end)
        end
        self:SendSetBattleInfo(army_ids,locations,UpdatePreview)
        return
    end

	for key, value in ipairs(self.previewData.defender.generals[1]) do
        local index = value.location
        self:UpdateEnemysItem(wolf.UnitUIMgr:GetUINode(self.ui, "panel_duiwu/panel_other/army_hero_" .. index), value)
    end
    --
    -- 处理上阵列表
    self.previewInfo = {}
    for idx = 1, 6 do
        table.insert(self.previewInfo, {})
    end
    for key, value in ipairs(self.previewData.attacker.generals[1]) do
        local data = clone(value)
        for lkey, lvalue in ipairs(self.armyHeros.myHeros) do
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
        self.previewInfo[value.location] = data
    end

    self:UpdateArmysList()
end

function SecretArenaBattleView:UpdateArmysList()
    -- 处理拥有的英雄列表
    self.formationHeros = {}
    for key, value in ipairs(self.armyHeros.myHeros) do
        local worked = false
        for idx = 1, 6 do
            local data = self.previewInfo[idx]
            if data.heroId ~= nil and tonumber(data.heroId) == tonumber(value.heroId) and data.uniqueId ~= "" then
                worked = true
                break
            end
        end
        local data = clone(value)
        data.uniqueId = self.previewData.attacker.playerInfo.uniqueId
        data.isWorked = worked
        table.insert(self.formationHeros, data)
    end
    --
    self:_UpdateSelfHeros()
    -- self:_UpdateOtherHeros()
    -- --
    for index = 1, 6 do
        self:_UpdateArmysItem(self.army_items[index], index)
    end
    self:_SetValidItems(self.valid_items)
end

function SecretArenaBattleView:_CheckArmysItems(  )
    for i=1,#self.valid_items do
        local item = self.valid_items[i]
        if item == self.army_items[1] or item == self.army_items[3] or item == self.army_items[5] then
            self.valid_items[1] = self.army_items[1]
            self.valid_items[2] = self.army_items[3]
            self.valid_items[3] = self.army_items[5]
            self.valid_items.type = FormationType.TYPE_0
            self.locations = {1,3,5}
            return
        else
            self.valid_items[1] = self.army_items[2]
            self.valid_items[2] = self.army_items[4]
            self.valid_items[3] = self.army_items[6]
            self.valid_items.type = FormationType.TYPE_1
            self.locations = {2,4,6}
            return
        end
    end
end

function SecretArenaBattleView:_SetValidItems( items )
    if items then
        self.valid_items = items
        self:_CheckArmysItems()
        return
    end

    if self.valid_items.type == FormationType.TYPE_1 then
        self.valid_items[1] = self.army_items[1]
        self.valid_items[2] = self.army_items[3]
        self.valid_items[3] = self.army_items[5]
        self.valid_items.type = FormationType.TYPE_0
        self.locations = {1,3,5}
        return clone(self.locations)
    else
        self.valid_items[1] = self.army_items[2]
        self.valid_items[2] = self.army_items[4]
        self.valid_items[3] = self.army_items[6]
        self.valid_items.type = FormationType.TYPE_1
        self.locations = {2,4,6}
        return clone(self.locations)
    end
end

function SecretArenaBattleView:SendSetBattleInfo( armys, locations, call_back )
    local heros = ""
    for i=1,#armys do
        heros = heros..locations[i]..","..armys[i]..";"
    end
    SecretArenaMgr.SendSetBattleInfo(heros,call_back)
end

function SecretArenaBattleView:_CheckArmys( armys )
    local _,pos1 = string.find("1,3,5",armys)
    local _,pos2 = string.find("2,4,6",armys)
    if pos1 ~= nil  or pos2 ~= nil then
        return true
    end
end

function SecretArenaBattleView:_CheckArmysList(start_type, start_pos, end_pos)
    local haa_change = false
    end_pos = self.army_target
    if   start_type == 3 then
        if end_pos ~= -1 then
            local temp = self.previewInfo[start_pos]
            self.previewInfo[start_pos] = self.previewInfo[end_pos]
            self.previewInfo[end_pos] = temp
            --
            haa_change = true
            self:_UpdateArmysItem(self.army_items[start_pos], start_pos)
            self:_UpdateArmysItem(self.army_items[end_pos], end_pos)
        else
            -- 判断剩余上阵武将数
            local count = 0
            for idx = 1, 6 do
                if self.previewInfo[idx].heroId ~= nil then
                    count = count + 1
                end
            end

            if count > 1 then
                self.previewInfo[start_pos] = {}
                haa_change = true
                self:UpdateArmysList()
            else
                MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_battle_error_3"))
            end
        end
    elseif start_type == 1 then
        if end_pos ~= -1 then
            -- 判断剩余上阵自己武将数
            local count = 0
            for idx = 1, 6 do
                if self.previewInfo[idx].heroId ~= nil and self.previewInfo[idx].uniqueId ~= "" then
                    if end_pos ~= idx then
                        count = count + 1
                    end
                end
            end

            if count < 3 then
                self.previewInfo[end_pos] = self.formationHeros[start_pos]
                haa_change = true
                self:UpdateArmysList()
            else
                MessageInfo.ShowMsgError(Utils.GetString("boundless_dungeon_battle_error_1"))
            end
        end
    elseif start_type == 2 then
    end

    self.army_target = -1
    self.is_in_army_ui = false
    if haa_change then
        local heros = ""
        local helpers = ""
        for idx = 1, 6 do
            local data = self.previewInfo[idx]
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
        SecretArenaMgr.SendSetBattleInfo(heros)
    end
end

function SecretArenaBattleView:_CheckArmyItemTarget(pos)
    local size = nil
    local pos_1 = nil
    local pos_2 = nil
    self.is_in_army_ui = false
    for index, item in ipairs(self.army_items) do
        size = item:GetSize()
        pos_1 = item:GetWorldPos()
        pos_2 = cc.pAdd(pos_1, size)
        if pos.x >= pos_1.x and pos.x <= pos_2.x and pos.y >= pos_1.y and pos.y <= pos_2.y then
            self.is_in_army_ui = true
            break
        end
    end

    for index, item in ipairs(self.valid_items) do
        size = item:GetSize()
        pos_1 = item:GetWorldPos()
        pos_2 = cc.pAdd(pos_1, size)
        if pos.x >= pos_1.x and pos.x <= pos_2.x and pos.y >= pos_1.y and pos.y <= pos_2.y then
            return self.locations[index]
        end
    end

    return -1
end

function SecretArenaBattleView:_UpdateSelfHeros()
    self.box_self_heros:SetItemNum(#self.formationHeros)
end

function SecretArenaBattleView:_UpdateSelfHeroItem(event)
    local objectData = event:GetData_object()
    local index = objectData:GetIndex() + 1
    local item = objectData:GetUIControl()

    local hero_info = self.formationHeros[index]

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

function SecretArenaBattleView:_UpdateArmysItem(item, index)
    local hero_info = self.previewInfo[index]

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
            --没有移动到对应目标就还原位置
            if self.army_target == -1 and self.is_in_army_ui then
                MessageInfo.ShowMsgError("boundless_dungeon_battle_error_4")
                self.army_target = index
            end
            self:_CheckArmysList(3, index)
        end)

        self:_UpdateHeroItem(move_item, self:_GetHeroDefById(hero_info.heroId, hero_info.name, hero_info.quality, hero_info.isJuexing))

        if hero_info.uniqueId == "" then
            wolf.UnitUIMgr:GetUINode(move_item, "label_other"):Show()
        else
            wolf.UnitUIMgr:GetUINode(move_item, "label_other"):Hide()
        end
        if #self.valid_items < 3 then
            self.valid_items[#self.valid_items + 1] = self.army_items[index]
        end
    else
        panel_move:Hide()
        img_added:Show()

        move_item:RemoveEventLua(Evt.Evt_Core_UI_Move_Press)
        move_item:RemoveEventLua(Evt.Evt_Core_UI_Move_Move)
        move_item:RemoveEventLua(Evt.Evt_Core_UI_Move_Release)
    end
end

function SecretArenaBattleView:_UpdateArmysHighlight(index)
    for l_index, l_item in ipairs(self.army_items) do
        local front_light = wolf.UnitUIMgr:GetUINode(l_item, "front_light")
        if l_index == index then
            front_light:Show()
        else
            front_light:Hide()
        end
    end
end

function SecretArenaBattleView:UpdateEnemysItem(item, hero_info)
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

function SecretArenaBattleView:_GetHeroVidByHeroId( hero_id )
    local hero_vid = nil

    for i,v in ipairs(self.armyHeros.myHeros) do
        if v.heroId == hero_id then
            hero_vid = v.heroVid
            break
        end
    end

    return hero_vid
end

function SecretArenaBattleView:_GetHeroDefById(hero_id, name, quality_lv, is_juexing)
    local hero_info = clone(Config.tHERO_ID[tostring(hero_id)])
    if hero_info == nil then
        print("----->SecretArenaBattleView:_GetHeroDefById() error:" .. tostring(hero_id))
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

function SecretArenaBattleView:_UpdateHeroItem(item, hero_info)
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

function SecretArenaBattleView:_ShowHeroInfo(hero_info, is_self)
    local call_back = function ()
        -- UITitle.SetTitleUIBack(function ( ... )
        --     UITitle.SetTitle("SecretArenaMgr", "secretArena.layout", 0, "emperor_bat_challenge", nil, nil, TitleType.sp)
        -- end)
    end
    PageMgr.OpenView("src.app.secretArena.view.SecretArenaHeroInfo", Common.Pack(hero_info, is_self, call_back), Common.Pack(SecretArenaMgr.ui_hero), false)
end

return SecretArenaBattleView