local BMPlayerHP = class("BMPlayerHP", BattleCls.CBMPlayerBase)

function BMPlayerHP:Run(act)
	assert(BattleConstants.BMActType.HP == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function BMPlayerHP:DoRun_()
    local fightPerformer = BattleMacroMgr.GetTroopMgr():GetFightPerformer(self.act.battleId)

    local hps = {}
    for _, side in pairs({BattleConstants.Side.ATT, BattleConstants.Side.DEF}) do
        if nil ~= self.act.hpData[side] then
            hps[side] = self.act.hpData[side].hp
        end
    end

    fightPerformer:UpdateHP(hps[BattleConstants.Side.ATT], hps[BattleConstants.Side.DEF])

    self:FinishAct_()
end

return BMPlayerHP