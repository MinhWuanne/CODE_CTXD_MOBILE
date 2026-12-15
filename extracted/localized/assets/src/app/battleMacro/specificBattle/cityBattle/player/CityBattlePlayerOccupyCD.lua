local CityBattlePlayerOccupyCD = class("CityBattlePlayerOccupyCD", BattleCls.CBMPlayerBase)

function CityBattlePlayerOccupyCD:Run(act)
	assert(BattleConstants.BMActType.CITY_BATTLE_OCCUPY_CD == act.type)

	BattleCls.CBMPlayerBase.Run(self, act)
end

function CityBattlePlayerOccupyCD:DoRun_()
    CityBattleUI.ShowOccupyCD(self.act.cd, self.act.cd - (os.clock() - self.act.timestamp) * 1000, self.act.playerInfo)
end

function CityBattlePlayerOccupyCD:RemoveCD()
    CityBattleUI.HideOccupyCD()

    self:FinishAct_()
end

return CityBattlePlayerOccupyCD