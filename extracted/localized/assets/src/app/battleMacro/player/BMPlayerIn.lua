local BMPlayerIn = class("BMPlayerHP", BattleCls.CBMPlayerBase)

function BMPlayerIn:Run(act)
	assert(BattleConstants.BMActType.IN == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function BMPlayerIn:DoRun_()
    BattleMacroMgr.GetTroopMgr():PerformTroopIn(self.act.troop, self.act.way, function()
        self:FinishAct_()
    end)
end

return BMPlayerIn