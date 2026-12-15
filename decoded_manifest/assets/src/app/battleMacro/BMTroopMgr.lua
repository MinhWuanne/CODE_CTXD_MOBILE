BMTroopMgr = class("BMTroopMgr")

function BMTroopMgr:Start()
    self.battleData = {}

    self.troopEntities = {}

    self.troopEntities_id = {}
    self.troopEntities_loc = {}

    self.queues = {}
    self.queues[BattleConstants.Side.ATT] = {}
    self.queues[BattleConstants.Side.DEF] = {}

    self.maxTroopNumOfSide = BattleConfig.COLUMN_COUNT * (BattleConfig.ROW_COUNT - 1) + BattleConfig.FIGHT_NUM

    self.onTroopLocChangedFunc = function(troopEntity, oldLoc, newLoc)
        if BattleConstants.TROOP_LOC_NONE ~= oldLoc then
            assert(self.troopEntities_loc[oldLoc] == troopEntity)
            self.troopEntities_loc[oldLoc] = nil
        end

        if BattleConstants.TROOP_LOC_NONE ~= newLoc then
            self.troopEntities_loc[newLoc] = troopEntity
        end
    end

    self.fightPerformers = {}
    self.duelPerformers = {}
end

function BMTroopMgr:End()
    self.battleData = nil

    for battleId, fightPerformer in pairs(self.fightPerformers) do
        fightPerformer:Dispose()
    end
    for _, duelPerformer in pairs(self.duelPerformers) do
        duelPerformer:Dispose()
    end
    self.fightPerformers = nil
    self.duelPerformers = nil

    for _, troopEntity in pairs(self.troopEntities) do
        self:DisposeTroopEntity(troopEntity)
    end

    self.onTroopLocChangedFunc = nil

    self.troopEntities = nil        -- only for update
                                    -- in this array, some troops can own a same troop id
    
    self.troopEntities_id = nil     -- only troops in queue or fighting are in this map, troops in duels are not
    self.troopEntities_loc = nil

    self.queues = nil
end

function BMTroopMgr:Update(delta)
    for battleId, fightPerformer in pairs(self.fightPerformers) do
        fightPerformer:Update(delta)
    end

    for _, duelPerformer in pairs (self.duelPerformers) do
        duelPerformer:Update(delta)
    end

    for _, troopEntity in pairs(self.troopEntities) do
        troopEntity:Update(delta)
    end
end

function BMTroopMgr:CreateTroopEntity(troop)
    local troopEntity = BattleCls.CBMEntityTroop.new()
    troopEntity:Init(troop)

    table.insert(self.troopEntities, troopEntity)

    self.troopEntities_id[troop.id] = troopEntity

    if BattleConstants.TROOP_LOC_NONE ~= troop.loc then
        self.troopEntities_loc[troop.loc] = troopEntity
    end

    BattleStage.AddNodeToUnitLayer(troopEntity:GetDisplay(), true)
    BattleStage.AddTroopUI(troopEntity:GetUI())

    troopEntity:AddEventListener(BattleConstants.EventType.TROOP_LOC_CHANGED, self.onTroopLocChangedFunc)
    
    return troopEntity
end

function BMTroopMgr:DisposeTroopEntity(troopEntity)
    table.removebyvalue(self.queues[troopEntity:GetSide()], troopEntity)

    troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_LOC_CHANGED, self.onTroopLocChangedFunc)

    BattleStage.RemoveTroopUI(troopEntity:GetUI())
    BattleStage.RemoveNodeFromUnitLayer(troopEntity:GetDisplay(), false) 
    
    if troopEntity == self.troopEntities_id[troopEntity:GetId()] then
        self.troopEntities_id[troopEntity:GetId()] = nil
    end
    if troopEntity == self.troopEntities_loc[troopEntity:GetLoc()] then
        self.troopEntities_loc[troopEntity:GetLoc()] = nil
    end

    table.removebyvalue(self.troopEntities, troopEntity)

    troopEntity:Dispose()
end

------------------------------------------------------------

function BMTroopMgr:GetAllTroopEntities()
    return self.troopEntities
end

function BMTroopMgr:GetTroopEntityById(troopId)
    return self.troopEntities_id[troopId]
end

