local BMActDuel = class("BMActDuel", BattleCls.CBMActBase)

function BMActDuel:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.DUEL

    self.troops = {}
    for i = 1, 2 do
        local troop = BattleCls.CTroop.new()
        troop:InitWithTroopData(data["troops"][i])
        table.insert(self.troops, troop)
    end

    ------------------------------------------

    self.showUI = true
    self.duelerDialog = nil
    self.accepterDialog = nil
end

return BMActDuel