local CityBattleTroopMgr = class("CityBattleTroopMgr", BattleCls.CBMTroopMgr)

function CityBattleTroopMgr:Start(data, cityId)
    BattleCls.CBMTroopMgr.Start(self)

    self.cityId = cityId
    self.battleId = data["battleId"]

    self.battleData.attUnitCount = data["attUnitCount"] or 0
    self.battleData.defUnitCount = data["defUnitCount"] or 0

    local fighting = (nil ~= data["attList"] and #data["attList"] > 0)

    if fighting then
        local troopAtt = BattleCls.CTroop.new()
        troopAtt:InitWithTroopData(table.remove(data["attList"], 1))
        local troopEntityAtt = self:CreateTroopEntity(troopAtt)
        
        local troopEntityDef = nil
        if #data["defList"] > 0 then
            local troopDef = BattleCls.CTroop.new()
            troopDef:InitWithTroopData(table.remove(data["defList"], 1))
            troopEntityDef = self:CreateTroopEntity(troopDef)
        end

        self:CreateFight(self.battleId, troopEntityAtt, troopEntityDef)
    
    else
        self:CreateFight(self.battleId, nil, nil)
    end

    local troopData
    local troop
    local troopEntity
    local i

    if nil ~= data["attList"] then
        i = 1
        while nil ~= data["attList"][i] do
            troopData = data["attList"][i]

            troop = BattleCls.CTroop.new()
            troop:InitWithTroopData(troopData)
            troop.loc = CityBattleConfig.GetQueueLoc(i, troop.side)

            troopEntity = self:CreateTroopEntity(troop)
            table.insert(self.queues[BattleConstants.Side.ATT], troopEntity)
            troopEntity:SetPosSandbox(CityBattleConfig.GetTroopPos(troop.loc))

            if BattleConfig.GetRow(troop.loc) > 3 then
                self:SetTroopInHiddenRow_(troopEntity)
            end

            i = i + 1
        end
    end
    
    if nil ~= data["defList"] then
        i = 1
        while nil ~= data["defList"][i] do
            troopData = data["defList"][i]

            troop = BattleCls.CTroop.new()
            troop:InitWithTroopData(troopData)
            troop.loc = CityBattleConfig.GetQueueLoc(i, troop.side)
        
            local troopEntity = self:CreateTroopEntity(troop)
            table.insert(self.queues[BattleConstants.Side.DEF], troopEntity)
            troopEntity:SetPosSandbox(CityBattleConfig.GetTroopPos(troop.loc))

            if BattleConfig.GetRow(troop.loc) > 3 then
                self:SetTroopInHiddenRow_(troopEntity)
            end

            i = i + 1
        end
    end
end

function CityBattleTroopMgr:End()
    self.cityId = nil
    self.battleId = nil

    BattleCls.CBMTroopMgr.End(self)
end

function CityBattleTroopMgr:OnBattleStarted(data)
    assert(1 == #data["attList"])

    local troopData = data["attList"][1]

    local troop = BattleCls.CTroop.new()
    troop:InitWithTroopData(troopData)

    local troopEntity = self:CreateTroopEntity(troop)
    table.insert(self.queues[BattleConstants.Side.ATT], troopEntity)
end

function CityBattleTroopMgr:DoPerformTroopIn_(troopEntity, way, callback)
    if BattleConfig.GetRow(troopEntity:GetLoc()) > 3 then
        self:SetTroopInHiddenRow_(troopEntity)
        if nil ~= callback then callback() end
    else
        BattleCls.CBMTroopMgr.DoPerformTroopIn_(self, troopEntity, way, callback)
    end
end

function CityBattleTroopMgr:DoPerformTroopOut_(troopEntity, way, callback)
    if BattleConfig.GetRow(troopEntity:GetLoc()) > 3 then
        if nil ~= callback then callback() end
    else
        BattleCls.CBMTroopMgr.DoPerformTroopOut_(self, troopEntity, way, callback)
    end 
end

function CityBattleTroopMgr:SetTroopInHiddenRow_(troopEntity)
    local function ChangeTroopOutOfHiddenRow(troopEntity, oldLoc, newLoc)
        if BattleConfig.GetRow(newLoc) <= 3 then
            troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_LOC_CHANGED, ChangeTroopOutOfHiddenRow)

            troopEntity:GetDisplay():Show()
            troopEntity:GetUI():Show()

            troopEntity:StopMoveInSandbox(false, false) -- stop moving of ChangeLoc()
            troopEntity:JoinBattle(BattleConstants.BMTroopInOutWay.MOVE)
        end
    end

    troopEntity:GetDisplay():Hide()
    troopEntity:GetUI():Hide()

    troopEntity:AddEventListener(BattleConstants.EventType.TROOP_LOC_CHANGED, ChangeTroopOutOfHiddenRow)
end

return CityBattleTroopMgr