function BMTroopMgr:GetTroopEntityByLoc(troopId)
    return self.troopEntities_loc[troopId]
end

------------------------------------------------------------

function BMTroopMgr:GetFightPerformer(battleId)
    return self.fightPerformers[battleId]
end

function BMTroopMgr:GetAllFightPerformers()
    return self.fightPerformers
end

------------------------------------------------------------

function BMTroopMgr:CreateFight(battleId, attTroopEntity, defTroopEntity)
    local fightPerformer = BattleCls.CBMFightPerformer.new()
    fightPerformer:Init(table.nums(self.fightPerformers) + 1, attTroopEntity, defTroopEntity)

    self.fightPerformers[battleId] = fightPerformer
end

function BMTroopMgr:PerformTroopIn(troop, way, callback)
    if nil ~= self:GetTroopEntityById(troop.id) then
        if nil ~= callback then callback() end
        return nil
    end

    local maxTroopNum = BattleConfig.COLUMN_COUNT * (BattleConfig.ROW_COUNT - 1)
    if #self.queues[troop.side] < maxTroopNum then
        troop.loc = self:GetTroopInLoc_(troop.side)

        local troopEntity = self:CreateTroopEntity(troop)
        table.insert(self.queues[troop.side], troopEntity)

        self:DoPerformTroopIn_(troopEntity, way, callback)

        return troopEntity
    else
        if nil ~= callback then callback() end
        return nil
    end
end

function BMTroopMgr:DoPerformTroopIn_(troopEntity, way, callback)
    troopEntity:SetPosSandbox(BattleConfig.GetTroopPos(troopEntity:GetLoc()))
    troopEntity:JoinBattle(way, callback)
end

function BMTroopMgr:PerformTroopOut(troopId, way, callback)
    local troopEntity = self:GetTroopEntityById(troopId)
    if nil == troopEntity then
        if nil ~= callback then callback() end
        return nil
    end

    local side = troopEntity:GetSide()

    local originalLoc = troopEntity:GetLoc()
    troopEntity:ChangeLoc(BattleConstants.TROOP_LOC_NONE)

    if BattleConstants.BMTroopInOutWay.DIE == way then
        assert(nil ~= troopEntity.fightPerformer)
        assert(troopEntity == troopEntity.fightPerformer.troopEntities[side])
        assert(troopEntity:GetData().dead)
        
        troopEntity.fightPerformer:TroopDie(side)
        self:DisposeTroopEntity(troopEntity)

        if nil ~= callback then callback() end

    else
        local idx = table.indexof(self.queues[side], troopEntity)
        table.remove(self.queues[side], idx)

        self.troopEntities_id[troopEntity:GetId()] = nil
        self.troopEntities_loc[troopEntity:GetLoc()] = nil

        self:CoverFreeLoc_(originalLoc)

        self:DoPerformTroopOut_(troopEntity, way, function()
            if BattleConstants.BMTroopInOutWay.DUEL ~= way then
                self:DisposeTroopEntity(troopEntity)
            end
            if nil ~= callback then callback() end
        end)
    end 

    return troopEntity
end

function BMTroopMgr:DoPerformTroopOut_(troopEntity, way, callback)
    troopEntity:LeaveBattle(way, callback)
end

function BMTroopMgr:PerformTroopFight(battleId, troopId, callback)
    local troopEntity = self:GetTroopEntityById(troopId)
    assert(nil ~= troopEntity)

    local side = troopEntity:GetSide()

    local idx = table.indexof(self.queues[side], troopEntity)
    assert(false ~= idx)
    table.remove(self.queues[side], idx)

    local fightPerformer = self:GetFightPerformer(battleId)
    assert(nil == fightPerformer.troopEntities[side])

    local originalLoc = troopEntity:GetLoc()
    fightPerformer:TroopEnterFighting(troopEntity, callback)
    self:CoverFreeLoc_(originalLoc)
end

