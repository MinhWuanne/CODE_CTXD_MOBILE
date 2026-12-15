local BMEntityTroop = class("BMEntityTroop", BattleCls.CEntityTroopBase)

function BMEntityTroop:Init(troop)
    BattleCls.CEntityTroopBase.Init(self, troop, BattleCls.CBMDispTroop)

    self.ui = nil
    self:InitUI_()

    self.fightPerformer = nil
    self.duelPerformer = nil

    if BattleConstants.TROOP_LOC_NONE == self:GetLoc() then
        self.display:Hide()
        self.ui:Hide()
    end

    self.isJoiningBattle = false
end

function BMEntityTroop:InitUI_()
    self.ui = BattleCls.CBMTroopUI.new()
    self.ui:Init(self)

    self:GetDisplay():AddChild(self.ui)
    self.ui:SetHeight(BattleConfig.Troop.TROOP_HEIGHT - 170)
end

function BMEntityTroop:Dispose()
    self.ui:Dispose()
    self.ui = nil

    self.fightPerformer = nil
    self.duelPerformer = nil

    self.isJoiningBattle = nil

    BattleCls.CEntityTroopBase.Dispose(self)
end

function BMEntityTroop:Update(delta)
    BattleCls.CEntityTroopBase.Update(self, delta)

    if self.display.alphaUpdated then
        self.ui:SetAlpha(self.display:GetAlpha())
    end
end

-----------------------------------------------------------------

function BMEntityTroop:GetUI()
    return self.ui
end

-----------------------------------------------------------------

function BMEntityTroop:ChangeLoc(newLoc, move, callback)
    local oldLoc = self:GetLoc()

    BattleCls.CEntityTroopBase.ChangeLoc(self, newLoc, move, callback)

    if BattleConstants.TROOP_LOC_NONE == oldLoc and BattleConstants.TROOP_LOC_NONE ~= newLoc then
        self.display:Show()
        self.ui:Show()
    end
end

-----------------------------------------------------------------

function BMEntityTroop:Show()
    self:GetDisplay():Show()
    self:GetUI():Show()
end

function BMEntityTroop:Hide()
    self:GetDisplay():Hide()
    self:GetUI():Hide(false)
end

-----------------------------------------------------------------

function BMEntityTroop:Die(damage, crit, extraDamage, specialEffects, attackerPos, dieParams, realDie, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    BattleCls.CEntityTroopBase.Die(self, damage, crit, extraDamage, specialEffects, attackerPos, dieParams, realDie, onHeroActionFinishedFunc, onAllActionsFinishedFunc)

    self.ui:Hide()
end

-----------------------------------------------------------------

-- TODO: way
function BMEntityTroop:JoinBattle(way, callback)
    self.isJoiningBattle = true

    local pos = BattleConfig.GetTroopPos(self:GetLoc())
    
    if BattleConstants.Side.ATT == self:GetSide() then
        pos.y = pos.y - 200
    elseif BattleConstants.Side.DEF == self:GetSide() then
        pos.y = pos.y + 200
    end
    self:SetPosSandbox(pos)

    local duration = self:MoveToMyPos(false)
    
    self.display:SetAlpha(0)
    self.display:FadeIn(duration, function()
        self.isJoiningBattle = false
        if nil ~= callback then callback() end

        self:Dispatch(BattleConstants.EventType.TROOP_JOINING_BATTLE_FINISHED)
    end)
end

-- TODO: way
function BMEntityTroop:JoinBattleHighlight(way, callback)
    self.isJoiningBattle = true

    self.display.updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.FORCE

    for _, soldier in pairs(self.display:GetSoldiers()) do
        soldier:Hide()
    end

    self.display:GetHero():HeroShow(function()
        local duration = 0.5

        for _, soldier in pairs(self.display:GetSoldiers()) do
            soldier:SetAlpha(0)
            soldier:FadeIn(duration)
        end

        DelayCallMgr.DelayCall(function()
            self.display.updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.FORCE

            self.isJoiningBattle = false
            if nil ~= callback then callback() end

            self:Dispatch(BattleConstants.EventType.TROOP_JOINING_BATTLE_FINISHED)
        end, duration + 0.1)
    end)
end

function BMEntityTroop:LeaveBattle(way, callback)
    local function DoLeaveBattle()
        if  BattleConstants.BMTroopInOutWay.DART == way or
            BattleConstants.BMTroopInOutWay.RETREAT == way or
            BattleConstants.BMTroopInOutWay.FIGHTING == way
        then
            local pos = self:GetPosSandbox()
            local delta
            if BattleConstants.BMTroopInOutWay.DART == way or BattleConstants.BMTroopInOutWay.FIGHTING == way then
                delta = 100
            else
                delta = -100
            end
            if BattleConstants.Side.ATT == self:GetSide() then
                pos.y = pos.y + delta
            elseif BattleConstants.Side.DEF == self:GetSide() then
                pos.y = pos.y - delta
            end

            local duration = self:MoveInSandbox(pos, -1, nil, nil, true)

            self.display:FadeOut(duration, callback)

        elseif BattleConstants.BMTroopInOutWay.DUEL == way then
            self.display:FadeOut(0.3, callback)
    
        else
            self.display:Hide()
            self.ui:Hide()
            if nil ~= callback then callback() end
        end
    end

    if self.isJoiningBattle then
        self:AddEventListener(BattleConstants.EventType.TROOP_JOINING_BATTLE_FINISHED, DoLeaveBattle)
    else
        DoLeaveBattle()
    end
end

-----------------------------------------------------------------

function BMEntityTroop:FlashToPos(pos, onDisappearedFunc, callback)
    self.display:FlashToPos(pos, onDisappearedFunc, callback)
end

-----------------------------------------------------------------

function BMEntityTroop:Attack(isDuel, onAttackingFunc, onAttackFinishedFunc)
    self.display:Attack(isDuel, onAttackingFunc, onAttackFinishedFunc)
end

-----------------------------------------------------------------

function BMEntityTroop:AddKillNum()
    self.troop.killNum = self.troop.killNum + 1

    self.display:UpdateKillNumText(true)
end




return BMEntityTroop