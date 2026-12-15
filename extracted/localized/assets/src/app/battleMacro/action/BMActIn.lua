local BMActIn = class("BMActIn", BattleCls.CBMActBase)

function BMActIn:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.IN

    self.troop = BattleCls.CTroop.new()
    self.troop:InitWithTroopData(data["troop"])
    self.side = self.troop.side

    self.way = data["way"]
end

return BMActIn