function BMTroopMgr:PerformDuel(duelerTroop, accepterTroop, showUI, duelerDialog, accepterDialog, autoFinish, callback)
    local troopEntityDueler = self:GetTroopEntityById(duelerTroop.id)
    local troopEntityAccepter = self:GetTroopEntityById(accepterTroop.id)

    local funcChain = FuncChainMgr.GetFuncChain()

    funcChain:PushFuncsCallbackLast(
        {function(callback)
            if nil ~= troopEntityDueler then
                self:PerformTroopOut(duelerTroop.id, BattleConstants.BMTroopInOutWay.DUEL, callback)
                -- make sure the winner is able to run TroopIn if duel ends before animation
                self.troopEntities_id[duelerTroop.id] = nil
            else
                if nil ~= callback then callback() end
            end
        end},
        {function(callback)
            if nil ~= troopEntityAccepter then
                self:PerformTroopOut(accepterTroop.id, BattleConstants.BMTroopInOutWay.DUEL, callback)
                -- make sure the winner is able to run TroopIn if duel ends before animation
                self.troopEntities_id[accepterTroop.id] = nil
            else
                if nil ~= callback then callback() end
            end
        end}
    )

    local duelPerformer = nil

    local function RunDuel(callback)
        local numDuelPlayers = table.nums(self.duelPerformers)
        local numFightPlayers = table.nums(self.fightPerformers)

        if numDuelPlayers >= BattleConfig.COLUMN_COUNT - numFightPlayers then
            if nil ~= troopEntityDueler then
                self:DisposeTroopEntity(troopEntityDueler)
                troopEntityDueler = nil
            end
            if nil ~= troopEntityAccepter then
                self:DisposeTroopEntity(troopEntityAccepter)
                troopEntityAccepter = nil
            end

            if nil ~= callback then callback() end
        
        else
            if nil == troopEntityDueler then
                troopEntityDueler = self:CreateTroopEntity(duelerTroop)
                -- make sure the winner is able to run TroopIn if duel ends before animation
                self.troopEntities_id[troopEntityDueler:GetId()] = nil
            end
            if nil == troopEntityAccepter then
                troopEntityAccepter = self:CreateTroopEntity(accepterTroop)
                -- make sure the winner is able to run TroopIn if duel ends before animation
                self.troopEntities_id[troopEntityAccepter:GetId()] = nil
            end

            local idxCandidates = {}
            for idx = numFightPlayers + 1, BattleConfig.COLUMN_COUNT do
                if nil == self.duelPerformers[idx] then
                    table.insert(idxCandidates, idx)
                end
            end
            local idx = idxCandidates[math.random(1, #idxCandidates)]

            duelPerformer = BattleCls.CBMDuelPerformer.new()
            duelPerformer:Init(idx, troopEntityDueler, troopEntityAccepter, showUI, duelerDialog, accepterDialog)

            self.duelPerformers[idx] = duelPerformer
            duelPerformer:Run(function()
                self:DisposeTroopEntity(troopEntityDueler)
                self:DisposeTroopEntity(troopEntityAccepter)
                    
                if nil ~= callback then callback() end
            end)
        end
    end

    local function FinishDuel(callback)
        if nil ~= duelPerformer then
            self.duelPerformers[duelPerformer.idx] = nil
            duelPerformer = nil
        end

        if nil ~= callback then callback() end
    end

    funcChain:PushFunc(RunDuel)
    funcChain:PushFunc(FinishDuel)
    funcChain:Run(callback)
end

------------------------------------------------------------

function BMTroopMgr:GetTroopInLoc_(side)
    local loc = nil
    for i = 1, self.maxTroopNumOfSide - BattleConfig.FIGHT_NUM do
        loc = BattleConfig.GetQueueLoc(i, side)
        if nil == self.troopEntities_loc[loc] then
            return loc
        end
    end

    return BattleConstants.TROOP_LOC_NONE
end

function BMTroopMgr:CoverFreeLoc_(freeLoc)
    assert(nil == self.troopEntities_loc[freeLoc], freeLoc)

    local column = BattleConfig.GetColumn(freeLoc)
    local troopToCoverOriginalLoc = BattleConstants.TROOP_LOC_NONE
    for _, troopEntity in pairs(self.queues[BattleConfig.GetSide(freeLoc)]) do
        troopToCoverOriginalLoc = troopEntity:GetLoc()

        if troopToCoverOriginalLoc > freeLoc and BattleConfig.GetColumn(troopToCoverOriginalLoc) == column then
            troopEntity:ChangeLoc(freeLoc, true)
            self:CoverFreeLoc_(troopToCoverOriginalLoc)

            break
        end
    end
end

return BMTroopMgr