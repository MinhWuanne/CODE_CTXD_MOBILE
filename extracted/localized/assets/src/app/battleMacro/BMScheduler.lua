local BMScheduler = class("BMScheduler")

function BMScheduler:Start(data)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.HP, BattleCls.CBMPlayerHP)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.IN, BattleCls.CBMPlayerIn)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.OUT, BattleCls.CBMPlayerOut)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.FIGHT, BattleCls.CBMPlayerFight)
    BMPlayerFactory.RegisterAct(BattleConstants.BMActType.DUEL, BattleCls.CBMPlayerDuel)

    self.acts = {}
    if data["id"] then
        self.pushIdxCur = data["id"] - 1
    else
        self.pushIdxCur = 0
    end

    self.players = {}

    self.autoFixPushMessageEnabled = true
    self.lastPushSince = 0
    self.pushFixingCallingsNum = 0

    self.pushPursuitEnabled = true
    self.ratioLvTable = {1, 1.1, 1.3, 1.6, 2.0, 2.5}
    self.ratioLvCur = 1

    self.finishingImmediately = false
end

function BMScheduler:End()
    self.acts = nil
    self.players = nil

    self.pushIdxCur = nil

    self.autoFixPushMessageEnabled = nil
    self.lastPushSince = nil
    self.pushFixingCallingsNum = nil

    self.pushPursuitEnabled = nil
    self.ratioLvTable = nil
    self.ratioLvCur = nil

    self.finishingImmediately = nil
end

function BMScheduler:Update(delta)
    -- An action can enqueue more work while it is running. Always read the
    -- oldest pending action, since pushing to the front moves its index.
    for _ = 1, #self.acts do
        if not self.acts then return end
        local act = self.acts[#self.acts]
        if not act or not self:CheckRunable_(act) then
            break
        end
        self:RunAct_(act)
    end 

    if not self.players then return end

    for act, player in pairs(self.players) do
        player:Update(delta)
    end

    if self.autoFixPushMessageEnabled and 0 == self.pushFixingCallingsNum then
        self.lastPushSince = self.lastPushSince + delta / BattleMgrCur.GetBattleRatio()

        if self.lastPushSince > 12 then
            self:FixPushMessage()
            self.lastPushSince = 0
        end
    end
end

function BMScheduler:FixPushMessage()
    
end

-- return whether fixing push messages is called or not
function BMScheduler:CheckPushMessageIdxAndHandleData_(data, handleFunc)
    if not self.autoFixPushMessageEnabled then
        handleFunc(data)
        return
    end

    -----------------------------------------------------------

    if data["id"] < self.pushIdxCur + 1 then
        return false

    elseif data["id"] == self.pushIdxCur + 1 then
        self.pushIdxCur = data["id"]
        self.lastPushSince = 0
        
        handleFunc(data)   
        return false

    else
        self:FixPushMessage()
        return true
    end
end

function BMScheduler:HandleBattleActionsData(data)
    self:CheckPushMessageIdxAndHandleData_(data, function(data)
        local act = nil
        for _, actData in pairs(data["actions"]) do
            actData.battleId = data["battleId"]
            act = BMActFactory.CreateAct(actData)
            self:PushAct(act)
        end
    end)
end

function BMScheduler:CheckPushData(data)
    return false
end

function BMScheduler:HandleBattleEndData(data)
    self.autoFixPushMessageEnabled = false
end

function BMScheduler:HandleWaitCountData(data)
    error()
end

function BMScheduler:PushAct(act)
    table.insert(self.acts, 1, act)

    if self.pushPursuitEnabled then
        self.ratioLvCur = self.ratioLvCur + 1
        BattleMgrCur.SetBattleRatio(BattleConfig.DEFAULT_RATIO * (self.ratioLvTable[self.ratioLvCur] or self.ratioLvTable[#self.ratioLvTable]))
    end
end

function BMScheduler:CheckRunable_(act)
    if  BattleConstants.BMActType.IN == act.type or
        (BattleConstants.BMActType.OUT == act.type and BattleConstants.BMTroopInOutWay.DIE ~= act.way)
    then
--        for battleId, fightPerformer in pairs(BattleMacroMgr.GetTroopMgr():GetAllFightPerformers()) do
--            if fightPerformer:IsQueueBlocked(act.side) then
--                return false
--            end
--        end
        return true

    elseif BattleConstants.BMActType.OUT == act.type and BattleConstants.BMTroopInOutWay.DIE == act.way then
        local fightPerformer = BattleMacroMgr.GetTroopMgr():GetFightPerformer(act.battleId)
        return nil ~= fightPerformer.troopEntities[act.side] and true == fightPerformer.troopEntities[act.side]:GetData().dead and false == fightPerformer:IsFightingbusy(act.side)
    
    elseif BattleConstants.BMActType.FIGHT == act.type then
        local fightPerformer = BattleMacroMgr.GetTroopMgr():GetFightPerformer(act.battleId)
        return nil == fightPerformer.troopEntities[act.side]

    elseif BattleConstants.BMActType.DUEL == act.type then
--        for battleId, fightPerformer in pairs(BattleMacroMgr.GetTroopMgr():GetAllFightPerformers()) do
--            if fightPerformer:IsQueueBlocked(BattleConstants.Side.ATT) or fightPerformer:IsQueueBlocked(BattleConstants.Side.DEF) then
--                return false
--            end
--        end
        return true

    elseif BattleConstants.BMActType.HP == act.type then
        local fightPerformer = BattleMacroMgr.GetTroopMgr():GetFightPerformer(act.battleId)
        if nil == fightPerformer then return false end

        for _, side in pairs({BattleConstants.Side.ATT, BattleConstants.Side.DEF}) do
        if nil ~= act.hpData[side] then
            if nil == fightPerformer.troopEntities[side] then return false end
            if fightPerformer.troopEntities[side]:GetId() ~= act.hpData[side].troopId then return false end
        end
    end
        return true
    
    else
        return true
    end
end

function BMScheduler:RunAct_(act)
    local player = BMPlayerFactory.CreatePlayer(act)
    self.players[act] = player

    player:AddEventListener(BattleConstants.EventType.BM_ACT_PLAYER_FINISHED, function()
        self.players[act] = nil
    end)

    table.removebyvalue(self.acts, act)

    if self.pushPursuitEnabled then
        self.ratioLvCur = self.ratioLvCur - 1
        BattleMgrCur.SetBattleRatio(BattleConfig.DEFAULT_RATIO * (self.ratioLvTable[self.ratioLvCur] or self.ratioLvTable[#self.ratioLvTable]))
    end

    player:Run(act)
end

return BMScheduler
