local BattleArrayView = class("BattleArrayView")

function BattleArrayView:ctor(ui)
    self.ui = ui

    self.battleType = nil
    self.ownArmyCnt = 0         -- 我方阵营队伍数量
    self.vsArmyCnt  = 0         -- 敌方阵营队伍数量
    self.battleArrayData = {}   -- 进入战斗相关数据
    self.battlePreviewData = {} -- 战斗预览阵容数据
    self.battleArenaData = {}   -- 擂台战斗数据
    self.isArmyStrike = true    -- 是否全军出击

    self.ownCardGroup = {}   -- 我方阵营队伍
    self.vsCardGroup  = {}   -- 敌法阵营队伍

    self.armyOffX    = {-72, -30, 0}
    self.POS_CONFIG  = {}

    self.army_moving = -1
    self.army_target = -1
    self.ownTimer    = nil
    self.vsTimer     = nil
    self.readyID     = nil

    -- self.own         = wolf.UnitUIMgr:GetUINode(self.ui, "layout_left")
    -- self.vs          = wolf.UnitUIMgr:GetUINode(self.ui, "layout_right")
    self.center      = wolf.UnitUIMgr:GetUINode(self.ui, "layout_center")
    self.bg_terrian  = wolf.UnitUIMgr:GetUINode(self.ui, "screen/bg")
    self.panel_left  = wolf.UnitUIMgr:GetUINode(self.center, "panel_left/panel_left")
    self.panel_right = wolf.UnitUIMgr:GetUINode(self.center, "panel_right")
    self.lbl_three   = wolf.UnitUIMgr:GetUINode(self.center, "panel_left/lbl_three")
    self.ownInfo     = wolf.UnitUIMgr:GetUINode(self.center, "self_info")
    self.vsInfo      = wolf.UnitUIMgr:GetUINode(self.center, "vs_info")
    self.lbl_switch  = wolf.UnitUIMgr:GetUINode(self.center, "label")
    self.lbl_uhand   = wolf.UnitUIMgr:GetUINode(self.center, "lbl_upperhand")
    self.arena_cd    = wolf.UnitUIMgr:GetUINode(self.center, "cd")
    self.arena_eb    = wolf.UnitUIMgr:GetUINode(self.center, "extra_bounce")
    self.btn_double  = wolf.UnitUIMgr:GetUINode(self.arena_eb, "0/btn_confirm")
    -- 退出战斗准备界面
    local back = wolf.UnitUIMgr:GetUINode(self.center, "img_btn_bg/close")
    local function BackPress()
        self.ui:Hide()
        BattleUIMgr.BackPressCallback(BattleUIMgr.BattleUIExitCode.Cancle)
    end
    back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BackPress)
    -- 打开布阵界面
    local array = wolf.UnitUIMgr:GetUINode(self.center, "btn_array")
    local function ArrayBtn()
        local function RefreshData()
        end
        PageMgr.OpenMgr("HeroFormationMgr", Common.Pack(0, RefreshData))
    end
    UnLockMgr.AddBtnEventLua(wolf.UnitUIMgr:GetUINode(self.center, "btn_array"), UnLock.EMBATTLE, ArrayBtn, UnLockMgr.CR, false)
    -- 开战按钮
    local battle = wolf.UnitUIMgr:GetUINode(self.center, "battle")
    local function BattlePress()
        AudioMgr.PlaySound(AudioMgr.UISound.Fight)
        Utils.Delay(function()
            if  BattleConstants.BattleType.Arena == self.battleType or
                BattleConstants.BattleType.CrossArena == self.battleType then
                if PageMgr.IsMgrOpened("BattleUIMgr") then
                    self:SetArenaBattleReady(function()
                        battle:Hide()
                        wolf.UnitUIMgr:GetUINode(self.arena_cd, "lbl_ready"):Show()
                    end)
                end
            else
                BattleUIMgr.StartBattle(self.battleType, self.battleArrayData)
            end
        end, 0.5)
    end
    battle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BattlePress)
    -- 擂台奖励加成
    UIbtn.MakeBtn(self.btn_double, "arena_fight_bounce_double", function()
        CostLimitMgr.CostDiamond(CostLimitMgr.Type.ArenaDoubleReward, self.battleArenaData.buffCost, function()
            self:SetArenaRewardBuff()
        end)
    end)
    -- 英雄前端表数据
    self.heroData = Config.GetDataWithId("hero", "id")
    --
    AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)
end

