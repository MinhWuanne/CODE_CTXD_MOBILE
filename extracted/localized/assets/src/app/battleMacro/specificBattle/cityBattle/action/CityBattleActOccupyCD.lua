local CityBattleActOccupyCD = class("CityBattleActOccupyCD", BattleCls.CBMActBase)

function CityBattleActOccupyCD:Init(data)
    BattleCls.CBMActBase.Init(self, data)

    self.type = BattleConstants.BMActType.CITY_BATTLE_OCCUPY_CD

    self.battleId = data["battleId"]

    self.cd = data["occupyCd"]

    self.playerInfo = {}
    self.playerInfo.playerName = data["attName"]
    self.playerInfo.playerPic = data["attPic"]
    self.playerInfo.forceId = data["attForceId"]

    self.timestamp = os.clock()
end

return CityBattleActOccupyCD