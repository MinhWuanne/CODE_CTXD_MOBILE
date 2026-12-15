local BMPlayerFight = class("BMPlayerFight", BattleCls.CBMPlayerBase)

function BMPlayerFight:Run(act)
	assert(BattleConstants.BMActType.FIGHT == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function BMPlayerFight:DoRun_()
    BattleMacroMgr.GetTroopMgr():PerformTroopFight(self.act.battleId, self.act.troopId, function()
        self:FinishAct_()
    end)
end

return BMPlayerFight