function BattleArrayView:Start(battleType, battleArrayData, battlePreviewData)
    self.battleType        = battleType
    self.battleArrayData   = battleArrayData
    self.battlePreviewData = battlePreviewData

    self:SetUI()

    local function Callback(battlePreviewData)
        if self.battleType == BattleConstants.BattleType.Arena or 
            self.battleType == BattleConstants.BattleType.CrossArena then
            self.battleArenaData = battlePreviewData
            self.battlePreviewData = battlePreviewData.fightInfoDto
            self:UpdateArenaCD()
            --
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ArenaRacePreview)
        else
            self.battlePreviewData = battlePreviewData
        end
        local terrain = (not self.battlePreviewData.terrain or self.battlePreviewData.terrain == 0) and 1 or self.battlePreviewData.terrain
        self.bg_terrian:SetImageInfo(terrain)
        self:_ResetView()
        self:UpdateBattleTitle()
        self:UpdateBattleArrayUI()
        self.ui:Show()
    end
    BattleUIMgr.PreviewBattle(battleType, battleArrayData, Callback)
    --
    AppUser.AddPush("push@arenaBattleReady", "BattleArrayView", function(pushData) self:PushFunc(pushData, "READY") end)
    AppUser.AddPush("push@arenaBattleEnter", "BattleArrayView", function(pushData) self:PushFunc(pushData, "ENTER") end)
end

function BattleArrayView:Over()
    if self.ownTimer then
        self.ownTimer:TimerOver()
        self.ownTimer = nil
    end
    if self.vsTimer then
        self.vsTimer:TimerOver()
        self.vsTimer = nil
    end
    if self.timerCD then
        self.timerCD:TimerOver()
        self.timerCD = nil
    end
    if self.readyID then
        Network.Remove_B(self.readyID)
        self.readyID = nil
    end
    AppUser.RemovePush("push@arenaBattleReady", "BattleArrayView")
    AppUser.RemovePush("push@arenaBattleEnter", "BattleArrayView")
    self._tTimer = {}
    self.ui:Hide()
end

function BattleArrayView:SetUI()
    self.arena_cd:SetVisible(self.battleType == BattleConstants.BattleType.Arena or self.battleType == BattleConstants.BattleType.CrossArena)
    self.arena_eb:SetVisible(self.battleType == BattleConstants.BattleType.Arena or self.battleType == BattleConstants.BattleType.CrossArena)
    wolf.UnitUIMgr:GetUINode(self.center, "btn_array"):SetVisible(self.battleType~=BattleConstants.BattleType.Arena and self.battleType ~= BattleConstants.BattleType.CrossArena)
    -- 是否车轮战
    if self.battleType == BattleConstants.BattleType.Replica or
        self.battleType == BattleConstants.BattleType.EmperorCity or
        self.battleType == BattleConstants.BattleType.Arena or
        self.battleType == BattleConstants.BattleType.CrossArena or
        self.battleType == BattleConstants.BattleType.BoundlessDungeonOther then
        self.isArmyStrike = false
        if self.battleType == BattleConstants.BattleType.EmperorCity then
            self.lbl_three:SetTextStr("battle_array_king_city")
            self.lbl_uhand:Show()
        elseif self.battleType == BattleConstants.BattleType.Arena or
            self.battleType == BattleConstants.BattleType.CrossArena then
            self.lbl_uhand:Hide()
        else
            self.lbl_three:SetTextStr("battle_array_three_roads")
            self.lbl_uhand:Hide()
        end
    else
        self.isArmyStrike = true
        self.lbl_uhand:Hide()
    end
    --
    if self.battleType == BattleConstants.BattleType.Arena then
        UIbtn.MakeBtn(self.btn_double, "arena_fight_bounce_double")
        wolf.UnitUIMgr:GetUINode(self.arena_eb, "0/lbl"):SetTextStr("arena_fight_win_reward_double")
    elseif self.battleType == BattleConstants.BattleType.CrossArena then
        UIbtn.MakeBtn(self.btn_double, "arena_fight_honor_double")
        wolf.UnitUIMgr:GetUINode(self.arena_eb, "0/lbl"):SetTextStr("arena_kf_fight_win_reward_double")
    end
