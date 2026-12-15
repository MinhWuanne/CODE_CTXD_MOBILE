local Script1CustomCommandPerformer = class("Script1CustomCommandPerformer")

function Script1CustomCommandPerformer:ctor()
    self.storyBranches = {}
end

function Script1CustomCommandPerformer:Perform(command, params, callback)
    if "SHOW_HERO_OPERATIONS" == command then
        SHandMgr.Show()
        if nil ~= callback then callback() end

    elseif "HIDE_HERO_OPERATIONS" == command then
        SHandMgr.CloseMenu()
        if nil ~= callback then callback() end

    elseif "LVBU_BETRAY" == command then
        if false ~= table.indexof(self.storyBranches, "LVBU_FIGHT") then
            BattleMacroMgr.scheduler:GoToScript("script5_1")
        elseif false ~= table.indexof(self.storyBranches, "GUANYU_FIGHT") then
            BattleMacroMgr.scheduler:GoToScript("script5_2")
        end
        if nil ~= callback then callback() end
    
    elseif "LVBU_TROOP_SHOOT_GUANYU" == command then
        self:LVBUTroopShootGUANYU_(callback)

    elseif "LVBU_ATTACK_GUANYU" == command then
        self:LVBUAttackGUANYU_(callback)
    
    elseif "GUANYU_DIE" == command then
        self:GUANYUDie_(callback)

    elseif "LVBU_LEAVE" == command then
        self:LVBULeave_(callback)

    elseif "FROZEN" == command then
        self:Frozen_(params, callback)

    elseif "CHANGE_MAX_FIGHT_NUM" == command then
        StoryBattleConfig.FIGHT_NUM = 5
        StoryBattleConfig.DUEL_NUM = 0

        if nil ~= callback then callback() end

    elseif "SHOW_WATCH_BATTLE" == command then
        StoryBattleUI.ShowOperation(function()
            TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueWatchWar)
            BattleMacroMgr.PlayStoryBattle()
        end, function()
            GuideMgr.ShowBtlGuide("STORY_WATCH", function()
                return StoryBattleUI.pnlOperation.btnWatchBattle
            end)
            if nil ~= callback then callback() end
        end)

    else
        if nil ~= callback then callback() end
    end
end

function Script1CustomCommandPerformer:MarkStoryBranch(key)
    table.insert(self.storyBranches, key)
end

function Script1CustomCommandPerformer:LVBUTroopShootGUANYU_(callback)
    local lvbuTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(3)
    local guanyuTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(1)

    BattleCls.CDispRangeTroop.Shoot(lvbuTroopEntity:GetDisplay(), guanyuTroopEntity:GetLoc(), BattleConstants.FUNCTION_NIL, function()
        if nil ~= callback then callback() end
    end, function()
        guanyuTroopEntity:Hurt(guanyuTroopEntity:GetData().hp, false, 0, nil, lvbuTroopEntity:GetPosSandbox(),
            SkillEffectTable.attack[lvbuTroopEntity:GetData().type].hittedParams,
            SkillEffectTable.attack[lvbuTroopEntity:GetData().type].dieParams, function()
                guanyuTroopEntity.ui:Hide()
                local guanyu = guanyuTroopEntity:GetDisplay():GetHero()
                guanyu:SetDir(5, true)
            end)
    end)
end

function Script1CustomCommandPerformer:LVBUAttackGUANYU_(callback)
    local lvbuTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(3)
    local guanyuTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(1)

    guanyuTroopEntity:GetDisplay():SwitchFightingActionsForAvatars()

    lvbuTroopEntity:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.FORCE
    guanyuTroopEntity:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.FORCE

    local lvbu = lvbuTroopEntity:GetDisplay():GetHero()
    lvbuTroopEntity:GetDisplay():AvatarOutOfFormation(lvbu, true)

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(function(callback)
        lvbu:FadeOut(0.2, callback)
    end)
    funcChain:PushDelay(0.2)
    funcChain:PushFunc(function(callback)
        lvbu:SetPosSandbox(cc.pAdd(guanyuTroopEntity:GetPosSandbox(), cc.p(0, -100)))
        lvbu:FadeIn(0.2, callback)
    end)
    funcChain:PushFunc(function(callback)
        lvbu:PlayCloseAttack(function()
            guanyuTroopEntity:Hurt(guanyuTroopEntity:GetData().hp, false, 0, nil, lvbu:GetPosSandbox(),
                SkillEffectTable.attack[BattleConstants.TroopType.DAO_DUN_BING].hittedParams,
                SkillEffectTable.attack[BattleConstants.TroopType.DAO_DUN_BING].dieParams, function()
                    guanyuTroopEntity.ui:Hide()
                    local guanyu = guanyuTroopEntity:GetDisplay():GetHero()
                    guanyu:SetDir(5, true)
                end)
            end, callback)
        AudioMgr.PlaySound("qiBingATK", false, true)
    end)
    funcChain:Run(function()
        lvbuTroopEntity:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.AUTO

        if nil ~= callback then callback() end
    end)
end

