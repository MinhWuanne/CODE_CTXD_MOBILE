local BMFightPerformer = class("BMFightPerformer")

function BMFightPerformer:Init(idx, attTroopEntity, defTroopEntity)
    self.idx = idx

    self.troopEntities = {}
    self.troopEntities[BattleConstants.Side.ATT] = attTroopEntity
    self.troopEntities[BattleConstants.Side.DEF] = defTroopEntity

    self.hpsNewest = {}
    self.hpsDisplaying = {}

    local attTroopLoc = BattleConfig.GetFightDuelLoc(self.idx, BattleConstants.Side.ATT)
    local defTroopLoc = BattleConfig.GetFightDuelLoc(self.idx, BattleConstants.Side.DEF)

    if attTroopEntity then
        attTroopEntity.fightPerformer = self
        attTroopEntity:ChangeLoc(attTroopLoc, false)
        attTroopEntity:SetPosSandbox(BattleConfig.GetTroopPos(attTroopLoc))
        attTroopEntity:GetDisplay():SetAvatarsUpdateTimer(BattleConfig.AVATAR_FIGHT_TIMER or 1)
        attTroopEntity:GetDisplay():SetAvatarIdleAction(true)

        self.hpsNewest[BattleConstants.Side.ATT] = attTroopEntity:GetData().hp
        self.hpsDisplaying[BattleConstants.Side.ATT] = attTroopEntity:GetData().hp
    else
        self.hpsNewest[BattleConstants.Side.ATT] = 0
        self.hpsDisplaying[BattleConstants.Side.ATT] = 0
    end

    if defTroopEntity then
        defTroopEntity.fightPerformer = self
        defTroopEntity:ChangeLoc(defTroopLoc, false)
        defTroopEntity:SetPosSandbox(BattleConfig.GetTroopPos(defTroopLoc))
        defTroopEntity:GetDisplay():SetAvatarsUpdateTimer(BattleConfig.AVATAR_FIGHT_TIMER or 1)
        defTroopEntity:GetDisplay():SetAvatarIdleAction(true)

        self.hpsNewest[BattleConstants.Side.DEF] = defTroopEntity:GetData().hp
        self.hpsDisplaying[BattleConstants.Side.DEF] = defTroopEntity:GetData().hp
    else
        self.hpsNewest[BattleConstants.Side.DEF] = 0
        self.hpsDisplaying[BattleConstants.Side.DEF] = 0
    end

    self.busyCount = {}
    self.busyCount[BattleConstants.Side.ATT] = 0
    self.busyCount[BattleConstants.Side.DEF] = 0

    self.posY = 0

    self.POS_DISTANCES = {}
    self.POS_DISTANCES[BattleConstants.Side.ATT] = BattleConfig.GetTroopPos(attTroopLoc).y - self.posY
    self.POS_DISTANCES[BattleConstants.Side.DEF] = BattleConfig.GetTroopPos(defTroopLoc).y - self.posY

    return attTroopLoc, defTroopLoc
end

function BMFightPerformer:Update(delta)
    if nil ~= self.troopEntities[BattleConstants.Side.ATT] and nil ~= self.troopEntities[BattleConstants.Side.DEF] then
        if  (not self:IsFightingbusy(BattleConstants.Side.ATT)) and
            (not self:IsFightingbusy(BattleConstants.Side.DEF)) and
            self.hpsDisplaying[BattleConstants.Side.ATT] > 0 and
            self.hpsDisplaying[BattleConstants.Side.DEF] > 0
        then
            self:PlayFighting_()
        end
    end
end

function BMFightPerformer:Dispose()
    if nil ~= self.troopEntities[BattleConstants.Side.ATT] then
        BattleMacroMgr.troopMgr:DisposeTroopEntity(self.troopEntities[BattleConstants.Side.ATT])
    end
    if nil ~= self.troopEntities[BattleConstants.Side.DEF] then
        BattleMacroMgr.troopMgr:DisposeTroopEntity(self.troopEntities[BattleConstants.Side.DEF])
    end

    self.troopEntities = nil

    self.hpsNewest = nil
    self.hpsDisplaying = nil
    self.busyCount = nil
    self.pos = nil
end

function BMFightPerformer:UpdateHP(attHP, defHP)
    if nil ~= attHP then
        self.hpsNewest[BattleConstants.Side.ATT] = attHP
    end
    if nil ~= defHP then
        self.hpsNewest[BattleConstants.Side.DEF] = defHP
    end
end

function BMFightPerformer:IsQueueBlocked(side)
    return (self.hpsNewest[side] <= 0 and self.hpsDisplaying[side] ~= self.hpsNewest[side])
end

function BMFightPerformer:IsFightingbusy(side)
    return self.busyCount[side] > 0
end

function BMFightPerformer:RetainFightingBusy_(side)
    self.busyCount[side] = self.busyCount[side] + 1
    if BattleConstants.BMTroopUpdateAvatarsState.FORCE ~= self.troopEntities[side]:GetDisplay().updateAvatarsState then
        self.troopEntities[side]:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.AUTO
    end
end

function BMFightPerformer:ReleaseFightingBusy_(side)
    if self.busyCount[side] > 0 then
        self.busyCount[side] = self.busyCount[side] - 1
        if 0 == self.busyCount[side] and BattleConstants.BMTroopUpdateAvatarsState.FORCE ~= self.troopEntities[side]:GetDisplay().updateAvatarsState then
            self.troopEntities[side]:GetDisplay().updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.DISABLE
        end
    end
end