end
-- 设置擂台奖励加成
function BattleArrayView:SetArenaRewardBuff()
    if self.battleArenaData.buffCost > ValueModify.GetValue(ValueModify.type.diamond) then
        local msg_data = Common.DialogBox_Str2("arena_fight_lack_diamond")
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("message_box_title", msg_data, nil, nil, function()
                PageMgr.CloseView()
            end))
    else
        local function Callback()
            wolf.UnitUIMgr:GetUINode(self.arena_eb, "0"):Hide()
            wolf.UnitUIMgr:GetUINode(self.arena_eb, "1"):Show()
            --
            TrackerMgr.SendUserEvent(TrackerMgr.UserEventKey.ArenaRewardDouble)
        end
        BattleUIMgr.SetArenaRewardBuff(Callback)
    end
end
function BattleArrayView:UpdateArenaCD()
    wolf.UnitUIMgr:GetUINode(self.arena_eb, "0/lbl_cost"):SetTextStr(self.battleArenaData.buffCost)
    local lbl_cd = wolf.UnitUIMgr:GetUINode(self.arena_cd, "cd")
    local leftTime = math.ceil(self.battleArenaData.leftTime/1000)
    local function Callback()
        if leftTime <= 0 then
            self.timerCD:TimerOver()
            self.timerCD = nil
            --
            -- BattleUIMgr.StartBattle(self.battleType, self.battleArrayData)
        end
        lbl_cd:SetTextStr(leftTime)
        leftTime = leftTime - 1
    end
    if not self.timerCD then
        self.timerCD = wolf.TimerMgr:GetInstance():CreateTimer(Callback, 1, false)
        Callback()
    end
end

function BattleArrayView:UpdateBattleTitle()
    local function BattleInfo(selfInfo, ownData)
        wolf.UnitUIMgr:GetUINode(selfInfo, "name"):SetTextStr(ownData.playerInfo.name)
        wolf.UnitUIMgr:GetUINode(selfInfo, "power"):SetTextStr(Utils.NumberFormat(ownData.fightPower))
        Utils.GetNationAlias(wolf.UnitUIMgr:GetUINode(selfInfo, "img_force"), ownData.playerInfo.force)
    end
    
    local ownData = self.battlePreviewData.attacker
    local vsData = self.battlePreviewData.defender
    BattleInfo(self.ownInfo, ownData)
    BattleInfo(self.vsInfo, vsData)
end

