local BMDuelPerformer = class("BMDuelPerformer")

function BMDuelPerformer:Init(idx, troopEntityDueler, troopEntityAccepter, showUI, duelerDialog, accepterDialog)
    self.idx = idx

    self.troopEntityDueler = troopEntityDueler
    self.troopEntityAccepter = troopEntityAccepter

    if nil == showUI then showUI = true end
    self.showUI = showUI

    self.duelerDialog = duelerDialog
    self.accepterDialog = accepterDialog

    self.troopEntityDueler.duelPerformer = self
    self.troopEntityAccepter.duelPerformer = self

    local duelTroopLoc = BattleConfig.GetFightDuelLoc(self.idx, self.troopEntityDueler:GetSide())
    local accepterTroopLoc = BattleConfig.GetFightDuelLoc(self.idx, self.troopEntityAccepter:GetSide())
    self.troopEntityDueler:ChangeLoc(duelTroopLoc, false)
    self.troopEntityAccepter:ChangeLoc(accepterTroopLoc, false)

    self.troopEntityDueler:StopMoveInSandbox(false)
    self.troopEntityAccepter:StopMoveInSandbox(false)
    self.troopEntityDueler:SetPosSandbox(BattleConfig.GetTroopPos(duelTroopLoc))
    self.troopEntityAccepter:SetPosSandbox(BattleConfig.GetTroopPos(accepterTroopLoc))

    self.troopEntityDueler:GetDisplay():SetAlpha(0)
    self.troopEntityAccepter:GetDisplay():SetAlpha(0)

    local pos = self.troopEntityDueler:GetPosSandbox()
    local side = self.troopEntityDueler:GetSide()
    if BattleConstants.Side.ATT == side then
        pos.y = pos.y - 200
    elseif BattleConstants.Side.DEF == side then
        pos.y = pos.y + 200
    end
    self.troopEntityDueler:SetPosSandbox(pos)

    self.troopEntityDueler:GetDisplay():SwitchFightingActionsForAvatars()
    self.troopEntityAccepter:GetDisplay():SwitchFightingActionsForAvatars()

    self.troopEntityDueler:GetDisplay():SetAvatarsUpdateTimer(BattleConfig.AVATAR_FIGHT_TIMER or 1)
    self.troopEntityAccepter:GetDisplay():SetAvatarsUpdateTimer(BattleConfig.AVATAR_FIGHT_TIMER or 1)
    self.troopEntityDueler:GetDisplay():SetAvatarIdleAction(true)
    self.troopEntityAccepter:GetDisplay():SetAvatarIdleAction(true)

    self.uiDuel = nil

    return duelTroopLoc, accepterTroopLoc
end

function BMDuelPerformer:Update(delta)
end

function BMDuelPerformer:Dispose()
    self.troopEntityDueler = nil
    self.troopEntityAccepter = nil

    if nil ~= self.uiDuel then
        BattleStage.RemoveTroopUI(self.uiDuel)
        self.uiDuel:Dispose()
        self.uiDuel = nil
    end

    self.showUI = nil

    self.duelerDialog = nil
    self.accepterDialog = nil
end

function BMDuelPerformer:Run(callback) 
    local function FadeIn(callback)
        self.troopEntityDueler:GetDisplay():FadeIn(0.3)
        self.troopEntityAccepter:GetDisplay():FadeIn(0.3, callback)

        if self.showUI then
            self.uiDuel = BattleCls.CBattlefieldDisplay.new()
            local node = wolf.UnitUIMgr:CreateUITemplate("battle_macro_duel")
            node:NotReleaseByParent()
            self.uiDuel:Init(node)
            self.uiDuel.scalePerspectiveEnabled = false

            self.uiDuel:SetPosSandbox(cc.pMidpoint(BattleConfig.GetTroopPos(self.troopEntityDueler:GetLoc()), BattleConfig.GetTroopPos(self.troopEntityAccepter:GetLoc())))
            self.uiDuel:SetHeight(150)
            BattleStage.AddTroopUI(self.uiDuel)
            self.uiDuel:Update()
        end
    end

    local function DuelerCharge(callback)
        local pos = self.troopEntityAccepter:GetPosSandbox()
        if BattleConstants.Side.ATT == self.troopEntityDueler:GetSide() then
            pos.y = pos.y - 230
        elseif BattleConstants.Side.DEF == self.troopEntityDueler:GetSide() then
            pos.y = pos.y + 230
        end
        self.troopEntityDueler:MoveInSandbox(pos, 0.3, "DoEaseOut", {3}, false, callback)
    end

    local function Fight(callback)
        DelayCallMgr.DelayCall(function()
            self.troopEntityDueler:Attack(true, BattleConstants.FUNCTION_NIL, callback) 
        end, 0)
        DelayCallMgr.DelayCall(function()
            self.troopEntityAccepter:Attack(true) 
        end, 0.25)
    end

    local function FadeOut(callback)
        if self.showUI then
            self.uiDuel:FadeOut(0.3, function()
                BattleStage.RemoveTroopUI(self.uiDuel)
                self.uiDuel:Dispose()
                self.uiDuel = nil
            end)
        end

        self.troopEntityDueler:GetDisplay():FadeOut(0.3)
        self.troopEntityAccepter:GetDisplay():FadeOut(0.3, callback)
    end

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFunc(FadeIn)
    funcChain:PushFunc(DuelerCharge)
    funcChain:PushFuncsCallbackFixed(
        {function()
            if nil ~= self.duelerDialog then
                self.troopEntityDueler:GetDisplay():HeroDialog(self.duelerDialog, callback)
            end
        end},
        {function()
            if nil ~= self.accepterDialog then
                self.troopEntityAccepter:GetDisplay():HeroDialog(self.accepterDialog, callback)
            end
        end},
        {Fight})
    funcChain:PushFunc(Fight)
    funcChain:PushFunc(Fight)
    funcChain:PushFunc(FadeOut)

    funcChain:Run(function()
        self:Dispose()
        if nil ~= callback then callback() end
    end)
end

return BMDuelPerformer