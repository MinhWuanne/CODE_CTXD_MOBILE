local CityBattlePlayerBattleEnd = class("CityBattlePlayerBattleEnd", BattleCls.CBMPlayerBase)

function CityBattlePlayerBattleEnd:Run(act)
	assert(BattleConstants.BMActType.CITY_BATTLE_END == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function CityBattlePlayerBattleEnd:DoRun_()
    CityBattleUI.ShowResult(self.act.resultData, PageMgr.CloseMgr)

    self:FinishAct_()
end

return CityBattlePlayerBattleEnd