function Script1CustomCommandPerformer:GUANYUDie_(callback)
    local guanyuTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(1)
    guanyuTroopEntity:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.FORCE

    if false ~= table.indexof(self.storyBranches, "GUANYU_FIGHT") then
        guanyuTroopEntity:Die(0, false, 0, nil, nil, {}, true, BattleConstants.FUNCTION_NIL, function()
            BattleMacroMgr.troopMgr:PerformTroopOut(guanyuTroopEntity:GetData().id, BattleConstants.BMTroopInOutWay.DIE, callback)
        end)

    elseif false ~= table.indexof(self.storyBranches, "LVBU_FIGHT") then
        guanyuTroopEntity:Die(0, false, 0, nil, nil, {}, true, BattleConstants.FUNCTION_NIL, function()
            BattleMacroMgr.troopMgr:DisposeTroopEntity(guanyuTroopEntity)
            if nil ~= callback then callback() end
        end)
    end
    SHandMgr.ShowGuanYuDead()
end

function Script1CustomCommandPerformer:LVBULeave_(callback)
    local lvbuTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(3)
    local lvbu = lvbuTroopEntity:GetDisplay():GetHero()
    
    local funcChain = FuncChainMgr.GetFuncChain()

    if false ~= table.indexof(self.storyBranches, "GUANYU_FIGHT") then
        funcChain:PushFunc(function(callback)
            lvbu:Dialog("story_battle_dialog_1_1", callback)
            AudioMgr.PlaySound("story_battle/story_battle_dialog_1_1")
        end)
        funcChain:PushFunc(function(callback) lvbuTroopEntity:LeaveBattle(BattleConstants.BMTroopInOutWay.DART, callback) end)
        funcChain:Run(function()
            BattleMacroMgr.troopMgr:DisposeTroopEntity(lvbuTroopEntity)
            if nil ~= callback then callback() end
        end)

    elseif false ~= table.indexof(self.storyBranches, "LVBU_FIGHT") then
        lvbuTroopEntity:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.FORCE

        funcChain:PushFunc(function(callback) lvbu:FadeOut(0.2, callback) end)
        funcChain:PushFunc(function(callback)
            lvbu:SetPosSandbox(lvbuTroopEntity:GetDisplay():GetAvatarPosInFormation(lvbu))
            lvbuTroopEntity:GetDisplay():AvatarInFormation(lvbu)
            lvbu:FadeIn(0.2, callback)
        end)
        funcChain:PushFunc(function(callback)
            lvbu:Dialog("story_battle_dialog_1_1", callback)
            AudioMgr.PlaySound("story_battle/story_battle_dialog_1_1")
        end)
        funcChain:PushFunc(function(callback) lvbuTroopEntity:LeaveBattle(BattleConstants.BMTroopInOutWay.DART, callback) end)
        funcChain:PushFunc(function(callback)
            lvbuTroopEntity:GetData().dead = true
            BattleMacroMgr.troopMgr:PerformTroopOut(lvbuTroopEntity:GetData().id, BattleConstants.BMTroopInOutWay.DIE, callback)
        end)
        funcChain:Run(callback)
    end
end

function Script1CustomCommandPerformer:Frozen_(params, callback)
    local troopFrozenNum = 0
    local troopHurtNum = 0

    local function OnTroopHurtFinished()
        troopHurtNum = troopHurtNum + 1
        if troopFrozenNum == troopHurtNum then
            if nil ~= callback then callback() end
        end
    end

    local simayiTroopEntity = BattleMacroMgr.troopMgr:GetTroopEntityById(201)
    BattleCls.CDispTroop.PlayEffectsForPartsByConfig(simayiTroopEntity:GetDisplay(), params.cast, BattleConstants.TROOP_LOC_NONE)
    local simayi = simayiTroopEntity:GetDisplay():GetHero()
    simayi:PlaySkill()

    for loc = StoryBattleConfig.COLUMN_COUNT + 1, StoryBattleConfig.COLUMN_COUNT * 2 do
        local troopEntity = BattleMacroMgr.troopMgr:GetTroopEntityByLoc(loc)
        if nil == troopEntity then break end

        troopEntity:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.FORCE

        troopFrozenNum = troopFrozenNum + 1

        DelayCallMgr.DelayCall(function()
            BattleCls.CDispTroop.PlayEffectsForPartsByConfig(troopEntity:GetDisplay(), params.troopFrozen, BattleConstants.TROOP_LOC_NONE)
            DelayCallMgr.DelayCall(function()
                troopEntity:GetDisplay():SwitchFightingActionsForAvatars()
                troopEntity:Hurt(math.round(troopEntity:GetData().hp * math.random() * 0.3), false, 0, nil, nil, {}, {}, OnTroopHurtFinished)
            end, 0.6)
        end, 0.6 + 0.05 * (loc - (StoryBattleConfig.COLUMN_COUNT + 1)))
    end

    DelayCallMgr.DelayCall(function()
        local hook = BattleHelper.CreateNodeByConfig(
            params.hook, false)
        hook:SetPosSandbox(StoryBattleConfig.GetTroopPos(StoryBattleConfig.COLUMN_COUNT + math.ceil(StoryBattleConfig.COLUMN_COUNT / 2)))
        BattleStage.AddNodeToSky(hook, true)
        BattleHelper.PlayNodeCreatedByConfig(hook, nil, function()
            BattleStage.RemoveNodeFromSky(hook, true)
        end)
    end, 0.6 + 0.6)
end

return Script1CustomCommandPerformer