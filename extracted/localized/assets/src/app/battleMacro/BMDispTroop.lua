local BMDispTroop = class("BMDispTroop", BattleCls.CDispTroopBase)

function BMDispTroop:Init(owner)
    local heroActionPath
    local soldierActionPath = "Data/Art/Action/role/soldier/"
    local idleActionEnabled

    if false then
        heroActionPath = "Data/Art/Action/role/hero/"
        idleActionEnabled = true
    else
        heroActionPath = "Data/Art/Action/role/hero_world/"
        idleActionEnabled = false
    end

    BattleCls.CDispTroopBase.Init(self, owner, heroActionPath, soldierActionPath, idleActionEnabled)

    self.updateAvatarsState = BattleConstants.BMTroopUpdateAvatarsState.AUTO

    self.TEXT_DELTA_POS = cc.p(0, 30)

    self.killNumText = nil
    self:UpdateKillNumText(false)
end

function BMDispTroop:Dispose()
    self.TEXT_DELTA_POS = nil

    self.updateAvatarsState = nil

    if nil ~= self.killNumText then
        BattleStage.RemoveTroopUI(self.killNumText)

        self.killNumText:Dispose()
        self.killNumText = nil
    end

    BattleCls.CDispTroopBase.Dispose(self)
end

function BMDispTroop:UpdateChildren_(delta)
    if BattleConstants.BMTroopUpdateAvatarsState.AUTO == self.updateAvatarsState then
        if self.posUpdated or self.scaleUpdated then
            return BattleCls.CBattlefieldDisplay.UpdateChildren_(self, delta)
        else
            self.owner:GetUI():Update(delta)
            if nil ~= self.killNumText then
                self.killNumText:Update(delta)
            end
            if nil ~= self.hero.uiDialog and self.hero.uiDialog:IsVisible() then
                self.hero:Update(delta)
            end
            return {}
        end
    
    elseif BattleConstants.BMTroopUpdateAvatarsState.FORCE == self.updateAvatarsState then
        return BattleCls.CBattlefieldDisplay.UpdateChildren_(self, delta)
    
    elseif BattleConstants.BMTroopUpdateAvatarsState.DISABLE == self.updateAvatarsState then
        self.owner:GetUI():Update(delta)
        if nil ~= self.hero.uiDialog and self.hero.uiDialog:IsVisible() then
            self.hero:Update(delta)
        end
        if nil ~= self.killNumText then
            self.killNumText:Update(delta)
        end
        return {}
    end
end

function BMDispTroop:SetAvatarIdleAction(enable)
    self.hero:SetAvatarIdleAction(enable)
    for _, soldier in pairs(self.soldiers) do
        soldier:SetAvatarIdleAction(enable)
    end
end

function BMDispTroop:SwitchFightingActionsForAvatars()
    if false == self.owner:GetData().isSoldierTroop then
        self.HERO_ACTION_RES_PATH = "Data/Art/Action/role/hero/"
        self.hero:SetActionPath(self.HERO_ACTION_RES_PATH)
    end
end

function BMDispTroop:SetAvatarsUpdateTimer(ratio)
    self.hero.action:SetUpdateTimer(ratio)
    for _, soldier in pairs(self.soldiers) do
        soldier.action:SetUpdateTimer(ratio)
    end
end

function BMDispTroop:FlashToPos(pos, onDisappearedFunc, callback)
    self:FadeOut(0.2, function()
        self:SetPosSandbox(pos)
        if nil ~= onDisappearedFunc then onDisappearedFunc() end

        self:FadeIn(0.2, callback)
    end)
end

function BMDispTroop:Attack(isDuel, onAttackingFunc, onAttackFinishedFunc)
    self.hero:PlayCloseAttack(function()
        if not isDuel then
            local v = math.random()
            if v > 0.5 then
                AudioMgr.PlaySound("attack1", false, true)
            else
                AudioMgr.PlaySound("attack2", false, true)
            end
        end

        if nil ~= onAttackingFunc then onAttackingFunc() end
    end, onAttackFinishedFunc)

    for _, soldier in pairs(self.soldiers) do
        soldier:PlayCloseAttack()
    end
end

function BMDispTroop:Hurt(damage, crit, extraDamage, die, specialEffects, attackerPos, hittedParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
    if damage > 0 then
        local textNode = nil
        if true == crit then
            textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.HURT_CRITICAL)
        else
            textNode = BattleTextNodePool.GetTextNode(BattleConstants.TextNodeType.HURT)
        end
        textNode:Show(cc.pAdd(self:GetPosScreen(), self.TEXT_DELTA_POS), damage, 2, self)
    end

    BattleCls.CDispTroopBase.Hurt(self, damage, crit, extraDamage, die, specialEffects, attackerPos, hittedParams, dieParams, onHeroActionFinishedFunc, onAllActionsFinishedFunc)
end

function BMDispTroop:UpdateKillNumText(animation)
    local killNum = self.owner:GetData().killNum
    if killNum < 2 then return end

    local killNumStr = killNum .. wolf.TranslateMgr:GetInstance():GetText("battle_macro_kill_num")
    local killNumTemplate
    if killNum <= 3 then killNumTemplate = "new_green2"
    elseif killNum <= 5 then killNumTemplate = "new_blue2"
    elseif killNum <= 5 then killNumTemplate = "new_purple2"
    elseif killNum <= 8 then killNumTemplate = "new_purple2"
    elseif killNum <= 12 then killNumTemplate = "new_orange2"
    else killNumTemplate = "new_red2" end

    if nil == self.killNumText then
        local ui = wolf.UnitUIMgr:CreateUITemplate("battle_macro_kill_num")
        ui:NotReleaseByParent()

        self.killNumText = BattleCls.CBattlefieldDisplay.new()
        self.killNumText:Init(ui, "kill num text")

        self.killNumText.scalePerspectiveEnabled = false
        self.killNumText.scaleInheritParent = false

        self:AddChild(self.killNumText)
        self.killNumText:SetHeight(BattleConfig.Troop.TROOP_HEIGHT + 120)

        BattleStage.AddTroopUI(self.killNumText)

        self.killNumText.lblVal = wolf.UnitUIMgr:GetUINode(ui, "label")
    end

    self.killNumText.lblVal:SetTextTemplate(killNumTemplate)
    self.killNumText.lblVal:SetTextStr(killNumStr)

    if animation then
        self.killNumText.lblVal:PlayUser(UIAct.user_0)
    end
end

return BMDispTroop