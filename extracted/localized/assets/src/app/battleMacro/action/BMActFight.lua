local BMActFight = class("BMActFight", BattleCls.CBMActBase)

function BMActFight:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.FIGHT

    self.battleId = data["battleId"]

    self.troopId = data["id"]
    if true == data["att"] then
        self.side = BattleConstants.Side.ATT
    else
        self.side = BattleConstants.Side.DEF
    end
end

return BMActFight