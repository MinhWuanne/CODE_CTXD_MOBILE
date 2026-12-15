local BattleArrayItem = class("BattleArrayItem")

function BattleArrayItem:ctor(node, idx)
    self.index     = idx
    self.node      = node

    self.roadName = {"battle_array_road_up", "battle_array_road_mid", "battle_array_road_down"}
    self.tArmyDef  = {}
    self.isSelf    = false
    self.isArmyStrike = true

    self.card_node      = wolf.UnitUIMgr:GetUINode(self.node, "battle_group")
    self.move_node      = wolf.UnitUIMgr:GetUINode(self.card_node, "move")
    self.img_bg         = wolf.UnitUIMgr:GetUINode(self.card_node, "img_bg")
    self.img_army_bg    = wolf.UnitUIMgr:GetUINode(self.card_node, "img_army_bg")
    self.vs_fp          = wolf.UnitUIMgr:GetUINode(self.card_node, "vs_fp")
    self.own_fp         = wolf.UnitUIMgr:GetUINode(self.card_node, "own_fp")
    self.panel_heros    = wolf.UnitUIMgr:GetUINode(self.card_node, "panel_heros")
    self.img_di         = wolf.UnitUIMgr:GetUINode(self.card_node, "img_di")
    self.lbl_army       = wolf.UnitUIMgr:GetUINode(self.card_node, "img_army_bg/lbl_army")
    self.move_pos       = wolf.UnitUIMgr:GetUINode(self.move_node, "pos")
    self.panel_no_heros = wolf.UnitUIMgr:GetUINode(self.card_node, "panel_no_heros")
    self.img_xianshou   = wolf.UnitUIMgr:GetUINode(self.card_node, "img_xianshou")                -- 皇城
    self.own_road       = wolf.UnitUIMgr:GetUINode(self.card_node, "own_road")                    -- 擂台
    self.vs_road        = wolf.UnitUIMgr:GetUINode(self.card_node, "vs_road")

    self.POS_CONFIG = {}
    for i = 1, 3 do
        local pos = self.panel_heros:GetChildByName("hero_"..i):GetLocalPos()
        table.insert(self.POS_CONFIG, pos)
    end
end

function BattleArrayItem:GetNode()
    return self.node
end

function BattleArrayItem:GetMoveNode()
    return self.move_node
end

function BattleArrayItem:GetMovePosNode()
    return self.move_pos
end

function BattleArrayItem:SetItemIdx(idx)
    self.index = idx
end

function BattleArrayItem:GetItemIdx()
    return self.index
end

------
function BattleArrayItem:SetPressListener(func)
    self.move_node:RemoveEventLua(Evt.Evt_Core_UI_Move_Press)
    if nil ~= func then
        local function Listener(event)
            func(self.index)
        end
        self.move_node:AddEventLua(Evt.Evt_Core_UI_Move_Press, Listener)
    end
end

function BattleArrayItem:SetMoveListener(func)
    self.move_node:RemoveEventLua(Evt.Evt_Core_UI_Move_Move)
    if nil ~= func then
        local function Listener(event)
            func(self, self.index, event:GetData_pos())
        end
        self.move_node:AddEventLua(Evt.Evt_Core_UI_Move_Move, Listener)
    end
    
end

function BattleArrayItem:SetReleaseListener(func)
    self.move_node:RemoveEventLua(Evt.Evt_Core_UI_Move_Release)
    if nil ~= func then
        local function Listener(event)
            func(self.node, self.index)
        end
        self.move_node:AddEventLua(Evt.Evt_Core_UI_Move_Release, Listener)
    end
end

