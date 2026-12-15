local BMPlayerDuel = class("BMPlayerHP", BattleCls.CBMPlayerBase)

function BMPlayerDuel:Run(act)
	assert(BattleConstants.BMActType.DUEL == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function BMPlayerDuel:DoRun_()
    BattleMacroMgr.GetTroopMgr():PerformDuel(self.act.troops[1], self.act.troops[2],
        self.act.showUI, self.act.duelerDialog, self.act.accepterDialog)

    self:FinishAct_()
end

return BMPlayerDuel