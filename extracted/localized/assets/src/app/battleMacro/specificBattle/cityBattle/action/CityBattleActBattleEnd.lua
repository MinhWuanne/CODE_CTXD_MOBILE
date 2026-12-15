local CityBattleActBattleEnd = class("CityBattleActBattleEnd", BattleCls.CBMActBase)

function CityBattleActBattleEnd:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.CITY_BATTLE_END

    self.battleId = data["battleId"]

    self.resultData = data
end

return CityBattleActBattleEnd