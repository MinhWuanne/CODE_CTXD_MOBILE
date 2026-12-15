local StoryBattleTroopMgr = class("StoryBattleTroopMgr", BattleCls.CBMTroopMgr)

function StoryBattleTroopMgr:Start(scriptFile)
    BattleCls.CBMTroopMgr.Start(self)

    self.scriptFile = scriptFile

    local troopData = nil;
    local troop = nil
    local troopEntity = nil

    for i = 1, self.maxTroopNumOfSide - BattleConfig.FIGHT_NUM do
        if nil == scriptFile.battleInfo.attackers[i] then break end
        troopData = StoryBattleConfig.GenerateTroopDataWithServerFormat(scriptFile.battleInfo.attackers[i])

        troop = BattleCls.CTroop.new()
        troop:InitWithTroopData(troopData)
        troop.loc = StoryBattleConfig.GetQueueLoc(i, troop.side)

        troopEntity = self:CreateTroopEntity(troop)
        table.insert(self.queues[BattleConstants.Side.ATT], troopEntity)
        troopEntity:SetPosSandbox(StoryBattleConfig.GetTroopPos(troop.loc))
    end
    
    for i = 1, self.maxTroopNumOfSide - BattleConfig.FIGHT_NUM do
        if nil == scriptFile.battleInfo.defenders[i] then break end
        troopData = StoryBattleConfig.GenerateTroopDataWithServerFormat(scriptFile.battleInfo.defenders[i])

        troop = BattleCls.CTroop.new()
        troop:InitWithTroopData(troopData)
        troop.loc = StoryBattleConfig.GetQueueLoc(i, troop.side)
        
        local troopEntity = self:CreateTroopEntity(troop)
        table.insert(self.queues[BattleConstants.Side.DEF], troopEntity)
        troopEntity:SetPosSandbox(StoryBattleConfig.GetTroopPos(troop.loc))
    end
end

function StoryBattleTroopMgr:End()
    self.scriptFile = nil

    BattleCls.CBMTroopMgr.End(self)
end

function StoryBattleTroopMgr:ReArrangeTroopLocs(side)
    local loc = nil
    for i = 1, self.maxTroopNumOfSide - BattleConfig.FIGHT_NUM do
        loc = BattleConfig.GetQueueLoc(i, side)
        if nil == self.troopEntities_loc[loc] then
            self:CoverFreeLoc_(loc)
        end
    end
end

return StoryBattleTroopMgr