local BMActHP = class("BMActHP", BattleCls.CBMActBase)

function BMActHP:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.HP

    self.battleId = data["battleId"]

    self.hpData = {}
    for i = 1, 2 do
        if nil == data["data"][i] then break end

        local info = {
            hp = data["data"][i]["hp"],
            troopId = data["data"][i]["id"],
        }
        if true == data["data"][i]["isAtt"] then
            self.hpData[BattleConstants.Side.ATT] = info
        else
            self.hpData[BattleConstants.Side.DEF] = info
        end  
    end
end

return BMActHP