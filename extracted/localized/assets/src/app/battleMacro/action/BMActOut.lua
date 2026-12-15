local BMActOut = class("BMActOut", BattleCls.CBMActBase)

function BMActOut:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.OUT

    self.troopId = data["id"]
    if true == data["att"] then
        self.side = BattleConstants.Side.ATT
    else
        self.side = BattleConstants.Side.DEF
    end

    self.way = data["way"]

    if BattleConstants.BMTroopInOutWay.DIE == self.way then
        self.battleId = data["battleId"]
    end
end

return BMActOut