function BattleArrayItem:SetItem(data, fightpower, isArmyStrike, isXianshou, isSelf, battleType)
    self.tArmyDef = clone(data)
    self.isSelf   = isSelf
    self.isArmyStrike = isArmyStrike
    --
    isXianshou = isXianshou or false

    local html_str = Utils.GenerateHtmlStr({"emperor_fight_num", "new_zhanli", 18}, {Utils.NumberFormat(fightpower), "new_touxiang_caozuo", 18})
    --
    -- local fp_str = string.format(Utils.GetString("battle_array_fightpower"), math.floor(fightpower or 0))
    -- local fp_str = string.format(Utils.GetString("battle_array_fightpower"), Utils.NumberFormat(fightpower))
    wolf.UnitUIMgr:GetUINode(self.own_fp, "lbl_fp"):SetTextStr(html_str)
    wolf.UnitUIMgr:GetUINode(self.vs_fp, "lbl_fp"):SetTextStr(html_str)
    local own_fp_w = wolf.UnitUIMgr:GetUINode(self.own_fp, "lbl_fp"):GetContentSize().x
    local vs_fp_w  = wolf.UnitUIMgr:GetUINode(self.vs_fp, "lbl_fp"):GetContentSize().x
    local total_w  = self.card_node:GetSize().x
    --
    local function IsShowFp()
        -- if self.isArmyStrike then
        --     return false
        -- else
            -- if BattleConstants.BattleType.Replica == battleType then
            --     return false
            -- else
                if #self.tArmyDef~=0 then
                    return true
                else
                    return false
                end
            -- end
        -- end
    end
    if isSelf then
        self.own_road:SetVisible((BattleConstants.BattleType.Arena==battleType or BattleConstants.BattleType.CrossArena==battleType) and #self.tArmyDef>0)
        self.vs_road:SetVisible(false)
        self.own_fp:SetVisible(IsShowFp())
        self.vs_fp:SetVisible(false)
        --
        self.img_bg:SetImageInfo("zhunbei_wofang_bg")
        self.img_army_bg:SetImageInfo("common_touxiang_duiwu_bg")
        self.img_army_bg:SetLocalPos(cc.p(526, 131))
        self.img_di:GetImage():SetLocalScale(cc.p(1, 1))
        self.img_di:SetLocalPos(cc.p(35, 42))
        self.img_xianshou:SetLocalPos(cc.p(total_w-own_fp_w-94, 123))
        if BattleConstants.BattleType.Arena == battleType or
            BattleConstants.BattleType.CrossArena==battleType then
            self.own_fp:SetLocalPos(cc.p(328, 133))
            wolf.UnitUIMgr:GetUINode(self.own_road, "lbl"):SetTextStr(self.roadName[self.index])
        else
            self.own_fp:SetLocalPos(cc.p(384, 133))
        end
    else
        self.own_road:SetVisible(false)
        self.vs_road:SetVisible((BattleConstants.BattleType.Arena==battleType or BattleConstants.BattleType.CrossArena==battleType) and #self.tArmyDef>0)
        self.own_fp:SetVisible(false)
        self.vs_fp:SetVisible(IsShowFp())
        --
        self.img_bg:SetImageInfo("zhunbei_difang_bg")
        self.img_army_bg:SetImageInfo("common_touxiang_duiwu_bg_1")
        self.img_army_bg:SetLocalPos(cc.p(30, 131))
        self.img_di:GetImage():SetLocalScale(cc.p(-1, -1))
        self.img_di:SetLocalPos(cc.p(12, 42))
        self.img_xianshou:SetLocalPos(cc.p(vs_fp_w+84, 123))
        if BattleConstants.BattleType.Arena == battleType or
            BattleConstants.BattleType.CrossArena==battleType then
            wolf.UnitUIMgr:GetUINode(self.vs_road, "lbl"):SetTextStr("battle_array_road_unknow")
            self.vs_fp:SetLocalPos(cc.p(76, 133))
        else
            self.vs_fp:SetLocalPos(cc.p(43, 133))
        end
    end
    --
    self.img_army_bg:SetVisible(self.isArmyStrike)
    --
    self.img_xianshou:SetVisible(not self.isArmyStrike and isXianshou)
    self.panel_no_heros:SetVisible(not self.isArmyStrike and #self.tArmyDef == 0)
    self.img_di:SetVisible(#self.tArmyDef ~= 0)
    self:SetArmyIndex(self.index)
    self:_SetHeroItem()
end

function BattleArrayItem:SetArmyIndex(idx)
    self.lbl_army:SetTextStr(string.format(Utils.GetString("battle_begin_army"), idx))
end

function BattleArrayItem:SetArmyUpperHand(isXianshou)
    self.img_xianshou:SetVisible(isXianshou)
end
-- 擂台
function BattleArrayItem:SetArmyRoad(idx)
    wolf.UnitUIMgr:GetUINode(self.own_road, "lbl"):SetTextStr(self.roadName[idx])
end

-- 刷新某一路英雄
function BattleArrayItem:_SetHeroItem()
    local cnt = #self.tArmyDef > 3 and 3 or #self.tArmyDef
    local size = self.panel_heros:GetSize()
    for i = 1, cnt, 1 do
        local ui = self.panel_heros:GetChildByName("hero_"..i)
        ui:SetVisible(false)
        local data = self.tArmyDef[i]
        if not data then return end
        local icon_hero  = wolf.UnitUIMgr:GetUINode(ui, "icon_hero")
        local panel_name = wolf.UnitUIMgr:GetUINode(ui, "panel_name")
        local icon_type  = wolf.UnitUIMgr:GetUINode(panel_name, "icon_type")
        local lbl_name   = wolf.UnitUIMgr:GetUINode(panel_name, "lbl_name")
        UIicon.SetItem(icon_hero, UIicon.BattleBeginHeroData(data))
        icon_type:SetImageInfo(Utils.GetHeroArms(data.role))
        lbl_name:SetTextStr(data.name)
    end
    -- 隐藏不足3个的英雄icon
    for i = cnt+1, 3 do
        self.panel_heros:GetChildByName("hero_"..i):SetVisible(false)
    end
    -- 重置某队英雄的位置
    for i = 1, cnt do
        local ui = self.panel_heros:GetChildByName("hero_"..i)
        if self.isSelf then
            ui:SetLocalPos(self.POS_CONFIG[i])
        else
            local pos = self.POS_CONFIG[i]
            ui:SetLocalPos(cc.p(size.x-pos.x-118, pos.y))
        end
    end
    if not self.isArmyStrike then
        if self.isSelf then
            -- self.img_fp:SetLocalPos(cc.p(382, 133))
            self.panel_no_heros:SetLocalPos(cc.p(0, 0))
        else
            -- self.img_fp:SetLocalPos(cc.p(43, 133))
            self.panel_no_heros:SetLocalPos(cc.p(-80, 0))
        end
    else
    end
end

return BattleArrayItem