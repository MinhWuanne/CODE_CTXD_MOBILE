local BMPlayerOut = class("BMPlayerHP", BattleCls.CBMPlayerBase)

function BMPlayerOut:Run(act)
	assert(BattleConstants.BMActType.OUT == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function BMPlayerOut:DoRun_()
    BattleMacroMgr.GetTroopMgr():PerformTroopOut(self.act.troopId, self.act.way, function()
        self:FinishAct_()
    end)
end

return BMPlayerOut