function BMFightPerformer:TroopEnterFighting(troopEntity, callback)
    self.troopEntities[troopEntity:GetSide()] = troopEntity
    troopEntity.fightPerformer = self

    troopEntity:StopMoveInSandbox(false)

    troopEntity:GetDisplay():SetAvatarsUpdateTimer(BattleConfig.AVATAR_FIGHT_TIMER or 1)
    troopEntity:GetDisplay():SetAvatarIdleAction(true)
    
    local side = troopEntity:GetSide()
    local newLoc = BattleConfig.GetFightDuelLoc(self.idx, side)

    self.hpsNewest[side] = troopEntity:GetData().hp
    self.hpsDisplaying[side] = troopEntity:GetData().hp
    
    self:RetainFightingBusy_(side)

    local function OnEnteringFinished()
        self:ReleaseFightingBusy_(side)
        if nil ~= callback then callback() end
    end

    local oldLoc = troopEntity:GetLoc()
    troopEntity:ChangeLoc(newLoc, false)

    if BattleConstants.TROOP_LOC_NONE == oldLoc then
        troopEntity:GetDisplay():SwitchFightingActionsForAvatars()
        troopEntity:JoinBattle(BattleConstants.BMTroopInOutWay.MOVE, OnEnteringFinished)

    else
        troopEntity:FlashToPos(cc.p(BattleConfig.GetTroopPos(newLoc).x, self.posY + self.POS_DISTANCES[side]), function()
            troopEntity:GetDisplay():SwitchFightingActionsForAvatars()
        end, OnEnteringFinished)
    end

    return newLoc
end

function BMFightPerformer:TroopDie(side)
    self.troopEntities[side].fightPerformer = nil
    self.troopEntities[side] = nil

    self.hpsNewest[side] = 0
    self.hpsDisplaying[side] = 0

    self.busyCount[side] = 0
end

function BMFightPerformer:PlayFighting_()
    local function Fight(side, callback)
        local attacker = self.troopEntities[side]
        local antiAttacker = self.troopEntities[1 - side]

        if attacker:GetData().dead then
            if nil ~= callback then callback() end
            return
        end

        self:RetainFightingBusy_(BattleConstants.Side.ATT)
        self:RetainFightingBusy_(BattleConstants.Side.DEF)

        local antiAttackerHP = self.hpsNewest[1 - side]
        local damage = antiAttacker:GetData().hp - antiAttackerHP

        local impactDisplacement = damage / antiAttacker:GetData().hpMax * 500
        if BattleConstants.Side.DEF == side then
            impactDisplacement = - impactDisplacement
        end

        self.posY = self.posY + impactDisplacement

        if BattleConstants.Side.ATT == side then
            if self.posY + self.POS_DISTANCES[BattleConstants.Side.DEF] > BattleConfig.MIN_DEF_FIGHT_POS_Y then
                self.posY = BattleConfig.MIN_DEF_FIGHT_POS_Y - self.POS_DISTANCES[BattleConstants.Side.DEF]
            end
        elseif BattleConstants.Side.DEF == side then
            if self.posY + self.POS_DISTANCES[BattleConstants.Side.ATT] < BattleConfig.MIN_ATT_FIGHT_POS_Y then
                self.posY = BattleConfig.MIN_ATT_FIGHT_POS_Y - self.POS_DISTANCES[BattleConstants.Side.ATT]
            end
        end
        
        local firstAttack = true    -- some heros has 2 or more attack key frame
        local function OnAttacking()
            if false == firstAttack then return end
            firstAttack = false

            local function OnHPed()
                self.hpsDisplaying[1 - side] = antiAttacker:GetData().hp
                self:ReleaseFightingBusy_(1 - side)
            end

            local hittedFreezeDuration = 0
            if math.abs(impactDisplacement) > 0 then
                hittedFreezeDuration = 0.25
            end

            if damage >= 0 then
                if antiAttackerHP <= 0 then
                    antiAttacker:Die(damage, false, 0, nil, attacker:GetPosSandbox(), {
                        {animation = BattleConstants.DieAnimation.BACK, proportion = 0.4},
                        {animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.4},
                        {animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1}
                    }, true, function()
                            attacker:AddKillNum()
                        end, OnHPed)
                else
                    antiAttacker:Hurt(damage, false, 0, nil, attacker:GetPosSandbox(), {
                        {animation = BattleConstants.HittedAnimation.NONE, proportion = 1, freezeDuration = hittedFreezeDuration}
                    }, {
                        {animation = BattleConstants.DieAnimation.BACK, proportion = 0.4},
                        {animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.4},
                        {animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1}
                    }, OnHPed, BattleConstants.FUNCTION_NIL)
                end
            else
                if antiAttacker:GetData().hp <= 0 then
                    antiAttacker:Revive(-damage, OnHPed)
                else
                    antiAttacker:Recover(-damage, OnHPed)
                end
            end

            antiAttacker:MoveInSandbox(cc.p(antiAttacker:GetPosSandbox().x, self.posY + self.POS_DISTANCES[1 - side]), 0.2, "DoEaseInOut", {3}, false)
        end

        local function OnAttackFinished()
            self:ReleaseFightingBusy_(side)
            if nil ~= callback then callback() end
        end

        attacker:MoveInSandbox(cc.p(attacker:GetPosSandbox().x, self.posY + self.POS_DISTANCES[side]), 0.3, nil, nil, false)
        attacker:Attack(false, OnAttacking, OnAttackFinished)
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(Fight, BattleConstants.Side.ATT)
    funcChain:PushFunc(Fight, BattleConstants.Side.DEF)

    funcChain:Run()
end

return BMFightPerformer