function BattleArrayView:UpdateBattleArrayUI()
    local ownData = self.battlePreviewData.attacker
    local vsData = self.battlePreviewData.defender
    --
    self:SetArmyUpperHand(ownData, vsData)

    self.ownArmyCnt = #(ownData.generals)
    self.vsArmyCnt  = #(vsData.generals)
    self.lbl_switch:SetVisible(self.ownArmyCnt > 1)
    
    local function BoxInfo(ui, armyData, isSelf)
        local armyCnt = isSelf and self.ownArmyCnt or self.vsArmyCnt
        if not self.isArmyStrike then
            armyCnt = 3
        end
        local _tGroup = {}
        -- 初始阵容
        for i = 1, 3 do
            local battle_group = wolf.UnitUIMgr:GetUINode(ui, "clip_" .. i)
            battle_group:SetVisible(i<=armyCnt)
            if i <= armyCnt then
                local _tHeroDef = self:_SortHeroData(armyData.generals[i])
                local armyItem = require("src.app.battleUIMgr.view.BattleArrayItem").new(battle_group, i)
                local fp = armyData.troopFightPower and armyData.troopFightPower[tostring(i)] or 0
                armyItem:SetItem(_tHeroDef, fp, self.isArmyStrike, armyData.upperHand[i], isSelf, self.battleType)
                if isSelf then
                    table.insert(self.ownCardGroup, armyItem)
                    if armyData.generals[i] then
                        armyItem:SetPressListener(function(index) self:_OnItemsPress(index) end)
                        armyItem:SetMoveListener(function(card, index, pos) self:_OnItemsMove(card, index, pos) end)
                        armyItem:SetReleaseListener(function(card, index) self:_OnItemsRelease(card, index) end)
                    end
                else
                    table.insert(self.vsCardGroup, armyItem)
                end
                table.insert(_tGroup, armyItem:GetNode())
            end
        end
        local _tGroup = Utils.ReverseTable(_tGroup)
        UIHelper.InitItemsCenterV(_tGroup, ui:GetSize().y, self.armyOffX[#_tGroup], 50, 161)
        if isSelf then
            for i, item in ipairs(_tGroup) do
                wolf.UnitUIMgr:GetUINode(ui, "rect"..i):SetLocalPos(item:GetLocalPos())
            end
        end
    end
    BoxInfo(self.panel_left, ownData, true)
    BoxInfo(self.panel_right, vsData, false)

    DoAction.RunAction(self.center, DoActionConfig.battle_prepare, {}, {})
    self:RunArmyCardAction(self.panel_left, true)
    self:RunArmyCardAction(self.panel_right, false)
end

-- 设置先后手
function BattleArrayView:SetArmyUpperHand(ownData, vsData)
    ownData.upperHand = {false, false, false}
    vsData.upperHand = {false, false, false}
    if BattleConstants.BattleType.EmperorCity == self.battleType then
        for i = 1, 3 do
            local own_fp = ownData.troopFightPower and ownData.troopFightPower[tostring(i)] or 0
            local vs_fp  = vsData.troopFightPower and vsData.troopFightPower[tostring(i)] or 0
            if own_fp == 0 or vs_fp == 0 then
                ownData.upperHand[i] = own_fp ~= 0 and true or false
                vsData.upperHand[i] = vs_fp ~= 0 and true or false          
            elseif own_fp >= vs_fp then
                ownData.upperHand[i] = true
                vsData.upperHand[i] = false
            else
                ownData.upperHand[i] = false
                vsData.upperHand[i] = true
            end
        end
    end
end

function BattleArrayView:ResetArmyItem()
    for i, item in ipairs(self.ownCardGroup) do
        item:SetArmyUpperHand(self.battlePreviewData.attacker.upperHand[i])
        item:SetArmyRoad(i)
    end
    for i, item in ipairs(self.vsCardGroup) do
        item:SetArmyUpperHand(self.battlePreviewData.defender.upperHand[i])
    end
end

function BattleArrayView:RunArmyCardAction(ui, isSelf)
    local index = 1
    local cnt = isSelf and #self.ownCardGroup or #self.vsCardGroup
    local speed = 80
    local timer = nil
    local num = isSelf and 1 or 2
    local function CardShow(idx)
        local clip = wolf.UnitUIMgr:GetUINode(ui, "clip_" .. idx)
        local img_shine = wolf.UnitUIMgr:GetUINode(clip, "img_shine")
        UIHelper.RunImageDB(img_shine)
        --
        AudioMgr.PlaySound(AudioMgr.UISound.Battle_Prepare)
        local width = clip:GetSize().x
        local function ClipChange()
            if isSelf then
                width = width - speed
                if width <= 0 then
                    self:RunHeroItemAction(index, isSelf)
                    index = index + 1
                    width = 0
                    if self.ownTimer then
                        self.ownTimer:TimerOver()
                        self.ownTimer = nil
                    end
                    if index <= cnt then
                        CardShow(index)
                    end
                end
            else
                width = width + speed
                if width >= 580 then
                    self:RunHeroItemAction(index, isSelf)
                    index = index + 1
                    width = 580
                    if self.vsTimer then
                        self.vsTimer:TimerOver()
                        self.vsTimer = nil
                    end
                    if index <= cnt then
                        CardShow(index)
                    end
                end
                width = width < 0 and 0 or width
            end
            UIHelper.SetUISize(clip, width)
        end
        if isSelf then
            self.ownTimer = wolf.TimerMgr:GetInstance():CreateTimer(ClipChange, 0.03, false)
        else
            self.vsTimer = wolf.TimerMgr:GetInstance():CreateTimer(ClipChange, 0.03, false)
        end
        ClipChange()
    end
    CardShow(1)
end

-- idx: 第几队
function BattleArrayView:RunHeroItemAction(idx, isSelf)
    local armyData = nil
    if isSelf then
        armyData = self.battlePreviewData.attacker
    else
        armyData = self.battlePreviewData.defender
    end
    if not self.isArmyStrike and not armyData.generals[idx] then return end
    local herosCnt = #armyData.generals[idx]
    local function DoAction(node, i)
        if not node then return end
        local show = wolf.DoShow:Create()
        local delay = wolf.DoDelayTime:Create(0.1*i)
        local sq = wolf.DoSequence:Create(delay, show)
        node:RunAction(sq)
    end
    for i = 1, herosCnt do
        local clip = nil
        local node = nil
        if isSelf then
            clip = wolf.UnitUIMgr:GetUINode(self.panel_left, "clip_"..idx)
            node = wolf.UnitUIMgr:GetUINode(clip, "battle_group/panel_heros/hero_"..i)
        else
            clip = wolf.UnitUIMgr:GetUINode(self.panel_right, "clip_"..idx)
            node = wolf.UnitUIMgr:GetUINode(clip, "battle_group/panel_heros/hero_"..i)
        end
        DoAction(node, i-1)
    end
end

--------------------private--------------------
function BattleArrayView:_OnItemsPress(index)
    local army_item = self.ownCardGroup[index]
    self.originPos  = army_item:GetNode():GetWorldPos()
    self.lastPos    = self.originPos
    --层级最高
    army_item:GetNode():GetParent():AddChild(army_item:GetNode())
end

local function ContainsPoint(rect, point)
    local bRet = false
    if point.x >= rect.x and point.x <= (rect.x + rect.w)
        and point.y >= rect.y and point.y <= (rect.y + rect.h) then
        bRet = true
    end
    return bRet
end

function BattleArrayView:HasHeros(idx)
    local bRet = false
    if not self.isArmyStrike then
        if nil ~= self.battlePreviewData.attacker.generals[idx] then
            bRet = true
        else
            bRet = false
        end
    else
        bRet = true
    end
    return bRet
end

function BattleArrayView:_OnItemsMove(cardItem, index, pos)
    local card = cardItem:GetNode()
    card:SetWorldPos(pos)
    local w_pos = cardItem:GetMovePosNode():GetWorldPos()

    for _, temCard in ipairs(self.ownCardGroup) do
        if index ~= temCard:GetItemIdx() then
            local local_pos = temCard:GetNode():PosWorld2Local(w_pos)
            local rect = wolf.UnitUIMgr:GetUINode(temCard:GetNode():GetParent(), "rect"..index):GetRect()
            if ContainsPoint(rect, local_pos) and self:HasHeros(temCard:GetItemIdx()) then
                local switchPos   = temCard:GetNode():GetWorldPos()
                local switchScale = temCard:GetNode():GetLocalScale()
                temCard:GetNode():SetWorldPos(self.originPos)
                temCard:GetNode():SetLocalScale(card:GetLocalScale())
                card:SetLocalScale(switchScale)
                self.originPos = switchPos
                self:_SwitchCardGroup(temCard, cardItem)
                break
            end
        end
    end
end

function BattleArrayView:_OnItemsRelease(card, index)
    self:_SwitchArmyData()
    --
    card:SetWorldPos(self.originPos)
    self.lastPos = self.originPos
    for i = #self.ownCardGroup, 1, -1 do
        self.ownCardGroup[i]:GetNode():GetParent():AddChild(self.ownCardGroup[i]:GetNode())
    end
    local arrayString = ""
    for i = 1, #self.ownCardGroup do
        arrayString = arrayString .. self.ownCardGroup[i]:GetItemIdx()
        if i ~= #self.ownCardGroup then
            arrayString = arrayString .. ","
        end
        self.ownCardGroup[i]:SetItemIdx(i)
    end
    local temString = ""
    for i = 1, #self.ownCardGroup do
        temString = temString .. self.ownCardGroup[i]:GetItemIdx()
        if i ~= #self.ownCardGroup then
            temString = temString .. ","
        end
    end
    if arrayString ~= temString then
        BattleUIMgr.BattleArray(arrayString)
        AudioMgr.PlaySound(AudioMgr.UISound.Upgrade)
    end
end

function BattleArrayView:_SwitchCardGroup(card1, card2)
    local idx1, idx2 = 0, 0
    for index, item in ipairs(self.ownCardGroup) do
        if item:GetItemIdx() == card1:GetItemIdx() then
            idx1 = index
        elseif item:GetItemIdx() == card2:GetItemIdx() then
            idx2 = index
        end
    end

    local tmpCard = self.ownCardGroup[idx1]
    self.ownCardGroup[idx1] = self.ownCardGroup[idx2]
    self.ownCardGroup[idx2] = tmpCard

    for i = #self.ownCardGroup, 1, -1 do
        self.ownCardGroup[i]:GetNode():GetParent():AddChild(self.ownCardGroup[i]:GetNode())
    end
end

function BattleArrayView:_SwitchArmyData()
    local generals = {}
    local troopFightPower = {}
    for idx1, card in ipairs(self.ownCardGroup) do
        local idx2 = card:GetItemIdx()
        card:SetArmyIndex(idx1)
        generals[idx1] = self.battlePreviewData.attacker.generals[idx2]
        troopFightPower[tostring(idx1)] = self.battlePreviewData.attacker.troopFightPower[tostring(idx2)]
    end
    self.battlePreviewData.attacker.generals = generals    
    self.battlePreviewData.attacker.troopFightPower = troopFightPower
    --
    self:SetArmyUpperHand(self.battlePreviewData.attacker, self.battlePreviewData.defender)
    self:ResetArmyItem()
end

-- 界面重置
function BattleArrayView:_ResetView()
    wolf.UnitUIMgr:GetUINode(self.ownInfo, "label"):SetVisible(self.isArmyStrike)
    wolf.UnitUIMgr:GetUINode(self.ownInfo, "power"):SetVisible(self.isArmyStrike)
    wolf.UnitUIMgr:GetUINode(self.vsInfo, "label"):SetVisible(self.isArmyStrike)
    wolf.UnitUIMgr:GetUINode(self.vsInfo, "power"):SetVisible(self.isArmyStrike)
    if BattleConstants.BattleType.Arena == self.battleType or
        BattleConstants.BattleType.CrossArena == self.battleType then
        wolf.UnitUIMgr:GetUINode(self.center, "panel_road"):SetVisible(false)
    else
        wolf.UnitUIMgr:GetUINode(self.center, "panel_road"):SetVisible(not self.isArmyStrike)
    end
    if self.battleType == BattleConstants.BattleType.EquipmentReplica then
        -- wolf.UnitUIMgr:GetUINode(self.ownInfo, "label"):SetVisible(false)
        -- wolf.UnitUIMgr:GetUINode(self.ownInfo, "power"):SetVisible(false)
        -- wolf.UnitUIMgr:GetUINode(self.vsInfo, "label"):SetVisible(false)
        -- wolf.UnitUIMgr:GetUINode(self.vsInfo, "power"):SetVisible(false)
    elseif self.battleType == BattleConstants.BattleType.Arena or self.battleType == BattleConstants.BattleType.CrossArena then
        wolf.UnitUIMgr:GetUINode(self.arena_eb, "0"):SetVisible(not self.battleArenaData.myBuff)
        wolf.UnitUIMgr:GetUINode(self.arena_eb, "1"):SetVisible(self.battleArenaData.myBuff)
        wolf.UnitUIMgr:GetUINode(self.arena_cd, "lbl_ready"):SetVisible(self.battleArenaData.myReady)
        wolf.UnitUIMgr:GetUINode(self.arena_cd, "lbl_vs_ready"):SetVisible(self.battleArenaData.otherReady)
        wolf.UnitUIMgr:GetUINode(self.center, "battle"):SetVisible(not self.battleArenaData.myReady)
    end
    self.lbl_three:SetVisible(false and not self.isArmyStrike)
    if not self.isArmyStrike and 
        self.battleType ~= BattleConstants.BattleType.Arena and
        self.battleType ~= BattleConstants.BattleType.CrossArena then
        -- self.panel_left:SetLocalDeltaPos(cc.p(74, 0))
        -- self.panel_right:SetLocalDeltaPos(cc.p(-71, 0))
        -- self.lbl_switch:SetLocalDeltaPos(cc.p(73, 45))
        -- self.lbl_uhand:SetLocalDeltaPos(cc.p(73, 45))
    end
end

-- 按是否是英雄排序
function BattleArrayView:_SortHeroData(t)
    -- 排序
    t = t or {}
    local _tHero, _tBing = {}, {}
    for k, v in pairs(t) do
        local hero_data = self.heroData[tostring(t[k].heroId)]
        if hero_data then
            if 0 == tonumber(hero_data.if_hero) then
                _tBing[k] = v
            else
                _tHero[k] = v
            end
        end
    end
    table.merge(_tHero, _tBing)
    return _tHero
end


-- 擂台准备
function BattleArrayView:SetArenaBattleReady(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else
        end
    end
    if BattleConstants.BattleType.Arena == self.battleType then
        self.readyID = Network.Send_B("ready", {}, Recv)
    else
        self.readyID = Network.Send_B("cross@ready", {}, Recv)
    end
end

function BattleArrayView:PushFunc(pushData, Tag)
    if "READY" == Tag then
        self.battleArenaData.otherReady = true
        wolf.UnitUIMgr:GetUINode(self.arena_cd, "lbl_vs_ready"):SetVisible(self.battleArenaData.otherReady)
        if self.battleArenaData.myReady then
            -- BattleUIMgr.StartBattle(self.battleType, self.battleArrayData)
        end
    elseif "ENTER" == Tag then
        local back = wolf.UnitUIMgr:GetUINode(self.center, "img_btn_bg/close")
        back:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
        BattleUIMgr.StartBattle(self.battleType, self.battleArrayData)
    end
end

return BattleArrayView
